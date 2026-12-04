extends SceneTree
## Capturas de la preparación: los cinco alimentos crudos, dorados y
## quemados sobre la mesa del patio, la tabla con el lomo, y la bandeja en la
## mano izquierda (abajo y mirando hacia abajo, con un filete encima).
##   CAPTURA_DIR=/ruta godot --path . --script res://herramientas/captura_preparacion.gd
const ALIMENTOS := ["filete", "chorizo", "pollo", "maiz", "pimiento"]


func _initialize() -> void:
	PartidaCaptura.usar(self)
	root.size = Vector2i(1280, 720)
	change_scene_to_file("res://escenas/patio_prueba.tscn")
	for i in 10:
		await process_frame
	var dir := OS.get_environment("CAPTURA_DIR")
	var mesa: Node3D = current_scene.get_node("Mesa")
	# Alimentos: una fila por grado de cocción.
	var grados := [0.0, 2.0, 4.0]
	for fila in grados.size():
		for col in ALIMENTOS.size():
			var pieza: RigidBody3D = load("res://escenas/alimentos/%s.tscn" % ALIMENTOS[col]).instantiate()
			current_scene.add_child(pieza)
			pieza.freeze = true
			pieza.global_position = mesa.global_position + Vector3(-0.75 + col * 0.2, 0.86, 0.25 - fila * 0.17)
			var c: Node = pieza.get_node("Coccion")
			for cara in 6:
				c.estado.grado[cara] = grados[fila]
			c.estado.temperatura_interna = 5.0 + grados[fila] * 30.0
			if col == 0 and fila == 0:
				c.salada[0] = 1
	var cam := Camera3D.new()
	current_scene.add_child(cam)
	cam.global_position = mesa.global_position + Vector3(-0.35, 1.45, 0.75)
	cam.look_at(mesa.global_position + Vector3(-0.35, 0.8, 0.0))
	cam.fov = 50
	cam.make_current()
	for i in 10:
		await process_frame
	root.get_texture().get_image().save_png(dir + "/prep_alimentos.png")
	# Tabla y lomo.
	var tabla: Node3D = current_scene.get_node("TablaLomo")
	cam.global_position = tabla.global_position + Vector3(0.1, 0.45, 0.5)
	cam.look_at(tabla.global_position + Vector3(0, 0.05, 0))
	for i in 5:
		await process_frame
	root.get_texture().get_image().save_png(dir + "/prep_lomo.png")
	cam.queue_free()
	await process_frame
	# Bandeja en la mano, con un filete.
	var jugador: Node3D = current_scene.get_node("Jugador")
	var camara := root.get_viewport().get_camera_3d()
	camara.make_current()
	var bandeja: Node3D = get_first_node_in_group("bandeja_mano")
	bandeja.coger()
	var filete: RigidBody3D = load("res://escenas/alimentos/filete.tscn").instantiate()
	current_scene.add_child(filete)
	bandeja.recibir(filete, bandeja.global_position)
	for i in 30:
		await process_frame
	root.get_texture().get_image().save_png(dir + "/prep_bandeja.png")
	var cabeza := camara.get_parent() as Node3D
	cabeza.rotation.x = deg_to_rad(-60)
	camara.rotation.x = 0
	for i in 30:
		await process_frame
	root.get_texture().get_image().save_png(dir + "/prep_bandeja_abajo.png")
	print("CAPTURA OK ", jugador != null)
	PartidaCaptura.borrar()
	quit()
