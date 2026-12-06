extends PruebaBase
## Humo, llamas, chispas y sonido: los efectos de la rejilla y de la comida,
## los sonidos propios y el autoload Sonido que escucha los eventos de juego.

const BUCLES: Array[StringName] = [&"chisporroteo", &"brasas", &"llama", &"abanico"]


func _ejecutar() -> void:
	# Esperar a que el árbol esté en marcha (en _initialize aún no lo está).
	await process_frame
	_sonidos_existen()
	await _rejilla_llamas_y_chispas()
	await _comida_humea_y_chisporrotea()
	await _eventos_suenan()


func _sonidos_existen() -> void:
	for nombre: StringName in EstadoSonido.EVENTOS.values():
		comprobar(Sonidos.cargar(nombre) != null, "existe el sonido %s" % nombre)
	for nombre in BUCLES:
		var s := Sonidos.cargar(nombre) as AudioStreamWAV
		comprobar(s != null and s.loop_mode == AudioStreamWAV.LOOP_FORWARD, "%s suena en bucle" % nombre)
	var corte := Sonidos.cargar(&"corte") as AudioStreamWAV
	comprobar(corte.loop_mode == AudioStreamWAV.LOOP_DISABLED, "los golpes sueltos no van en bucle")


func _nueva_rejilla() -> RejillaCalor:
	var r := RejillaCalor.new()
	r.empezar_encendida = false
	r.inercia = 0.0
	root.add_child(r)
	await process_frame
	return r


func _rejilla_llamas_y_chispas() -> void:
	var r := await _nueva_rejilla()
	var e := r.efectos
	comprobar(e != null, "la rejilla crea sus efectos")
	e.actualizar()
	comprobar(not e.llamas.emitting and not e.chispas.emitting and not e.humo.emitting, "sin brasas no hay llamas, chispas ni humo")
	comprobar(not e.sonido.playing, "sin brasas no crepita")

	r.poner_brasas(0, 0, 1.0, 1.0)
	r.poner_brasas(1, 0, 1.0, 0.7)
	e.actualizar()
	comprobar(e.llamas.emitting, "con brasas salen llamas")
	comprobar(e.humo.emitting, "y algo de humo")
	comprobar(not e.llamas_avivadas.emitting and not e.chispas.emitting, "sin abanicar no hay llamas altas ni chispas")
	comprobar(e.sonido.playing, "las brasas crepitan")
	var al_rojo := _puntos_en_celda(r, e.llamas, 0)
	var en_reposo := _puntos_en_celda(r, e.llamas, 1)
	comprobar(al_rojo > en_reposo, "al rojo hay más llamas que en reposo (%d > %d)" % [al_rojo, en_reposo])

	r.avivar(r.to_global(Vector3(-0.7, 0, -0.3)), 0.1)
	e.actualizar()
	comprobar(e.llamas_avivadas.emitting and e.chispas.emitting, "al avivar suben llamas altas y saltan chispas")
	for i in 20:
		r._physics_process(0.1)
	e.actualizar()
	comprobar(not e.llamas_avivadas.emitting and not e.chispas.emitting, "al dejar de abanicar se calman")

	var rafaga := e.chispas_en(r.to_global(Vector3.ZERO))
	comprobar(rafaga != null and rafaga.one_shot and rafaga.emitting, "volcar brasas suelta una ráfaga de chispas")

	for i in r.carbon.size():
		r.poner_brasas(i % r.celdas.x, i / r.celdas.x, 0.0)
	e.actualizar()
	comprobar(not e.llamas.emitting and not e.sonido.playing, "sin carbón se apagan las llamas y el sonido")
	r.queue_free()


## Puntos de salida de un emisor que caen en la celda `i`.
func _puntos_en_celda(r: RejillaCalor, p: CPUParticles3D, i: int) -> int:
	var n := 0
	for punto in p.emission_points:
		var c := r.celda_en(p.to_global(punto))
		if c.y * r.celdas.x + c.x == i:
			n += 1
	return n


func _comida_humea_y_chisporrotea() -> void:
	var r := await _nueva_rejilla()
	for i in r.carbon.size():
		r.poner_brasas(i % r.celdas.x, i / r.celdas.x, 1.0, 1.0)
	r._physics_process(0.1)
	var comida: RigidBody3D = load("res://escenas/alimentos/hamburguesa.tscn").instantiate()
	comida.freeze = true
	root.add_child(comida)
	await process_frame
	comida.global_position = r.global_position + Vector3(2.0, 0.02, 0)
	var coccion: CoccionComponente = comida.find_children("*", "CoccionComponente", true, false)[0]
	var e := coccion.efectos
	await frames_fisica(3)
	comprobar(e != null and not e.sonido.playing and not e.humo.emitting, "fuera de la parrilla la comida ni suena ni humea")

	comida.global_position = r.global_position + Vector3(0, 0.02, 0)
	await frames_fisica(3)
	comprobar(e.intensidad > 0.5, "en la parrilla caliente chisporrotea fuerte (%.2f)" % e.intensidad)
	comprobar(e.sonido.playing and e.humo.emitting, "suena y echa humo")
	var claro := e.humo.color

	coccion.estado.grado[coccion.cara_apoyada] = 4.0
	await frames_fisica(2)
	comprobar(e.humo.color.get_luminance() < claro.get_luminance() - 0.2, "si se quema, el humo se oscurece")
	comprobar(e.humo.color.a > claro.a, "y es más espeso")

	comida.global_position = r.global_position + Vector3(2.0, 0.02, 0)
	await frames_fisica(3)
	comprobar(not e.sonido.playing and not e.humo.emitting, "al sacarla deja de sonar y de humear")
	comida.queue_free()
	r.queue_free()


func _eventos_suenan() -> void:
	var sonido := Globales.sonido()
	comprobar(sonido != null, "existe el autoload Sonido")
	var guion := GDScript.new()
	guion.source_code = "extends Node3D\nsignal cortado(filete: Node)\n"
	guion.reload()
	var lomo: Node3D = guion.new()
	root.add_child(lomo)
	var antes: int = sonido.cuenta.get(&"corte", 0)
	lomo.emit_signal(&"cortado", null)
	comprobar(sonido.cuenta.get(&"corte", 0) == antes + 1, "un nodo nuevo con la señal cortado suena al emitirla")
	comprobar(root.get_node_or_null("Sonido_corte") != null, "el sonido se pone en el mundo")
	# Si el nodo cambia de padre vuelve a entrar en el árbol: no debe sonar dos veces.
	var padre := Node3D.new()
	root.add_child(padre)
	lomo.reparent(padre)
	lomo.emit_signal(&"cortado", null)
	comprobar(sonido.cuenta.get(&"corte", 0) == antes + 2, "tras cambiar de padre suena una sola vez por evento")
	await esperar_fisica(1.0)
	comprobar(root.get_node_or_null("Sonido_corte") == null, "el sonido suelto se borra al acabar")
	padre.queue_free()
