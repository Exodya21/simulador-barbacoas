@tool
extends RefCounted
## Zona «desbroce» de la estancia: en ruinas o reformada (`hecha`).
## La construye Estancia.construir_zona().


## Desbroce: maleza, pasto seco y basura por todo el terreno, o pasto cortado.
static func construir(pz: EstanciaPiezas, z: Node3D, hecha: bool) -> void:
	var area := Rect2(-PlanoEstancia.MITAD.x, -PlanoEstancia.MITAD.y, PlanoEstancia.MITAD.x * 2, PlanoEstancia.MITAD.y * 2)
	var suelo := PlaneMesh.new()
	suelo.size = area.size
	Geo.malla(z, suelo, Vector3(0, 0.006, 0), EstanciaPiezas.C_PASTO if hecha else EstanciaPiezas.C_PASTO_SECO)
	var entrada := PlaneMesh.new()
	entrada.size = Vector2(4.0, 6.0)
	Geo.malla(z, entrada, Vector3(0, 0.014, PlanoEstancia.TRANQUERA_Z - 3.0), EstanciaPiezas.C_TIERRA)
	if hecha:
		Geo.pasto(z, area, 9.0, 0.13, EstanciaPiezas.C_PASTO_CORTADO, EstanciaPiezas.C_PASTO_CORTADO_PUNTA, PlanoEstancia.sin_pasto(), 21)
		return
	Geo.pasto(z, area, 7.0, 0.6, EstanciaPiezas.C_MALEZA, EstanciaPiezas.C_MALEZA_PUNTA, PlanoEstancia.sin_pasto(), 22)
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	# Matas y cardos.
	var matas: Array[Transform3D] = []
	var colores: Array[Color] = []
	var excluir := PlanoEstancia.sin_pasto()
	for i in 320:
		var p2 := Vector2(rng.randf_range(-PlanoEstancia.MITAD.x + 1, PlanoEstancia.MITAD.x - 1), rng.randf_range(-PlanoEstancia.MITAD.y + 1, PlanoEstancia.MITAD.y - 1))
		var dentro := false
		for r in excluir:
			if r.has_point(p2):
				dentro = true
				break
		if dentro or (absf(p2.x) < 2.0 and p2.y > 14.0):
			continue
		var esc := rng.randf_range(0.35, 1.0)
		var bas := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(esc, esc * rng.randf_range(0.35, 0.6), esc))
		matas.append(Transform3D(bas, Vector3(p2.x, esc * 0.12, p2.y)))
		colores.append(EstanciaPiezas.C_YUYO.lerp(EstanciaPiezas.C_YUYO_SECO, rng.randf()))
	var sm := SphereMesh.new()
	sm.radius = 0.6
	sm.height = 1.0
	sm.radial_segments = 6
	sm.rings = 3
	Geo.multi(z, Geo.facetar(sm, 0.15, 5), matas, colores)
	# Basura: cubiertas viejas, tablones, un bidón oxidado y escombro.
	for i in 7:
		var tor := TorusMesh.new()
		tor.inner_radius = 0.2
		tor.outer_radius = 0.38
		tor.rings = 8
		tor.ring_segments = 5
		var pos := Vector3(rng.randf_range(-30, 30), 0.1, rng.randf_range(-6, 20))
		Geo.malla(z, tor, pos, EstanciaPiezas.C_NEUMATICO, Vector3(rng.randf_range(-10, 10), 0, rng.randf_range(-10, 10)))
	for i in 12:
		var pos := Vector3(rng.randf_range(-32, 32), 0.05, rng.randf_range(-8, 21))
		pz.caja(z, Vector3(rng.randf_range(1.2, 2.4), 0.05, 0.2), pos, EstanciaPiezas.C_MADERA_VIEJA, Vector3(rng.randf_range(-5, 5), rng.randf() * 180.0, 0), false)
	Geo.cilindro(z, 0.3, 0.3, 0.9, Vector3(-6.0, 0.3, 14.0), EstanciaPiezas.C_OXIDO, 9, Vector3(90, 30, 0))
	Geo.cilindro(z, 0.3, 0.3, 0.9, Vector3(13.0, 0.45, 15.0), EstanciaPiezas.C_OXIDO, 9)
	pz.escombro(z, Vector3(-9, 0, 16), 0.9, 31)
	pz.escombro(z, Vector3(27, 0, 18), 0.8, 32)
	pz.escombro(z, Vector3(-30, 0, 0), 1.0, 33)
