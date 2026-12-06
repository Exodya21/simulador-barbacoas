class_name EfectosFuego
extends RefCounted
## Fábrica de partículas del fuego, con el estilo low-poly del juego:
## - **humo**: bocanadas redondas y suaves que suben, crecen y se desvanecen.
## - **llamas**: lenguas de fuego en forma de cono de 4 caras, de amarillo a naranja.
## - **chispas**: cubitos naranjas que saltan hacia arriba y caen.
## Son CPUParticles3D (funcionan igual en todas las gráficas y en las pruebas
## headless). Emiten en coordenadas del mundo: lo que ya ha salido no sigue al
## nodo. La intensidad se cambia con `color.a` (humo) o con los puntos de
## salida (`EMISSION_SHAPE_POINTS`), nunca con `amount`, que las reinicia.

static var _material_humo: StandardMaterial3D
static var _material_llama: StandardMaterial3D


## Humo que sube. `color` se mezcla con la rampa (su alfa = cuánto se ve).
static func humo(cantidad := 16, vida := 3.0, tamano := 0.25) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = "Humo"
	p.amount = cantidad
	p.lifetime = vida
	p.direction = Vector3.UP
	p.spread = 10.0
	p.gravity = Vector3(0.08, 0.25, 0.0)
	p.initial_velocity_min = 0.15
	p.initial_velocity_max = 0.35
	p.damping_min = 0.05
	p.damping_max = 0.15
	p.angle_min = -180.0
	p.angle_max = 180.0
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.2
	p.scale_amount_curve = _curva([Vector2(0, 0.35), Vector2(1, 2.4)])
	p.color = Paleta.HUMO
	p.color_ramp = _rampa([Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.45), Color(1, 1, 1, 0.0)], [0.0, 0.15, 1.0])
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * tamano
	quad.material = _mat_humo()
	p.mesh = quad
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p


## Llamas cortas que lamen hacia arriba. `altura` es lo que sube una llama (m).
static func llamas(cantidad := 40, altura := 0.12) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = "Llamas"
	p.amount = cantidad
	p.lifetime = 0.45
	p.randomness = 0.5
	p.direction = Vector3.UP
	p.spread = 8.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = altura / 0.45 * 0.7
	p.initial_velocity_max = altura / 0.45 * 1.3
	p.angle_min = -180.0
	p.angle_max = 180.0
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.1
	p.scale_amount_curve = _curva([Vector2(0, 0.6), Vector2(0.3, 1.0), Vector2(1, 0.0)])
	p.color_ramp = _rampa([Paleta.LLAMA, Paleta.BRASA, Paleta.BRASA.darkened(0.3)], [0.0, 0.5, 1.0])
	var cono := CylinderMesh.new()
	cono.top_radius = 0.0
	cono.bottom_radius = 0.022
	cono.height = 0.07
	cono.radial_segments = 4
	cono.rings = 1
	cono.material = _mat_llama()
	p.mesh = cono
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p


## Chispas que saltan y caen. Con `una_vez` sale una ráfaga al poner `emitting`.
static func chispas(cantidad := 24, una_vez := false) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = "Chispas"
	p.amount = cantidad
	p.lifetime = 1.1
	p.one_shot = una_vez
	p.explosiveness = 0.9 if una_vez else 0.0
	p.randomness = 0.6
	p.direction = Vector3.UP
	p.spread = 35.0
	p.gravity = Vector3(0, -2.5, 0)
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 2.4
	p.damping_min = 0.5
	p.damping_max = 1.5
	p.scale_amount_curve = _curva([Vector2(0, 1.0), Vector2(1, 0.0)])
	p.color_ramp = _rampa([Paleta.LLAMA, Paleta.CHISPA, Paleta.BRASA], [0.0, 0.4, 1.0])
	var cubo := BoxMesh.new()
	cubo.size = Vector3.ONE * 0.008
	cubo.material = _mat_llama()
	p.mesh = cubo
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p


## Pone los puntos de salida (en coordenadas locales del emisor) y lo enciende
## si hay alguno; sin puntos deja de emitir (lo que ya salió acaba su vida).
static func emitir_en(p: CPUParticles3D, puntos: PackedVector3Array) -> void:
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_POINTS
	if puntos.is_empty():
		p.emitting = false
		return
	p.emission_points = puntos
	p.emitting = true


static func _mat_humo() -> StandardMaterial3D:
	if _material_humo == null:
		var bocanada := GradientTexture2D.new()
		bocanada.fill = GradientTexture2D.FILL_RADIAL
		bocanada.fill_from = Vector2(0.5, 0.5)
		bocanada.fill_to = Vector2(0.5, 0.0)
		bocanada.gradient = _rampa([Color(1, 1, 1, 1), Color(1, 1, 1, 0.6), Color(1, 1, 1, 0)], [0.0, 0.5, 1.0])
		_material_humo = StandardMaterial3D.new()
		_material_humo.albedo_texture = bocanada
		_material_humo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_material_humo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_material_humo.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		_material_humo.vertex_color_use_as_albedo = true
	return _material_humo


static func _mat_llama() -> StandardMaterial3D:
	if _material_llama == null:
		_material_llama = StandardMaterial3D.new()
		_material_llama.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_material_llama.vertex_color_use_as_albedo = true
	return _material_llama


static func _curva(puntos: Array[Vector2]) -> Curve:
	var c := Curve.new()
	for punto in puntos:
		c.add_point(punto)
	return c


static func _rampa(colores: Array[Color], posiciones: Array[float]) -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array(posiciones)
	g.colors = PackedColorArray(colores)
	return g
