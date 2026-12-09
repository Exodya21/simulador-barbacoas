extends SceneTree
## Saca una captura de la mesa con los tres invitados sentados esperando su
## pedido (bocadillo y barra de paciencia) y las comandas arriba a la izquierda.
##   CAPTURA=C:/ruta/invitados.png godot --path . --script res://herramientas/captura_invitados.gd
func _initialize() -> void:
	PartidaCaptura.usar(self)
	root.size = Vector2i(1280, 720)
	change_scene_to_file("res://escenas/estancia/estancia.tscn")
	await process_frame
	await process_frame
	var hud := current_scene.get_node_or_null("HudEstancia")
	if hud and hud.get("_carta"):
		hud._carta.queue_free()
	var asado: Asado = current_scene.get_node("Asado")
	asado.automatico = false
	asado.empezar()
	for i in Asado.INVITADOS:
		var inv := asado.invitados[i] if i < asado.invitados.size() else asado.traer_siguiente()
		await physics_frame
		inv.global_position = inv.camino[inv.camino.size() - 2]
		inv._tramo = inv.camino.size() - 1
	for i in 60:
		await physics_frame
	asado.invitados[1].paciencia *= 0.35
	var cam := Camera3D.new()
	current_scene.add_child(cam)
	var m := PlanoEstancia.MESA
	cam.global_position = m + Vector3(-3.4, 1.7, -2.6)
	cam.look_at(m + Vector3(-3.4, 1.1, 1.2))
	cam.fov = 70
	cam.make_current()
	for i in 20:
		await process_frame
	root.get_texture().get_image().save_png(OS.get_environment("CAPTURA"))
	print("CAPTURA OK")
	PartidaCaptura.borrar()
	quit()
