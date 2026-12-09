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
	_carnes_como_hamburguesa()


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
	comprobar(pedido.evaluar(perfecta, 0.5).nota == 5, "con media paciencia aún no resta")
	comprobar(pedido.evaluar(perfecta, 0.0).nota == 3, "si se le acaba la paciencia, baja la nota (%d)" % pedido.evaluar(perfecta, 0.0).nota)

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
	_sal(pedido, perfecta)
	perfecta.get_node("Suciedad").sucia = true
	r = pedido.evaluar(perfecta, 1.0)
	comprobar(not r.aceptada and r.motivo == "INVITADO_sucia", "sucia no la acepta")
	perfecta.queue_free()

	var chorizo := await _pieza(CHORIZO, lejos, 76.0)
	chorizo.freeze = true
	r = pedido.evaluar(chorizo, 1.0)
	comprobar(not r.aceptada and r.motivo == "INVITADO_no_pedi", "otra cosa que no ha pedido no la acepta")
	comprobar(Pedido.new(chorizo.get_node("Coccion").tipo, "hecho").evaluar(chorizo, 1.0).nota == 5, "el chorizo hecho se puntúa igual que la hamburguesa")
	chorizo.queue_free()

	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var menu: Array[TipoAlimento] = [hamburguesa]
	for i in 10:
		var p := Pedido.al_azar(menu, rng)
		comprobar(p.punto in hamburguesa.puntos_pedido, "al azar solo pide puntos que admite el alimento (%s)" % p.punto)


## Con sal o sin sal: sale en el pedido y cuenta en la nota.
func _sal(sin_sal: Pedido, pieza: RigidBody3D) -> void:
	var c: CoccionComponente = pieza.get_node("Coccion")
	var con_sal := Pedido.new(sin_sal.tipo, sin_sal.punto, true)
	comprobar(sin_sal.texto().ends_with(tr("PEDIDO_sin_sal")) and con_sal.texto().ends_with(tr("PEDIDO_con_sal")), "el pedido dice si la quiere con sal o sin sal (%s)" % con_sal.texto())
	comprobar(sin_sal.evaluar(pieza, 1.0).nota == 5 and con_sal.evaluar(pieza, 1.0).nota == 3, "pedida con sal y sin salar baja a 3")
	c.salada[EstadoCoccion.Cara.ARRIBA] = 1
	comprobar(con_sal.evaluar(pieza, 1.0).nota == 4, "salada por una cara: 4")
	c.salada[EstadoCoccion.Cara.ABAJO] = 1
	comprobar(con_sal.evaluar(pieza, 1.0).nota == 5, "salada por las dos caras: 5")
	comprobar(sin_sal.evaluar(pieza, 1.0).nota == 3, "pedida sin sal y salada baja a 3")
	c.salada.fill(0)
	var filete: TipoAlimento = load("res://datos/alimentos/filete.tres")
	comprobar(Pedido.new(filete, "al punto").con_sal, "el filete se pide siempre con sal")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var con := 0
	for i in 40:
		if Pedido.al_azar([sin_sal.tipo] as Array[TipoAlimento], rng).con_sal:
			con += 1
	comprobar(con > 5 and con < 35, "al azar unos la piden con sal y otros sin (%d de 40)" % con)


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
	var barra_antes := hud.barra(uno)
	comprobar(barra_antes > 0.9, "su comanda tiene la barra de tiempo casi llena (%.2f)" % barra_antes)
	await esperar_fisica(0.5)
	await process_frame
	comprobar(uno.paciencia < antes, "la paciencia se va gastando")
	comprobar(hud.barra(uno) < barra_antes, "y la barra va bajando")
	comprobar(not ", ".join(hud.lineas()).contains("%"), "el tiempo ya no sale en porcentaje")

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
	_platos_al_alcance(asado)


## Los platos están al borde del lado del quincho (norte, -Z), donde se
## ponen los invitados, para llegar con las pinzas sin cruzar la mesa.
func _platos_al_alcance(asado: Asado) -> void:
	var mesa := PlanoEstancia.MESA
	for p in asado.platos:
		comprobar(p.global_position.z < mesa.z - 0.3, "el plato está al borde del lado del quincho (%.2f)" % p.global_position.z)
	comprobar(Asado.DE_PIE_Z < 0.0, "los invitados se ponen del lado del quincho")


## Las carnes se cocinan, de momento, con los mismos valores que la hamburguesa.
func _carnes_como_hamburguesa() -> void:
	var h: TipoAlimento = load("res://datos/alimentos/hamburguesa.tres")
	for nombre in ["filete", "chorizo", "pollo"]:
		var t: TipoAlimento = load("res://datos/alimentos/%s.tres" % nombre)
		var iguales := t.segundos_por_grado == h.segundos_por_grado and t.conduccion == h.conduccion 			and t.temperatura_inicial == h.temperatura_inicial and t.punto_poco_hecho == h.punto_poco_hecho 			and t.punto_al_punto == h.punto_al_punto and t.punto_hecho == h.punto_hecho 			and t.punto_pasado == h.punto_pasado and t.puntos_pedido == h.puntos_pedido
		comprobar(iguales, "el %s se cocina como la hamburguesa" % nombre)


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
