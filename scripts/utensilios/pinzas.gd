class_name Pinzas
extends UtensilioMano
## Pinzas de barbacoa en la mano del jugador.
##
## - Apuntas a una comida y **mantienes el clic izquierdo**: las pinzas la
##   cogen y la aprietan mientras sigas apretando. Mientras la llevas, flota
##   sobre el punto al que apuntas (parrilla, mesa…). **Al soltar el clic** la
##   dejas justo ahí.
## - Con la comida cogida, **un clic derecho** abre el minijuego de dar la
##   vuelta: una línea sube y baja por una barra. **Al soltar el clic
##   izquierdo** se para la línea, la comida salta dando un par de vueltas y
##   cae según el resultado:
##   - PERFECTO: cae dada la vuelta, en su sitio.
##   - BIEN: se escurre; cae del lado bueno o no (más probable cuanto más
##     cerca del perfecto).
##   - MAL: sale despedida y cae al suelo.
## - Soltando la comida encima de la bandeja (BandejaMano) se queda en ella;
##   cogiéndola con las pinzas se quita de la bandeja.
## Van en el cinturón (UtensilioMano): solo funcionan cuando están en la mano.
## No hacen nada si no pueden usarse (UtensilioMano.puede_usarse: inventario
## abierto o algo cogido con E, porque Cogito usa el clic para lanzarlo). Al guardarlas sueltan lo que llevaran.

## Evento de juego, para el sonido y la puntuación (aún nadie lo escucha):
## al coger y al soltar una pieza.
signal cogido(cuerpo: RigidBody3D)
signal soltado(cuerpo: RigidBody3D)
## Al acabar la animación de dar la vuelta (la comida ya está suelta).
signal vuelta_terminada(cuerpo: RigidBody3D, resultado: MinijuegoVuelta.Resultado, dada_la_vuelta: bool)

const GRUPO := "pinzas"
## Capas de física (Cogito): 1 entorno, 2 objetos con los que se interactúa.
const CAPA_ENTORNO := Capas.ENTORNO
const CAPA_INTERACTUABLES := Capas.INTERACTUABLES
## La bandeja de la mano izquierda y lo que lleva.
const CAPA_BANDEJA := Capas.BANDEJA_MANO
const GRUPO_COMIDA := "comida"
## Distancia horizontal (m) para considerar que una pieza está apilada sobre otra.
const RADIO_PILA := 0.1

## Distancia máxima (m) desde la cámara para coger y para colocar.
@export var alcance := 1.8
## Altura (m) del centro de la comida sobre la superficie a la que apuntas.
@export var altura_sobre_superficie := 0.03
## Rapidez con la que la pieza cogida sigue al punto de colocación (1/s).
@export var seguimiento := 18.0
## Ángulo (grados) de cada brazo abierto y cerrado.
@export var apertura_abierta := 7.0
@export var apertura_cerrada := 0.7
## Velocidad (m/s) con la que sale despedida la comida al fallar el minijuego.
@export var impulso_fallo := 2.6

@export_group("Animación de dar la vuelta")
@export var duracion_vuelta := 0.65
@export var altura_vuelta := 0.22

var sostenido: RigidBody3D
var minijuego: MinijuegoVuelta
var rng := RandomNumberGenerator.new()
## Animación de dar la vuelta (VueltaEnElAire), con los valores de arriba.
var vuelta: VueltaEnElAire
## Cuerpos que están dando la vuelta en el aire (animación en curso).
var en_el_aire: Array[RigidBody3D] = []


@onready var _punta: Marker3D = $Punta
@onready var _brazo_arriba: Node3D = $Modelo/Pinzas/BrazoArriba
@onready var _brazo_abajo: Node3D = $Modelo/Pinzas/BrazoAbajo
@onready var _barra: BarraMinijuego = $Interfaz/BarraMinijuego


func _ready() -> void:
	if id == &"":
		id = &"pinzas"
	add_to_group(GRUPO)
	rng.randomize()
	vuelta = VueltaEnElAire.new(rng)
	vuelta.duracion = duracion_vuelta
	vuelta.altura = altura_vuelta
	vuelta.impulso_fallo = impulso_fallo
	_poner_apertura(apertura_abierta)
	super()


func al_cambiar_mano(en_mano: bool) -> void:
	if not en_mano and sostenido:
		soltar()


func _physics_process(delta: float) -> void:
	if sostenido and not is_instance_valid(sostenido):
		sostenido = null
		_cerrar_minijuego()
		_poner_apertura(apertura_abierta)
	if not activo:
		return
	if puede_usarse():
		_leer_controles()
	if minijuego:
		minijuego.avanzar(delta)
	if sostenido:
		var mezcla := 1.0 - exp(-seguimiento * delta)
		sostenido.global_position = sostenido.global_position.lerp(punto_de_colocacion(), mezcla)


func _leer_controles() -> void:
	var apretando := Input.is_action_pressed("action_primary")
	if Input.is_action_just_pressed("action_primary") and sostenido == null:
		intentar_coger()
	if sostenido and Input.is_action_just_pressed("action_secondary") and minijuego == null:
		abrir_minijuego()
	if sostenido and not apretando:
		if minijuego:
			terminar_minijuego()
		else:
			soltar()


## Alimento (cuerpo con cocción) bajo la mira, o null.
func alimento_apuntado() -> RigidBody3D:
	var golpe := rayo_mira(alcance, CAPA_INTERACTUABLES | CAPA_BANDEJA)
	var cuerpo := golpe.get("collider") as RigidBody3D
	if cuerpo and cuerpo.has_node("Coccion") and not cuerpo in en_el_aire:
		return cuerpo
	return null


## Dónde quedaría la comida cogida: sobre la superficie a la que apuntas
## (dentro del alcance) o, si no apuntas a nada, en la punta de las pinzas.
func punto_de_colocacion() -> Vector3:
	var excluir: Array[RID] = []
	if sostenido:
		excluir.append(sostenido.get_rid())
		# Lo que va apilado encima no cuenta como suelo: si no, la pieza de
		# abajo intentaría subir a través de la de arriba.
		for encima in apiladas_encima(sostenido):
			excluir.append(encima.get_rid())
	var golpe := rayo_mira(alcance, CAPA_ENTORNO | CAPA_INTERACTUABLES | CAPA_BANDEJA, excluir)
	if not golpe.is_empty():
		return golpe.position + Vector3.UP * altura_sobre_superficie
	return _punta.global_position


## Piezas de comida apoyadas encima de `cuerpo` (en su vertical y más arriba).
func apiladas_encima(cuerpo: RigidBody3D) -> Array[RigidBody3D]:
	var resultado: Array[RigidBody3D] = []
	for nodo in get_tree().get_nodes_in_group(GRUPO_COMIDA):
		var otro := nodo as RigidBody3D
		if otro == null or otro == cuerpo:
			continue
		var d := otro.global_position - cuerpo.global_position
		if Vector2(d.x, d.z).length() < RADIO_PILA and d.y > -0.005:
			resultado.append(otro)
	return resultado


func intentar_coger() -> bool:
	var objetivo := alimento_apuntado()
	if objetivo == null:
		return false
	coger(objetivo)
	return true


func coger(cuerpo: RigidBody3D) -> void:
	if sostenido:
		soltar()
	var bandeja := BandejaMano.bandeja_de(cuerpo)
	if bandeja:
		bandeja.quitar(cuerpo)
	sostenido = cuerpo
	_congelar(cuerpo)
	_poner_apertura(apertura_cerrada)
	cogido.emit(cuerpo)


## Suelta la comida donde apuntas (o en `donde`, si se da), tal cual, sin
## dar la vuelta.
func soltar(donde := Vector3.INF) -> RigidBody3D:
	var cuerpo := sostenido
	if cuerpo == null or not is_instance_valid(cuerpo):
		sostenido = null
		return null
	var punto := donde if donde.is_finite() else punto_de_colocacion()
	cuerpo.global_position = punto
	sostenido = null
	_cerrar_minijuego()
	_poner_apertura(apertura_abierta)
	# Encima de una bandeja: se queda sujeta en ella.
	var bandeja := BandejaMano.bandeja_en(get_tree(), punto)
	if bandeja == null or not bandeja.recibir(cuerpo, punto):
		_liberar(cuerpo)
	soltado.emit(cuerpo)
	return cuerpo


func abrir_minijuego() -> void:
	if sostenido == null:
		return
	minijuego = MinijuegoVuelta.new(rng)
	if _barra:
		_barra.abrir(minijuego)


## Para la línea donde esté, lanza la animación de dar la vuelta y devuelve
## el resultado. La comida queda suelta al acabar la animación
## (señal vuelta_terminada).
func terminar_minijuego() -> MinijuegoVuelta.Resultado:
	var juego := minijuego
	var resultado := juego.resultado()
	var cuerpo := sostenido
	if cuerpo == null or not is_instance_valid(cuerpo):
		_cerrar_minijuego()
		return resultado
	var dada_la_vuelta := false
	match resultado:
		MinijuegoVuelta.Resultado.PERFECTO:
			dada_la_vuelta = true
		MinijuegoVuelta.Resultado.BIEN:
			dada_la_vuelta = juego.sale_dada_la_vuelta()
	cuerpo.global_position = punto_de_colocacion()
	sostenido = null
	_cerrar_minijuego()
	_poner_apertura(apertura_abierta)
	if _barra:
		_barra.mostrar_resultado_de(resultado, dada_la_vuelta)
	_animar_vuelta(cuerpo, resultado, dada_la_vuelta)
	return resultado


## Salto con un par de vueltas en el aire (VueltaEnElAire); mientras dura,
## la pieza no se puede coger. La comida queda suelta al acabar.
func _animar_vuelta(cuerpo: RigidBody3D, resultado: MinijuegoVuelta.Resultado, dada_la_vuelta: bool) -> void:
	en_el_aire.append(cuerpo)
	await vuelta.animar(self, cuerpo, resultado, dada_la_vuelta, _camara_actual())
	en_el_aire.erase(cuerpo)
	if is_instance_valid(cuerpo):
		vuelta_terminada.emit(cuerpo, resultado, dada_la_vuelta)


## Mientras se lleva o vuela, la comida no tiene física propia (la mueven las
## pinzas), pero sigue chocando: empuja a la comida que toca en vez de
## atravesarla. Con el jugador no choca nunca (capas distintas).
func _congelar(cuerpo: RigidBody3D) -> void:
	cuerpo.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	cuerpo.freeze = true


## Devuelve la física, sin velocidad (no sale disparada).
func _liberar(cuerpo: RigidBody3D) -> void:
	VueltaEnElAire.liberar(cuerpo)


func _cerrar_minijuego() -> void:
	minijuego = null
	if _barra:
		_barra.cerrar()


func _poner_apertura(grados: float) -> void:
	if _brazo_arriba == null or _brazo_abajo == null:
		return
	var radianes := deg_to_rad(grados)
	var tween := create_tween().set_parallel()
	tween.tween_property(_brazo_arriba, "rotation:x", radianes, 0.08)
	tween.tween_property(_brazo_abajo, "rotation:x", -radianes, 0.08)

