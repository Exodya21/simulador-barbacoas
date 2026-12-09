class_name Invitado
extends AnimatableBody3D
## Un invitado al asado. Lo crea Asado, que le da el pedido, el camino hasta
## su sitio en la mesa y su plato.
##
## 1. **Llega** andando por el camino hasta su sitio.
## 2. **Espera** con el pedido encima de la cabeza y una barra de paciencia
##    (verde → roja). La comida que se deja en su plato (soltada, no cogida
##    con las pinzas) la mira al rato: si es lo que pidió, se la come y le da
##    nota (Pedido.evaluar); si no, avisa y la deja ahí.
## 3. **Come** un momento y se va por donde vino.
## Si se le acaba la paciencia, se va enfadado sin comer (nota 0).
## Es low-poly y sin animaciones: cajas y una bola, con un balanceo al andar.

enum Fase { LLEGANDO, ESPERANDO, COMIENDO, YENDOSE, IDO }

## Metros por segundo al andar.
const VELOCIDAD := 1.6
## Segundos que tiene que estar la comida quieta en el plato para que la mire.
const ESPERA_PLATO := 0.8
## Segundos que tarda en comer antes de irse.
const TIEMPO_COMER := 4.0
## Ancho de la barra de paciencia (m).
const ANCHO_BARRA := 0.5
const C_PACIENCIA_BIEN := Color("5cb85c")
const C_PACIENCIA_MAL := Color("d9534f")
const C_BARRA_FONDO := Color("2b2a2e")
const C_PIEL := [Color("e8b894"), Color("c68a62"), Color("8d5a3c")]
const C_CAMISA := [Color("3f7a4c"), Color("b3472f"), Color("4a6fa5"), Color("d4a93c"), Color("8e6bb8")]
const C_PANTALON := Color("3b3a40")

## Evento de juego (sonido): se come lo que le han servido.
signal servido(comida: RigidBody3D, nota: int, pago: int)
## Ya está atendido: comido (nota 1–5) o enfadado (nota 0). Para Asado.
signal atendido(invitado: Invitado, nota: int, pago: int)
## Ha llegado a su sitio y ya pide.
signal sentado(invitado: Invitado)

var pedido: Pedido
## Segundos de paciencia al sentarse y los que le quedan.
var paciencia_total := 300.0
var paciencia := 300.0
var fase := Fase.LLEGANDO
## Nota que ha dado (0 si se fue enfadado o aún no ha comido).
var nota := 0
## Puntos por los que pasa al llegar (el último es su sitio); al irse, al revés.
var camino := PackedVector3Array()
## Hacia dónde mira sentado (punto en el mundo).
var mirar_a := Vector3.ZERO
## Area3D del plato donde se le deja la comida.
var plato: Area3D

var _tramo := 0
var _paso := 0.0
var _en_plato := {}
var _comida: RigidBody3D
var _tiempo_comer := 0.0
var _cuerpo: Node3D
var _bocadillo: Label3D
var _aviso: Label3D
var _barra: Node3D
var _relleno: MeshInstance3D
var _mat_relleno: StandardMaterial3D


func _ready() -> void:
	collision_layer = Capas.NPC
	collision_mask = 0
	sync_to_physics = false
	var forma := CollisionShape3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.radius = 0.25
	capsula.height = 1.75
	forma.shape = capsula
	forma.position.y = 0.875
	add_child(forma)
	_construir()
	if not camino.is_empty():
		global_position = camino[0]


func _construir() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(name)
	_cuerpo = Node3D.new()
	_cuerpo.name = "Cuerpo"
	add_child(_cuerpo)
	var piel: Color = C_PIEL[rng.randi() % C_PIEL.size()]
	var camisa: Color = C_CAMISA[rng.randi() % C_CAMISA.size()]
	for lado in [-0.1, 0.1]:
		Geo.caja(_cuerpo, Vector3(0.14, 0.8, 0.16), Vector3(lado, 0.4, 0), C_PANTALON, Vector3.ZERO, false)
		Geo.caja(_cuerpo, Vector3(0.1, 0.6, 0.12), Vector3(lado * 2.6, 1.15, 0), camisa, Vector3(0, 0, lado * 40.0), false)
	Geo.caja(_cuerpo, Vector3(0.44, 0.62, 0.26), Vector3(0, 1.1, 0), camisa, Vector3.ZERO, false)
	Geo.bola(_cuerpo, 0.15, Vector3(0, 1.58, 0), piel, Vector3.ONE, 0.08, rng.randi(), 7)
	if rng.randf() < 0.5:
		# Boina o sombrero de paja.
		var sombrero := EstanciaPiezas.C_PAJA if rng.randf() < 0.5 else C_PANTALON
		Geo.cilindro(_cuerpo, 0.2, 0.15, 0.06, Vector3(0, 1.72, 0), sombrero, 8, Vector3.ZERO, false)

	_bocadillo = _etiqueta(2.2, 40)
	_bocadillo.visible = false
	_aviso = _etiqueta(2.6, 40)
	_aviso.modulate = EstanciaPiezas.C_LUZ
	_aviso.visible = false

	_barra = Node3D.new()
	_barra.name = "Paciencia"
	_barra.position.y = 1.98
	_barra.visible = false
	add_child(_barra)
	Geo.caja(_barra, Vector3(ANCHO_BARRA + 0.03, 0.07, 0.01), Vector3(0, 0, -0.006), C_BARRA_FONDO, Vector3.ZERO, false)
	_relleno = Geo.caja(_barra, Vector3(ANCHO_BARRA, 0.05, 0.01), Vector3.ZERO, C_PACIENCIA_BIEN, Vector3.ZERO, false)
	_mat_relleno = StandardMaterial3D.new()
	_mat_relleno.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_relleno.material_override = _mat_relleno


func _etiqueta(alto: float, tam: int) -> Label3D:
	var l := Label3D.new()
	l.position.y = alto
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.pixel_size = 0.0025
	l.font_size = tam
	l.outline_size = 12
	l.modulate = Paleta.MANTEL
	add_child(l)
	return l


func _physics_process(delta: float) -> void:
	match fase:
		Fase.LLEGANDO:
			if _andar(delta, camino):
				_sentarse()
		Fase.ESPERANDO:
			paciencia = maxf(paciencia - delta, 0.0)
			_mirar_plato(delta)
			if fase == Fase.ESPERANDO and paciencia <= 0.0:
				_irse_enfadado()
		Fase.COMIENDO:
			_tiempo_comer += delta
			if is_instance_valid(_comida):
				_comida.scale = Vector3.ONE * maxf(1.0 - _tiempo_comer / TIEMPO_COMER, 0.05)
			if _tiempo_comer >= TIEMPO_COMER:
				if is_instance_valid(_comida):
					_comida.queue_free()
				_irse()
		Fase.YENDOSE:
			var vuelta := camino.duplicate()
			vuelta.reverse()
			if _andar(delta, vuelta):
				fase = Fase.IDO
				queue_free()


func _process(_delta: float) -> void:
	if not _barra.visible:
		return
	var p := paciencia / paciencia_total if paciencia_total > 0.0 else 0.0
	_relleno.scale.x = maxf(p, 0.001)
	_relleno.position.x = -ANCHO_BARRA * (1.0 - p) * 0.5
	_mat_relleno.albedo_color = C_PACIENCIA_MAL.lerp(C_PACIENCIA_BIEN, p)
	var cam := get_viewport().get_camera_3d()
	if cam:
		_barra.global_basis = cam.global_basis


## Avanza por `puntos`. Devuelve true al llegar al último.
func _andar(delta: float, puntos: PackedVector3Array) -> bool:
	if _tramo >= puntos.size():
		return true
	var destino := puntos[_tramo]
	var hacia := destino - global_position
	hacia.y = 0.0
	var paso := VELOCIDAD * delta
	if hacia.length() <= paso:
		global_position = destino
		_tramo += 1
		if _tramo >= puntos.size():
			_cuerpo.position.y = 0.0
			return true
	else:
		global_position += hacia.normalized() * paso
		_mirar_hacia(global_position + hacia)
	_paso += delta * 9.0
	_cuerpo.position.y = absf(sin(_paso)) * 0.04
	return false


func _mirar_hacia(punto: Vector3) -> void:
	var plano := Vector3(punto.x, global_position.y, punto.z)
	if plano.distance_to(global_position) > 0.01:
		look_at(plano, Vector3.UP, true)


func _sentarse() -> void:
	fase = Fase.ESPERANDO
	_tramo = 0
	paciencia = paciencia_total
	_mirar_hacia(mirar_a)
	_bocadillo.text = pedido.texto(true)
	_bocadillo.visible = true
	_barra.visible = true
	sentado.emit(self)


## Mira la comida que hay en su plato.
func _mirar_plato(delta: float) -> void:
	if plato == null:
		return
	var dentro := {}
	for cuerpo in plato.get_overlapping_bodies():
		var comida := cuerpo as RigidBody3D
		if comida == null or comida.freeze or not comida.has_node("Coccion"):
			continue
		dentro[comida] = true
		_en_plato[comida] = _en_plato.get(comida, 0.0) + delta
		if _en_plato[comida] >= ESPERA_PLATO:
			_en_plato[comida] = -INF  # no volver a mirarla hasta que salga
			probar(comida)
			if fase != Fase.ESPERANDO:
				return
	for comida in _en_plato.keys():
		if not dentro.has(comida):
			_en_plato.erase(comida)


## Mira `comida`: si es lo que pidió, se la come y da nota. Devuelve el
## resultado de Pedido.evaluar().
func probar(comida: RigidBody3D) -> Dictionary:
	var r := pedido.evaluar(comida, paciencia / paciencia_total)
	if not r.aceptada:
		AvisoFlotante.mostrar(_aviso, tr(r.motivo), 2.0)
		return r
	nota = r.nota
	_comida = comida
	# Que no la vuelva a coger nadie mientras se la come.
	comida.freeze = true
	comida.collision_layer = 0
	fase = Fase.COMIENDO
	_tiempo_comer = 0.0
	_barra.visible = false
	_bocadillo.text = tr("INVITADO_nota") % nota
	servido.emit(comida, nota, r.pago)
	atendido.emit(self, nota, r.pago)
	return r


func _irse_enfadado() -> void:
	nota = 0
	_bocadillo.text = tr("INVITADO_me_voy")
	atendido.emit(self, 0, 0)
	_irse()


func _irse() -> void:
	fase = Fase.YENDOSE
	_tramo = 0
	_barra.visible = false
	await get_tree().create_timer(3.0).timeout
	if is_instance_valid(_bocadillo):
		_bocadillo.visible = false
