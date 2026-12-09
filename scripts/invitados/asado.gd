class_name Asado
extends Node3D
## El asado con invitados (modo carrera): cuando la parrilla tiene brasas,
## llegan INVITADOS invitados uno tras otro por el camino, se ponen en la mesa
## y piden (Pedido). Cada uno da nota al comer y paga (va a la Herencia).
## Cuando están todos atendidos, sale el resumen (nota media y lo cobrado) y,
## al rato, si sigue habiendo brasas, empieza otro asado.
##
## Los platos se ponen en la mesa del patio (PlanoEstancia.MESA), en la mitad
## que sigue en pie aunque la mesa esté en ruinas, al borde del lado del
## quincho (de donde viene el jugador con la comida) para llegar con las
## pinzas; los invitados se ponen de ese mismo lado.

## Invitados por asado.
const INVITADOS := 3
## Brasas (0–1) que tiene que tener alguna celda para que lleguen los invitados.
const BRASAS_PARA_EMPEZAR := 0.4
## Sitios en la mesa, relativos a PlanoEstancia.MESA: x a lo largo de la mesa.
const SITIOS_X: Array[float] = [-5.14, -3.43, -1.71]
## El plato, a este lado de la mesa (z) y a esta altura (y).
const PLATO := Vector2(-0.42, 0.815)
## Donde se pone el invitado (z, del mismo lado que el plato).
const DE_PIE_Z := -1.6
## Camino desde la tranquera hasta la mesa (sin pasar por el aljibe), rodeándola
## por el oeste hasta el lado del quincho.
const CAMINO: Array[Vector3] = [Vector3(0, 0, 30), Vector3(0, 0, 16), Vector3(4, 0, 2), Vector3(12, 0, -5.6)]
const C_PLATO := Color("f4f1ea")

## Avisa al HUD de lo que pasa ("Llegan los invitados", el resumen…).
signal aviso(texto: String)
## Cambia la lista de comandas (alguien pide o ya está atendido).
signal comandas_cambiadas
## Fin de un asado: nota media (0–5) y pesos cobrados.
signal terminado(nota_media: float, cobrado: int)

@export var rejilla: RejillaCalor
## Lo que pueden pedir. El filete no está hasta que se pueda comprar otro lomo.
@export var menu: Array[TipoAlimento] = [
	preload("res://datos/alimentos/hamburguesa.tres"),
	preload("res://datos/alimentos/chorizo.tres"),
	preload("res://datos/alimentos/pollo.tres"),
	preload("res://datos/alimentos/maiz.tres"),
	preload("res://datos/alimentos/pimiento.tres"),
]
## Segundos entre un invitado y el siguiente.
@export var entre_invitados := 25.0
## Paciencia (s) de cada invitado desde que se sienta.
@export var paciencia := 300.0
## Segundos desde el resumen hasta el siguiente asado.
@export var descanso := 60.0
## Si es false, solo empieza llamando a empezar() (para las pruebas).
@export var automatico := true

var en_marcha := false
var invitados: Array[Invitado] = []
var platos: Array[Area3D] = []
## Notas y pagos de los atendidos en este asado.
var notas: Array[int] = []
var cobrado := 0
var rng := RandomNumberGenerator.new()

var _espera := 0.0
var _por_llegar := 0
var _hasta_siguiente := 0.0


func _ready() -> void:
	rng.randomize()
	for i in SITIOS_X.size():
		platos.append(_poner_plato(i))
	if not Engine.is_editor_hint():
		var hud := HudPedidos.new(self)
		add_child(hud)


func _poner_plato(i: int) -> Area3D:
	var p := Node3D.new()
	p.name = "Plato%d" % (i + 1)
	add_child(p)
	p.global_position = PlanoEstancia.MESA + Vector3(SITIOS_X[i], PLATO.y, PLATO.x)
	Geo.cilindro(p, 0.17, 0.19, 0.02, Vector3.ZERO, C_PLATO, 12, Vector3.ZERO, false)
	var zona := Area3D.new()
	zona.name = "Zona"
	zona.collision_layer = 0
	zona.collision_mask = Capas.ENTORNO | Capas.INTERACTUABLES
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(0.36, 0.2, 0.36)
	forma.shape = caja
	forma.position.y = 0.06
	zona.add_child(forma)
	p.add_child(zona)
	return zona


func _physics_process(delta: float) -> void:
	if not en_marcha:
		if automatico:
			_hasta_siguiente -= delta
			if _hasta_siguiente <= 0.0 and hay_brasas():
				empezar()
		return
	if _por_llegar > 0:
		_espera -= delta
		if _espera <= 0.0:
			_llega_uno()
			_espera = entre_invitados


## True si alguna zona de la parrilla ya está en brasas.
func hay_brasas() -> bool:
	if rejilla == null:
		return false
	for b in rejilla.brasas:
		if b >= BRASAS_PARA_EMPEZAR:
			return true
	return false


## Empieza un asado: los invitados van llegando.
func empezar() -> void:
	if en_marcha:
		return
	en_marcha = true
	notas.clear()
	cobrado = 0
	invitados.clear()
	_por_llegar = mini(INVITADOS, SITIOS_X.size())
	_espera = 0.0
	_avisar(tr("ASADO_llegan"))
	comandas_cambiadas.emit()


func _llega_uno() -> Invitado:
	var i := invitados.size()
	_por_llegar -= 1
	var inv := Invitado.new()
	inv.name = "Invitado%d" % (i + 1)
	inv.pedido = Pedido.al_azar(menu, rng)
	inv.paciencia_total = paciencia
	inv.plato = platos[i]
	var sitio := PlanoEstancia.MESA + Vector3(SITIOS_X[i], 0, DE_PIE_Z)
	inv.camino = PackedVector3Array(CAMINO + [Vector3(sitio.x, 0, sitio.z - 1.0), sitio])
	inv.mirar_a = PlanoEstancia.MESA + Vector3(SITIOS_X[i], 0, 0)
	inv.atendido.connect(_al_atender)
	inv.sentado.connect(func(_i: Invitado) -> void: comandas_cambiadas.emit())
	invitados.append(inv)
	add_child(inv)
	return inv


## Hace llegar al siguiente invitado ya (para las pruebas).
func traer_siguiente() -> Invitado:
	if _por_llegar <= 0:
		return null
	_espera = entre_invitados
	return _llega_uno()


func _al_atender(inv: Invitado, nota: int, pago: int) -> void:
	notas.append(nota)
	cobrado += pago
	var h := Globales.herencia()
	if pago > 0 and h:
		h.ganar(pago, "%s · %s" % [tr("INVITADO_nota") % nota, inv.pedido.texto()])
	elif nota == 0:
		_avisar(tr("ASADO_se_fue") % inv.pedido.texto())
	comandas_cambiadas.emit()
	if notas.size() >= INVITADOS:
		_terminar()


func _terminar() -> void:
	en_marcha = false
	var media := nota_media()
	_avisar(tr("ASADO_resumen") % [media, EstadoHerencia.formatear(cobrado)])
	terminado.emit(media, cobrado)
	_hasta_siguiente = descanso


## Avisa por su señal y en el HUD de la estancia (el aviso de la Herencia).
func _avisar(texto: String) -> void:
	aviso.emit(texto)
	var h := Globales.herencia()
	if h:
		h.aviso.emit(texto)


func nota_media() -> float:
	if notas.is_empty():
		return 0.0
	var suma := 0
	for n in notas:
		suma += n
	return float(suma) / notas.size()


## Los que esperan su comida ahora mismo.
func esperando() -> Array[Invitado]:
	var lista: Array[Invitado] = []
	for inv in invitados:
		if is_instance_valid(inv) and inv.fase == Invitado.Fase.ESPERANDO:
			lista.append(inv)
	return lista
