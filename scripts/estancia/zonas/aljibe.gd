@tool
extends RefCounted
## Zona «aljibe» de la estancia: en ruinas o reformada (`hecha`).
## La construye Estancia.construir_zona().


## Aljibe de ladrillo con su arco de hierro y la roldana.
static func construir(pz: EstanciaPiezas, z: Node3D, hecha: bool) -> void:
	var a := PlanoEstancia.ALJIBE
	if hecha:
		Geo.cilindro(z, 1.0, 1.0, 1.0, a + Vector3(0, 0.5, 0), Paleta.LADRILLO, 14)
		Geo.cilindro(z, 1.1, 1.1, 0.12, a + Vector3(0, 1.06, 0), EstanciaPiezas.C_PIEDRA, 14, Vector3.ZERO, false)
		Geo.cilindro(z, 0.82, 0.82, 0.02, a + Vector3(0, 1.13, 0), EstanciaPiezas.C_HUECO, 14, Vector3.ZERO, false)
		for x in [-0.95, 0.95]:
			Geo.barra(z, a + Vector3(x, 1.1, 0), a + Vector3(x, 2.3, 0), 0.06, EstanciaPiezas.C_HIERRO)
		var puntos := PackedVector3Array()
		for i in 9:
			var t := i / 8.0
			puntos.append(a + Vector3(lerpf(-0.95, 0.95, t), 2.3 + sin(t * PI) * 0.55, 0))
		for i in 8:
			Geo.barra(z, puntos[i], puntos[i + 1], 0.06, EstanciaPiezas.C_HIERRO)
		Geo.cilindro(z, 0.12, 0.12, 0.06, a + Vector3(0, 2.7, 0), EstanciaPiezas.C_HIERRO, 8, Vector3(90, 0, 0), false)
		Geo.barra(z, a + Vector3(0, 2.62, 0), a + Vector3(0, 1.55, 0), 0.015, EstanciaPiezas.C_SOGA)
		Geo.cilindro(z, 0.13, 0.1, 0.22, a + Vector3(0, 1.45, 0), EstanciaPiezas.C_BALDE, 8, Vector3.ZERO, false)
	else:
		Geo.cilindro(z, 1.0, 1.0, 0.6, a + Vector3(0, 0.3, 0), EstanciaPiezas.C_LADRILLO_VIEJO, 14)
		pz.caja(z, Vector3(2.4, 0.05, 0.25), a + Vector3(0, 0.63, -0.3), EstanciaPiezas.C_MADERA_VIEJA, Vector3(0, 10, 0), false)
		pz.caja(z, Vector3(2.4, 0.05, 0.25), a + Vector3(0, 0.63, 0.25), EstanciaPiezas.C_MADERA_VIEJA, Vector3(0, -6, 0), false)
		pz.escombro(z, a + Vector3(1.2, 0, 0.6), 0.5, 61, EstanciaPiezas.C_LADRILLO_VIEJO)
		Geo.barra(z, a + Vector3(-1.6, 0.05, 1.3), a + Vector3(0.2, 0.05, 2.1), 0.06, EstanciaPiezas.C_OXIDO)
		Geo.barra(z, a + Vector3(0.2, 0.05, 2.1), a + Vector3(1.4, 0.05, 1.6), 0.06, EstanciaPiezas.C_OXIDO)
