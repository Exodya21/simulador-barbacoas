class_name InventarioHud
extends CanvasLayer
## Pantalla del inventario: se abre y se cierra con **Tab** (la acción
## `inventory`, la misma que usaba el inventario de Cogito, que ya no se abre).
##
## Arriba están los huecos del inventario y abajo los 4 del cinturón. Con el
## ratón se arrastra un utensilio de un hueco a otro (HuecoInventario) y se
## cambian. Mientras está abierta, el jugador no se mueve ni mira (se toma la
## entrada del InputRouter de Cogito), el ratón se ve y los utensilios no
## responden. Esc también la cierra.

const COLUMNAS := 4
const COLOR_VELO := Color(0.0, 0.0, 0.0, 0.45)
const COLOR_PANEL := Color(0.17, 0.165, 0.18, 0.92)  # Paleta: Carbón
const COLOR_TEXTO := Color(0.95, 0.93, 0.89)

var abierto := false
var huecos_inventario: Array[HuecoInventario] = []
var huecos_cinturon: Array[HuecoInventario] = []
var _raiz: Control
var _titulos: Array[Label] = []
var _ayuda: Label


func _ready() -> void:
	layer = 6
	_construir()
	_raiz.visible = false
	var cinturon := get_node_or_null("/root/Cinturon")
	if cinturon:
		cinturon.cambiado.connect(func(_i: int) -> void: actualizar())
	actualizar()


func _input(evento: InputEvent) -> void:
	if evento.is_action_pressed("inventory"):
		alternar()
		get_viewport().set_input_as_handled()
	elif abierto and (evento.is_action_pressed("menu") or evento.is_action_pressed("ui_cancel")):
		cerrar()
		get_viewport().set_input_as_handled()


func alternar() -> void:
	if abierto:
		cerrar()
	else:
		abrir()


func abrir() -> void:
	if abierto:
		return
	abierto = true
	_raiz.visible = true
	actualizar()
	_poner_abierto(true)
	var router := get_node_or_null("/root/InputRouter")
	if router:
		router.push(_entrada_bloqueada)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func cerrar() -> void:
	if not abierto:
		return
	abierto = false
	_raiz.visible = false
	_poner_abierto(false)
	var router := get_node_or_null("/root/InputRouter")
	if router:
		router.remove(_entrada_bloqueada)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Mientras el inventario está abierto, la entrada del juego viene aquí (y
## no al jugador): no se hace nada con ella.
func _entrada_bloqueada(_evento: InputEvent) -> void:
	pass


func _poner_abierto(valor: bool) -> void:
	var cinturon := get_node_or_null("/root/Cinturon")
	if cinturon:
		cinturon.inventario_abierto = valor


func actualizar() -> void:
	for h in huecos_inventario:
		h.actualizar()
	for h in huecos_cinturon:
		h.actualizar()
	if _titulos.size() == 2:
		_titulos[0].text = tr("INVENTARIO_titulo")
		_titulos[1].text = tr("INVENTARIO_cinturon")
		_ayuda.text = tr("INVENTARIO_ayuda")


func _construir() -> void:
	_raiz = Control.new()
	_raiz.name = "Inventario"
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_raiz)
	var velo := ColorRect.new()
	velo.color = COLOR_VELO
	velo.set_anchors_preset(Control.PRESET_FULL_RECT)
	velo.mouse_filter = Control.MOUSE_FILTER_STOP
	_raiz.add_child(velo)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(centro)
	var panel := PanelContainer.new()
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = COLOR_PANEL
	estilo.set_corner_radius_all(10)
	estilo.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", estilo)
	centro.add_child(panel)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 12)
	panel.add_child(columna)
	columna.add_child(_titulo())
	var rejilla := GridContainer.new()
	rejilla.columns = COLUMNAS
	rejilla.add_theme_constant_override("h_separation", 10)
	rejilla.add_theme_constant_override("v_separation", 10)
	columna.add_child(rejilla)
	var cinturon := get_node_or_null("/root/Cinturon")
	var n_inventario: int = cinturon.HUECOS_INVENTARIO if cinturon else 12
	var n_cinturon: int = cinturon.HUECOS if cinturon else 4
	for i in n_inventario:
		var h := HuecoInventario.new(&"inventario", i)
		rejilla.add_child(h)
		huecos_inventario.append(h)
	columna.add_child(HSeparator.new())
	columna.add_child(_titulo())
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 10)
	columna.add_child(fila)
	for i in n_cinturon:
		var h := HuecoInventario.new(&"cinturon", i)
		fila.add_child(h)
		huecos_cinturon.append(h)
	_ayuda = Label.new()
	_ayuda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ayuda.add_theme_font_size_override("font_size", 16)
	_ayuda.add_theme_color_override("font_color", HuecoInventario.COLOR_BORDE)
	columna.add_child(_ayuda)


func _titulo() -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", 22)
	l.add_theme_color_override("font_color", COLOR_TEXTO)
	_titulos.append(l)
	return l


func _notification(que: int) -> void:
	if que == NOTIFICATION_TRANSLATION_CHANGED and _titulos.size() == 2:
		actualizar()
