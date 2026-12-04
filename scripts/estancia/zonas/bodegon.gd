@tool
extends RefCounted
## Zona «bodegon» de la estancia: en ruinas o reformada (`hecha`).
## La construye Estancia.construir_zona().


## Bodegón de ladrillo con el pasaje de la pérgola hacia la casa.
static func construir(pz: EstanciaPiezas, z: Node3D, hecha: bool) -> void:
	var b := PlanoEstancia.BODEGON
	var frente := b.z + 4.5
	pz.caja(z, Vector3(12.2, 0.3, 9.2), b + Vector3(0, 0.15, 0), EstanciaPiezas.C_ZOCALO)
	if hecha:
		pz.caja(z, Vector3(12, 3.6, 9), b + Vector3(0, 1.8, 0), Paleta.LADRILLO)
		Geo.malla(z, Geo.tejado_dos_aguas(13.0, 10.2, 2.4), b + Vector3(0, 3.6, 0), EstanciaPiezas.C_TEJA_OSCURA, Vector3.ZERO, Geo.material(EstanciaPiezas.C_TEJA_OSCURA, 0.9, 0.0, true))
		Geo.malla(z, Geo.hastial(9.0, 2.0), b + Vector3(6.0, 3.6, 0), Paleta.LADRILLO)
		Geo.malla(z, Geo.hastial(9.0, 2.0), b + Vector3(-6.0, 3.6, 0), Paleta.LADRILLO, Vector3(0, 180, 0))
		# Puerta doble, ventanas con reja, farolitos y el cartel.
		pz.caja(z, Vector3(2.5, 3.0, 0.1), Vector3(b.x, 1.5, frente + 0.03), EstanciaPiezas.C_MADERA_OSCURA, Vector3.ZERO, false)
		pz.caja(z, Vector3(2.1, 2.7, 0.06), Vector3(b.x, 1.45, frente + 0.1), Paleta.MADERA, Vector3.ZERO, false)
		pz.caja(z, Vector3(0.04, 2.7, 0.08), Vector3(b.x, 1.45, frente + 0.12), EstanciaPiezas.C_MADERA_OSCURA, Vector3.ZERO, false)
		for x in [-4.0, 4.0]:
			pz.ventana(z, Vector3(b.x + x, 1.8, frente), EstanciaPiezas.C_MADERA_OSCURA, true)
		for x in [-1.7, 1.7]:
			pz.caja(z, Vector3(0.22, 0.32, 0.18), Vector3(b.x + x, 2.7, frente + 0.1), EstanciaPiezas.C_LUZ, Vector3.ZERO, false).material_override = Geo.material(EstanciaPiezas.C_LUZ, 0.5, 3.0)
			pz.poner_luz(z, Vector3(b.x + x, 2.6, frente + 0.6), 0.8, 5.0)
		pz.caja(z, Vector3(2.6, 0.5, 0.06), Vector3(b.x, 3.3, frente + 0.06), EstanciaPiezas.C_MADERA_OSCURA, Vector3.ZERO, false)
		pz.letrero(z, "BODEGÓN", Vector3(b.x, 3.3, frente + 0.1), 0.0, 70, Paleta.MANTEL)
		for x in [-5.2, 5.2]:
			Geo.cilindro(z, 0.38, 0.38, 0.95, Vector3(b.x + x, 0.47, frente + 0.8), EstanciaPiezas.C_BARRICA, 10)
			Geo.cilindro(z, 0.4, 0.4, 0.05, Vector3(b.x + x, 0.75, frente + 0.8), EstanciaPiezas.C_HIERRO, 10, Vector3.ZERO, false)
		# Pérgola con enredadera entre el bodegón y la casa.
		for pos in [Vector3(-11.6, 0, -17.2), Vector3(-6.4, 0, -17.2), Vector3(-11.6, 0, -12.8), Vector3(-6.4, 0, -12.8)]:
			pz.poste(z, pos, 2.8, 0.09, EstanciaPiezas.C_MADERA_OSCURA)
		for zz in [-17.2, -15.0, -12.8]:
			pz.caja(z, Vector3(5.6, 0.12, 0.12), Vector3(-9, 2.85, zz), EstanciaPiezas.C_MADERA_OSCURA, Vector3.ZERO, false)
		var rng := RandomNumberGenerator.new()
		rng.seed = 91
		for i in 9:
			var pos := Vector3(rng.randf_range(-11.5, -6.5), 3.0, rng.randf_range(-17.0, -13.0))
			Geo.bola(z, rng.randf_range(0.6, 0.9), pos, EstanciaPiezas.C_HOJA.lerp(EstanciaPiezas.C_HOJA_OSCURA, rng.randf()), Vector3(1.3, 0.45, 1.3), 0.25, 92 + i, 6)
		for i in 10:
			var pos := Vector3(rng.randf_range(-11.5, -6.5), 2.75, rng.randf_range(-17.0, -13.0))
			Geo.bola(z, 0.12, pos, EstanciaPiezas.C_LAVANDA, Vector3(1, 1.6, 1), 0.1, 0, 5)
	else:
		# Esquina derecha derrumbada: pared baja, el techo caído dentro y escombro.
		pz.caja(z, Vector3(8, 3.6, 9), b + Vector3(-2, 1.8, 0), EstanciaPiezas.C_LADRILLO_VIEJO)
		pz.caja(z, Vector3(4, 2.1, 9), b + Vector3(4, 1.05, 0), EstanciaPiezas.C_LADRILLO_VIEJO)
		pz.caja(z, Vector3(1.6, 0.8, 9), b + Vector3(2.8, 2.5, 0), EstanciaPiezas.C_LADRILLO_VIEJO, Vector3(0, 0, 25), false)
		Geo.malla(z, Geo.tejado_dos_aguas(8.6, 10.2, 2.4), b + Vector3(-1.9, 3.6, 0), EstanciaPiezas.C_TEJA_VIEJA, Vector3.ZERO, Geo.material(EstanciaPiezas.C_TEJA_VIEJA, 0.9, 0.0, true))
		Geo.malla(z, Geo.hastial(9.0, 2.0), b + Vector3(-6.0, 3.6, 0), EstanciaPiezas.C_LADRILLO_VIEJO, Vector3(0, 180, 0))
		pz.caja(z, Vector3(4.4, 0.15, 5.2), b + Vector3(4.2, 2.4, -1.0), EstanciaPiezas.C_TEJA_VIEJA, Vector3(18, 0, -14), false)
		pz.escombro(z, Vector3(b.x + 6.8, 0, frente + 0.6), 1.0, 93)
		pz.escombro(z, Vector3(b.x + 5.0, 0, frente + 1.2), 0.6, 94, EstanciaPiezas.C_LADRILLO_VIEJO)
		pz.caja(z, Vector3(2.5, 3.0, 0.1), Vector3(b.x, 1.5, frente + 0.03), EstanciaPiezas.C_MADERA_VIEJA, Vector3.ZERO, false)
		pz.tapiado(z, Vector3(b.x, 1.5, frente + 0.06), 2.3, 2.6)
		pz.ventana(z, Vector3(b.x - 4.0, 1.8, frente), EstanciaPiezas.C_MADERA_VIEJA, false)
		# Pérgola caída.
		pz.poste(z, Vector3(-11.6, 0, -17.2), 2.8, 0.09, EstanciaPiezas.C_MADERA_VIEJA)
		pz.poste(z, Vector3(-6.4, 0, -12.8), 2.8, 0.09, EstanciaPiezas.C_MADERA_VIEJA)
		pz.caja(z, Vector3(5.6, 0.12, 0.12), Vector3(-9, 1.4, -15.0), EstanciaPiezas.C_MADERA_VIEJA, Vector3(0, 20, 28), false)
		pz.caja(z, Vector3(5.6, 0.12, 0.12), Vector3(-9, 0.1, -13.5), EstanciaPiezas.C_MADERA_VIEJA, Vector3(0, -15, 0), false)
