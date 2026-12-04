extends PruebaBase
## Cinturón: cuatro huecos con pinzas, abanico, trapo y chimenea; solo el de la
## mano funciona; las manchas solo se limpian con el trapo en la mano; el texto
## de la comida solo sale al mirarla y sin números.


var _partida_real := ""


func _initialize() -> void:
	if FileAccess.file_exists("user://estancia.cfg"):
		_partida_real = FileAccess.get_file_as_string("user://estancia.cfg")
	super()


func _ejecutar() -> void:
	change_scene_to_file("res://escenas/patio_prueba.tscn")
	await process_frame
	await process_frame
	# Sin tipos propios: Cogito aún no ha cargado sus autoloads al compilar esto.
	var cinturon: Node = root.get_node("Cinturon")
	cinturon.reiniciar()
	await process_frame
	comprobar(cinturon.huecos == [&"pinzas", &"abanico", &"trapo", &"chimenea"], "el cinturón empieza con pinzas, abanico, trapo y chimenea")
	comprobar(cinturon.en_mano() == &"pinzas", "se empieza con las pinzas en la mano")
	var utensilios := {}
	for u in get_nodes_in_group("utensilio_mano"):
		utensilios[u.id] = u
	comprobar(utensilios.size() == 8, "hay ocho utensilios en el patio (%d)" % utensilios.size())
	var camara := root.get_viewport().get_camera_3d()
	for id in cinturon.huecos:
		comprobar(utensilios[id].get_parent() == camara, "%s va colgado de la cámara" % id)
	for id in [&"pala", &"magiclick", &"cuchillo", &"salero"]:
		comprobar(cinturon.inventario.has(id) and not utensilios[id].suelto and not utensilios[id].visible, "%s empieza en el inventario" % id)
		comprobar(utensilios[id].get_parent() == camara, "%s va colgado de la cámara aunque esté guardado" % id)
	var depuracion: Node = root.get_node("Depuracion")
	comprobar(not depuracion.activa, "los números de depuración empiezan escondidos (F3)")
	cinturon.seleccionar(1)
	cinturon._unhandled_input(_rueda(MOUSE_BUTTON_WHEEL_DOWN))
	comprobar(cinturon.seleccionado == 2, "rueda abajo pasa al siguiente")
	cinturon._unhandled_input(_rueda(MOUSE_BUTTON_WHEEL_UP))
	cinturon._unhandled_input(_rueda(MOUSE_BUTTON_WHEEL_UP))
	comprobar(cinturon.seleccionado == 0, "rueda arriba vuelve al anterior")
	_solo_uno_activo(utensilios, &"pinzas")

	cinturon.seleccionar(1)
	_solo_uno_activo(utensilios, &"abanico")
	cinturon.seleccionar(1)
	comprobar(cinturon.en_mano() == &"abanico", "seleccionar otra vez el mismo hueco lo deja en la mano")
	cinturon.alternar(1)
	comprobar(cinturon.en_mano() == &"", "pulsar otra vez la tecla del que llevas lo guarda")
	_solo_uno_activo(utensilios, &"")
	cinturon.pasar(1)
	comprobar(cinturon.en_mano() == &"pinzas", "con las manos libres la rueda saca el primero")
	cinturon.pasar(-1)
	comprobar(cinturon.en_mano() == &"chimenea", "la rueda hacia atrás da la vuelta al último")

	# Manos: la derecha agarra el utensilio de la mano; la izquierda, libre.
	var manos: Node3D = current_scene.find_child("Manos", true, false)
	comprobar(manos != null and manos.get_parent() == camara, "las manos van colgadas de la cámara")
	comprobar(manos.sujecion != null, "la mano izquierda tiene sitio para el vaso")
	cinturon.sacar(&"abanico")
	for i in 30:
		await process_frame
	var objetivo: Transform3D = utensilios[&"abanico"].transform_mano()
	comprobar(manos.derecha.transform.origin.distance_to(objetivo.origin) < 0.01, "la mano derecha agarra el abanico")
	cinturon.manos_libres()
	for i in 30:
		await process_frame
	comprobar(manos.derecha.transform.origin.distance_to(manos.reposo_derecha) < 0.01, "sin utensilio la mano derecha descansa")

	# Soltar, recoger y colocar a gusto.
	cinturon.sacar(&"trapo")
	var trapo: Node3D = utensilios[&"trapo"]
	comprobar(trapo.soltar_al_suelo(), "G suelta el trapo")
	comprobar(cinturon.huecos[2] == &"" and cinturon.en_mano() == &"", "su hueco queda libre y la mano vacía")
	comprobar(trapo.suelto and trapo.visible and not trapo.activo and trapo.cuerpo_suelto != null, "el trapo queda en el mundo como objeto")
	await _frames_fisica(30)
	comprobar(trapo.cuerpo_suelto.global_position.y < camara.global_position.y - 0.5, "y cae")
	# Con F se recoge, como cualquier objeto de Cogito.
	var pic: Node = get_first_node_in_group("Player").player_interaction_component
	var ojos := camara.get_parent() as Node3D
	ojos.look_at(trapo.cuerpo_suelto.global_position)
	await _frames_fisica(10)
	comprobar(pic.interactable == trapo.cuerpo_suelto, "mirando el trapo tirado, Cogito lo ve")
	comprobar(pic.interactable.interaction_nodes.size() == 1, "con su acción de guardar (F)")
	var tecla_f := InputEventAction.new()
	tecla_f.action = &"interact"
	tecla_f.pressed = true
	pic.on_input(tecla_f)
	await process_frame
	comprobar(not trapo.suelto and cinturon.huecos[2] == &"trapo" and trapo.activo, "F lo recoge al cinturón y a la mano")
	ojos.rotation = Vector3.ZERO
	trapo.soltar_al_suelo()
	await _frames_fisica(30)
	# Con el cinturón lleno, F lo mete en el inventario.
	cinturon.huecos[2] = &"relleno"
	ojos.look_at(trapo.cuerpo_suelto.global_position)
	await _frames_fisica(10)
	pic.on_input(tecla_f)
	await process_frame
	comprobar(not trapo.suelto and cinturon.inventario.has(&"trapo"), "con el cinturón lleno, F lo mete en el inventario")
	ojos.rotation = Vector3.ZERO
	cinturon.huecos[2] = &""
	cinturon.quitar(&"trapo")
	cinturon.huecos[2] = &"trapo"
	cinturon.sacar(&"trapo")
	trapo.soltar_al_suelo()
	await _frames_fisica(30)
	var i_pala: int = cinturon.inventario.find(&"pala")
	comprobar(cinturon.intercambiar(&"inventario", i_pala, &"cinturon", 2), "la pala se arrastra del inventario al hueco libre")
	comprobar(cinturon.huecos[2] == &"pala" and cinturon.inventario[i_pala] == &"", "y su hueco del inventario queda vacío")
	comprobar(trapo.recoger() and cinturon.inventario.has(&"trapo"), "con el cinturón lleno, lo recogido va al inventario")
	comprobar(not trapo.suelto and not trapo.activo and not trapo.visible, "y queda guardado")
	cinturon.mover(2, 0)
	comprobar(cinturon.huecos[0] == &"pala" and cinturon.huecos[2] == &"pinzas" and cinturon.en_mano() == &"pala", "Mayús + número mueve el de la mano a otro hueco")
	cinturon.intercambiar(&"inventario", cinturon.inventario.find(&"trapo"), &"cinturon", 0)
	comprobar(cinturon.huecos[0] == &"trapo" and cinturon.inventario.has(&"pala"), "arrastrar a un hueco ocupado los cambia")
	comprobar(cinturon.en_mano() == &"trapo" and trapo.activo, "y en la mano queda lo que se ha puesto en su hueco")
	# Con todo lleno no cabe.
	for i in cinturon.inventario.size():
		if cinturon.inventario[i] == &"":
			cinturon.inventario[i] = &"relleno"
	trapo.soltar_al_suelo()
	cinturon.huecos[0] = &"relleno"
	comprobar(not trapo.recoger() and trapo.suelto, "con el cinturón y el inventario llenos no se recoge")
	cinturon.reiniciar()
	comprobar(trapo.recoger() and trapo.get_parent() == camara, "al vaciar el cinturón se puede recoger otra vez")
	await process_frame

	# Pantalla del inventario (Tab).
	var hud: Node = current_scene.find_child("InventarioHud", true, false)
	comprobar(hud != null, "hay pantalla de inventario")
	var tab := InputEventAction.new()
	tab.action = &"inventory"
	tab.pressed = true
	hud._input(tab)
	comprobar(hud.abierto and cinturon.inventario_abierto, "Tab abre el inventario")
	comprobar(Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "con el inventario abierto se ve el ratón")
	var router: Node = root.get_node("InputRouter")
	comprobar(router.input_stack.back().get_object() == hud, "el jugador no se mueve mientras está abierto")
	comprobar(not utensilios[&"pinzas"].puede_usarse(), "los utensilios no responden al clic")
	var antes: int = cinturon.seleccionado
	cinturon._unhandled_input(_rueda(MOUSE_BUTTON_WHEEL_DOWN))
	comprobar(cinturon.seleccionado == antes, "ni la rueda del cinturón")
	comprobar(hud.huecos_inventario.size() == 12 and hud.huecos_cinturon.size() == 4, "12 huecos de inventario y 4 de cinturón")
	var origen: Node = hud.huecos_inventario[cinturon.inventario.find(&"cuchillo")]
	var destino: Node = hud.huecos_cinturon[1]
	var datos := {"zona": origen.zona, "indice": origen.indice}
	comprobar(destino._can_drop_data(Vector2.ZERO, datos), "se puede soltar un utensilio en un hueco del cinturón")
	destino._drop_data(Vector2.ZERO, datos)
	comprobar(cinturon.huecos[1] == &"cuchillo" and cinturon.inventario.has(&"abanico"), "arrastrar con el ratón cambia el inventario y el cinturón")
	comprobar(destino._nombre.text == tr("CINTURON_cuchillo"), "y el hueco lo enseña")
	comprobar(origen._get_drag_data(Vector2.ZERO) != null, "lo que hay en un hueco se puede arrastrar")
	hud._input(tab)
	comprobar(not hud.abierto and not cinturon.inventario_abierto, "Tab lo cierra")
	comprobar(router.input_stack.back().get_object() != hud, "y el jugador vuelve a moverse")
	cinturon.reiniciar()
	await process_frame

	# Guardar las pinzas suelta lo que llevan.
	cinturon.sacar(&"pinzas")
	var pinzas: Node = utensilios[&"pinzas"]
	var h := current_scene.get_node("Hamburguesa1") as RigidBody3D
	pinzas.coger(h)
	cinturon.sacar(&"trapo")
	comprobar(pinzas.sostenido == null and not h.freeze, "al guardar las pinzas sueltan la comida")

	# Manchas: solo con el trapo en la mano.
	var mancha: Node = load("res://escenas/limpieza/mancha_grasa.tscn").instantiate()
	current_scene.add_child(mancha)
	mancha.global_position = Vector3(-2, 0, 1)
	var limpiar: Node = mancha.get_node("Limpiar")
	comprobar(not limpiar.is_disabled, "con el trapo en la mano se puede limpiar")
	cinturon.sacar(&"pinzas")
	comprobar(limpiar.is_disabled and mancha.display_name == "MANCHA_grasa_sin_trapo", "sin el trapo en la mano no se puede limpiar y la mancha lo dice")
	mancha.queue_free()

	# Texto de la comida: solo al mirarla, con el término y sin números.
	var coccion: Node = h.get_node("Coccion")
	var etiqueta: Label3D = coccion.get_node("Termometro")
	await _frames_fisica(3)
	comprobar(not etiqueta.visible, "sin mirar la comida no se ve su texto")
	Input.action_press("action_primary")  # las pinzas sueltan al soltar el clic
	pinzas.coger(h)
	await _frames_fisica(3)
	comprobar(etiqueta.visible, "llevándola con las pinzas se ve su texto")
	if depuracion.activa:
		depuracion.alternar()
	await _frames_fisica(3)
	var texto := etiqueta.text
	comprobar(not texto.contains("°") and not texto.contains("(") and not texto.contains("Interior"), "sin depuración no hay temperaturas ni números: «%s»" % texto.replace("\n", " / "))
	comprobar(texto.begins_with("Crudo"), "enseña el término: «%s»" % texto.get_slice("\n", 0))
	pinzas.soltar()
	Input.action_release("action_primary")

	# Se guarda con la partida y se recupera al cargar.
	var herencia: Node = root.get_node("Herencia")
	cinturon.reiniciar()
	cinturon.intercambiar(&"inventario", cinturon.inventario.find(&"pala"), &"cinturon", 1)
	cinturon.intercambiar(&"inventario", cinturon.inventario.find(&"salero"), &"inventario", 9)
	var huecos_antes: Array[StringName] = cinturon.huecos.duplicate()
	var inventario_antes: Array[StringName] = cinturon.inventario.duplicate()
	var cfg := ConfigFile.new()
	cfg.load(herencia.ruta_guardado)
	comprobar(Array(cfg.get_value("cinturon", "huecos", PackedStringArray())) == Array(PackedStringArray(huecos_antes)), "cada cambio del cinturón se guarda en la partida")
	# Se vacía sin avisar (sin guardar) y se carga la partida.
	cinturon.huecos.fill(&"")
	cinturon.inventario.fill(&"")
	herencia.cargar()
	comprobar(cinturon.huecos == huecos_antes, "al cargar, el cinturón queda como estaba: %s" % [cinturon.huecos])
	comprobar(cinturon.inventario == inventario_antes, "y el inventario también, hueco a hueco")
	# Lo que estaba tirado al salir vuelve al inventario; lo desconocido se ignora.
	cinturon.restaurar(PackedStringArray(["pinzas", "nada", "pinzas", ""]), PackedStringArray(["pala"]))
	comprobar(cinturon.huecos == [&"pinzas", &"", &"", &""], "se ignoran ids desconocidos y repetidos")
	var cuantos := 0
	for id in cinturon.todos():
		if cinturon.tiene(id):
			cuantos += 1
	comprobar(cuantos == cinturon.todos().size(), "ningún utensilio se pierde: los que faltan van al inventario")
	comprobar(not FileAccess.file_exists("user://estancia.cfg") or FileAccess.get_file_as_string("user://estancia.cfg") == _partida_real, "las pruebas no tocan la partida del jugador")
	cinturon.reiniciar()


func _rueda(boton: MouseButton) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = boton
	e.pressed = true
	return e


func _solo_uno_activo(utensilios: Dictionary, id: StringName) -> void:
	for otro in utensilios:
		var u: Node3D = utensilios[otro]
		if u.suelto:
			continue
		var debe: bool = otro == id
		comprobar(u.activo == debe and u.visible == debe, "%s %s" % [otro, "en la mano" if debe else "guardado"])


func _frames_fisica(n: int) -> void:
	for i in n:
		await physics_frame
