class_name VueltaEnElAire
extends RefCounted
## Animación de dar la vuelta a una pieza con las pinzas (después del
## minijuego): salta haciendo un par de vueltas en el aire y cae según el
## resultado.
## - PERFECTO: cae dada la vuelta, en su sitio.
## - BIEN: cae en su sitio (dada la vuelta o no) y se escurre con un bamboleo.
## - MAL: se escapa a mitad del salto y sale despedida hacia un lado.
## La usa Pinzas; durante el salto la pieza no tiene física (la mueve esto).

## Duración (s) del salto entero y altura (m) que alcanza.
var duracion := 0.65
var altura := 0.22
## Velocidad (m/s) con la que sale despedida con MAL.
var impulso_fallo := 2.6
var rng: RandomNumberGenerator


func _init(p_rng: RandomNumberGenerator = null) -> void:
	rng = p_rng if p_rng else RandomNumberGenerator.new()


## Lanza el salto de `cuerpo` (ya congelado) y espera a que acabe. `nodo` es
## quien crea la animación y `camara` sirve para elegir el eje del giro y hacia
## dónde sale despedida.
func animar(nodo: Node, cuerpo: RigidBody3D, resultado: MinijuegoVuelta.Resultado, dada_la_vuelta: bool, camara: Camera3D) -> void:
	var eje := Voltear.eje_horizontal(camara)
	var base := cuerpo.global_position
	var giro_inicial := cuerpo.global_basis
	# Dos vueltas enteras, más media si acaba dada la vuelta.
	var angulo_total := TAU * 2.0 + (PI if dada_la_vuelta else 0.0)
	var mal := resultado == MinijuegoVuelta.Resultado.MAL
	# Con MAL se escapa a mitad del salto.
	var hasta := 0.45 if mal else 1.0
	var tween := nodo.create_tween()
	tween.tween_method(func(t: float) -> void:
		if not is_instance_valid(cuerpo):
			return
		cuerpo.global_position = base + Vector3.UP * altura * 4.0 * t * (1.0 - t)
		cuerpo.global_basis = Basis(eje, angulo_total * t) * giro_inicial,
		0.0, hasta, duracion * hasta)
	await tween.finished
	if not is_instance_valid(cuerpo):
		return
	if not mal:
		cuerpo.global_position = base
		cuerpo.global_basis = (Basis(eje, angulo_total) * giro_inicial).orthonormalized()
	liberar(cuerpo)
	match resultado:
		MinijuegoVuelta.Resultado.BIEN:
			cuerpo.angular_velocity = eje * rng.randf_range(-2.0, 2.0)
		MinijuegoVuelta.Resultado.MAL:
			_lanzar_al_suelo(cuerpo, eje, camara)


## Devuelve la física a la pieza, sin velocidad (no sale disparada).
static func liberar(cuerpo: RigidBody3D) -> void:
	cuerpo.freeze = false
	cuerpo.linear_velocity = Vector3.ZERO
	cuerpo.angular_velocity = Vector3.ZERO


## La pieza sale despedida hacia un lado (y un poco hacia el jugador).
func _lanzar_al_suelo(cuerpo: RigidBody3D, eje: Vector3, camara: Camera3D) -> void:
	var lado := eje if rng.randf() < 0.5 else -eje
	var hacia_jugador := Vector3.ZERO
	if camara:
		hacia_jugador = camara.global_basis.z
		hacia_jugador.y = 0.0
		hacia_jugador = hacia_jugador.normalized()
	cuerpo.linear_velocity = (lado + hacia_jugador * 0.6).normalized() * impulso_fallo + Vector3.UP * 1.2
	cuerpo.angular_velocity = Vector3(rng.randf_range(-12, 12), rng.randf_range(-6, 6), rng.randf_range(-12, 12))
