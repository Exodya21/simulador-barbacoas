extends SceneTree
## Saca una captura del fuego: la parrilla encendida con llamas, la zona
## izquierda avivada (llamas altas y chispas), una hamburguesa que se hace
## (humo claro) y otra quemándose (humo oscuro).
##   CAPTURA=C:/ruta/fuego.png godot --path . --script res://herramientas/captura_fuego.gd
func _initialize() -> void:
	PartidaCaptura.usar(self)
	root.size = Vector2i(1280, 720)
	change_scene_to_file("res://escenas/patio_prueba.tscn")
	await process_frame
	await process_frame
	var r: RejillaCalor = current_scene.get_node("Parrilla/RejillaCalor")
	r.encender_dos_zonas()
	var h1 := current_scene.get_node("Hamburguesa1") as RigidBody3D
	var h2 := current_scene.get_node("Hamburguesa2") as RigidBody3D
	h1.global_position = r.to_global(Vector3(-0.15, 0.03, 0.1))
	h2.global_position = r.to_global(Vector3(0.45, 0.03, 0.1))
	current_scene.get_node("Hamburguesa3").queue_free()
	for i in 90:
		await physics_frame
	var quemada: CoccionComponente = h1.find_children("*", "CoccionComponente", true, false)[0]
	quemada.estado.grado[quemada.cara_apoyada] = 4.0
	# Avivar la zona izquierda mientras corre el fuego.
	var punto := r.to_global(Vector3(-0.55, 0, -0.1))
	for i in 150:
		r.avivar(punto, 1.0 / 60.0, 0.35)
		await physics_frame
	var cam := Camera3D.new()
	current_scene.add_child(cam)
	cam.global_position = r.global_position + Vector3(0.0, 0.6, 1.0)
	cam.look_at(r.global_position + Vector3(0, 0.12, -0.05))
	cam.fov = 55
	cam.make_current()
	for i in 20:
		r.avivar(punto, 1.0 / 60.0, 0.35)
		await process_frame
	var img := root.get_texture().get_image()
	img.save_png(OS.get_environment("CAPTURA"))
	print("CAPTURA OK")
	PartidaCaptura.borrar()
	quit()
