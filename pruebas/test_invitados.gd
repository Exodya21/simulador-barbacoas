extends PruebaBase
## Invitados con pedidos y puntuación: la nota de cada pieza (Pedido), los
## invitados que llegan a la mesa, piden, comen o se van enfadados, el pago a
## la Herencia, las comandas del HUD y el asado que empieza con brasas.

const HAMBURGUESA := "res://escenas/alimentos/hamburguesa.tscn"
const CHORIZO := "res://escenas/alimentos/chorizo.tscn"


func _ejecutar() -> void:
	change_scene_to_file("res://escenas/estancia/estancia.tscn")
	await process_frame
	await process_frame
	await _notas()
	await _asado()
	await _empieza_con_brasas()


## Una pieza nueva en `pos`, con el interior a `t_interior` °C y las caras de
## arriba y abajo con grado `grado`.
func _pieza(ruta: String, pos: Vector3, t_interior: float, grado := 2.0) -> RigidBody3D:
	var comida: RigidBody3D = load(ruta).instantiate()
	current_scene.add_child(comida)
	comida.global_position = pos
	await process_frame
	var c: CoccionComponente = comida.get_node("Coccion")
	c.estado.temperatura_interna = t_interior
	c.estado.grado[EstadoCoccion.Cara.ARRIBA] = grado
	c.estado.grado[EstadoCoccion.Cara.ABAJO] = grado
	return comida


func _notas() -> void:
	var hamburguesa: TipoAlimento = load("res://datos/alimentos/hamburguesa.tres")
	var pedido := Pedido.new(hamburguesa, "al punto")
	comprobar(pedido.texto() != "" and pedido.texto().begins_with(tr("ALIMENTO_hamburguesa")), "el pedido se lee (%s)" % pedido.texto())
	var lejos := Vector3(0, 1, 40)
	var perfecta := await _pieza(HAMBURGUESA, lejos, 63.0)
	perfecta.freeze = true
	var r := pedido.evaluar(perfecta, 1.0)
	comprobar(r.aceptada and r.nota == 5, "al punto, bien dorada y a tiempo: 5 (%d)" % r.nota)
	comprobar(r.pago == 1950, "un 5 paga el precio y un 30 %% de propina (%d)" % r.pago)
	comprobar(pedido.evaluar(perfecta, 0.0).nota == 4, "si casi se le acaba la paciencia, baja la nota")

	var c: CoccionComponente = perfecta.get_node("Coccion")
	c.estado.temperatura_interna = 72.0
	r = pedido.evaluar(perfecta, 1.0)
	comprobar(r.aceptada and r.nota == 3, "un punto de más: 3 (%d)" % r.nota)
	comprobar(r.pago == 900, "un 3 no lleva propina (%d)" % r.pago)
	c.estado.temperatura_interna = 63.0
	c.estado.grado[EstadoCoccion.Cara.ABAJO] = 4.2
	comprobar(pedido.evaluar(perfecta, 1.0).nota == 2, "con una cara quemada baja mucho")
	c.estado.temperatura_interna = 20.0
	r = pedido.evaluar(perfecta, 1.0)
	comprobar(not r.aceptada and r.motivo == "INVITADO_cruda", "cruda no la acepta")
	c.estado.temperatura_interna = 63.0
	c.estado.grado[EstadoCoccion.Cara.ABAJO] = 2.0
	perfecta.get_node("Suciedad").sucia = true
	r = pedido.evaluar(perfecta, 1.0)
	comprobar(not r.aceptada and r.motivo == "INVITADO_sucia", "sucia no la acepta")
	perfecta.queue_free()

	var chorizo := await _pieza(CHORIZO, lejos, 76.0)
	chorizo.freeze = true
	r = pedido.evaluar(chorizo, 1.0)
	comprobar(not r.aceptada and r.motivo == "INVITADO_no_pedi", "otra cosa que no ha pedido no la acepta")
	comprobar(Pedido.new(chorizo.get_node("Coccion").tipo, "hecho").evaluar(chorizo, 1.0).nota == 5, "el chorizo se pide hecho")
	chorizo.queue_free()

	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var menu: Array[TipoAlimento] = [hamburguesa]
	for i in 10:
		var p := Pedido.al_azar(menu, rng)
		comprobar(p.punto in hamburguesa.puntos_pedido, "al azar solo pide puntos que admite el alimento (%s)" % p.punto)


## Sienta al invitado sin esperar el paseo desde la tranquera.
func _sentar(inv: Invitado) -> void:
	inv.global_position = inv.camino[inv.camino.size() - 2]
	inv._tramo = inv.camino.size() - 1
	await esperar_fisica(1.0)


func _asado() -> void:
	var asado: Asado = current_scene.get_node("Asado")
	comprobar(asado != null and asado.platos.size() == Asado.INVITADOS, "la estancia tiene el asado con un plato por invitado")
	comprobar(not asado.en_marcha, "sin brasas no llega nadie")
	asado.automatico = false
	var h := Globales.herencia()
	var sonido := Globales.sonido()
	var hud: HudPedidos = asado.get_node("HudPedidos")
	var hamburguesa: TipoAlimento = load("res://datos/alimentos/hamburguesa.tres")

	asado.empezar()
	await frames_fisica(2)
	comprobar(asado.invitados.size() == 1, "al empezar llega el primero")
	var uno := asado.invitados[0]
	comprobar(uno.fase == Invitado.Fase.LLEGANDO, "llega andando")
	var desde := uno.global_position
	await frames_fisica(30)
	comprobar(uno.global_position.distance_to(desde) > 0.3, "anda por el camino")
	uno.pedido = Pedido.new(hamburguesa, "al punto")
	await _sentar(uno)
	comprobar(uno.fase == Invitado.Fase.ESPERANDO, "llega a su sitio y espera")
	comprobar(uno.global_position.distance_to(uno.camino[uno.camino.size() - 1]) < 0.01, "está en su sitio de la mesa")
	hud.actualizar()
	comprobar(", ".join(hud.lineas()).contains(uno.pedido.texto()), "su pedido sale en las comandas (%s)" % ", ".join(hud.lineas()))
	var antes := uno.paciencia
	await esperar_fisica(0.5)
	comprobar(uno.paciencia < antes, "la paciencia se va gastando")

	# En el plato: primero algo que no ha pedido, luego lo bueno.
	var plato := uno.plato.global_position
	var chorizo := await _pieza(CHORIZO, plato + Vector3(0, 0.08, 0), 76.0)
	await esperar_fisica(1.5)
	comprobar(uno.fase == Invitado.Fase.ESPERANDO and is_instance_valid(chorizo), "lo que no ha pedido lo deja en el plato")
	chorizo.queue_free()
	var dinero: int = h.dinero
	var ventas: int = sonido.cuenta.get(&"venta", 0)
	var buena := await _pieza(HAMBURGUESA, plato + Vector3(0, 0.08, 0), 63.0)
	await esperar_fisica(1.5)
	comprobar(uno.fase == Invitado.Fase.COMIENDO and uno.nota == 5, "lo que ha pedido se lo come y da un 5 (%d)" % uno.nota)
	comprobar(h.dinero == dinero + 1950, "paga a la herencia (%d)" % (h.dinero - dinero))
	comprobar(sonido.cuenta.get(&"venta", 0) == ventas + 1, "suena la caja al servir")
	comprobar(buena.freeze, "nadie se la puede quitar mientras come")
	await esperar_fisica(Invitado.TIEMPO_COMER + 0.5)
	comprobar(not is_instance_valid(buena), "se la acaba")
	comprobar(uno.fase == Invitado.Fase.YENDOSE, "y se va")
	hud.actualizar()
	comprobar(hud.lineas().is_empty(), "ya no sale en las comandas")

	# El segundo se cansa de esperar.
	var dos := asado.traer_siguiente()
	comprobar(dos != null and dos.plato == asado.platos[1], "el segundo va a su plato")
	await _sentar(dos)
	var avisos: Array[String] = []
	asado.aviso.connect(func(t: String) -> void: avisos.append(t))
	dos.paciencia = 0.05
	await esperar_fisica(0.3)
	comprobar(dos.fase == Invitado.Fase.YENDOSE and dos.nota == 0, "si se le acaba la paciencia se va enfadado")
	comprobar(avisos.size() == 1, "y avisa de que se ha ido sin comer")

	# El tercero come y se acaba el asado.
	var terminado := contar_senal(asado.terminado)
	var tres := asado.traer_siguiente()
	tres.pedido = Pedido.new(hamburguesa, "hecho")
	await _sentar(tres)
	await _pieza(HAMBURGUESA, tres.plato.global_position + Vector3(0, 0.08, 0), 63.0)
	await esperar_fisica(1.5)
	comprobar(tres.nota == 3, "pedida hecha y servida al punto: 3 (%d)" % tres.nota)
	comprobar(terminado[0] == 1 and not asado.en_marcha, "con los tres atendidos se acaba el asado")
	comprobar(is_equal_approx(asado.nota_media(), 8.0 / 3.0), "la nota media cuenta al que se fue con un 0 (%.2f)" % asado.nota_media())
	comprobar(asado.traer_siguiente() == null, "no viene nadie más")
	await esperar_fisica(Invitado.TIEMPO_COMER + 0.5)


func _empieza_con_brasas() -> void:
	var asado: Asado = current_scene.get_node("Asado")
	asado.automatico = true
	asado._hasta_siguiente = 0.0
	await frames_fisica(3)
	comprobar(not asado.en_marcha, "sin brasas no empieza otro")
	asado.rejilla.poner_brasas(0, 0, 1.0, 1.0)
	asado.rejilla._physics_process(0.1)
	await frames_fisica(3)
	comprobar(asado.hay_brasas() and asado.en_marcha, "con brasas llegan los invitados")
