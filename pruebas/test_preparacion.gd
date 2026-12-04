extends PruebaBase
## Preparación de la comida: los cinco alimentos (se cocinan con sentido),
## cortar un filete del lomo alto con el cuchillo, salarlo por las dos caras,
## llevarlo en la bandeja de la mano izquierda poniéndolo y quitándolo con las
## pinzas, y las cajas de producto.

const ALIMENTOS := ["filete", "chorizo", "pollo", "maiz", "pimiento"]
const PASO := 1.0 / 30.0


func _ejecutar() -> void:
	_alimentos_se_cocinan()
	await _patio()


func _alimentos_se_cocinan() -> void:
	for clave in ALIMENTOS:
		var tipo: TipoAlimento = load("res://datos/alimentos/%s.tres" % clave)
		comprobar(tipo != null, "%s tiene sus datos de cocción" % clave)
		var escena: PackedScene = load("res://escenas/alimentos/%s.tscn" % clave)
		var pieza := escena.instantiate()
		var malla := pieza.get_node("Malla") as MeshInstance3D
		var material := malla.material_override as ShaderMaterial
		comprobar(material != null and material.shader.resource_path.ends_with("coccion.gdshader"), "%s usa el shader de cocción" % clave)
		comprobar(pieza.get_node("Coccion").tipo == tipo and pieza.is_in_group("comida"), "%s es comida con su tipo" % clave)
		pieza.free()
		# Dándole la vuelta cada 40 s a 220 °C llega al punto en menos de 8 min
		# y no se quema la cara antes de llegar.
		var e := EstadoCoccion.new(tipo)
		var segundos := 0.0
		var cara := EstadoCoccion.Cara.ABAJO
		while e.temperatura_interna < tipo.punto_al_punto and segundos < 480.0:
			for i in int(40.0 / PASO):
				e.avanzar(PASO, cara, 220.0, 20.0)
			segundos += 40.0
			cara = EstadoCoccion.Cara.ARRIBA if cara == EstadoCoccion.Cara.ABAJO else EstadoCoccion.Cara.ABAJO
		comprobar(segundos < 480.0, "%s llega al punto dándole la vuelta (%.0f s)" % [clave, segundos])
		var peor := maxf(e.grado[EstadoCoccion.Cara.ARRIBA], e.grado[EstadoCoccion.Cara.ABAJO])
		comprobar(peor < 4.0, "%s no se quema antes de estar al punto (grado %.1f)" % [clave, peor])


func _patio() -> void:
	change_scene_to_file("res://escenas/patio_prueba.tscn")
	for i in 3:
		await process_frame
	var cinturon: Node = root.get_node("Cinturon")
	cinturon.reiniciar()
	var camara := root.get_viewport().get_camera_3d()

	# Cortar un filete del lomo.
	var lomo: Node3D = get_first_node_in_group("lomo_alto")
	var cuchillo := utensilio(&"cuchillo")
	var salero := utensilio(&"salero")
	comprobar(lomo != null and cuchillo != null and salero != null, "en el patio están el lomo, el cuchillo y el salero")
	var antes: int = lomo.filetes
	var cortes := contar_senal(lomo.cortado)
	comprobar(cuchillo.cortar_un_poco(lomo, 0.3) == null, "hay que mantener el clic un rato para cortar")
	var filete: RigidBody3D = cuchillo.cortar_un_poco(lomo, 1.0)
	comprobar(filete != null and lomo.filetes == antes - 1, "el cuchillo corta un filete y el lomo mengua (%d)" % lomo.filetes)
	await frames_fisica(30)
	var coccion: Node = filete.get_node("Coccion")
	comprobar(coccion.tipo.lleva_sal, "el filete hay que salarlo")
	comprobar(coccion.texto_sal() == tr("SAL_ninguna"), "recién cortado no tiene sal")

	# Salar las dos caras, dándole la vuelta.
	comprobar(cortes[0] == 1, "cortar un filete emite la señal cortado")
	var saladas := contar_senal(salero.salada)
	comprobar(salero.salar(filete), "el salero sala la cara de arriba")
	comprobar(not salero.salar(filete), "la misma cara no se sala dos veces")
	comprobar(not coccion.salada_entera() and coccion.texto_sal() == tr("SAL_una_cara"), "falta la otra cara")
	filete.global_basis = Basis(Vector3.RIGHT, PI) * filete.global_basis
	comprobar(salero.salar(filete) and coccion.salada_entera(), "dándole la vuelta se sala la otra cara")
	comprobar(saladas[0] == 2, "cada cara salada emite la señal salada (%d)" % saladas[0])
	var malla := filete.get_node("Malla") as MeshInstance3D
	comprobar(malla.get_instance_shader_parameter("sal_abajo") == 1.0, "la sal se ve en el shader")
	comprobar(not salero.salar(null), "sin apuntar a comida no sala nada")

	# Bandeja en la mano izquierda.
	var bandeja: Node3D = get_first_node_in_group("bandeja_mano")
	var manos: Node3D = current_scene.find_child("Manos", true, false)
	comprobar(bandeja.coger() and bandeja.en_mano and bandeja.get_parent() == camara, "F coge la bandeja con la mano izquierda")
	for i in 30:
		await process_frame
	comprobar(manos.izquierda.transform.origin.distance_to(bandeja.transform_mano().origin) < 0.01, "la mano izquierda la sujeta")

	# Las pinzas ponen el filete en la bandeja apuntándole.
	var pinzas: Node3D = utensilio(&"pinzas")
	cinturon.sacar(&"pinzas")
	var cogidas := contar_senal(pinzas.cogido)
	var soltadas := contar_senal(pinzas.soltado)
	pinzas.coger(filete)
	pinzas.soltar(bandeja.to_global(Vector3(0.05, 0.04, 0.03)))
	comprobar(cogidas[0] == 1 and soltadas[0] == 1, "las pinzas emiten cogido y soltado")
	comprobar(filete.get_parent().get_parent() == bandeja and filete.freeze, "soltándolo encima, el filete se queda en la bandeja")
	var jugador := get_first_node_in_group("Player") as CollisionObject3D
	comprobar(filete.collision_layer & jugador.collision_mask == 0, "en la bandeja, la comida no choca con el jugador (capa %d, máscara %d)" % [filete.collision_layer, jugador.collision_mask])
	comprobar(bandeja.collision_layer & jugador.collision_mask == 0, "ni la bandeja en la mano")
	comprobar(_nadie_choca_con(bandeja.collision_layer), "ningún cuerpo de la escena tiene esa capa en su máscara")
	comprobar(bandeja.contiene_punto(bandeja.to_global(Vector3(0.1, 0.03, 0.05))), "la bandeja reconoce lo que cae encima")
	# Al moverse la bandeja la comida va con ella.
	var pos_antes := filete.global_position
	bandeja.position.x += 0.2
	comprobar(filete.global_position.distance_to(pos_antes) > 0.05, "la comida viaja con la bandeja")

	# Las pinzas lo cogen de la bandeja y lo dejan en la parrilla.
	bandeja.position.x -= 0.2
	pinzas.coger(filete)
	comprobar(filete.get_parent() == current_scene and filete.collision_layer == 2, "al cogerlo con las pinzas sale de la bandeja")
	var rejilla: Node3D = current_scene.get_node("Parrilla/RejillaCalor")
	rejilla.encender_dos_zonas()
	pinzas.soltar(rejilla.to_global(Vector3(-0.5, 0.04, 0)))
	comprobar(not filete.freeze and filete.get_parent() == current_scene, "en la parrilla queda suelto")
	await frames_fisica(60)
	comprobar(coccion.cara_apoyada >= 0, "y se apoya en la rejilla para cocinarse")
	Input.action_release("action_primary")

	# Dejar la bandeja (Q).
	comprobar(bandeja.dejar() and not bandeja.en_mano and bandeja.get_parent() == current_scene, "Q deja la bandeja en el mundo")
	comprobar(bandeja.collision_layer == 1 << 1, "y vuelve a poder cogerse con F")

	# Cajas de producto.
	for nombre in ["CajaChorizo", "CajaPollo", "CajaMaiz", "CajaPimiento"]:
		var caja: Node3D = current_scene.get_node(nombre)
		var pieza: RigidBody3D = caja.comprar()
		comprobar(pieza.get_node("Coccion").tipo == caja.tipo, "%s da su producto" % nombre)


func _nadie_choca_con(capa: int) -> bool:
	for nodo in current_scene.find_children("*", "CollisionObject3D", true, false):
		if (nodo as CollisionObject3D).collision_mask & capa != 0:
			printerr("  choca: %s" % nodo.get_path())
			return false
	return true
