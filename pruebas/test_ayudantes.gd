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
