class_name CajaProducto
extends CogitoObject
## Caja con un producto crudo (chorizo, pollo, mazorca, pimiento…). Con F se
## compra una pieza (se paga con el dinero de la Herencia, como en la
## conservadora) y aparece encima de la caja.
## Va en el StaticBody3D raíz de escenas/preparacion/caja_producto.tscn.

const HERENCIA := preload("res://scripts/estancia/herencia.gd")

@export var alimento: PackedScene
@export var tipo: TipoAlimento
@export var color_caja := Color("8a5a3b")

@onready var _comprar: Node = $Comprar


func _ready() -> void:
	super()
	Geo.caja(self, Vector3(0.34, 0.12, 0.24), Vector3(0, 0.06, 0), color_caja, Vector3.ZERO, false)
	_muestras()
	if tipo:
		display_name = tipo.nombre
		_comprar.interaction_text = tr("INTERACT_comprar") % [tr(tipo.nombre), HERENCIA.formatear(tipo.coste_compra)]


## Llamado por la BasicInteraction (F).
func interact(player_interaction_component = null) -> void:
	var herencia := get_node_or_null("/root/Herencia")
	if herencia and not herencia.gastar(tipo.coste_compra):
		if player_interaction_component and player_interaction_component.has_method("send_hint"):
			player_interaction_component.send_hint(null, tr("AVISO_sin_dinero_carne"))
		return
	comprar()


## Saca una pieza cruda encima de la caja.
func comprar() -> RigidBody3D:
	var pieza := alimento.instantiate() as RigidBody3D
	get_tree().current_scene.add_child(pieza)
	pieza.global_position = global_position + Vector3(0, 0.25, 0)
	return pieza


## Unas piezas de muestra (solo la malla) dentro de la caja.
func _muestras() -> void:
	if alimento == null:
		return
	var modelo := alimento.instantiate()
	var malla := modelo.get_node_or_null("Malla") as MeshInstance3D
	if malla:
		for i in 3:
			var copia := malla.duplicate() as MeshInstance3D
			copia.position = Vector3(-0.09 + i * 0.09, 0.13, 0) + malla.position
			copia.rotation.y = 0.3 * (i - 1)
			add_child(copia)
	modelo.free()
