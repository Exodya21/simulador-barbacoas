class_name CoccionEfectos
extends Node3D
## Lo que se ve y se oye de un alimento al cocinarse (la cocción va en
## CoccionComponente, que crea este nodo como hijo «Efectos»):
## - **Chisporroteo**: suena mientras está apoyado en una parrilla caliente,
##   más fuerte cuanto más caliente.
## - **Humo**: sube de la pieza en la parrilla. Claro mientras se hace; se
##   vuelve oscuro y espeso cuando la cara apoyada se pasa o se quema.
## Así el punto se lee también por el oído y el humo, no solo por el color.

## Temperatura (°C) de rejilla a la que empieza a chisporrotear.
const T_EMPIEZA := 90.0
## Temperatura (°C) a la que chisporrotea a tope.
const T_TOPE := 230.0
## Grado de la cara apoyada desde el que el humo se oscurece (3 = pasado).
const GRADO_HUMO_OSCURO := 2.6

var coccion: CoccionComponente
var humo: CPUParticles3D
var sonido: AudioStreamPlayer3D
## De 0 a 1: lo fuerte que chisporrotea ahora.
var intensidad := 0.0


func _init(p_coccion: CoccionComponente = null) -> void:
	coccion = p_coccion
	name = "Efectos"


func _ready() -> void:
	if coccion == null:
		coccion = get_parent() as CoccionComponente
	humo = EfectosFuego.humo(16, 2.2, 0.16)
	humo.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	humo.emission_sphere_radius = 0.04
	humo.emitting = false
	add_child(humo)
	sonido = Sonidos.bucle(self, &"chisporroteo")
	# Cada pieza suena un poco distinta.
	sonido.pitch_scale = randf_range(0.9, 1.12)


## Lo llama CoccionComponente después de cada paso de cocción.
func actualizar() -> void:
	var en_parrilla := coccion.cara_apoyada >= 0
	intensidad = 0.0
	if en_parrilla:
		intensidad = clampf(inverse_lerp(T_EMPIEZA, T_TOPE, coccion.temperatura_contacto), 0.0, 1.0)
	Sonidos.poner_bucle(sonido, intensidad, -4.0)
	humo.emitting = intensidad > 0.05
	if humo.emitting:
		var grado: float = coccion.estado.grado[coccion.cara_apoyada]
		var quemandose := clampf(grado - GRADO_HUMO_OSCURO, 0.0, 1.0)
		var color := Paleta.HUMO.lerp(Paleta.HUMO_QUEMADO, quemandose)
		color.a = clampf(0.2 + 0.35 * intensidad + 0.6 * quemandose, 0.0, 1.0)
		humo.color = color
	# El humo sale de encima de la pieza, gire como gire.
	humo.global_position = coccion.global_position + Vector3.UP * 0.03
