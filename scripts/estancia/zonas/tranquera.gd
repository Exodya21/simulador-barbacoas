@tool
extends RefCounted
## Zona «tranquera» de la estancia: en ruinas o reformada (`hecha`).
## La construye Estancia.construir_zona().


## Tranquera de la entrada con el arco y el cartel "El fogón de los sueños".
static func construir(pz: EstanciaPiezas, z: Node3D, hecha: bool) -> void:
	var tz := PlanoEstancia.TRANQUERA_Z
	var c_poste := EstanciaPiezas.C_MADERA_OSCURA if hecha else EstanciaPiezas.C_MADERA_VIEJA
	for x in [-2.9, 2.9]:
		pz.caja(z, Vector3(0.45, 3.4, 0.45), Vector3(x, 1.7, tz), c_poste, Vector3(0, 0, 0 if hecha else (2.0 if x < 0 else -3.0)))
	if hecha:
		_hoja_tranquera(pz, z, Vector3(-2.6, 0, tz), 1.0, 80.0, Vector3.ZERO, Paleta.MADERA)
		_hoja_tranquera(pz, z, Vector3(2.6, 0, tz), -1.0, -80.0, Vector3.ZERO, Paleta.MADERA)
		var puntos := PackedVector3Array()
		for i in 13:
			var t := i / 12.0
			puntos.append(Vector3(lerpf(-2.9, 2.9, t), 3.35 + sin(t * PI) * 1.0, tz))
		for i in 12:
			Geo.barra(z, puntos[i], puntos[i + 1], 0.09, EstanciaPiezas.C_HIERRO)
			Geo.barra(z, puntos[i] + Vector3(0, -0.25, 0) * sin(i / 12.0 * PI), puntos[i + 1] + Vector3(0, -0.25, 0) * sin((i + 1) / 12.0 * PI), 0.04, EstanciaPiezas.C_HIERRO)
		pz.caja(z, Vector3(3.5, 0.72, 0.08), Vector3(0, 4.62, tz), EstanciaPiezas.C_CARTEL, Vector3.ZERO, false)
		var texto := "El fogón de los sueños"
		pz.letrero(z, texto, Vector3(0, 4.62, tz + 0.05), 0.0, 60, Paleta.MANTEL)
		pz.letrero(z, texto, Vector3(0, 4.62, tz - 0.05), 180.0, 60, Paleta.MANTEL)
	else:
		# Una hoja tirada en el suelo y la otra colgando torcida; el arco roto
		# y el cartel caído contra el poste, casi sin letras.
		_hoja_tranquera(pz, z, Vector3(-2.3, 0.08, tz - 1.4), 1.0, 25.0, Vector3(-86, 0, 0), EstanciaPiezas.C_MADERA_VIEJA)
		_hoja_tranquera(pz, z, Vector3(2.6, 0, tz), -1.0, -35.0, Vector3(0, 0, -6), EstanciaPiezas.C_MADERA_VIEJA)
		for i in 5:
			var t0 := i / 12.0
			var t1 := (i + 1) / 12.0
			Geo.barra(z, Vector3(lerpf(-2.9, 2.9, t0), 3.35 + sin(t0 * PI), tz), Vector3(lerpf(-2.9, 2.9, t1), 3.35 + sin(t1 * PI) - (0.15 if i == 4 else 0.0), tz), 0.09, EstanciaPiezas.C_OXIDO)
		var cartel := Node3D.new()
		cartel.position = Vector3(4.3, 0.75, tz + 0.5)
		cartel.rotation_degrees = Vector3(0, -15, 78)
		z.add_child(cartel)
		pz.caja(cartel, Vector3(3.5, 0.72, 0.08), Vector3.ZERO, EstanciaPiezas.C_CARTEL_VIEJO, Vector3.ZERO, false)
		pz.letrero(cartel, "El fog n de l s  ueños", Vector3(0, 0, 0.05), 0.0, 60, EstanciaPiezas.C_LETRAS_GASTADAS)
		pz.escombro(z, Vector3(-3.6, 0, tz + 0.8), 0.4, 41, EstanciaPiezas.C_OXIDO)


## Una hoja de la tranquera: tablas horizontales con su diagonal. Gira en la
## bisagra `bisagra`; `sentido` = 1 se abre hacia +X y -1 hacia -X.
static func _hoja_tranquera(pz: EstanciaPiezas, z: Node3D, bisagra: Vector3, sentido: float, giro_y: float, rot_extra: Vector3, color: Color) -> void:
	var hoja := Node3D.new()
	hoja.position = bisagra
	hoja.rotation_degrees = rot_extra + Vector3(0, giro_y, 0)
	z.add_child(hoja)
	var largo := 2.5
	for alto in [0.35, 0.75, 1.15, 1.55]:
		pz.caja(hoja, Vector3(largo, 0.16, 0.07), Vector3(sentido * largo * 0.5, alto, 0), color)
	pz.caja(hoja, Vector3(0.14, 1.5, 0.08), Vector3(sentido * (largo - 0.07), 0.95, 0), color, Vector3.ZERO, false)
	pz.caja(hoja, Vector3(0.14, 1.5, 0.08), Vector3(sentido * 0.07, 0.95, 0), color, Vector3.ZERO, false)
	Geo.barra(hoja, Vector3(sentido * 0.1, 0.3, 0.06), Vector3(sentido * (largo - 0.1), 1.6, 0.06), 0.12, color)
