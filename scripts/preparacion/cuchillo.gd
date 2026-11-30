class_name Cuchillo
extends UtensilioMano
## Cuchillo de carnicero. Va en el cinturón (escenas/utensilios/cuchillo.tscn).
##
## Con el cuchillo en la mano, **mantener el clic izquierdo** apuntando al lomo
## alto lo va cortando (vaivén del cuchillo); al cabo de `segundos_corte` sale
## un filete. Para cortar otro hay que soltar el clic y volver a empezar.

const CAPAS := (1 << 0) | (1 << 1)

## Segundos que hay que mantener el clic para cortar un filete.
@export var segundos_corte := 0.9
## Distancia máxima (m) desde la cámara.
@export var alcance := 1.6

## De 0 a 1 mientras se corta.
var progreso := 0.0
var _cortado_este_clic := false

@onready var _modelo: Node3D = $Modelo


func _ready() -> void:
	if id == &"":
		id = &"cuchillo"
	super()


func al_cambiar_mano(en_mano: bool) -> void:
	progreso = 0.0
	if en_mano:
		avisar("CUCHILLO_ayuda")


func _physics_process(delta: float) -> void:
	if not activo:
		return
	var apretado := not jugador_lleva_algo() and Input.is_action_pressed("action_primary")
	if not apretado:
		_cortado_este_clic = false
		progreso = 0.0
		_modelo.position = _modelo.position.lerp(Vector3.ZERO, minf(1.0, delta * 12.0))
		return
	if _cortado_este_clic:
		return
	var lomo := lomo_apuntado()
	if Input.is_action_just_pressed("action_primary") and lomo == null:
		avisar("CUCHILLO_apunta_lomo")
	if lomo:
		cortar_un_poco(lomo, delta)


## Avanza el corte `delta` segundos. Devuelve el filete si acaba de salir.
func cortar_un_poco(lomo: LomoAlto, delta: float) -> RigidBody3D:
	progreso += delta / maxf(segundos_corte, 0.01)
	_modelo.position.z = sin(progreso * TAU * 3.0) * 0.04
	if progreso < 1.0:
		return null
	progreso = 0.0
	_cortado_este_clic = true
	var filete := lomo.cortar()
	if lomo.filetes == 0:
		avisar("LOMO_acabado")
	return filete


## Lomo alto bajo la mira, o null.
func lomo_apuntado() -> LomoAlto:
	var golpe := rayo_mira(alcance, CAPAS)
	var nodo: Node = golpe.get("collider")
	return nodo as LomoAlto
