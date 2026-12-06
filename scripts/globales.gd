class_name Globales
extends RefCounted
## Acceso tipado a los autoloads del juego, en un solo sitio:
##   Globales.cinturon().guardar(id)   en vez de   get_node_or_null("/root/Cinturon")
## Devuelven el autoload con su clase (el editor completa y avisa de errores)
## o null si no existe, así que se pueden usar también en pruebas y
## herramientas, incluso antes de que el nodo entre en el árbol.

static func cinturon() -> EstadoCinturon:
	return _autoload("Cinturon") as EstadoCinturon


static func herencia() -> EstadoHerencia:
	return _autoload("Herencia") as EstadoHerencia


static func depuracion() -> EstadoDepuracion:
	return _autoload("Depuracion") as EstadoDepuracion


static func equipo() -> EstadoEquipo:
	return _autoload("Equipo") as EstadoEquipo


static func sonido() -> EstadoSonido:
	return _autoload("Sonido") as EstadoSonido


## True si la depuración (F3) está activa.
static func depurando() -> bool:
	var dep := depuracion()
	return dep != null and dep.activa


## El InputRouter de Cogito (sin tipo: es de Cogito).
static func input_router() -> Node:
	return _autoload("InputRouter")


static func _autoload(nombre: String) -> Node:
	var arbol := Engine.get_main_loop() as SceneTree
	if arbol == null or arbol.root == null:
		return null
	return arbol.root.get_node_or_null(nombre)
