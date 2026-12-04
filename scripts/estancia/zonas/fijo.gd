@tool
extends RefCounted
## Lo que no se reforma: el campo, el camino de tierra, el alambrado, los
## álamos, el monte, los cerros, el pasto de fuera y el ombú.


static func construir(pz: EstanciaPiezas, p: Node3D) -> void:
	# Suelo: un campo grande con colisión y el camino de tierra.
	pz.caja(p, Vector3(400, 0.2, 400), Vector3(0, -0.1, 0), EstanciaPiezas.C_CAMPO)
	var tierra := PlaneMesh.new()
	tierra.size = Vector2(5.5, PlanoEstancia.CAMINO_FIN_Z - PlanoEstancia.TRANQUERA_Z + 14)
	Geo.malla(p, tierra, Vector3(0, 0.012, (PlanoEstancia.TRANQUERA_Z + PlanoEstancia.CAMINO_FIN_Z + 14) * 0.5 - 7), EstanciaPiezas.C_TIERRA)
	_cerco(pz, p)
	# Álamos a los lados del camino y por detrás del terreno.
	var n := 0
	var z := PlanoEstancia.TRANQUERA_Z + 3.0
	while z < PlanoEstancia.CAMINO_FIN_Z + 8:
		pz.alamo(p, Vector3(-8.0, 0, z), 100 + n)
		pz.alamo(p, Vector3(8.0, 0, z), 200 + n)
		z += 5.0
		n += 1
	for i in 13:
		pz.alamo(p, Vector3(-36 + i * 6.0, 0, -PlanoEstancia.MITAD.y - 4.0), 300 + i)
	for i in 8:
		pz.alamo(p, Vector3(-PlanoEstancia.MITAD.x - 4.0, 0, -21 + i * 6.0), 400 + i)
		pz.alamo(p, Vector3(PlanoEstancia.MITAD.x + 4.0, 0, -21 + i * 6.0), 500 + i)
	# Monte y cerros a lo lejos.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 40:
		var ang := rng.randf() * TAU
		var dist := rng.randf_range(55.0, 95.0)
		var pos := Vector3(cos(ang) * dist, 0, sin(ang) * dist * 0.8)
		if absf(pos.x) < 14 and pos.z > 20:
			continue
		pz.arbol(p, pos, rng.randf_range(6.0, 10.0), 600 + i)
	for i in 9:
		var ang := TAU * i / 9.0 + 0.3
		var dist := rng.randf_range(170.0, 190.0)
		Geo.bola(p, rng.randf_range(35.0, 60.0), Vector3(cos(ang) * dist, -8.0, sin(ang) * dist), EstanciaPiezas.C_CERRO.lerp(EstanciaPiezas.C_HOJA_OSCURA, rng.randf() * 0.5), Vector3(1.8, 0.35, 1.2), 0.08, 700 + i, 10)
	# Pasto de fuera del cerco (dentro lo pone el desbroce).
	Geo.pasto(p, Rect2(-70, -55, 140, 125), 1.6, 0.35, EstanciaPiezas.C_PASTO_CAMPO, EstanciaPiezas.C_PASTO_CAMPO_PUNTA, [Rect2(-3, PlanoEstancia.TRANQUERA_Z, 6, 40)], 11, Rect2(-PlanoEstancia.MITAD.x, -PlanoEstancia.MITAD.y, PlanoEstancia.MITAD.x * 2, PlanoEstancia.MITAD.y * 2))
	_ombu(pz, p)


## Alambrado de postes y alambre alrededor del terreno y del camino, con
## paredes invisibles para que no se salga.
static func _cerco(pz: EstanciaPiezas, p: Node3D) -> void:
	var tramos: Array = [
		[Vector3(-PlanoEstancia.MITAD.x, 0, -PlanoEstancia.MITAD.y), Vector3(PlanoEstancia.MITAD.x, 0, -PlanoEstancia.MITAD.y)],
		[Vector3(-PlanoEstancia.MITAD.x, 0, -PlanoEstancia.MITAD.y), Vector3(-PlanoEstancia.MITAD.x, 0, PlanoEstancia.MITAD.y)],
		[Vector3(PlanoEstancia.MITAD.x, 0, -PlanoEstancia.MITAD.y), Vector3(PlanoEstancia.MITAD.x, 0, PlanoEstancia.MITAD.y)],
		[Vector3(-PlanoEstancia.MITAD.x, 0, PlanoEstancia.MITAD.y), Vector3(-3.2, 0, PlanoEstancia.MITAD.y)],
		[Vector3(3.2, 0, PlanoEstancia.MITAD.y), Vector3(PlanoEstancia.MITAD.x, 0, PlanoEstancia.MITAD.y)],
		[Vector3(-6, 0, PlanoEstancia.TRANQUERA_Z), Vector3(-6, 0, PlanoEstancia.CAMINO_FIN_Z)],
		[Vector3(6, 0, PlanoEstancia.TRANQUERA_Z), Vector3(6, 0, PlanoEstancia.CAMINO_FIN_Z)],
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for tramo in tramos:
		var a: Vector3 = tramo[0]
		var b: Vector3 = tramo[1]
		var postes := maxi(1, int(a.distance_to(b) / 3.0))
		for i in postes + 1:
			var pos := a.lerp(b, float(i) / postes)
			var inclinado := Vector3(rng.randf_range(-4, 4), 0, rng.randf_range(-4, 4))
			Geo.cilindro(p, 0.07, 0.06, 1.4, pos + Vector3(0, 0.7, 0), EstanciaPiezas.C_MADERA_VIEJA, 5, inclinado, false)
		for alto in [0.45, 0.8, 1.15]:
			Geo.barra(p, a + Vector3(0, alto, 0), b + Vector3(0, alto, 0), 0.012, EstanciaPiezas.C_HIERRO)
		var medio := (a + b) * 0.5 + Vector3(0, 1.5, 0)
		var largo := a.distance_to(b)
		var tam := Vector3(0.3, 3.0, largo) if absf(a.x - b.x) < 0.01 else Vector3(largo, 3.0, 0.3)
		Geo.muro_invisible(p, tam, medio)
	Geo.muro_invisible(p, Vector3(12, 3, 0.3), Vector3(0, 1.5, PlanoEstancia.CAMINO_FIN_Z))


## Ombú: el árbol del abuelo. Siempre en pie, con raíces enormes.
static func _ombu(pz: EstanciaPiezas, p: Node3D) -> void:
	var o := PlanoEstancia.OMBU
	Geo.cilindro(p, 1.5, 0.9, 3.4, o + Vector3(0, 1.7, 0), EstanciaPiezas.C_CORTEZA_OMBU, 9)
	for i in 6:
		var ang := TAU * i / 6.0 + 0.4
		var dir := Vector3(cos(ang), 0, sin(ang))
		var raiz := Geo.caja(p, Vector3(0.5, 0.45, 2.6), o + dir * 1.9 + Vector3(0, 0.12, 0), EstanciaPiezas.C_CORTEZA_OMBU, Vector3(0, rad_to_deg(-ang) + 90.0, 0), false)
		raiz.rotate_object_local(Vector3.RIGHT, deg_to_rad(-9))
	for i in 4:
		var ang := TAU * i / 4.0
		var dir := Vector3(cos(ang), 0, sin(ang))
		Geo.barra(p, o + Vector3(0, 3.0, 0), o + dir * 3.2 + Vector3(0, 5.2, 0), 0.45, EstanciaPiezas.C_CORTEZA_OMBU)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in 8:
		var ang := TAU * i / 8.0
		var dist := 3.0 if i % 2 == 0 else 2.0
		var pos := o + Vector3(cos(ang) * dist, rng.randf_range(5.6, 6.8), sin(ang) * dist)
		Geo.bola(p, rng.randf_range(2.3, 3.0), pos, EstanciaPiezas.C_HOJA.lerp(EstanciaPiezas.C_HOJA_OSCURA, rng.randf() * 0.7), Vector3(1.2, 0.8, 1.2), 0.2, 50 + i, 8)
	Geo.bola(p, 3.2, o + Vector3(0, 7.4, 0), EstanciaPiezas.C_HOJA, Vector3(1.2, 0.7, 1.2), 0.2, 60, 8)
