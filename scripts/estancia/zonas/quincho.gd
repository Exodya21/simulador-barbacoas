@tool
extends RefCounted
## Zona «quincho» de la estancia: en ruinas o reformada (`hecha`).
## La construye Estancia.construir_zona().


## Quincho con techo de paja, la pared de la parrilla, el brasero y el
## mostrador de venta. La parrilla de verdad (RejillaCalor) está en la escena:
## es la parrilla del abuelo, que sigue en pie aunque todo lo demás no.
static func construir(pz: EstanciaPiezas, z: Node3D, hecha: bool) -> void:
	var q := PlanoEstancia.QUINCHO
	pz.caja(z, Vector3(13, 0.15, 9), q + Vector3(0, 0.075, 0), EstanciaPiezas.C_BALDOSA if hecha else EstanciaPiezas.C_BALDOSA_SUCIA)
	var ladrillo := Paleta.LADRILLO if hecha else EstanciaPiezas.C_LADRILLO_VIEJO
	var madera := EstanciaPiezas.C_MADERA_OSCURA if hecha else EstanciaPiezas.C_MADERA_VIEJA
	# Pared del fondo con el hueco de la parrilla.
	var pared_z := q.z - 4.05
	pz.caja(z, Vector3(12.4, 2.7, 0.9), Vector3(q.x, 1.35, pared_z), ladrillo)
	pz.caja(z, Vector3(4.2, 1.6, 0.04), Vector3(20, 1.6, pared_z + 0.46), EstanciaPiezas.C_HUECO, Vector3.ZERO, false)
	# Mesada de obra a la izquierda de la parrilla (para la carne).
	pz.caja(z, Vector3(2.4, 0.8, 1.0), Vector3(16.6, 0.4, -17.6), ladrillo)
	pz.caja(z, Vector3(2.6, 0.06, 1.1), Vector3(16.6, 0.83, -17.6), Paleta.MADERA if hecha else EstanciaPiezas.C_MADERA_VIEJA)
	var techo := Geo.tejado_cuatro_aguas(14.6, 10.6, 2.8)
	if hecha:
		for x in [-6.2, 0.0, 6.2]:
			pz.poste(z, q + Vector3(x, 0.15, 4.2), 2.7, 0.14, madera)
		for zz in [-1.0, 1.6]:
			pz.poste(z, q + Vector3(-6.2, 0.15, zz), 2.7, 0.14, madera)
			pz.poste(z, q + Vector3(6.2, 0.15, zz), 2.7, 0.14, madera)
		pz.caja(z, Vector3(12.8, 0.22, 0.22), q + Vector3(0, 2.85, 4.2), madera, Vector3.ZERO, false)
		pz.caja(z, Vector3(0.22, 0.22, 8.6), q + Vector3(-6.2, 2.85, 0), madera, Vector3.ZERO, false)
		pz.caja(z, Vector3(0.22, 0.22, 8.6), q + Vector3(6.2, 2.85, 0), madera, Vector3.ZERO, false)
		Geo.malla(z, techo, q + Vector3(0, 2.95, 0), EstanciaPiezas.C_PAJA, Vector3.ZERO, Geo.material(EstanciaPiezas.C_PAJA, 1.0, 0.0, true))
		# Campana y chimenea encima de la parrilla, con humo.
		var campana := CylinderMesh.new()
		campana.top_radius = 0.45
		campana.bottom_radius = 1.7
		campana.height = 1.0
		campana.radial_segments = 4
		campana.rings = 1
		Geo.malla(z, Geo.facetar(campana, 0.0, 0), Vector3(20, 2.35, -17.95), EstanciaPiezas.C_HIERRO, Vector3(0, 45, 0))
		pz.caja(z, Vector3(0.7, 3.8, 0.7), Vector3(20, 4.6, -18.4), ladrillo)
		pz.caja(z, Vector3(0.95, 0.15, 0.95), Vector3(20, 6.55, -18.4), EstanciaPiezas.C_HIERRO, Vector3.ZERO, false)
		pz.poner_humo(z, Vector3(20, 6.8, -18.4))
		# Brasero con leña encendida.
		pz.caja(z, Vector3(1.3, 0.9, 1.0), Vector3(23.6, 0.45, -17.6), ladrillo)
		Geo.cilindro(z, 0.42, 0.5, 0.35, Vector3(23.6, 1.07, -17.6), EstanciaPiezas.C_HIERRO, 6, Vector3.ZERO, false)
		for i in 3:
			Geo.cilindro(z, 0.07, 0.07, 0.8, Vector3(23.6, 1.15, -17.6 + (i - 1) * 0.15), Paleta.MADERA, 6, Vector3(0, 0, 90 + (i - 1) * 12), false)
		pz.poner_fuego(z, Vector3(23.6, 1.2, -17.6), 0.9)
		# Leña apilada.
		for fila in 3:
			for i in 6 - fila:
				Geo.cilindro(z, 0.12, 0.12, 1.1, Vector3(26.6, 0.27 + fila * 0.21, -13.8 + i * 0.25 + fila * 0.12), Paleta.MADERA.lerp(EstanciaPiezas.C_MADERA_OSCURA, (i % 3) * 0.3), 6, Vector3(0, 0, 90), false)
		# Asador criollo (la cruz) clavado junto al brasero.
		Geo.barra(z, Vector3(25.6, 0.0, -16.6), Vector3(25.2, 2.3, -17.2), 0.09, EstanciaPiezas.C_HIERRO)
		Geo.barra(z, Vector3(24.7, 1.5, -16.9), Vector3(25.9, 1.6, -16.9), 0.07, EstanciaPiezas.C_HIERRO)
		Geo.bola(z, 0.45, Vector3(25.36, 1.35, -16.88), EstanciaPiezas.C_CORDERO, Vector3(1.0, 1.5, 0.35), 0.15, 77, 6)
		# Mostrador de venta, de cara a la mesa.
		pz.caja(z, Vector3(3.0, 0.96, 0.7), Vector3(18, 0.48 + 0.15, -10.8), Paleta.MADERA)
		pz.caja(z, Vector3(3.2, 0.06, 0.8), Vector3(18, 1.14, -10.8), EstanciaPiezas.C_MADERA_OSCURA, Vector3.ZERO, false)
		pz.poner_luz(z, Vector3(20, 2.4, -14), 1.2, 9.0, EstanciaPiezas.C_LUZ)
	else:
		# Techo hundido por un lado, un poste menos y un trozo caído.
		for x in [-6.2, 0.0]:
			pz.poste(z, q + Vector3(x, 0.15, 4.2), 2.7, 0.14, madera)
		pz.poste(z, q + Vector3(-6.2, 0.15, -1.0), 2.7, 0.14, madera)
		Geo.cilindro(z, 0.14, 0.13, 2.7, q + Vector3(5.0, 0.3, 4.6), madera, 7, Vector3(0, 30, 90))
		var t := Geo.malla(z, techo, q + Vector3(-0.6, 2.55, 0), EstanciaPiezas.C_PAJA_VIEJA, Vector3(0, 0, 6), Geo.material(EstanciaPiezas.C_PAJA_VIEJA, 1.0, 0.0, true))
		t.scale = Vector3(0.88, 1.0, 1.0)
		pz.caja(z, Vector3(4.6, 0.3, 4.0), q + Vector3(5.0, 1.1, 2.0), EstanciaPiezas.C_PAJA_VIEJA, Vector3(35, 0, -12), false)
		# Campana en el suelo, chimenea partida y ladrillos sueltos.
		var campana := CylinderMesh.new()
		campana.top_radius = 0.45
		campana.bottom_radius = 1.7
		campana.height = 1.0
		campana.radial_segments = 4
		campana.rings = 1
		Geo.malla(z, Geo.facetar(campana, 0.0, 0), Vector3(17.4, 0.55, -13.8), EstanciaPiezas.C_OXIDO, Vector3(70, 20, 15))
		pz.caja(z, Vector3(0.7, 1.0, 0.7), Vector3(20, 3.2, -18.4), ladrillo, Vector3.ZERO, false)
		pz.escombro(z, Vector3(22.5, 0.15, -16.4), 0.6, 51, EstanciaPiezas.C_LADRILLO_VIEJO)
		# Brasero partido, lleno de ceniza.
		pz.caja(z, Vector3(1.3, 0.5, 1.0), Vector3(23.6, 0.25, -17.6), ladrillo)
		pz.caja(z, Vector3(1.0, 0.04, 0.7), Vector3(23.6, 0.52, -17.6), Paleta.CENIZA, Vector3.ZERO, false)
		# Leña desparramada.
		var rng := RandomNumberGenerator.new()
		rng.seed = 52
		for i in 7:
			Geo.cilindro(z, 0.11, 0.11, 1.0, Vector3(rng.randf_range(24.5, 27.0), 0.26, rng.randf_range(-15, -11.5)), EstanciaPiezas.C_MADERA_VIEJA, 6, Vector3(0, rng.randf() * 180.0, 90), false)
		# Mostrador improvisado: un tablón sobre dos bidones.
		Geo.cilindro(z, 0.3, 0.3, 0.92, Vector3(16.9, 0.61, -10.8), EstanciaPiezas.C_OXIDO, 9)
		Geo.cilindro(z, 0.3, 0.3, 0.92, Vector3(19.1, 0.61, -10.8), EstanciaPiezas.C_OXIDO, 9)
		pz.caja(z, Vector3(3.0, 0.06, 0.7), Vector3(18, 1.1, -10.8), EstanciaPiezas.C_MADERA_VIEJA)
