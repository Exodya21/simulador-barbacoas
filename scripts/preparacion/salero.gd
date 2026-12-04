class_name Salero
extends UtensilioMano
## Salero. Va en el cinturón (escenas/utensilios/salero.tscn).
##
## Con el salero en la mano, un **clic izquierdo** apuntando a una pieza de
## comida sala la cara que mira hacia arriba. Para la otra cara hay que darle
## la vuelta (con las pinzas: clic derecho) y volver a salar.

## Evento de juego, para el sonido y la puntuación (aún nadie lo escucha):
## al salar una cara.
signal salada(cuerpo: RigidBody3D)

const CAPAS := Capas.MIRA | Capas.BANDEJA_MANO

## Distancia máxima (m) desde la cámara.
@export var alcance := 1.6

@onready var _modelo: Node3D = $Modelo
@onready var _sal: CPUParticles3D = $Modelo/Sal


func _ready() -> void:
	if id == &"":
		id = &"salero"
	super()


func al_cambiar_mano(en_mano: bool) -> void:
	if en_mano:
		avisar("SALERO_ayuda")


func _physics_process(_delta: float) -> void:
	if puede_usarse() and Input.is_action_just_pressed("action_primary"):
		var golpe := rayo_mira(alcance, CAPAS)
		salar(golpe.get("collider") as RigidBody3D)


## Sala la cara de arriba de `cuerpo`. Devuelve true si la ha salado.
func salar(cuerpo: RigidBody3D) -> bool:
	_agitar()
	var coccion: Node = cuerpo.get_node_or_null("Coccion") if cuerpo else null
	if coccion == null:
		avisar("SALERO_apunta_comida")
		return false
	if not coccion.salar():
		avisar("SALERO_ya_salada")
		return false
	avisar("SAL_dos_caras" if coccion.salada_entera() else "SALERO_dale_la_vuelta")
	salada.emit(cuerpo)
	return true


func _agitar() -> void:
	_sal.restart()
	_sal.emitting = true
	var tween := create_tween()
	tween.tween_property(_modelo, "rotation:x", -0.9, 0.08)
	tween.tween_property(_modelo, "rotation:x", -0.4, 0.08)
	tween.tween_property(_modelo, "rotation:x", -0.9, 0.08)
	tween.tween_property(_modelo, "rotation:x", 0.0, 0.15)
