class_name BandejaMano
extends CogitoObject
## Bandeja para llevar la comida a la parrilla con la **mano izquierda**.
## Va en el StaticBody3D raíz de escenas/preparacion/bandeja_mano.tscn.
##
## - En el mundo: **F** la coge con la mano izquierda.
## - En la mano va abajo a la izquierda; **al mirar hacia abajo** la mano la
##   sube al centro, horizontal, para poder poner y quitar la comida.
## - En la mano: **Q** (acción `dejar_bandeja`) la deja donde apuntas (una
##   mesa, la mesada…) o, si no apuntas a nada cerca, en el suelo delante.
## - La comida se pone y se quita **con las pinzas**: al soltar la pieza
##   encima de la bandeja se queda sujeta en ella (y viaja con la bandeja);
##   al cogerla con las pinzas se suelta de la bandeja.

signal comida_puesta(cuerpo: RigidBody3D)
signal comida_quitada(cuerpo: RigidBody3D)

const GRUPO := "bandeja_mano"
## Capa de física de la bandeja en la mano y de lo que lleva (capa 8,
## «BandejaMano»): ningún cuerpo la tiene en su máscara, así que no choca con
## el jugador (máscara 1 y 6) ni con nada; solo la ven los rayos de las pinzas
## y del salero, que la piden a propósito.
const CAPA_EN_MANO := 1 << 7
const CAPA_MUNDO := 1 << 1
## Medio tamaño de la superficie de la bandeja (m).
const MEDIDA := Vector2(0.19, 0.14)
## Huecos para la comida, en coordenadas de la bandeja.
const HUECOS: Array[Vector2] = [
	Vector2(-0.11, -0.06), Vector2(0.0, -0.06), Vector2(0.11, -0.06),
	Vector2(-0.11, 0.06), Vector2(0.0, 0.06), Vector2(0.11, 0.06),
]

## Posición y giro respecto a la cámara cuando va en la mano izquierda.
@export var posicion_en_camara := Vector3(-0.26, -0.3, -0.52)
@export var giro_en_camara := Vector3(6.0, 8.0, 0.0)
## Posición respecto a la cámara al mirar hacia abajo (en el centro).
@export var posicion_mirando := Vector3(0.0, 0.0, -0.42)
## Inclinación de la mirada (grados hacia abajo) a la que empieza a subir
## la bandeja y a la que ya está en el centro.
@export var mirada_empieza := 25.0
@export var mirada_centro := 50.0
## Distancia máxima (m) a la que se deja donde apuntas.
@export var alcance_dejar := 2.0

var en_mano := false

@onready var _superficie: Node3D = $Superficie
@onready var _coger: Node = $Coger


func _ready() -> void:
	super()
	add_to_group(GRUPO)


## Llamado por la BasicInteraction (F): la coge con la mano izquierda.
func interact(_player_interaction_component = null) -> void:
	coger()


func _process(_delta: float) -> void:
	if en_mano:
		colocar_en_mano()
	_sujetar_comida()


func _physics_process(_delta: float) -> void:
	_sujetar_comida()


## El servidor de física reescribe la posición de los cuerpos aunque estén
## congelados: se vuelve a poner cada pieza en su hueco en cada fotograma.
func _sujetar_comida() -> void:
	for c in comida():
		if c.has_meta("en_bandeja"):
			c.transform = c.get_meta("en_bandeja")


## Coloca la bandeja en la mano según hacia dónde mira el jugador.
func colocar_en_mano() -> void:
	var camara := get_parent() as Node3D
	if camara == null:
		return
	var abajo := -rad_to_deg(camara.global_rotation.x)
	var t := clampf(inverse_lerp(mirada_empieza, mirada_centro, abajo), 0.0, 1.0)
	t = t * t * (3.0 - 2.0 * t)
	position = posicion_en_camara.lerp(posicion_mirando, t)
	# Al subirla se mantiene horizontal: compensa la inclinación de la mirada.
	var giro := giro_en_camara.lerp(Vector3(abajo, 0, 0), t)
	rotation_degrees = giro


func _unhandled_input(evento: InputEvent) -> void:
	if en_mano and InputMap.has_action("dejar_bandeja") and evento.is_action_pressed("dejar_bandeja"):
		dejar()
		get_viewport().set_input_as_handled()


func coger() -> bool:
	var camara := get_viewport().get_camera_3d()
	if en_mano or camara == null:
		return false
	en_mano = true
	set("collision_layer", CAPA_EN_MANO)
	reparent(camara, false)
	colocar_en_mano()
	_coger.set("is_disabled", true)
	_avisar("BANDEJA_ayuda")
	return true


## La deja donde apunta el jugador, o en el suelo delante si no apunta a nada.
func dejar() -> bool:
	var camara := get_viewport().get_camera_3d()
	if not en_mano or camara == null:
		return false
	var espacio := get_world_3d().direct_space_state
	var origen := camara.global_position
	var delante := -camara.global_basis.z
	var consulta := PhysicsRayQueryParameters3D.create(origen, origen + delante * alcance_dejar, 1 | CAPA_MUNDO)
	consulta.exclude = _cuerpos_comida()
	var golpe := espacio.intersect_ray(consulta)
	if golpe.is_empty() or (golpe.normal as Vector3).y < 0.7:
		var sitio := origen + Vector3(delante.x, 0, delante.z).normalized() * 0.7
		var abajo := PhysicsRayQueryParameters3D.create(sitio, sitio + Vector3.DOWN * 3.0, 1 | CAPA_MUNDO)
		abajo.exclude = consulta.exclude
		golpe = espacio.intersect_ray(abajo)
		if golpe.is_empty():
			return false
	var giro := atan2(-delante.x, -delante.z)
	reparent(get_tree().current_scene, false)
	global_transform = Transform3D(Basis(Vector3.UP, giro), golpe.position)
	en_mano = false
	set("collision_layer", CAPA_MUNDO)
	_coger.set("is_disabled", false)
	return true


## True si `punto` (global) cae sobre la bandeja.
func contiene_punto(punto: Vector3) -> bool:
	var local := to_local(punto)
	return absf(local.x) <= MEDIDA.x + 0.02 and absf(local.z) <= MEDIDA.y + 0.02 and local.y > -0.03 and local.y < 0.15


## Bandeja (en la mano o en el mundo) sobre la que cae `punto`, o null.
static func bandeja_en(arbol: SceneTree, punto: Vector3) -> BandejaMano:
	for nodo in arbol.get_nodes_in_group(GRUPO):
		var b := nodo as BandejaMano
		if b and b.contiene_punto(punto):
			return b
	return null


## La bandeja que lleva a `cuerpo`, o null.
static func bandeja_de(cuerpo: Node) -> BandejaMano:
	var padre: Node = cuerpo.get_parent() if cuerpo else null
	return padre.get_parent() as BandejaMano if padre else null


func comida() -> Array[RigidBody3D]:
	var lista: Array[RigidBody3D] = []
	for hijo in _superficie.get_children():
		if hijo is RigidBody3D:
			lista.append(hijo)
	return lista


## Pone una pieza en el hueco libre más cercano a `punto`. False si está llena.
func recibir(cuerpo: RigidBody3D, punto := Vector3.INF) -> bool:
	var hueco: Variant = _hueco_libre(to_local(punto) if punto.is_finite() else Vector3.ZERO)
	if hueco == null:
		return false
	cuerpo.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	cuerpo.freeze = true
	if not cuerpo.has_meta("capa_original"):
		cuerpo.set_meta("capa_original", cuerpo.collision_layer)
		cuerpo.set_meta("mascara_original", cuerpo.collision_mask)
	cuerpo.collision_layer = CAPA_EN_MANO
	cuerpo.collision_mask = 0
	var base := cuerpo.global_basis
	cuerpo.reparent(_superficie, false)
	cuerpo.basis = (global_basis.inverse() * base).orthonormalized()
	cuerpo.position = Vector3(hueco.x, _media_altura(cuerpo), hueco.y)
	cuerpo.set_meta("en_bandeja", cuerpo.transform)
	comida_puesta.emit(cuerpo)
	return true


## Quita una pieza de la bandeja y la devuelve a la escena (sigue congelada:
## la mueven las pinzas).
func quitar(cuerpo: RigidBody3D) -> void:
	if cuerpo.get_parent() != _superficie:
		return
	cuerpo.reparent(get_tree().current_scene, true)
	cuerpo.collision_layer = cuerpo.get_meta("capa_original", CAPA_MUNDO)
	cuerpo.collision_mask = cuerpo.get_meta("mascara_original", 3)
	cuerpo.remove_meta("capa_original")
	cuerpo.remove_meta("mascara_original")
	cuerpo.remove_meta("en_bandeja")
	comida_quitada.emit(cuerpo)


## Transformación de la mano izquierda que la sujeta (coordenadas de la
## cámara), con el mismo convenio que UtensilioMano.transform_mano().
func transform_mano() -> Transform3D:
	var y := (transform.basis * Vector3.FORWARD).normalized()
	var brazo := Vector3(-0.35, -0.6, 1.0)
	var z := (brazo - y * brazo.dot(y)).normalized()
	return Transform3D(Basis(y.cross(z), y, z), transform * Vector3(-MEDIDA.x - 0.01, -0.01, 0.03))


func _hueco_libre(cerca: Vector3) -> Variant:
	var mejor: Variant = null
	var mejor_d := INF
	for h in HUECOS:
		var ocupado := false
		for c in comida():
			if Vector2(c.position.x, c.position.z).distance_to(h) < 0.05:
				ocupado = true
				break
		if ocupado:
			continue
		var d := h.distance_to(Vector2(cerca.x, cerca.z))
		if d < mejor_d:
			mejor_d = d
			mejor = h
	return mejor


## Mitad del alto de la pieza según su forma de colisión, en su posición actual.
func _media_altura(cuerpo: RigidBody3D) -> float:
	var forma := cuerpo.get_node_or_null("Colision") as CollisionShape3D
	if forma == null or forma.shape == null:
		return 0.03
	var caja := forma.shape.get_debug_mesh().get_aabb()
	caja = (Transform3D(cuerpo.basis, Vector3.ZERO) * forma.transform) * caja
	return -caja.position.y + 0.012


func _cuerpos_comida() -> Array[RID]:
	var rids: Array[RID] = []
	for c in comida():
		rids.append(c.get_rid())
	return rids


func _avisar(clave: String) -> void:
	var jugador := get_tree().get_first_node_in_group("Player")
	var pic = jugador.get("player_interaction_component") if jugador else null
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, tr(clave))
