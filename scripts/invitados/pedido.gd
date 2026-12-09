class_name Pedido
extends RefCounted
## Lo que pide un invitado (un alimento, su punto y si lo quiere con sal o
## sin sal) y la nota que le da a la pieza que le sirven. Sin nodos, para
## poder probarlo solo.
##
## Nota de 1 a 5 = 5 × punto × caras × sal × espera. Cuenta cómo está hecha
## la pieza, la sal y lo que ha esperado el invitado:
## - **Punto**: el pedido vale 1; uno al lado, 0,6; dos al lado, 0,3.
## - **Caras** (arriba y abajo): como en la bandeja de venta (quemada, pasada
##   o sin sellar restan).
## - **Sal** (se cuentan las caras saladas con el salero): si la pide, dos
##   caras o más 1, una 0,8, ninguna 0,6; si la pide sin sal y tiene, 0,6.
## - **Espera**: con más de media paciencia, 1; luego baja hasta 0,5 cuando
##   se le acaba.
## Pago = precio de venta × nota / 5, más propina con 4 (10 %) o 5 (30 %).
## Cruda, sucia u otra cosa que no ha pedido: no la acepta.

## Los puntos del interior en orden, para ver lo lejos que está del pedido.
const PUNTOS: Array[String] = ["poco hecho", "al punto", "hecho", "muy hecho"]
## Propina según la nota.
const PROPINA := {4: 0.1, 5: 0.3}

var tipo: TipoAlimento
## Punto del interior que quiere (uno de PUNTOS).
var punto: String
## Si lo quiere salado (con el salero) o sin sal.
var con_sal: bool


func _init(p_tipo: TipoAlimento, p_punto: String, p_con_sal := false) -> void:
	tipo = p_tipo
	punto = p_punto
	# Lo que lleva sal siempre (el filete) se pide siempre con sal.
	con_sal = p_con_sal or tipo.lleva_sal


## Un pedido al azar del menú, con uno de los puntos que admite cada alimento
## y, la mitad de las veces, con sal.
static func al_azar(menu: Array[TipoAlimento], rng: RandomNumberGenerator) -> Pedido:
	var t: TipoAlimento = menu[rng.randi() % menu.size()]
	var puntos := t.puntos_pedido
	return Pedido.new(t, puntos[rng.randi() % puntos.size()], rng.randf() < 0.5)


## «Hamburguesa · al punto · con sal» (el punto aparte para que no choque el
## género). Con `en_dos_lineas`, la sal va en otra línea (encima del invitado).
func texto(en_dos_lineas := false) -> String:
	return "%s · %s%s%s" % [tr(tipo.nombre), tr("PUNTO_" + punto.replace(" ", "_")),
		"
" if en_dos_lineas else " · ", tr("PEDIDO_con_sal" if con_sal else "PEDIDO_sin_sal")]


## Nota que le da a `comida` con `paciencia` (de 0 a 1) aún por gastar.
## Devuelve {aceptada, motivo, nota, pago}; `motivo` es la clave del aviso
## cuando no la acepta (o "" si la acepta).
func evaluar(comida: Node, paciencia: float) -> Dictionary:
	var r := {"aceptada": false, "motivo": "", "nota": 0, "pago": 0}
	var coccion := comida.get_node_or_null("Coccion")
	if coccion == null or coccion.estado == null:
		r.motivo = "INVITADO_no_es_comida"
		return r
	var estado: EstadoCoccion = coccion.estado
	if estado.tipo != tipo:
		r.motivo = "INVITADO_no_pedi"
		return r
	var suciedad := comida.get_node_or_null("Suciedad")
	if suciedad and suciedad.sucia:
		r.motivo = "INVITADO_sucia"
		return r
	var tiene := estado.punto_interior()
	if tiene == "crudo":
		r.motivo = "INVITADO_cruda"
		return r
	var factor := factor_punto(tiene) * BandejaVenta.factor_caras(estado)
	factor *= factor_sal(coccion.salada)
	factor *= factor_espera(paciencia)
	var nota := clampi(roundi(5.0 * factor), 1, 5)
	var pago: float = tipo.precio_venta * nota / 5.0 * (1.0 + PROPINA.get(nota, 0.0))
	r.aceptada = true
	r.nota = nota
	r.pago = int(round(pago / 50.0)) * 50
	return r


## Lo que resta la sal según las caras saladas (`salada`, una por cara).
func factor_sal(salada: PackedByteArray) -> float:
	var caras := 0
	for s in salada:
		caras += s
	if not con_sal:
		return 1.0 if caras == 0 else 0.6
	return [0.6, 0.8, 1.0][mini(caras, 2)]


## Lo que resta la espera: 1 con más de media paciencia; luego baja hasta 0,5
## cuando se le acaba.
static func factor_espera(paciencia: float) -> float:
	return lerpf(0.5, 1.0, clampf(paciencia * 2.0, 0.0, 1.0))


## Lo que vale `tiene` frente al punto pedido: 1, 0,6, 0,3 o 0,15.
func factor_punto(tiene: String) -> float:
	var distancia := absi(PUNTOS.find(tiene) - PUNTOS.find(punto))
	return [1.0, 0.6, 0.3, 0.15][clampi(distancia, 0, 3)]
