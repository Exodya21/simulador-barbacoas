extends SceneTree
## Huella de la estancia construida (nodos, posiciones, mallas, colores y
## formas), en ruinas y reformada, para comprobar que un cambio de código no
## cambia lo que se construye. Uso: godot --headless --path . --script res://herramientas/huella_estancia.gd
func _initialize() -> void:
	var script := load("res://scripts/estancia/estancia.gd")
	var estancia := Node3D.new()
	estancia.set_script(script)
	root.add_child(estancia)
	await process_frame
	var ruina := _huella(estancia)
	var h: Node = root.get_node("Herencia")
	h.ruta_guardado = "user://huella.cfg"
	for r in h.CATALOGO:
		h.hechas.append(r.id)
	estancia.construir()
	await process_frame
	var reformada := _huella(estancia)
	h.hechas.clear()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://huella.cfg"))
	print("HUELLA ruina=%s reformada=%s" % [ruina, reformada])
	quit()


func _huella(raiz: Node) -> String:
	var partes := PackedStringArray()
	for n in raiz.find_children("*", "", true, false):
		var linea := n.get_class()
		if n is Node3D:
			var t: Transform3D = (n as Node3D).global_transform
			linea += " %.3v %.3v %.3v %.3v" % [t.origin, t.basis.x, t.basis.y, t.basis.z]
		if n is MeshInstance3D and n.mesh:
			linea += " %s %s" % [n.mesh.get_class(), n.mesh.get_aabb()]
			var m = n.material_override
			if m is StandardMaterial3D:
				linea += " %s" % m.albedo_color
		if n is MultiMeshInstance3D and n.multimesh:
			linea += " multi %d %s" % [n.multimesh.instance_count, n.multimesh.get_aabb()]
		if n is CollisionShape3D and n.shape:
			linea += " %s" % n.shape.get_debug_mesh().get_aabb()
		if n is Light3D:
			linea += " luz %.2f %s" % [n.light_energy, n.light_color]
		if n is Label3D:
			linea += " " + n.text
		partes.append(linea)
	return "%d nodos, %s" % [partes.size(), "\n".join(partes).md5_text()]
