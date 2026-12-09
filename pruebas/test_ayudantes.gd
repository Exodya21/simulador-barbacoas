extends PruebaBase
## Ayudantes comunes: las capas de física (Capas), los autoloads (Globales),
## hablar con el jugador de Cogito (Jugador) y las etiquetas que se enseñan un
## rato (AvisoFlotante).


func _ejecutar() -> void:
	comprobar(Capas.MIRA == Capas.ENTORNO | Capas.INTERACTUABLES, "MIRA son el entorno y los objetos")
	comprobar(ProjectSettings.get_setting("layer_names/3d_physics/layer_2") == "Interactables", "las capas coinciden con los nombres del proyecto")
	comprobar(ProjectSettings.get_setting("layer_names/3d_physics/layer_8") == "BandejaMano", "la capa de la bandeja tiene nombre")
	comprobar(Globales.cinturon() == root.get_node("Cinturon") and Globales.cinturon() is EstadoCinturon, "Globales da el cinturón con su clase")
	comprobar(Globales.herencia() is EstadoHerencia and Globales.depuracion() is EstadoDepuracion and Globales.equipo() is EstadoEquipo, "y la herencia, la depuración y el equipo")
	comprobar(Globales.input_router() != null, "y el InputRouter de Cogito")
	comprobar(Globales.depurando() == Globales.depuracion().activa, "depurando() dice si F3 está activa")
	_sin_colores_sueltos()
	comprobar(Jugador.interaccion(self) == null and not Jugador.lleva_algo(self), "sin jugador no falla")
	Jugador.avisar(self, "BANDEJA_ayuda")

	change_scene_to_file("res://escenas/patio_prueba.tscn")
	for i in 3:
		await process_frame
	var jugador := Jugador.nodo(self) as CollisionObject3D
	comprobar(jugador != null and Jugador.interaccion(self) != null, "encuentra al jugador y su componente de interacción")
	comprobar(jugador.collision_mask & Capas.BANDEJA_MANO == 0, "el jugador no choca con la capa de la bandeja")
	comprobar(jugador.collision_mask & Capas.NPC != 0, "pero sí con la de los NPC (por eso la bandeja no puede ir ahí)")
	comprobar(not Jugador.lleva_algo(self), "al empezar no lleva nada cogido con E")
	# Cogito puede seguir apuntando a un objeto ya borrado (el cuerpo de un
	# utensilio recogido con F): mirado() debe dar null, no un SCRIPT ERROR
	# (en el editor ese error para el juego y parece que se congela).
	var pic := Jugador.interaccion(self)
	var borrado := Node3D.new()
	borrado.free()
	var antes: Variant = pic.get("interactable")
	pic.set("interactable", borrado)
	comprobar(Jugador.mirado(self) == null, "si Cogito mira un objeto ya borrado, mirado() da null")
	pic.set("interactable", antes)
	# Sin imagen que leer (headless, o la ventana minimizada en el juego), el
	# medidor de luz de Cogito se salta la medición en vez de dar un SCRIPT
	# ERROR (comprobar.sh falla si sale uno).
	var medidores := jugador.find_children("*", "CogitoLightmeter", true, false)
	comprobar(not medidores.is_empty(), "el jugador tiene medidor de luz")
	for medidor in medidores:
		medidor.update_lightmeter_attribute()

	var etiqueta := Label3D.new()
	current_scene.add_child(etiqueta)
	AvisoFlotante.mostrar(etiqueta, "hola", 0.1)
	comprobar(etiqueta.visible and etiqueta.text == "hola", "la etiqueta enseña el aviso")
	await create_timer(0.2).timeout
	comprobar(not etiqueta.visible, "y lo esconde al rato")
	AvisoFlotante.mostrar(etiqueta, "uno", 0.1)
	AvisoFlotante.mostrar(etiqueta, "dos", 0.3)
	await create_timer(0.2).timeout
	comprobar(etiqueta.visible and etiqueta.text == "dos", "un aviso viejo no esconde uno nuevo")


## Ningún color hex suelto en los scripts: o de Paleta, o una constante con
## nombre (ver la regla en scripts/paleta.gd).
func _sin_colores_sueltos() -> void:
	var sueltos := PackedStringArray()
	var patron := RegEx.create_from_string(r'Color\("#?[0-9a-fA-F]{6}"\)')
	for ruta in _scripts("res://scripts"):
		var n := 0
		for linea in FileAccess.get_file_as_string(ruta).split("
"):
			n += 1
			if not linea.begins_with("const ") and patron.search(linea):
				sueltos.append("%s:%d" % [ruta.get_file(), n])
	comprobar(sueltos.is_empty(), "no hay colores escritos sueltos en el código (%s)" % ", ".join(sueltos))


func _scripts(carpeta: String) -> PackedStringArray:
	var lista := PackedStringArray()
	for archivo in DirAccess.get_files_at(carpeta):
		if archivo.ends_with(".gd"):
			lista.append(carpeta.path_join(archivo))
	for sub in DirAccess.get_directories_at(carpeta):
		lista.append_array(_scripts(carpeta.path_join(sub)))
	return lista

