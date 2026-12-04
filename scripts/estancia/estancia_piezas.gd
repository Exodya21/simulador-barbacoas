@tool
class_name EstanciaPiezas
extends RefCounted
## Piezas low-poly con las que se levanta la estancia (sobre Geo): cajas,
## postes, letreros, luces, bombillas, guirnaldas, fuego, humo, tablones,
## escombro, árboles, álamos, losas y ventanas, con los colores propios del
## escenario. Lo usan Estancia y las zonas (scripts/estancia/zonas/).
## Guarda las luces del fuego para que Estancia las haga parpadear.

# Colores propios del escenario (los de la paleta van en Paleta).
const C_PASTO := Color("5f9440")
const C_PASTO_SECO := Color("8a8550")
const C_CAMPO := Color("6f9a48")
const C_TIERRA := Color("b08a5e")
const C_CAL := Color("f1ebdf")
const C_CAL_SUCIA := Color("cbbfa8")
const C_MANCHA := Color("8f8a70")
const C_ZOCALO := Color("8e8577")
const C_TEJA := Color("b3472f")
const C_TEJA_VIEJA := Color("7a4a3c")
const C_TEJA_OSCURA := Color("6b3a2a")
const C_MADERA_OSCURA := Color("5e3b25")
const C_MADERA_VIEJA := Color("6e6152")
const C_LADRILLO_VIEJO := Color("8a4a3a")
const C_BALDOSA := Color("b86b4b")
const C_BALDOSA_SUCIA := Color("85614f")
const C_GALERIA := Color("cdb898")
const C_PAJA := Color("c9a24e")
const C_PAJA_VIEJA := Color("8c7b58")
const C_HIERRO := Color("2d2d30")
const C_OXIDO := Color("6b3d26")
const C_PIEDRA := Color("cfc6b4")
const C_ESCOMBRO := Color("8c8378")
const C_POSTIGO := Color("3f7a4c")
const C_HUECO := Color("1d1a18")
const C_HOJA := Color("3f6e2f")
const C_HOJA_OSCURA := Color("2f5424")
const C_ALAMO := Color("355f27")
const C_SECO := Color("7d6a45")
const C_LAVANDA := Color("8e6bb8")
const C_LIMON := Color("e8d23a")
const C_SANTA_RITA := Color("d6336f")
const C_HAMACA := Color("c0392b")
const C_LUZ := Color("ffd27a")
## Luz anaranjada de las llamas.
const C_LUZ_FUEGO := Color("ff9a3c")
const C_CERRO := Color("587f3c")

# Colores de detalles de cada zona.
## Soga del aljibe.
const C_SOGA := Color("b9a27a")
## Balde de madera del aljibe.
const C_BALDE := Color("6f5a3a")
## Barricas del bodegón.
const C_BARRICA := Color("7a4e2d")
## Picaporte de la casa.
const C_LATON := Color("d4a93c")
## Flecos de la hamaca.
const C_FLECOS := Color("e67e22")
## Sillones de mimbre de la galería.
const C_MIMBRE := Color("c8a06a")
## Cactus de la mesita.
const C_CACTUS := Color("6a994e")
## Pasto cortado (desbroce hecho): base…
const C_PASTO_CORTADO := Color("5f9a3c")
## …y punta de las briznas.
const C_PASTO_CORTADO_PUNTA := Color("8fbf55")
## Pasto seco y maleza (sin desbrozar): base…
const C_MALEZA := Color("7d7f3e")
## …y punta.
const C_MALEZA_PUNTA := Color("b3a25c")
## Yuyos: del verde oscuro…
const C_YUYO := Color("3e4a22")
## …al marrón seco.
const C_YUYO_SECO := Color("5c4a2c")
## Neumáticos tirados.
const C_NEUMATICO := Color("222222")
## Pasto de fuera del cerco: base…
const C_PASTO_CAMPO := Color("5d8c3c")
## …y punta.
const C_PASTO_CAMPO_PUNTA := Color("8a9a4a")
## Tronco y raíces del ombú.
const C_CORTEZA_OMBU := Color("6b4a2e")
## Lavanda en sombra.
const C_LAVANDA_OSCURA := Color("6e4f99")
## Flores amarillas del jardín.
const C_FLOR_AMARILLA := Color("e9c46a")
## Blanco roto: flores, platos y la tapa de la conservadora.
const C_BLANCO_ROTO := Color("f4f1ea")
## Hojas del limonero.
const C_HOJA_LIMONERO := Color("4a8a32")
## Vasos de la mesa.
const C_VIDRIO := Color("dfe8ea")
## Botellas de vino de la mesa.
const C_BOTELLA := Color("2d4a2a")
## Cordero en la cruz del asador.
const C_CORDERO := Color("a0522d")
## Cartel de la tranquera, reformado…
const C_CARTEL := Color("2a2a2a")
## …y caído.
const C_CARTEL_VIEJO := Color("3a3734")
## Letras casi borradas del cartel caído.
const C_LETRAS_GASTADAS := Color("8a8378")
## Conservadora azul.
const C_CONSERVADORA := Color("2f6fa3")

## Luces de fuego que parpadean (las mueve Estancia._process).
var luces_fuego: Array[OmniLight3D] = []


func caja(p: Node3D, tam: Vector3, pos: Vector3, c: Color, rot := Vector3.ZERO, solida := true) -> MeshInstance3D:
	return Geo.caja(p, tam, pos, c, rot, solida)

func poste(p: Node3D, pos: Vector3, alto: float, radio: float, c: Color, solida := true) -> MeshInstance3D:
	return Geo.cilindro(p, radio, radio * 0.9, alto, pos + Vector3(0, alto * 0.5, 0), c, 7, Vector3.ZERO, solida)

func letrero(p: Node3D, texto: String, pos: Vector3, rot_y: float, tam: int, c: Color) -> Label3D:
	var l := Label3D.new()
	l.text = texto
	l.font_size = tam
	l.pixel_size = 0.004
	l.modulate = c
	l.outline_size = 0
	l.double_sided = false
	l.position = pos
	l.rotation_degrees.y = rot_y
	p.add_child(l)
	return l

func poner_luz(p: Node3D, pos: Vector3, energia: float, alcance: float, color := C_LUZ, parpadea := false, sombra := false) -> OmniLight3D:
	var luz := OmniLight3D.new()
	luz.position = pos
	luz.light_color = color
	luz.light_energy = energia
	luz.omni_range = alcance
	luz.shadow_enabled = sombra
	p.add_child(luz)
	if parpadea:
		luz.set_meta("energia", energia)
		luces_fuego.append(luz)
	return luz

## Bombilla encendida (guirnaldas, farolas).
func bombilla(p: Node3D, pos: Vector3, radio := 0.05) -> void:
	var sm := SphereMesh.new()
	sm.radius = radio
	sm.height = radio * 2.0
	sm.radial_segments = 6
	sm.rings = 3
	Geo.malla(p, sm, pos, C_LUZ, Vector3.ZERO, Geo.material(C_LUZ, 0.5, 4.0))

## Guirnalda de bombillas colgando entre dos puntos.
func guirnalda(p: Node3D, a: Vector3, b: Vector3, flecha: float, separacion := 0.6) -> void:
	var tramos := maxi(2, int(a.distance_to(b) / separacion))
	var puntos := Geo.curva_colgante(a, b, flecha, tramos)
	for i in range(puntos.size() - 1):
		Geo.barra(p, puntos[i], puntos[i + 1], 0.015, C_HIERRO)
	for i in range(1, puntos.size() - 1):
		bombilla(p, puntos[i] + Vector3(0, -0.07, 0))

## Llamas: conos que brillan y una luz que parpadea.
func poner_fuego(p: Node3D, pos: Vector3, tam := 1.0) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(pos.x * 100.0)
	for i in 5:
		var off := Vector3(rng.randf_range(-0.25, 0.25), 0, rng.randf_range(-0.15, 0.15)) * tam
		var alto := rng.randf_range(0.3, 0.6) * tam
		var color := Paleta.BRASA if i % 2 == 0 else Paleta.LLAMA
		var cm := CylinderMesh.new()
		cm.top_radius = 0.0
		cm.bottom_radius = 0.12 * tam
		cm.height = alto
		cm.radial_segments = 5
		cm.rings = 1
		var mi := Geo.malla(p, cm, pos + off + Vector3(0, alto * 0.5, 0), color, Vector3.ZERO, Geo.material(color, 0.6, 3.0))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	poner_luz(p, pos + Vector3(0, 0.6, 0.3), 2.5 * tam, 7.0, C_LUZ_FUEGO, true, true)

## Humo que sube de una chimenea.
func poner_humo(p: Node3D, pos: Vector3) -> void:
	var humo := CPUParticles3D.new()
	humo.position = pos
	humo.amount = 26
	humo.lifetime = 7.0
	humo.preprocess = 7.0
	humo.direction = Vector3.UP
	humo.spread = 12.0
	humo.gravity = Vector3(0.25, 0.35, 0)
	humo.initial_velocity_min = 0.4
	humo.initial_velocity_max = 0.7
	humo.scale_amount_min = 0.6
	humo.scale_amount_max = 1.2
	var curva := Curve.new()
	curva.add_point(Vector2(0, 0.4))
	curva.add_point(Vector2(1, 2.6))
	humo.scale_amount_curve = curva
	var rampa := Gradient.new()
	rampa.set_color(0, Color(0.85, 0.82, 0.8, 0.35))
	rampa.set_color(1, Color(0.85, 0.82, 0.8, 0.0))
	humo.color_ramp = rampa
	var quad := QuadMesh.new()
	quad.size = Vector2(1.2, 1.2)
	var bocanada := GradientTexture2D.new()
	bocanada.fill = GradientTexture2D.FILL_RADIAL
	bocanada.fill_from = Vector2(0.5, 0.5)
	bocanada.fill_to = Vector2(0.5, 0.0)
	var degradado := Gradient.new()
	degradado.set_color(0, Color(1, 1, 1, 1))
	degradado.set_color(1, Color(1, 1, 1, 0))
	bocanada.gradient = degradado
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = bocanada
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.vertex_color_use_as_albedo = true
	quad.material = mat
	humo.mesh = quad
	p.add_child(humo)

## Tablones clavados en cruz tapando un hueco (puertas y ventanas en ruinas).
func tapiado(p: Node3D, centro: Vector3, ancho: float, alto: float, rot_y := 0.0) -> void:
	var base := Node3D.new()
	base.position = centro
	base.rotation_degrees.y = rot_y
	p.add_child(base)
	var largo := sqrt(ancho * ancho + alto * alto)
	var ang := rad_to_deg(atan2(alto, ancho))
	caja(base, Vector3(largo, 0.16, 0.04), Vector3(0, 0, 0.04), C_MADERA_VIEJA, Vector3(0, 0, ang), false)
	caja(base, Vector3(largo, 0.16, 0.04), Vector3(0, 0, 0.07), C_MADERA_VIEJA, Vector3(0, 0, -ang), false)
	caja(base, Vector3(ancho + 0.2, 0.18, 0.04), Vector3(0, alto * 0.3, 0.09), C_MADERA_VIEJA, Vector3(0, 0, 3), false)

## Montón de escombro (cascotes y ladrillos sueltos).
func escombro(p: Node3D, centro: Vector3, radio: float, semilla: int, color := C_ESCOMBRO) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	for i in 7:
		var off := Vector3(rng.randf_range(-radio, radio), 0, rng.randf_range(-radio, radio))
		var r := rng.randf_range(0.2, 0.45) * radio
		Geo.bola(p, r, centro + off + Vector3(0, r * 0.4, 0), color.lerp(C_LADRILLO_VIEJO, rng.randf() * 0.5), Vector3(1, 0.6, 1), 0.3, semilla + i, 5)
	for i in 6:
		var off := Vector3(rng.randf_range(-radio, radio) * 1.4, 0.06, rng.randf_range(-radio, radio) * 1.4)
		caja(p, Vector3(0.24, 0.07, 0.12), centro + off, C_LADRILLO_VIEJO, Vector3(rng.randf_range(-20, 20), rng.randf() * 180.0, 0), false)

## Árbol genérico de copa redonda.
func arbol(p: Node3D, pos: Vector3, alto: float, semilla: int, color := C_HOJA, seco := false) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	Geo.cilindro(p, 0.22 * alto / 6.0 + 0.1, 0.12, alto * 0.55, pos + Vector3(0, alto * 0.275, 0), C_MADERA_OSCURA, 6)
	var copas := 3 if seco else 4
	for i in copas:
		var off := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.3, 0.5), rng.randf_range(-1, 1)) * alto * 0.18
		var r := alto * rng.randf_range(0.2, 0.28) * (0.7 if seco else 1.0)
		var c := color.lerp(C_HOJA_OSCURA, rng.randf() * 0.6)
		Geo.bola(p, r, pos + Vector3(0, alto * 0.7, 0) + off, c, Vector3.ONE, 0.22, semilla + i, 7)

## Álamo: alto y fino.
func alamo(p: Node3D, pos: Vector3, semilla: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var alto := rng.randf_range(9.0, 12.0)
	Geo.cilindro(p, 0.2, 0.12, 2.0, pos + Vector3(0, 1.0, 0), C_MADERA_OSCURA, 6)
	Geo.bola(p, 1.0, pos + Vector3(0, alto * 0.55, 0), C_ALAMO.lerp(C_HOJA_OSCURA, rng.randf() * 0.5), Vector3(1.4, alto * 0.42, 1.4), 0.12, semilla, 8)

## Losas de piedra a lo largo de un camino.
func camino_losas(p: Node3D, puntos: PackedVector3Array, semilla: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var transformadas: Array[Transform3D] = []
	var colores: Array[Color] = []
	for i in range(puntos.size() - 1):
		var a := puntos[i]
		var b := puntos[i + 1]
		var dir := (b - a).normalized()
		var giro := atan2(dir.x, dir.z)
		var pasos := int(a.distance_to(b) / 0.75)
		for k in pasos:
			var pos := a.lerp(b, float(k) / pasos)
			for lado: float in [-0.38, 0.38]:
				var lat := Vector3(dir.z, 0, -dir.x) * (lado + rng.randf_range(-0.08, 0.08))
				var bas := Basis(Vector3.UP, giro + rng.randf_range(-0.25, 0.25)).scaled(Vector3(rng.randf_range(0.8, 1.1), 1, rng.randf_range(0.8, 1.1)))
				transformadas.append(Transform3D(bas, pos + lat + Vector3(0, 0.02, 0)))
				colores.append(C_PIEDRA.lerp(C_ESCOMBRO, rng.randf() * 0.4))
	var bm := BoxMesh.new()
	bm.size = Vector3(0.62, 0.05, 0.6)
	Geo.multi(p, bm, transformadas, colores, false)

func plano(tam: Vector2) -> PlaneMesh:
	var pm := PlaneMesh.new()
	pm.size = tam
	return pm

## Ventana en una fachada que mira a +Z: hueco, marco y, si está bien, reja;
## si no, tapiada con tablones.
func ventana(z: Node3D, centro: Vector3, marco: Color, bien: bool, ancho := 1.2, alto := 1.5) -> void:
	caja(z, Vector3(ancho + 0.2, alto + 0.2, 0.06), centro + Vector3(0, 0, 0.02), marco, Vector3.ZERO, false)
	caja(z, Vector3(ancho, alto, 0.06), centro + Vector3(0, 0, 0.04), C_HUECO, Vector3.ZERO, false)
	if bien:
		for i in 4:
			var x := -ancho * 0.5 + ancho * (i + 1) / 5.0
			caja(z, Vector3(0.03, alto, 0.03), centro + Vector3(x, 0, 0.09), C_HIERRO, Vector3.ZERO, false)
		caja(z, Vector3(ancho, 0.03, 0.03), centro + Vector3(0, 0, 0.09), C_HIERRO, Vector3.ZERO, false)
	else:
		tapiado(z, centro + Vector3(0, 0, 0.05), ancho, alto)
