class_name PruebaBase
extends SceneTree
## Base de las pruebas headless: lleva la cuenta de fallos y sale con código 1
## si alguno falla. Cada prueba extiende esta clase y define `_ejecutar()`.

var fallos := 0
var comprobaciones := 0


## Las pruebas guardan aquí, nunca en la partida del jugador.
const RUTA_PARTIDA_PRUEBA := "user://prueba_partida.cfg"


func _initialize() -> void:
	_partida_de_prueba()
	await _ejecutar()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(RUTA_PARTIDA_PRUEBA))
	var nombre: String = get_script().resource_path.get_file()
	if fallos > 0:
		printerr("PRUEBA FALLA: %s · %d de %d comprobaciones fallidas" % [nombre, fallos, comprobaciones])
		quit(1)
	else:
		print("PRUEBA OK: %s · %d comprobaciones" % [nombre, comprobaciones])
		quit(0)


func _ejecutar() -> void:
	pass


func comprobar(condicion: bool, mensaje: String) -> void:
	comprobaciones += 1
	if not condicion:
		fallos += 1
		printerr("  ✗ " + mensaje)


## Cambia la partida a un archivo de prueba y empieza de cero (dinero,
## reformas, cinturón e inventario), sea cual sea la partida del jugador.
func _partida_de_prueba() -> void:
	var herencia := root.get_node_or_null("Herencia")
	if herencia:
		herencia.ruta_guardado = RUTA_PARTIDA_PRUEBA
		herencia.reiniciar()
