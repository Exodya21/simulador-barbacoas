@tool
extends RefCounted
## Zona «jardin» de la estancia: en ruinas o reformada (`hecha`).
## La construye Estancia.construir_zona().


## Jardín: caminos de losas, lavanda, farolas, el limonero y un banco bajo el ombú.
static func construir(pz: EstanciaPiezas, z: Node3D, hecha: bool) -> void:
	if hecha:
		pz.camino_losas(z, PackedVector3Array([Vector3(0, 0, 21), Vector3(0, 0, 8), Vector3(0, 0, -10.2)]), 71)
		pz.camino_losas(z, PackedVector3Array([Vector3(-0.5, 0, 8.5), Vector3(-6, 0, 5), Vector3(-11, 0, -1), Vector3(-14, 0, -7.2)]), 72)
		pz.camino_losas(z, PackedVector3Array([Vector3(0.5, 0, 8.5), Vector3(7, 0, 5), Vector3(12, 0, 1), Vector3(14.5, 0, -1.6)]), 73)
		# Lavanda a los dos lados del camino del centro.
		var flores: Array[Transform3D] = []
		var colores: Array[Color] = []
		var rng := RandomNumberGenerator.new()
		rng.seed = 74
		var zz := 6.5
		while zz > -9.0:
			for x in [-1.25, 1.25]:
				for k in 3:
					var pos := Vector3(x + rng.randf_range(-0.2, 0.2), 0.25, zz + rng.randf_range(-0.3, 0.3))
					flores.append(Transform3D(Basis().scaled(Vector3(0.22, 0.32, 0.22)), pos))
					colores.append(EstanciaPiezas.C_LAVANDA.lerp(EstanciaPiezas.C_LAVANDA_OSCURA, rng.randf()))
			zz -= 1.4
		# Canteros con flores delante de la galería.
		for i in 28:
			var pos := Vector3(-27.5 + i * 0.55, 0.18, -7.0 + rng.randf_range(-0.15, 0.15))
			flores.append(Transform3D(Basis().scaled(Vector3(0.16, 0.2, 0.16)), pos))
			colores.append([EstanciaPiezas.C_SANTA_RITA, EstanciaPiezas.C_FLOR_AMARILLA, EstanciaPiezas.C_BLANCO_ROTO][i % 3])
		var sm := SphereMesh.new()
		sm.radius = 1.0
		sm.height = 2.0
		sm.radial_segments = 6
		sm.rings = 3
		Geo.multi(z, Geo.facetar(sm, 0.1, 9), flores, colores)
		# Farolas.
		for pos in [Vector3(2.2, 0, 10.5), Vector3(-9.5, 0, -2.5), Vector3(12.5, 0, 3.0), Vector3(2.2, 0, 20.0)]:
			pz.poste(z, pos, 3.0, 0.06, EstanciaPiezas.C_HIERRO)
			pz.caja(z, Vector3(0.32, 0.42, 0.32), pos + Vector3(0, 3.15, 0), EstanciaPiezas.C_LUZ, Vector3.ZERO, false).material_override = Geo.material(EstanciaPiezas.C_LUZ, 0.5, 3.0)
			pz.caja(z, Vector3(0.42, 0.06, 0.42), pos + Vector3(0, 3.39, 0), EstanciaPiezas.C_HIERRO, Vector3.ZERO, false)
			pz.poner_luz(z, pos + Vector3(0, 3.0, 0), 1.3, 9.0)
		# Limonero con limones.
		pz.arbol(z, PlanoEstancia.LIMONERO, 4.2, 81, EstanciaPiezas.C_HOJA_LIMONERO)
		for i in 14:
			var ang := TAU * i / 14.0
			Geo.bola(z, 0.09, PlanoEstancia.LIMONERO + Vector3(cos(ang) * 1.05, 2.9 + sin(i * 1.7) * 0.4, sin(ang) * 1.05), EstanciaPiezas.C_LIMON, Vector3.ONE, 0.0, 0, 5)
		# Banco bajo el ombú.
		pz.caja(z, Vector3(2.0, 0.08, 0.45), PlanoEstancia.OMBU + Vector3(2.6, 0.45, 2.6), Paleta.MADERA, Vector3(0, -45, 0))
		pz.caja(z, Vector3(2.0, 0.4, 0.08), PlanoEstancia.OMBU + Vector3(2.75, 0.75, 2.75), Paleta.MADERA, Vector3(-10, -45, 0), false)
	else:
		pz.arbol(z, PlanoEstancia.LIMONERO, 3.6, 81, EstanciaPiezas.C_SECO, true)
		Geo.cilindro(z, 0.06, 0.06, 3.0, Vector3(2.2, 0.08, 10.5), EstanciaPiezas.C_OXIDO, 6, Vector3(0, 40, 88), false)
		pz.caja(z, Vector3(1.0, 0.08, 0.45), PlanoEstancia.OMBU + Vector3(2.4, 0.2, 2.8), EstanciaPiezas.C_MADERA_VIEJA, Vector3(15, -30, 10), false)
