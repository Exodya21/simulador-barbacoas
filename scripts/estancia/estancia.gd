@tool
class_name Estancia
extends Node3D
## "El fogón de los sueños": la estancia criolla que te deja el abuelo.
##
## Se levanta entera desde código con formas low-poly (scripts/estancia/geo.gd).
## Este script solo dirige: las posiciones van en PlanoEstancia, los colores y
## las piezas (cajas, postes, luces…) en EstanciaPiezas, y cada zona en su
## archivo de scripts/estancia/zonas/.
## Cada reforma (datos/estancia/*.tres) es una zona hija con dos versiones,
## en ruinas y reformada; al pagar una reforma (autoload Herencia) solo se
## reconstruye esa zona. Lo que no se reforma (cerco, álamos, ombú, cerros)
## es fijo.
##
## Plano (metros; norte = -Z; se entra por el sur, por el camino de álamos):
##   casa criolla (-20, -15) · bodegón (0, -15) · quincho y parrilla (21, -15)
##   mesa para 30 (21, -3) · ombú (-18, 7) · aljibe (6, 9) · limonero (24, 11)
##   tranquera (0, 24) · camino de álamos de z = 24 a z = 56.

const ZONAS: Array[StringName] = [&"desbroce", &"tranquera", &"quincho", &"mesa", &"aljibe", &"jardin", &"bodegon", &"casa"]
const ESCENA_CARTEL := "res://escenas/estancia/cartel_reforma.tscn"
## Altura del centro de la tabla del cartel (su origen).
const ALTO_CARTEL := 1.25
## Lo fijo y cada zona, con su función estática construir(pz, nodo[, hecha]).
const FIJO := preload("res://scripts/estancia/zonas/fijo.gd")
const CONSTRUCTORES := {
	&"desbroce": preload("res://scripts/estancia/zonas/desbroce.gd"),
	&"tranquera": preload("res://scripts/estancia/zonas/tranquera.gd"),
	&"quincho": preload("res://scripts/estancia/zonas/quincho.gd"),
	&"mesa": preload("res://scripts/estancia/zonas/mesa.gd"),
	&"aljibe": preload("res://scripts/estancia/zonas/aljibe.gd"),
	&"jardin": preload("res://scripts/estancia/zonas/jardin.gd"),
	&"bodegon": preload("res://scripts/estancia/zonas/bodegon.gd"),
	&"casa": preload("res://scripts/estancia/zonas/casa.gd"),
}


## Dónde va el cartel de obra de cada reforma: posición del pie y giro (grados).
const CARTELES := {
	&"desbroce": [Vector3(-3.6, 0, 19.5), 15.0],
	&"tranquera": [Vector3(3.9, 0, 27.5), 0.0],
	&"quincho": [Vector3(25.0, 0, -8.4), 0.0],
	&"mesa": [Vector3(21.0, 0, 2.4), 0.0],
	&"aljibe": [Vector3(8.4, 0, 10.6), -10.0],
	&"jardin": [Vector3(-2.6, 0, 10.5), 10.0],
	&"bodegon": [Vector3(3.6, 0, -8.4), 0.0],
	&"casa": [Vector3(-20.0, 0, -5.6), 0.0],
}


## Ver en el editor la estancia reformada en vez de en ruinas.
@export var vista_editor_reformada := false:
	set(valor):
		vista_editor_reformada = valor
		if is_inside_tree() and Engine.is_editor_hint():
			construir()

var _zonas := {}
## Las piezas con las que se construye (y las luces del fuego que parpadean).
var _piezas := EstanciaPiezas.new()
var _tiempo := 0.0


func _ready() -> void:
	construir()
	if Engine.is_editor_hint():
		return
	var h := _herencia()
	if h:
		h.reforma_hecha.connect(_al_reformar)


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_tiempo += delta
	for luz in _piezas.luces_fuego:
		if is_instance_valid(luz):
			var base: float = luz.get_meta("energia")
			luz.light_energy = base * (0.8 + 0.12 * sin(_tiempo * 13.0 + luz.position.x) + 0.08 * sin(_tiempo * 29.0))


func _herencia() -> Node:
	return get_node_or_null("/root/Herencia")


## Levanta toda la estancia desde cero.
func construir() -> void:
	for hijo in get_children():
		remove_child(hijo)
		hijo.queue_free()
	_zonas.clear()
	_piezas = EstanciaPiezas.new()
	var fijo := Node3D.new()
	fijo.name = "Fijo"
	add_child(fijo)
	FIJO.construir(_piezas, fijo)
	for id in ZONAS:
		var zona := Node3D.new()
		zona.name = String(id).capitalize()
		add_child(zona)
		_zonas[id] = zona
		construir_zona(id)


func zona(id: StringName) -> Node3D:
	return _zonas.get(id)


func esta_hecha(id: StringName) -> bool:
	if Engine.is_editor_hint():
		return vista_editor_reformada
	var h := _herencia()
	return h != null and h.hecha(id)


## Vuelve a levantar una zona según esté reformada o no.
func construir_zona(id: StringName) -> void:
	var z: Node3D = _zonas[id]
	for hijo in z.get_children():
		z.remove_child(hijo)
		hijo.queue_free()
	var hecha := esta_hecha(id)
	CONSTRUCTORES[id].construir(_piezas, z, hecha)
	if not hecha and not Engine.is_editor_hint() and CARTELES.has(id):
		_poner_cartel(z, id)


func _al_reformar(id: StringName) -> void:
	if _zonas.has(id):
		construir_zona(id)


func _poner_cartel(z: Node3D, id: StringName) -> void:
	var escena := load(ESCENA_CARTEL) as PackedScene
	var cartel := escena.instantiate()
	cartel.set("reforma_id", id)
	cartel.name = "Cartel"
	var datos: Array = CARTELES[id]
	cartel.position = datos[0] + Vector3(0, ALTO_CARTEL, 0)
	cartel.rotation_degrees.y = datos[1]
	z.add_child(cartel)
