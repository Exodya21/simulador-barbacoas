class_name LomoAlto
extends CogitoObject
## Pieza grande de lomo alto de vaca sobre la tabla de cortar. Con el cuchillo
## en la mano (mantener clic apuntándole) se corta un filete: sale del extremo
## derecho, tumbado sobre la tabla, y el lomo se acorta.
## Va en el StaticBody3D «Lomo» de escenas/preparacion/tabla_lomo.tscn.

## Evento de juego, para el sonido y la puntuación (aún nadie lo escucha):
## al cortar un filete.
signal cortado(filete: RigidBody3D)

const GRUPO := "lomo_alto"
const ESCENA_FILETE := preload("res://escenas/alimentos/filete.tscn")
const COLOR_CARNE := Color(0.62, 0.13, 0.16)
const COLOR_GRASA := Color(0.93, 0.85, 0.72)

## Filetes que quedan.
@export var filetes := 8
## Grosor de cada filete (m).
@export var grosor := 0.028
## Sección del lomo: alto (Y) y ancho (Z), en m. Coincide con el filete tumbado.
@export var alto := 0.1
@export var ancho := 0.13
## Grosor de la capa de grasa de arriba (m).
@export var grasa := 0.014
## Dónde aparece el filete cortado (coordenadas del lomo).
@export var sitio_filete := Vector3(0.17, 0.02, 0.0)

var _carne: MeshInstance3D
var _grasa: MeshInstance3D
var _forma: CollisionShape3D


func _ready() -> void:
	super()
	add_to_group(GRUPO)
	_carne = _nueva_malla("Carne", COLOR_CARNE)
	_grasa = _nueva_malla("Grasa", COLOR_GRASA)
	_forma = CollisionShape3D.new()
	_forma.name = "Colision"
	_forma.shape = BoxShape3D.new()
	add_child(_forma)
	_pintar()


func largo() -> float:
	return filetes * grosor


## Corta un filete y lo deja sobre la tabla. Devuelve null si no queda lomo.
func cortar() -> RigidBody3D:
	if filetes <= 0:
		return null
	filetes -= 1
	var filete := ESCENA_FILETE.instantiate() as RigidBody3D
	get_tree().current_scene.add_child(filete)
	filete.global_transform = Transform3D(global_basis, to_global(sitio_filete))
	_pintar()
	cortado.emit(filete)
	if filetes == 0:
		visible = false
		_forma.disabled = true
	return filete


## El lomo empieza en x = 0 y crece hacia −X: se corta por el extremo de +X.
func _pintar() -> void:
	var l := maxf(largo(), 0.001)
	(_carne.mesh as BoxMesh).size = Vector3(l, alto - grasa, ancho)
	_carne.position = Vector3(-l * 0.5, (alto - grasa) * 0.5, 0)
	(_grasa.mesh as BoxMesh).size = Vector3(l, grasa, ancho)
	_grasa.position = Vector3(-l * 0.5, alto - grasa * 0.5, 0)
	(_forma.shape as BoxShape3D).size = Vector3(l, alto, ancho)
	_forma.position = Vector3(-l * 0.5, alto * 0.5, 0)


func _nueva_malla(nombre: String, color: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = BoxMesh.new()
	mi.material_override = Geo.material(color, 0.8)
	add_child(mi)
	return mi
