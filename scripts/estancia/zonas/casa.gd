@tool
extends RefCounted
## Zona «casa» de la estancia: en ruinas o reformada (`hecha`).
## La construye Estancia.construir_zona().


## Casa criolla encalada con techo de tejas y galería.
static func construir(pz: EstanciaPiezas, z: Node3D, hecha: bool) -> void:
	var c := PlanoEstancia.CASA
	var frente := c.z + 4.5
	pz.caja(z, Vector3(16.2, 0.35, 9.2), c + Vector3(0, 0.175, 0), EstanciaPiezas.C_ZOCALO)
	pz.caja(z, Vector3(16, 3.2, 9), c + Vector3(0, 1.6, 0), EstanciaPiezas.C_CAL if hecha else EstanciaPiezas.C_CAL_SUCIA)
	var teja := EstanciaPiezas.C_TEJA if hecha else EstanciaPiezas.C_TEJA_VIEJA
	Geo.malla(z, Geo.tejado_cuatro_aguas(17.2, 10.2, 2.4), c + Vector3(0, 3.2, 0), teja, Vector3.ZERO, Geo.material(teja, 0.85, 0.0, true))
	pz.caja(z, Vector3(0.6, 1.4, 0.6), c + Vector3(4, 5.0, -1.5), EstanciaPiezas.C_CAL if hecha else EstanciaPiezas.C_CAL_SUCIA, Vector3.ZERO, false)
	# Suelo de la galería.
	pz.caja(z, Vector3(16, 0.15, 2.9), Vector3(c.x, 0.075, frente + 1.45), EstanciaPiezas.C_GALERIA if hecha else EstanciaPiezas.C_MANCHA)
	var postes_x := [-7.6, -3.8, 0.0, 3.8, 7.6]
	if hecha:
		for x in postes_x:
			pz.poste(z, Vector3(c.x + x, 0.15, frente + 2.6), 2.6, 0.11, EstanciaPiezas.C_MADERA_OSCURA)
		pz.caja(z, Vector3(16.4, 0.2, 0.2), Vector3(c.x, 2.8, frente + 2.6), EstanciaPiezas.C_MADERA_OSCURA, Vector3.ZERO, false)
		pz.caja(z, Vector3(16.6, 0.12, 3.4), Vector3(c.x, 2.98, frente + 1.6), EstanciaPiezas.C_TEJA, Vector3(8, 0, 0), false)
		# Fachada: puerta, ventanas con reja y postigos verdes abiertos.
		pz.caja(z, Vector3(1.3, 2.3, 0.08), Vector3(c.x, 1.15 + 0.35, frente + 0.03), Paleta.MADERA, Vector3.ZERO, false)
		Geo.bola(z, 0.05, Vector3(c.x + 0.45, 1.45, frente + 0.1), EstanciaPiezas.C_LATON, Vector3.ONE, 0.0, 0, 5)
		for x in [-4.6, 4.6]:
			pz.ventana(z, Vector3(c.x + x, 1.75, frente), EstanciaPiezas.C_MADERA_OSCURA, true)
			for lado in [-1.0, 1.0]:
				pz.caja(z, Vector3(0.6, 1.6, 0.05), Vector3(c.x + x + lado * 0.95, 1.75, frente + 0.05), EstanciaPiezas.C_POSTIGO, Vector3.ZERO, false)
		# Hamaca paraguaya entre los dos primeros postes.
		var puntos := Geo.curva_colgante(Vector3(c.x - 7.4, 2.1, frente + 2.5), Vector3(c.x - 4.0, 2.1, frente + 2.5), 1.1, 10)
		for i in range(puntos.size() - 1):
			Geo.barra(z, puntos[i], puntos[i + 1], 0.09, EstanciaPiezas.C_HAMACA)
		for i in range(2, puntos.size() - 2, 2):
			Geo.barra(z, puntos[i], puntos[i] + Vector3(0, -0.3, 0), 0.02, EstanciaPiezas.C_FLECOS)
		# Dos sillones con una mesita y un cactus.
		for x in [2.6, 5.6]:
			pz.caja(z, Vector3(0.9, 0.45, 0.8), Vector3(c.x + x, 0.38, frente + 1.3), EstanciaPiezas.C_MIMBRE)
			pz.caja(z, Vector3(0.9, 0.8, 0.12), Vector3(c.x + x, 0.75, frente + 0.95), EstanciaPiezas.C_MIMBRE, Vector3(-8, 0, 0), false)
		pz.caja(z, Vector3(0.6, 0.4, 0.5), Vector3(c.x + 4.1, 0.35, frente + 1.35), EstanciaPiezas.C_MADERA_OSCURA)
		Geo.cilindro(z, 0.07, 0.07, 0.25, Vector3(c.x + 4.1, 0.68, frente + 1.35), EstanciaPiezas.C_CACTUS, 6, Vector3.ZERO, false)
		# Santa Rita trepando por el último poste.
		Geo.barra(z, Vector3(c.x + 7.75, 0.15, frente + 2.75), Vector3(c.x + 7.7, 2.85, frente + 2.7), 0.06, EstanciaPiezas.C_HOJA_OSCURA)
		var rng := RandomNumberGenerator.new()
		rng.seed = 101
		for i in 12:
			var pos := Vector3(c.x + 7.6 + rng.randf_range(-0.6, 0.6), rng.randf_range(1.0, 3.0), frente + 2.7 + rng.randf_range(-0.3, 0.3))
			Geo.bola(z, rng.randf_range(0.12, 0.2), pos, EstanciaPiezas.C_SANTA_RITA if i % 3 else EstanciaPiezas.C_HOJA, Vector3.ONE, 0.2, i, 5)
		pz.poner_luz(z, Vector3(c.x, 2.5, frente + 1.4), 0.9, 7.0)
	else:
		# Techo con agujeros, galería medio caída, ventanas y puerta tapiadas.
		var pendiente := rad_to_deg(atan2(2.4, 5.1))
		for hueco in [[-4.0, 0.35, 1.6], [1.5, 0.55, 1.2], [5.0, 0.25, 1.0]]:
			var f: float = hueco[1]
			var pos := Vector3(c.x + hueco[0], 3.2 + 2.4 * f + 0.03, c.z + 5.1 - 5.1 * f)
			pz.caja(z, Vector3(hueco[2], 0.05, 0.9), pos, EstanciaPiezas.C_HUECO, Vector3(pendiente, 0, 0), false)
		for mancha in [[-6.0, 1.0, 1.6], [2.5, 2.2, 1.0], [6.5, 0.6, 1.3]]:
			pz.caja(z, Vector3(mancha[2], mancha[2] * 0.7, 0.02), Vector3(c.x + mancha[0], mancha[1], frente + 0.01), EstanciaPiezas.C_MANCHA, Vector3.ZERO, false)
		for x in [-7.6, -3.8, 0.0]:
			pz.poste(z, Vector3(c.x + x, 0.15, frente + 2.6), 2.6, 0.11, EstanciaPiezas.C_MADERA_VIEJA)
		pz.caja(z, Vector3(8.4, 0.12, 3.4), Vector3(c.x - 4.0, 2.98, frente + 1.6), EstanciaPiezas.C_TEJA_VIEJA, Vector3(8, 0, 0), false)
		pz.caja(z, Vector3(8.4, 0.12, 3.4), Vector3(c.x + 4.4, 1.55, frente + 1.7), EstanciaPiezas.C_TEJA_VIEJA, Vector3(8, 0, -19))
		Geo.cilindro(z, 0.11, 0.1, 2.6, Vector3(c.x + 5.5, 0.3, frente + 3.6), EstanciaPiezas.C_MADERA_VIEJA, 7, Vector3(0, 20, 90))
		pz.caja(z, Vector3(1.3, 2.3, 0.08), Vector3(c.x, 1.5, frente + 0.03), EstanciaPiezas.C_MADERA_VIEJA, Vector3.ZERO, false)
		pz.tapiado(z, Vector3(c.x, 1.5, frente + 0.05), 1.3, 2.3)
		for x in [-4.6, 4.6]:
			pz.ventana(z, Vector3(c.x + x, 1.75, frente), EstanciaPiezas.C_MADERA_VIEJA, false)
		pz.caja(z, Vector3(0.6, 1.6, 0.05), Vector3(c.x - 3.6, 0.2, frente + 1.0), EstanciaPiezas.C_MADERA_VIEJA.lerp(EstanciaPiezas.C_POSTIGO, 0.4), Vector3(-88, 25, 0), false)
		pz.escombro(z, Vector3(c.x + 6.5, 0.15, frente + 1.6), 0.6, 102, EstanciaPiezas.C_TEJA_VIEJA)
