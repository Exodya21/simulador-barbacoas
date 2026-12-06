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
	var sumar := func() -> void: cuenta[0] += 1
	senal.connect(sumar.unbind(argumentos) if argumentos > 0 else sumar)
	return cuenta


## Punto del suelo despejado del patio de prueba (marcador «ZonaLibre») más
## `desplazamiento`. Las pruebas que dejan caer cosas o colocan al jugador lo
## usan en vez de coordenadas fijas: si se reordena el patio, basta con mover
## el marcador a un sitio libre.
func zona_libre(desplazamiento := Vector3.ZERO) -> Vector3:
	var marca := current_scene.get_node_or_null("ZonaLibre") as Node3D
	if marca == null:
		comprobar(false, "el patio de prueba no tiene el marcador ZonaLibre")
		return desplazamiento
	return marca.global_position + desplazamiento


## Comprueba que alrededor de `punto` (en el suelo) no hay nada más que el
## suelo, para que un patio reordenado dé un fallo claro y no uno raro.
func comprobar_despejado(punto: Vector3, radio := 0.5) -> void:
	var esfera := SphereShape3D.new()
	esfera.radius = radio
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = esfera
	consulta.transform = Transform3D(Basis(), Vector3(punto.x, punto.y + radio + 0.05, punto.z))
	consulta.collision_mask = Capas.MIRA
	var estorbos := PackedStringArray()
	for golpe in root.get_world_3d().direct_space_state.intersect_shape(consulta, 16):
		var cuerpo: Node = golpe.collider
		if cuerpo and not cuerpo.is_in_group("suelo"):
			estorbos.append(String(cuerpo.name))
	comprobar(estorbos.is_empty(), "el sitio de la prueba en %s está despejado (estorba: %s)" % [punto, ", ".join(estorbos)])

