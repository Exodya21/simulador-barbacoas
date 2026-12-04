class_name PartidaCaptura
extends RefCounted
## Las herramientas de captura mueven el cinturón y tocan el dinero, y la
## Herencia guarda la partida con cada cambio. Para no pisar nunca la del
## jugador, cada herramienta usa esta partida aparte, que empieza de cero y
## se borra al acabar (igual que PruebaBase en las pruebas).

const RUTA := "user://captura_partida.cfg"


static func usar(arbol: SceneTree) -> void:
	var herencia := arbol.root.get_node_or_null("Herencia")
	if herencia:
		herencia.ruta_guardado = RUTA
		herencia.reiniciar()


static func borrar() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(RUTA))
