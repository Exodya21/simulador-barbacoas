class_name HudPedidos
extends CanvasLayer
## Comandas del asado, arriba a la izquierda: qué ha pedido cada invitado
## sentado y cuánta paciencia le queda (verde → rojo). Lo crea Asado.

const C_PAPEL := Paleta.MANTEL
const C_TINTA := Color("3b2a1e")

var asado: Asado
var _panel: PanelContainer
var _lista: VBoxContainer
var _tiempo := 0.0


func _init(p_asado: Asado = null) -> void:
	asado = p_asado
	name = "HudPedidos"


func _ready() -> void:
	layer = 5
	_panel = PanelContainer.new()
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(C_PAPEL, 0.92)
	estilo.border_color = Paleta.MADERA
	estilo.set_border_width_all(3)
	estilo.set_corner_radius_all(6)
	estilo.set_content_margin_all(10)
	_panel.add_theme_stylebox_override("panel", estilo)
	_panel.position = Vector2(32, 24)
	_panel.visible = false
	add_child(_panel)
	_lista = VBoxContainer.new()
	_lista.add_theme_constant_override("separation", 4)
	_panel.add_child(_lista)
	if asado:
		asado.comandas_cambiadas.connect(actualizar)


func _process(delta: float) -> void:
	_tiempo += delta
	if _tiempo >= 0.5:
		_tiempo = 0.0
		actualizar()


## Vuelve a escribir las comandas.
func actualizar() -> void:
	if asado == null:
		return
	var esperan := asado.esperando()
	_panel.visible = not esperan.is_empty()
	for hijo in _lista.get_children():
		_lista.remove_child(hijo)
		hijo.queue_free()
	if esperan.is_empty():
		return
	_lista.add_child(_linea(tr("ASADO_comandas"), 20, C_TINTA))
	for inv in esperan:
		var p := inv.paciencia / inv.paciencia_total if inv.paciencia_total > 0.0 else 0.0
		var color := Invitado.C_PACIENCIA_MAL.lerp(Invitado.C_PACIENCIA_BIEN, p).darkened(0.25)
		_lista.add_child(_linea("• %s  (%d %%)" % [inv.pedido.texto(), roundi(p * 100.0)], 18, color))
	# El panel se encoge al quitar líneas.
	_panel.reset_size()


## Las líneas que hay escritas (para las pruebas).
func lineas() -> PackedStringArray:
	var textos := PackedStringArray()
	for hijo in _lista.get_children():
		if hijo is Label:
			textos.append(hijo.text)
	return textos


func _linea(texto: String, tam: int, color: Color) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	return l
