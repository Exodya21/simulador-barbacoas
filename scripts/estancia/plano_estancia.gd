@tool
class_name PlanoEstancia
extends RefCounted
## Plano de la estancia (metros; norte = -Z; se entra por el sur):
## dónde está cada edificio y cada árbol importante.

## Mitad del terreno cercado: X de -36 a 36 y Z de -24 a 24.
const MITAD := Vector2(36, 24)
const CASA := Vector3(-20, 0, -15)
const BODEGON := Vector3(0, 0, -15)
const QUINCHO := Vector3(21, 0, -15)
const MESA := Vector3(21, 0, -3)
const ALJIBE := Vector3(6, 0, 9)
const OMBU := Vector3(-18, 0, 7)
const LIMONERO := Vector3(24, 0, 11)
const TRANQUERA_Z := 24.0
const CAMINO_FIN_Z := 56.0


## Rectángulos (XZ) sin pasto: los edificios.
static func sin_pasto() -> Array[Rect2]:
	return [
		Rect2(CASA.x - 8.6, CASA.z - 4.8, 17.2, 12.2),
		Rect2(BODEGON.x - 6.4, BODEGON.z - 4.8, 12.8, 9.6),
		Rect2(QUINCHO.x - 6.7, QUINCHO.z - 4.7, 13.4, 9.4),
		Rect2(ALJIBE.x - 1.0, ALJIBE.z - 1.0, 2.0, 2.0),
		Rect2(OMBU.x - 1.6, OMBU.z - 1.6, 3.2, 3.2),
	]
