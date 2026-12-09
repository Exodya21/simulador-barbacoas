class_name HudPedidos
extends CanvasLayer
## Comandas del asado, arriba a la izquierda: qué ha pedido cada invitado
## sentado y, debajo, una barra con el tiempo que le queda que va bajando
## (y pasa de verde a rojo). Lo crea Asado.

const C_PAPEL := Paleta.MANTEL
const C_TINTA := Color("3b2a1e")
## Tamaño de la barra de tiempo de cada comanda (píxeles).
const BARRA := Vector2(260, 10)

var asado: Asado
var _panel: PanelContainer
var _lista: VBoxContainer
## Invitado → su relleno de la barra, para bajarlo cada fotograma.
var _barras := {}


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


func _process(_delta: float) -> void:
	for inv in _barras.keys():
		if not is_instance_valid(inv) or inv.fase != Invitado.Fase.ESPERANDO:
			actualizar()
			return
		poner_barra(_barras[inv], inv)


## Vuelve a escribir las comandas (cuando alguien se sienta o ya está atendido).
func actualizar() -> void:
	if asado == null:
		return
	var esperan := asado.esperando()
	_panel.visible = not esperan.is_empty()
	_barras.clear()
	for hijo in _lista.get_children():
		_lista.remove_child(hijo)
		hijo.queue_free()
	if esperan.is_empty():
		return
	_lista.add_child(_linea(tr("ASADO_comandas"), 20, C_TINTA))
	for inv in esperan:
		_lista.add_child(_linea("• " + inv.pedido.texto(), 18, C_TINTA))
		var fondo := ColorRect.new()
		fondo.color = Invitado.C_BARRA_FONDO
		fondo.custom_minimum_size = BARRA
		var relleno := ColorRect.new()
		relleno.size = BARRA
		fondo.add_child(relleno)
		_lista.add_child(fondo)
		_barras[inv] = relleno
		poner_barra(relleno, inv)
	# El panel se encoge al quitar líneas.
	_panel.reset_size()


## Ancho y color del relleno según el tiempo que le queda a `inv`.
func poner_barra(relleno: ColorRect, inv: Invitado) -> void:
	var p := clampf(inv.paciencia / inv.paciencia_total, 0.0, 1.0) if inv.paciencia_total > 0.0 else 0.0
	relleno.size = Vector2(BARRA.x * p, BARRA.y)
	relleno.color = Invitado.C_PACIENCIA_MAL.lerp(Invitado.C_PACIENCIA_BIEN, p)


## Las líneas que hay escritas (para las pruebas).
func lineas() -> PackedStringArray:
	var textos := PackedStringArray()
	for hijo in _lista.get_children():
		if hijo is Label:
			textos.append(hijo.text)
	return textos


## Lo que queda de la barra de `inv`, de 0 a 1 (para las pruebas; -1 si no tiene).
func barra(inv: Invitado) -> float:
	if not _barras.has(inv):
		return -1.0
	return _barras[inv].size.x / BARRA.x


func _linea(texto: String, tam: int, color: Color) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	return l
