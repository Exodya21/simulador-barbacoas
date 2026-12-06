class_name Sonidos
extends RefCounted
## Ayudantes para poner sonidos en el mundo. Los sonidos son propios
## (arte/sonidos/*.wav, generados con herramientas/sonidos.py) y van por el bus SFX.
##   Sonidos.reproducir(&"corte", lomo.global_position)   un golpe suelto
##   var p := Sonidos.bucle(self, &"brasas")              uno continuo (se para y
##                                                         se arranca con playing)

const RUTA := "res://arte/sonidos/%s.wav"
const BUS := &"SFX"

static var _cache := {}


## El sonido con ese nombre, o null si no existe.
static func cargar(nombre: StringName) -> AudioStream:
	if not _cache.has(nombre):
		var ruta := RUTA % nombre
		_cache[nombre] = load(ruta) if ResourceLoader.exists(ruta) else null
		if _cache[nombre] == null:
			push_warning("Sonidos: no existe %s" % ruta)
	return _cache[nombre]


## Suena una vez en `posicion` (global) y se borra al acabar. Cada vez cambia
## un poco el tono para que no suene repetido. Devuelve el reproductor.
static func reproducir(nombre: StringName, posicion: Vector3, volumen_db := 0.0, variacion_tono := 0.08) -> AudioStreamPlayer3D:
	var arbol := Engine.get_main_loop() as SceneTree
	var stream := cargar(nombre)
	if arbol == null or arbol.root == null or stream == null:
		return null
	var p := _nuevo(nombre, stream, volumen_db)
	p.pitch_scale = 1.0 + randf_range(-variacion_tono, variacion_tono)
	arbol.root.add_child(p)
	p.global_position = posicion
	p.play()
	# Se borra al acabar (con un temporizador: `finished` no llega si no hay
	# salida de audio, p. ej. en las pruebas headless).
	var dura := stream.get_length() / p.pitch_scale + 0.2
	arbol.create_timer(dura).timeout.connect(func() -> void:
		if is_instance_valid(p):
			p.queue_free())
	return p


## Reproductor en bucle colgado de `padre`, parado. Se enciende con
## `playing = true` (o `poner_bucle`) y su volumen se cambia a mano.
static func bucle(padre: Node3D, nombre: StringName, volumen_db := 0.0) -> AudioStreamPlayer3D:
	var stream := cargar(nombre)
	var p := _nuevo(nombre, stream, volumen_db)
	padre.add_child(p)
	return p


## Enciende o apaga un bucle con un volumen de 0 a 1 (0 = parado).
static func poner_bucle(p: AudioStreamPlayer3D, intensidad: float, volumen_max_db := 0.0) -> void:
	if p == null or p.stream == null:
		return
	if intensidad <= 0.01:
		if p.playing:
			p.stop()
		return
	p.volume_db = volumen_max_db + linear_to_db(clampf(intensidad, 0.0, 1.0))
	if not p.playing:
		p.play(randf() * p.stream.get_length())


static func _nuevo(nombre: StringName, stream: AudioStream, volumen_db: float) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.name = "Sonido_%s" % nombre
	p.stream = stream
	p.bus = BUS
	p.volume_db = volumen_db
	p.unit_size = 3.0
	p.max_distance = 25.0
	return p
