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


# --- Ayudantes comunes de las pruebas ---

## Espera `segundos` de física (pasos de física, no tiempo real).
func esperar_fisica(segundos: float) -> void:
	for i in int(segundos * Engine.physics_ticks_per_second):
		await physics_frame


## Espera `n` pasos de física.
func frames_fisica(n: int) -> void:
	for i in n:
		await physics_frame


## El utensilio de mano (UtensilioMano) con ese id, o null.
func utensilio(id: StringName) -> Node3D:
	for u in get_nodes_in_group("utensilio_mano"):
		if u.id == id:
			return u
	return null


## Cuenta las veces que se emite `senal`: devuelve un array cuyo elemento 0
## va subiendo. Ej.: `var cortes := contar_senal(lomo.cortado)` … `cortes[0]`.
func contar_senal(senal: Signal) -> Array[int]:
	var cuenta: Array[int] = [0]
	var argumentos := 0
	for info in senal.get_object().get_signal_list():
		if info.name == senal.get_name():
			argumentos = info.args.size()
	senal.connect((func() -> void: cuenta[0] += 1).unbind(argumentos))
	return cuenta

