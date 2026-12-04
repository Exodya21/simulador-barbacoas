extends SceneTree
## Captura de la pantalla del inventario abierta (Tab) en el patio.
##   CAPTURA=/ruta/inventario.png godot --path . --script res://herramientas/captura_inventario.gd
func _initialize() -> void:
	PartidaCaptura.usar(self)
	root.size = Vector2i(1280, 720)
	change_scene_to_file("res://escenas/patio_prueba.tscn")
	for i in 20:
		await process_frame
	var hud: Node = current_scene.find_child("InventarioHud", true, false)
	hud.abrir()
	for i in 10:
		await process_frame
	root.get_texture().get_image().save_png(OS.get_environment("CAPTURA"))
	hud.cerrar()
	print("CAPTURA OK")
	PartidaCaptura.borrar()
	quit()
