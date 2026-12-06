class_name RejillaEfectos
extends Node3D
## Fuego vivo de una RejillaCalor (la simulación va aparte, en ella):
## - **Llamas bajas** entre las brasas encendidas, más cuanto más calor.
## - **Llamas altas** que pasan la rejilla donde se aviva con el abanico.
## - **Chispas** donde se aviva, y una ráfaga al volcar brasas (`chispas_en`).
## - **Humo** fino sobre las celdas calientes.
## - **Sonido** de brasas crepitando (solo crujidos), más fuerte cuanto más calor.
## Lo crea la propia RejillaCalor como hijo «Efectos» y lee sus datos.

const CADA := 0.25
## Copias máximas de cada celda en los puntos de salida (más copias = más llamas).
const COPIAS_MAX := 3

var rejilla: RejillaCalor
var llamas: CPUParticles3D
var llamas_avivadas: CPUParticles3D
var chispas: CPUParticles3D
var humo: CPUParticles3D
var sonido: AudioStreamPlayer3D
var _reloj := 0.0


func _init(p_rejilla: RejillaCalor = null) -> void:
	rejilla = p_rejilla
	name = "Efectos"


func _ready() -> void:
	if rejilla == null:
		rejilla = get_parent() as RejillaCalor
	var fondo := Vector3(0, -rejilla.altura, 0)
	llamas = EfectosFuego.llamas(60, rejilla.altura * 0.6)
	llamas.position = fondo
	add_child(llamas)
	llamas_avivadas = EfectosFuego.llamas(50, rejilla.altura * 1.6)
	llamas_avivadas.name = "LlamasAvivadas"
	llamas_avivadas.position = fondo
	add_child(llamas_avivadas)
	chispas = EfectosFuego.chispas(30)
	chispas.position = fondo
	add_child(chispas)
	humo = EfectosFuego.humo(10, 2.5, 0.18)
	add_child(humo)
	sonido = Sonidos.bucle(self, &"brasas")
	actualizar()


func _physics_process(delta: float) -> void:
	_reloj -= delta
	if _reloj <= 0.0:
		_reloj = CADA
		actualizar()


## Vuelve a calcular de dónde salen las llamas, las chispas y el humo, y el
## volumen de las brasas.
func actualizar() -> void:
	var bajas := PackedVector3Array()
	var altas := PackedVector3Array()
	var saltan := PackedVector3Array()
	var humean := PackedVector3Array()
	var azar := RandomNumberGenerator.new()
	azar.seed = 1234
	for i in rejilla.brasas.size():
		var calor := rejilla.brasas[i]
		if calor <= 0.05:
			continue
		var avivado := rejilla.avivado_celda(i)
		# Brasas en reposo: alguna llamita; al rojo (más del reposo), bastantes.
		var exceso := clampf((rejilla.fuego[i] - rejilla.fuego_reposo) / maxf(0.01, 1.0 - rejilla.fuego_reposo), 0.0, 1.0)
		_anadir(bajas, i, roundi(calor * (0.5 + 2.5 * exceso)), azar)
		_anadir(altas, i, roundi(avivado * COPIAS_MAX), azar)
		_anadir(saltan, i, roundi(avivado * 2.0), azar)
		_anadir(humean, i, 1 if calor > 0.5 and i % 3 == 0 else 0, azar)
	EfectosFuego.emitir_en(llamas, bajas)
	EfectosFuego.emitir_en(llamas_avivadas, altas)
	EfectosFuego.emitir_en(chispas, saltan)
	EfectosFuego.emitir_en(humo, humean)
	var calor_medio := rejilla.calor_medio()
	# El carbón bien prendido apenas humea: un velo fino.
	humo.color = Color(Paleta.HUMO, clampf(calor_medio * 0.25, 0.0, 0.18))
	Sonidos.poner_bucle(sonido, clampf(calor_medio * 1.5, 0.0, 1.0), 0.0)


## Una ráfaga de chispas en un punto (al volcar brasas), que se borra sola.
func chispas_en(posicion_global: Vector3, cantidad := 40) -> CPUParticles3D:
	var rafaga := EfectosFuego.chispas(cantidad, true)
	rafaga.name = "RafagaChispas"
	add_child(rafaga)
	rafaga.global_position = posicion_global + Vector3.DOWN * rejilla.altura * 0.5
	rafaga.emitting = true
	rafaga.finished.connect(rafaga.queue_free)
	return rafaga


## Añade `copias` puntos repartidos dentro de la celda `i`, en coordenadas
## del emisor (las llamas salen de las brasas y el humo de la rejilla).
func _anadir(puntos: PackedVector3Array, i: int, copias: int, azar: RandomNumberGenerator) -> void:
	var celdas := rejilla.celdas
	var tam := Vector2(rejilla.tamano.x / celdas.x, rejilla.tamano.y / celdas.y)
	var centro := Vector3(
		-rejilla.tamano.x * 0.5 + (i % celdas.x + 0.5) * tam.x, 0.0,
		-rejilla.tamano.y * 0.5 + (i / celdas.x + 0.5) * tam.y)
	for k in mini(copias, COPIAS_MAX):
		puntos.append(centro + Vector3(azar.randf_range(-0.4, 0.4) * tam.x, 0.0, azar.randf_range(-0.4, 0.4) * tam.y))
