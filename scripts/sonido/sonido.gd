class_name EstadoSonido
extends Node
## Autoload «Sonido»: escucha los eventos de juego y pone su sonido.
##
## Los utensilios y las zonas no saben nada del audio: solo emiten su señal
## (ver «Evento de juego» en cada script). Aquí, cada nodo que entra en el
## árbol y tiene una de esas señales queda conectado a su sonido. Para añadir
## uno: una fila en EVENTOS y su .wav en herramientas/sonidos.py.
##
## Los sonidos continuos (brasas, chisporroteo, abanico) no pasan por
## aquí: los lleva cada nodo, porque dependen de su estado en cada momento.

## Señal → sonido.
const EVENTOS := {
	&"cortado": &"corte",
	&"salada": &"sal",
	&"prendida": &"encendido",
	&"volcada": &"volcado",
	&"vendida": &"venta",
	&"limpiada": &"limpiar",
	&"ensuciada": &"ensuciar",
	&"comida_tirada": &"basura",
	&"cogido": &"pinzas_coger",
	&"soltado": &"pinzas_soltar",
	&"servido": &"venta",
}

## Volumen (dB) de los que deben sonar más flojos que el resto.
const VOLUMEN := {
	&"pinzas_coger": -6.0,
	&"pinzas_soltar": -8.0,
}

## Veces que ha sonado cada evento (para las pruebas).
var cuenta := {}


func _ready() -> void:
	get_tree().node_added.connect(_conectar)
	for nodo in get_tree().root.find_children("*", "", true, false):
		_conectar(nodo)


func _conectar(nodo: Node) -> void:
	# Un nodo que se mueve de padre vuelve a entrar: se conecta una sola vez.
	if nodo.has_meta(&"_sonido"):
		return
	for senal: StringName in EVENTOS:
		if nodo.has_signal(senal):
			nodo.set_meta(&"_sonido", true)
			var llamada := _sonar.bind(nodo, EVENTOS[senal])
			var argumentos := _argumentos(nodo, senal)
			nodo.connect(senal, llamada.unbind(argumentos) if argumentos > 0 else llamada)


func _sonar(nodo: Node, nombre: StringName) -> void:
	cuenta[nombre] = cuenta.get(nombre, 0) + 1
	Sonidos.reproducir(nombre, _posicion(nodo), VOLUMEN.get(nombre, 0.0))


func _argumentos(nodo: Node, senal: StringName) -> int:
	for info in nodo.get_signal_list():
		if info.name == senal:
			return info.args.size()
	return 0


## Dónde suena: el propio nodo, o su padre si no es 3D (p. ej. SuciedadComponente).
func _posicion(nodo: Node) -> Vector3:
	while nodo != null:
		if nodo is Node3D and nodo.is_inside_tree():
			return nodo.global_position
		nodo = nodo.get_parent()
	return Vector3.ZERO
