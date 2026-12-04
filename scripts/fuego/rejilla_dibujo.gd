@tool
class_name RejillaDibujo
extends Node3D
## Lo que se ve de una RejillaCalor (la simulación va aparte, en ella):
## - **Barras** de la rejilla con su marco (si `crear_barras`).
## - **Brasas**: trozos de carbón low-poly bajo la rejilla, tantos como carbón
##   quede en cada celda; brillan según el fuego (shaders/brasas.gdshader) y se
##   vuelven grises de ceniza al acabarse. También ajusta la luz de las brasas.
## - **Depuración** (F3): un cuadro de color por celda, de azul (frío) a rojo.
## Lo crea la propia RejillaCalor como hijo «Dibujo» y lee sus datos.

const BRASAS_CADA := 0.1
const DEPURACION_CADA := 0.2

var rejilla: RejillaCalor
var _malla_depuracion: MultiMeshInstance3D
var _malla_brasas: MultiMeshInstance3D
var _reloj_depuracion := 0.0
var _reloj_brasas := 0.0


func _init(p_rejilla: RejillaCalor = null) -> void:
	rejilla = p_rejilla
	name = "Dibujo"


func _ready() -> void:
	if rejilla == null:
		rejilla = get_parent() as RejillaCalor
	if rejilla.crear_barras:
		_crear_barras()
	if not Engine.is_editor_hint():
		_crear_brasas()
		_crear_depuracion()


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_reloj_brasas -= delta
	if _reloj_brasas <= 0.0:
		_reloj_brasas = BRASAS_CADA
		pintar_brasas()
	_reloj_depuracion -= delta
	if _malla_depuracion and _malla_depuracion.visible and _reloj_depuracion <= 0.0:
		_reloj_depuracion = DEPURACION_CADA
		_pintar_depuracion()


func _tam_celda() -> Vector2:
	return Vector2(rejilla.tamano.x / rejilla.celdas.x, rejilla.tamano.y / rejilla.celdas.y)


# --- Barras de la rejilla: de delante a atrás, con un marco alrededor ---

func _crear_barras() -> void:
	var tamano := rejilla.tamano
	var material := StandardMaterial3D.new()
	material.albedo_color = Paleta.METAL
	material.metallic = 0.6
	material.roughness = 0.5
	var barra := BoxMesh.new()
	barra.size = Vector3(0.012, 0.012, tamano.y)
	barra.material = material
	var marco := BoxMesh.new()
	marco.size = Vector3(tamano.x, 0.016, 0.016)
	marco.material = material
	var num := maxi(2, int(tamano.x / rejilla.separacion_barras))
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = barra
	multi.instance_count = num
	for k in num:
		var x := -tamano.x * 0.5 + tamano.x * (k + 0.5) / num
		multi.set_instance_transform(k, Transform3D(Basis(), Vector3(x, -0.008, 0)))
	var barras := MultiMeshInstance3D.new()
	barras.name = "Barras"
	barras.multimesh = multi
	add_child(barras)
	for signo in [-1.0, 1.0]:
		var lado := MeshInstance3D.new()
		lado.name = "Marco"
		lado.mesh = marco
		lado.position = Vector3(0, -0.008, signo * tamano.y * 0.5)
		add_child(lado)


# --- Brasas visibles ---

func _crear_brasas() -> void:
	var trozo := SphereMesh.new()
	trozo.radius = 0.035
	trozo.height = 0.05
	trozo.radial_segments = 5
	trozo.rings = 2
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/brasas.gdshader")
	trozo.material = material
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = trozo
	multi.instance_count = rejilla.celdas.x * rejilla.celdas.y * RejillaCalor.BRASAS_POR_CELDA
	_malla_brasas = MultiMeshInstance3D.new()
	_malla_brasas.name = "Brasas"
	_malla_brasas.multimesh = multi
	_malla_brasas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_malla_brasas)
	pintar_brasas()


## Cada celda muestra tantos trozos como carbón le queda; brillan según el
## fuego y se vuelven grises de ceniza cuando se acaban.
func pintar_brasas() -> void:
	if _malla_brasas == null:
		return
	var multi := _malla_brasas.multimesh
	var tamano := rejilla.tamano
	var celdas := rejilla.celdas
	var carbon := rejilla.carbon
	var tam_celda := _tam_celda()
	var por_celda := RejillaCalor.BRASAS_POR_CELDA
	var azar := RandomNumberGenerator.new()
	var fondo := -rejilla.altura - 0.03
	for celda in carbon.size():
		var x := celda % celdas.x
		var z := celda / celdas.x
		var visibles := ceili(carbon[celda] * por_celda)
		azar.seed = celda * 7919 + 17
		for k in por_celda:
			var i := celda * por_celda + k
			var desplazamiento := Vector3(
				azar.randf_range(-0.45, 0.45) * tam_celda.x, azar.randf_range(0.0, 0.02),
				azar.randf_range(-0.45, 0.45) * tam_celda.y)
			var giro := Basis.from_euler(Vector3(azar.randf() * TAU, azar.randf() * TAU, azar.randf() * TAU))
			var escala := azar.randf_range(0.8, 1.3) * (0.6 + 0.4 * clampf(carbon[celda] * 2.0, 0.0, 1.0))
			if k >= visibles:
				escala = 0.0
			var centro := Vector3(-tamano.x * 0.5 + (x + 0.5) * tam_celda.x, fondo, -tamano.y * 0.5 + (z + 0.5) * tam_celda.y)
			multi.set_instance_transform(i, Transform3D(giro.scaled(Vector3.ONE * escala), centro + desplazamiento))
			# r = fuego, g = ceniza, b = fase del parpadeo.
			var ceniza := clampf(1.0 - carbon[celda] * 2.5, 0.0, 0.8)
			multi.set_instance_color(i, Color(rejilla.fuego[celda], ceniza, azar.randf(), 1.0))
	var luz := rejilla.luz
	if luz:
		luz.light_energy = rejilla.energia_luz_maxima * rejilla.calor_medio()
		luz.visible = luz.light_energy > 0.02


# --- Depuración: un cuadro de color por celda (azul frío → rojo caliente) ---

func _crear_depuracion() -> void:
	var tamano := rejilla.tamano
	var celdas := rejilla.celdas
	var tam_celda := _tam_celda()
	var plano := PlaneMesh.new()
	plano.size = tam_celda * 0.9
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.vertex_color_use_as_albedo = true
	plano.material = material
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = plano
	multi.instance_count = celdas.x * celdas.y
	for z in celdas.y:
		for x in celdas.x:
			var centro := Vector3(
				-tamano.x * 0.5 + (x + 0.5) * tam_celda.x, 0.005,
				-tamano.y * 0.5 + (z + 0.5) * tam_celda.y)
			multi.set_instance_transform(z * celdas.x + x, Transform3D(Basis(), centro))
	_malla_depuracion = MultiMeshInstance3D.new()
	_malla_depuracion.name = "DepuracionCalor"
	_malla_depuracion.multimesh = multi
	_malla_depuracion.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_malla_depuracion)
	var dep := get_node_or_null("/root/Depuracion")
	_malla_depuracion.visible = dep.activa if dep else false
	if dep:
		dep.cambiado.connect(func(activa: bool) -> void: _malla_depuracion.visible = activa)
	_pintar_depuracion()


func _pintar_depuracion() -> void:
	var multi := _malla_depuracion.multimesh
	var celdas := rejilla.celdas
	for i in celdas.x * celdas.y:
		var temperatura := rejilla.temperatura_celda(i % celdas.x, i / celdas.x)
		var t := inverse_lerp(rejilla.temperatura_ambiente, rejilla.temperatura_maxima, temperatura)
		var color := Color(0.2, 0.4, 1.0).lerp(Color(1.0, 0.85, 0.1), clampf(t * 2.0, 0.0, 1.0))
		if t > 0.5:
			color = Color(1.0, 0.85, 0.1).lerp(Color(1.0, 0.1, 0.05), clampf((t - 0.5) * 2.0, 0.0, 1.0))
		color.a = 0.45
		multi.set_instance_color(i, color)
