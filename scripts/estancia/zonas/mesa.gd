@tool
extends RefCounted
## Zona «mesa» de la estancia: en ruinas o reformada (`hecha`).
## La construye Estancia.construir_zona().


## Mesa larga para 30 bajo una pérgola con guirnaldas.
static func construir(pz: EstanciaPiezas, z: Node3D, hecha: bool) -> void:
	var m := PlanoEstancia.MESA
	if hecha:
		pz.caja(z, Vector3(13, 0.08, 1.2), m + Vector3(0, 0.76, 0), Paleta.MADERA)
		Geo.malla(z, pz.plano(Vector2(13.1, 0.95)), m + Vector3(0, 0.805, 0), Paleta.MANTEL)
		for i in 6:
			var x := -6.0 + i * 2.4
			for lado in [-0.45, 0.45]:
				pz.caja(z, Vector3(0.1, 0.72, 0.1), m + Vector3(x, 0.36, lado), EstanciaPiezas.C_MADERA_OSCURA, Vector3.ZERO, false)
		for lado in [-0.95, 0.95]:
			pz.caja(z, Vector3(13, 0.07, 0.38), m + Vector3(0, 0.45, lado), Paleta.MADERA)
			for i in 5:
				pz.caja(z, Vector3(0.08, 0.42, 0.3), m + Vector3(-6.0 + i * 3.0, 0.21, lado), EstanciaPiezas.C_MADERA_OSCURA, Vector3.ZERO, false)
		# 30 platos, vasos y unas botellas de vino.
		for i in 15:
			var x := -6.0 + i * (12.0 / 14.0)
			for lado in [-0.32, 0.32]:
				Geo.cilindro(z, 0.14, 0.12, 0.025, m + Vector3(x, 0.825, lado), EstanciaPiezas.C_BLANCO_ROTO, 10, Vector3.ZERO, false)
				Geo.cilindro(z, 0.035, 0.03, 0.1, m + Vector3(x + 0.22, 0.86, lado * 0.7), EstanciaPiezas.C_VIDRIO, 6, Vector3.ZERO, false)
		for x in [-4.5, -1.0, 2.5, 5.5]:
			Geo.cilindro(z, 0.045, 0.045, 0.3, m + Vector3(x, 0.96, 0), EstanciaPiezas.C_BOTELLA, 6, Vector3.ZERO, false)
		# Pérgola con guirnaldas de luces.
		var esquinas := [Vector3(-7.5, 0, -3.5), Vector3(7.5, 0, -3.5), Vector3(-7.5, 0, 3.5), Vector3(7.5, 0, 3.5)]
		for e in esquinas:
			pz.poste(z, m + e, 3.2, 0.1, EstanciaPiezas.C_MADERA_OSCURA)
		var arriba := Vector3(0, 3.1, 0)
		pz.guirnalda(z, m + esquinas[0] + arriba, m + esquinas[3] + arriba, 0.7)
		pz.guirnalda(z, m + esquinas[1] + arriba, m + esquinas[2] + arriba, 0.7)
		pz.guirnalda(z, m + esquinas[0] + arriba, m + esquinas[1] + arriba, 0.5)
		pz.guirnalda(z, m + esquinas[2] + arriba, m + esquinas[3] + arriba, 0.5)
		pz.guirnalda(z, PlanoEstancia.QUINCHO + Vector3(-6.2, 2.8, 4.2), m + esquinas[0] + arriba, 0.6)
		pz.guirnalda(z, PlanoEstancia.QUINCHO + Vector3(6.2, 2.8, 4.2), m + esquinas[1] + arriba, 0.6)
		for x in [-5.0, 0.0, 5.0]:
			pz.poner_luz(z, m + Vector3(x, 2.5, 0), 0.9, 7.0)
	else:
		# Media mesa en pie, la otra media en el suelo y un banco volcado.
		pz.caja(z, Vector3(6, 0.08, 1.2), m + Vector3(-3.5, 0.76, 0), EstanciaPiezas.C_MADERA_VIEJA)
		for x in [-6.0, -1.0]:
			for lado in [-0.45, 0.45]:
				pz.caja(z, Vector3(0.1, 0.72, 0.1), m + Vector3(x, 0.36, lado), EstanciaPiezas.C_MADERA_VIEJA, Vector3.ZERO, false)
		pz.caja(z, Vector3(6, 0.08, 1.2), m + Vector3(3.6, 0.38, 0.2), EstanciaPiezas.C_MADERA_VIEJA, Vector3(0, 6, 9))
		pz.caja(z, Vector3(6, 0.07, 0.38), m + Vector3(-3.0, 0.2, 1.3), EstanciaPiezas.C_MADERA_VIEJA, Vector3(80, 0, 0))
		pz.poste(z, m + Vector3(-7.5, 0, -3.5), 3.2, 0.1, EstanciaPiezas.C_MADERA_VIEJA)
		Geo.cilindro(z, 0.1, 0.09, 3.2, m + Vector3(5.5, 0.1, 3.8), EstanciaPiezas.C_MADERA_VIEJA, 7, Vector3(0, 70, 90))
