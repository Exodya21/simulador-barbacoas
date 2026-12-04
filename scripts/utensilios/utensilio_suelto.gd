extends CogitoObject
## Cuerpo físico de un utensilio del cinturón tirado en el mundo
## (escenas/utensilios/utensilio_suelto.tscn). Lo crea UtensilioMano al
## soltarlo (G) y mete dentro el utensilio; con F (su BasicInteraction
## «Recoger») el utensilio vuelve al cinturón o al inventario.
## La interacción va en la escena, así que Cogito la encuentra (su dueño es
## este objeto).

const GRUPO := "utensilio_suelto"
## Tamaño mínimo (m) de la caja de colisión, para piezas muy finas.
const LADO_MINIMO := 0.04

## El utensilio que lleva dentro.
var utensilio: Node3D


func _ready() -> void:
	super()
	add_to_group(GRUPO)


## Mete dentro `nuevo` (un UtensilioMano), con una caja de colisión de su
## tamaño, y lo deja en `donde` con velocidad `empuje`. Hay que llamarlo ya
## dentro del árbol.
func envolver(nuevo: Node3D, donde: Transform3D, empuje: Vector3) -> void:
	utensilio = nuevo
	name = "%sSuelto" % String(nuevo.get("id")).capitalize()
	display_name = "CINTURON_%s" % nuevo.get("id")
	var caja := caja_mallas(nuevo)
	var forma := BoxShape3D.new()
	forma.size = caja.size.max(Vector3.ONE * LADO_MINIMO)
	var colision := $Colision as CollisionShape3D
	colision.shape = forma
	colision.position = caja.get_center()
	global_transform = donde.orthonormalized()
	set("linear_velocity", empuje)
	if nuevo.get_parent():
		nuevo.reparent(self, false)
	else:
		add_child(nuevo)
	nuevo.transform = Transform3D.IDENTITY
	nuevo.visible = true


## Llamado por la BasicInteraction (F).
func interact(_player_interaction_component = null) -> void:
	if utensilio and is_instance_valid(utensilio):
		utensilio.recoger()


## Caja que envuelve todas las mallas de `nodo`, en sus coordenadas.
static func caja_mallas(nodo: Node3D) -> AABB:
	var caja := AABB()
	var primera := true
	for hijo in nodo.find_children("*", "MeshInstance3D", true, false):
		var mi := hijo as MeshInstance3D
		if mi.mesh == null:
			continue
		var trozo := _relativo(nodo, mi) * mi.mesh.get_aabb()
		caja = trozo if primera else caja.merge(trozo)
		primera = false
	if primera:
		caja = AABB(Vector3.ONE * -0.05, Vector3.ONE * 0.1)
	return caja


## Transformación de `hijo` en coordenadas de `raiz`.
static func _relativo(raiz: Node3D, hijo: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var n: Node = hijo
	while n != null and n != raiz:
		if n is Node3D:
			t = (n as Node3D).transform * t
		n = n.get_parent()
	return t
