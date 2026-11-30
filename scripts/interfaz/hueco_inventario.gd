class_name HuecoInventario
extends PanelContainer
## Un hueco de la pantalla del inventario (InventarioHud): del cinturón o del
## inventario. Se arrastra con el ratón a otro hueco y se cambian los dos
## (Cinturon.intercambiar).

const TAM := Vector2(110, 62)
const COLOR_FONDO := Color(0.17, 0.165, 0.18, 0.9)    # Paleta: Carbón
const COLOR_BORDE := Color(0.604, 0.580, 0.549, 0.9)  # Paleta: Ceniza
const COLOR_MANO := Color(0.910, 0.467, 0.180, 1.0)   # Paleta: Brasa
const COLOR_ENCIMA := Color(0.961, 0.753, 0.290, 1.0) # Paleta: Llama

var zona: StringName
var indice := 0
var _nombre: Label
var _tecla: Label
var _encima := false


func _init(p_zona: StringName = &"", p_indice := 0) -> void:
	zona = p_zona
	indice = p_indice
	custom_minimum_size = TAM
	mouse_filter = Control.MOUSE_FILTER_STOP
	var caja := Control.new()
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(caja)
	_tecla = Label.new()
	_tecla.position = Vector2(6, 2)
	_tecla.add_theme_font_size_override("font_size", 18)
	_tecla.add_theme_color_override("font_color", COLOR_BORDE)
	_tecla.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja.add_child(_tecla)
	_nombre = Label.new()
	_nombre.set_anchors_preset(Control.PRESET_FULL_RECT)
	_nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_nombre.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_nombre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_nombre.add_theme_font_size_override("font_size", 18)
	_nombre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja.add_child(_nombre)
	mouse_entered.connect(_poner_encima.bind(true))
	mouse_exited.connect(_poner_encima.bind(false))


func _poner_encima(si: bool) -> void:
	_encima = si
	actualizar()


func _cinturon() -> Node:
	return get_node_or_null("/root/Cinturon")


func objeto() -> StringName:
	var c := _cinturon()
	return c.objeto_en(zona, indice) if c else &""


func actualizar() -> void:
	var c := _cinturon()
	var id := objeto()
	_nombre.text = tr("CINTURON_%s" % id) if id != &"" else ""
	_tecla.text = str(indice + 1) if zona == &"cinturon" else ""
	var en_mano: bool = c != null and zona == &"cinturon" and c.seleccionado == indice and id != &""
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = COLOR_FONDO
	estilo.border_color = COLOR_ENCIMA if _encima else (COLOR_MANO if en_mano else COLOR_BORDE)
	estilo.set_border_width_all(4 if (en_mano or _encima) else 1)
	estilo.set_corner_radius_all(6)
	add_theme_stylebox_override("panel", estilo)


func _get_drag_data(_posicion: Vector2) -> Variant:
	var id := objeto()
	if id == &"":
		return null
	var vista := Label.new()
	vista.text = tr("CINTURON_%s" % id)
	vista.add_theme_font_size_override("font_size", 20)
	vista.add_theme_color_override("font_color", COLOR_ENCIMA)
	vista.add_theme_constant_override("outline_size", 6)
	set_drag_preview(vista)
	return {"zona": zona, "indice": indice}


func _can_drop_data(_posicion: Vector2, datos: Variant) -> bool:
	return datos is Dictionary and datos.has("zona") and datos.has("indice")


func _drop_data(_posicion: Vector2, datos: Variant) -> void:
	var c := _cinturon()
	if c:
		c.intercambiar(datos.zona, datos.indice, zona, indice)
