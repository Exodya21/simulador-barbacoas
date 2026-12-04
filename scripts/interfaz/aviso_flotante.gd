class_name AvisoFlotante
extends RefCounted
## Enseña un texto en una etiqueta 3D (encima de un objeto) durante unos
## segundos y la vuelve a esconder. Lo usan la conservadora, la bandeja de
## venta, los carteles de obra y la basura.


static func mostrar(etiqueta: Label3D, texto: String, segundos: float) -> void:
	if etiqueta == null:
		return
	etiqueta.text = texto
	etiqueta.visible = true
	await etiqueta.get_tree().create_timer(segundos).timeout
	# Si mientras tanto se ha enseñado otro texto, que lo esconda ese.
	if is_instance_valid(etiqueta) and etiqueta.text == texto:
		etiqueta.visible = false
