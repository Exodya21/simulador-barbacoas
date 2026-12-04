class_name EstadoCinturon
extends Node
## Autoload Cinturon: los utensilios que el jugador lleva colgados.
##
## Tiene `HUECOS` huecos; en cada uno va el id de un utensilio (o vacío). Solo
## uno va en la mano: con las teclas 1–4 (acciones quickslot_1..4, `alternar`)
## se saca el de ese hueco, y pulsando otra vez la del que ya llevas se guarda
## y quedas con las manos libres. La rueda del ratón pasa al siguiente o al anterior.
## Mayús + 1–4 mueve el de la mano a ese hueco (cambiándolo por el que hubiera).
## Con G se suelta el de la mano y su hueco queda libre; al recogerlo (F) va al
## hueco seleccionado si está libre, o al primero libre.
## Si el cinturón está lleno, lo recogido va al inventario.
##
## Además del cinturón hay un **inventario** de `HUECOS_INVENTARIO` huecos
## (Tab, InventarioHud): ahí van los utensilios que no caben, y con el ratón se
## arrastran entre el inventario y el cinturón (`intercambiar`).
## Los utensilios (UtensilioMano) escuchan `cambiado` y se enseñan o se guardan.
## La barra de abajo de la pantalla es CinturonHud.

signal cambiado(seleccionado: int)
## Se abre o se cierra el inventario (Tab).
signal inventario_abierto_cambiado(abierto: bool)

const HUECOS := 4
const NINGUNO := -1
## Utensilios con los que se empieza, por orden de hueco.
const INICIALES: Array[StringName] = [&"pinzas", &"abanico", &"trapo", &"chimenea"]
const ACCIONES := ["quickslot_1", "quickslot_2", "quickslot_3", "quickslot_4"]
const HUECOS_INVENTARIO := 12
## Utensilios con los que se empieza en el inventario.
const INICIALES_INVENTARIO: Array[StringName] = [&"cuchillo", &"salero", &"pala", &"magiclick"]
## guardar() devuelve esto si el utensilio ha ido al inventario.
const EN_INVENTARIO := -2
const ZONA_CINTURON := &"cinturon"
const ZONA_INVENTARIO := &"inventario"

var huecos: Array[StringName] = []
var inventario: Array[StringName] = []
## True mientras la pantalla del inventario está abierta: los utensilios y
## las teclas del cinturón no responden.
var inventario_abierto := false:
	set(valor):
		if valor != inventario_abierto:
			inventario_abierto = valor
			inventario_abierto_cambiado.emit(valor)
## Hueco del utensilio que va en la mano, o NINGUNO.
var seleccionado := 0


func _ready() -> void:
	reiniciar()


## Vuelve al cinturón inicial, con el primer utensilio en la mano.
func reiniciar() -> void:
	huecos.clear()
	huecos.resize(HUECOS)
	for i in HUECOS:
		huecos[i] = INICIALES[i] if i < INICIALES.size() else &""
	inventario.clear()
	inventario.resize(HUECOS_INVENTARIO)
	for i in HUECOS_INVENTARIO:
		inventario[i] = INICIALES_INVENTARIO[i] if i < INICIALES_INVENTARIO.size() else &""
	inventario_abierto = false
	seleccionado = 0
	cambiado.emit(seleccionado)


func _unhandled_input(evento: InputEvent) -> void:
	if inventario_abierto:
		return
	# La rueda se lee directamente: las teclas guardadas de Cogito pueden tener
	# las dos acciones de la rueda en el mismo sentido.
	var boton := evento as InputEventMouseButton
	if boton:
		if boton.pressed and boton.button_index == MOUSE_BUTTON_WHEEL_UP:
			pasar(-1)
		elif boton.pressed and boton.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			pasar(1)
		if boton.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			return
	for i in ACCIONES.size():
		if InputMap.has_action(ACCIONES[i]) and evento.is_action_pressed(ACCIONES[i]):
			var tecla := evento as InputEventWithModifiers
			if tecla and tecla.shift_pressed and seleccionado != NINGUNO:
				mover(seleccionado, i)
			else:
				alternar(i)
			return
	if evento.is_action_pressed("quickslot_next_wieldable"):
		pasar(1)
	elif evento.is_action_pressed("quickslot_prev_wieldable"):
		pasar(-1)


## Saca a la mano el utensilio del hueco `i` (si el hueco está vacío, quedan
## las manos libres con ese hueco elegido). Si ya estaba en la mano, sigue.
func seleccionar(i: int) -> void:
	if i < 0 or i >= HUECOS:
		return
	seleccionado = i
	cambiado.emit(seleccionado)


## Lo que hacen las teclas 1–4: saca el utensilio del hueco `i` y, si ya lo
## llevabas en la mano, lo guarda (manos libres).
func alternar(i: int) -> void:
	if i == seleccionado:
		manos_libres()
	else:
		seleccionar(i)


## Guarda lo que lleva en la mano: ningún hueco elegido.
func manos_libres() -> void:
	seleccionado = NINGUNO
	cambiado.emit(seleccionado)


## Pasa al hueco siguiente (+1) o anterior (−1) que tenga algo.
func pasar(paso: int) -> void:
	var i := seleccionado
	if i == NINGUNO:
		i = -1 if paso > 0 else HUECOS
	for intento in HUECOS:
		i = posmod(i + paso, HUECOS)
		if huecos[i] != &"":
			seleccionado = i
			cambiado.emit(seleccionado)
			return


## Id del utensilio que va en la mano, o &"" si las manos están libres.
func en_mano() -> StringName:
	return huecos[seleccionado] if seleccionado != NINGUNO else &""


func tiene_en_mano(id: StringName) -> bool:
	return en_mano() == id


## Hueco donde está un utensilio, o NINGUNO.
func hueco_de(id: StringName) -> int:
	return huecos.find(id)


## Saca a la mano un utensilio por su id (si está en el cinturón).
func sacar(id: StringName) -> void:
	var i := hueco_de(id)
	if i != NINGUNO:
		seleccionar(i)


## Quita un utensilio del cinturón o del inventario (al soltarlo): su hueco
## queda libre (y seleccionado, con las manos vacías, si era el de la mano).
func quitar(id: StringName) -> void:
	var i := hueco_de(id)
	if i != NINGUNO:
		huecos[i] = &""
	var j := inventario.find(id)
	if j != NINGUNO:
		inventario[j] = &""
	if i != NINGUNO or j != NINGUNO:
		cambiado.emit(seleccionado)


## True si el utensilio está en el cinturón o en el inventario.
func tiene(id: StringName) -> bool:
	return huecos.has(id) or inventario.has(id)


## Guarda un utensilio recogido: en el hueco seleccionado si está libre, si no
## en el primero libre, y lo saca a la mano. Con el cinturón lleno va al
## inventario (devuelve EN_INVENTARIO). Devuelve el hueco, o NINGUNO si no
## cabe en ningún sitio.
func guardar(id: StringName) -> int:
	if inventario.has(id):
		return EN_INVENTARIO
	var i := hueco_de(id)
	if i == NINGUNO:
		if seleccionado != NINGUNO and huecos[seleccionado] == &"":
			i = seleccionado
		else:
			i = huecos.find(&"")
	if i == NINGUNO:
		var j := inventario.find(&"")
		if j == NINGUNO:
			return NINGUNO
		inventario[j] = id
		cambiado.emit(seleccionado)
		return EN_INVENTARIO
	huecos[i] = id
	seleccionado = i
	cambiado.emit(seleccionado)
	return i


## Mueve el utensilio del hueco `desde` al hueco `hasta`, cambiándolo por el
## que hubiera allí. El que llevabas en la mano sigue en la mano.
func mover(desde: int, hasta: int) -> void:
	if desde < 0 or desde >= HUECOS or hasta < 0 or hasta >= HUECOS or desde == hasta:
		return
	var otro := huecos[hasta]
	huecos[hasta] = huecos[desde]
	huecos[desde] = otro
	if seleccionado == desde:
		seleccionado = hasta
	elif seleccionado == hasta:
		seleccionado = desde
	cambiado.emit(seleccionado)


## Lo que hay en un hueco de una zona (ZONA_CINTURON o ZONA_INVENTARIO).
func objeto_en(zona: StringName, i: int) -> StringName:
	var lista := _lista(zona)
	return lista[i] if i >= 0 and i < lista.size() else &""


## Cambia lo que hay en dos huecos, de la misma zona o de zonas distintas
## (arrastrar con el ratón en el inventario). Si el hueco de la mano cambia,
## se saca a la mano lo que haya quedado en él.
func intercambiar(zona_a: StringName, a: int, zona_b: StringName, b: int) -> bool:
	var lista_a := _lista(zona_a)
	var lista_b := _lista(zona_b)
	if a < 0 or a >= lista_a.size() or b < 0 or b >= lista_b.size():
		return false
	if zona_a == zona_b and a == b:
		return false
	var otro := lista_b[b]
	lista_b[b] = lista_a[a]
	lista_a[a] = otro
	if zona_a == ZONA_CINTURON and zona_b == ZONA_CINTURON:
		if seleccionado == a:
			seleccionado = b
		elif seleccionado == b:
			seleccionado = a
	cambiado.emit(seleccionado)
	return true


func _lista(zona: StringName) -> Array[StringName]:
	return huecos if zona == ZONA_CINTURON else inventario


## Todos los utensilios que existen (los del cinturón y los del inventario
## al empezar).
func todos() -> Array[StringName]:
	var lista: Array[StringName] = []
	lista.append_array(INICIALES)
	lista.append_array(INICIALES_INVENTARIO)
	return lista


## Vuelve a poner lo guardado en la partida (Herencia.cargar). Ignora ids
## que no existen o repetidos, y lo que falte (lo que estaba tirado en el
## suelo al salir) vuelve al inventario: no se pierde ningún utensilio.
func restaurar(guardado_huecos: PackedStringArray, guardado_inventario: PackedStringArray) -> void:
	var conocidos := todos()
	var puestos: Array[StringName] = []
	huecos.clear()
	huecos.resize(HUECOS)
	inventario.clear()
	inventario.resize(HUECOS_INVENTARIO)
	for zona in [[guardado_huecos, huecos], [guardado_inventario, inventario]]:
		var origen: PackedStringArray = zona[0]
		var destino: Array[StringName] = zona[1]
		for i in mini(origen.size(), destino.size()):
			var id := StringName(origen[i])
			if id in conocidos and not id in puestos:
				destino[i] = id
				puestos.append(id)
	for id in conocidos:
		if not id in puestos:
			var libre := inventario.find(&"")
			if libre == NINGUNO:
				break
			inventario[libre] = id
	seleccionado = 0 if huecos[0] != &"" else NINGUNO
	cambiado.emit(seleccionado)
