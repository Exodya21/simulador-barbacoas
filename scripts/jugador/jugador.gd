class_name Jugador
extends RefCounted
## Ayudantes para hablar con el jugador de Cogito desde cualquier script, en un
## solo sitio: el jugador (grupo «Player») y su PlayerInteractionComponent
## (avisos abajo a la izquierda, lo que mira, si lleva algo cogido con E).
## Se usan sin tipos de Cogito para que funcionen también en las pruebas.

const GRUPO := "Player"


## El nodo del jugador, o null si no hay.
static func nodo(arbol: SceneTree) -> Node:
	return arbol.get_first_node_in_group(GRUPO) if arbol else null


## El PlayerInteractionComponent del jugador, o null.
static func interaccion(arbol: SceneTree) -> Node:
	var jugador := nodo(arbol)
	if jugador == null:
		return null
	var pic: Variant = jugador.get("player_interaction_component")
	return pic if is_instance_valid(pic) and pic is Node else null


## Aviso abajo a la izquierda, como los de Cogito. `clave` se traduce.
static func avisar(arbol: SceneTree, clave: String) -> void:
	var pic := interaccion(arbol)
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, TranslationServer.translate(clave))


## Lo que mira el jugador (el interactuable que tiene delante), o null.
## Ojo: Cogito puede seguir apuntando a un objeto ya borrado (p. ej. el cuerpo
## de un utensilio recogido con F). `is` falla con un objeto borrado, así que
## primero is_instance_valid.
static func mirado(arbol: SceneTree) -> Node:
	var pic := interaccion(arbol)
	var objeto: Variant = pic.get("interactable") if pic else null
	return objeto if is_instance_valid(objeto) and objeto is Node else null


## True si lleva algo cogido con E (Cogito usa entonces el clic para lanzarlo).
static func lleva_algo(arbol: SceneTree) -> bool:
	var pic := interaccion(arbol)
	return pic != null and bool(pic.get("is_carrying"))
