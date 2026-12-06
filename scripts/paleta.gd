class_name Paleta
extends RefCounted
## Paleta low-poly del juego (propuesta F0, pendiente de aprobar en el GDD).
## Colores planos: el estilo se apoya en la forma y la luz, no en texturas.
##
## Regla: ningún color se escribe suelto en el código («Color("…")» en medio
## de una función). Se usa uno de aquí, o una constante con nombre (los del
## escenario van en EstanciaPiezas). Para la interfaz con transparencia:
## Color(Paleta.CARBON, 0.8). Lo vigila pruebas/test_ayudantes.gd.

# Fuego y brasas
const BRASA := Color("e8772e")
const LLAMA := Color("f5c04a")
const CARBON := Color("2b2a2e")
const CENIZA := Color("9a948c")
## Humo claro (carbón prendiendo, carne en su punto) y humo de algo quemándose.
const HUMO := Color("dcd6cf")
const HUMO_QUEMADO := Color("4a4541")
## Chispas que suben al avivar o volcar las brasas.
const CHISPA := Color("ffb347")

# Parrilla y patio
const METAL := Color("5a5f66")
const LADRILLO := Color("b5533c")
const MADERA := Color("8a5a3b")
const CESPED := Color("6fa34b")
const MANTEL := Color("f3e6cf")

# Cielo
const CIELO_DIA := Color("6c9bd2")
const CIELO_ATARDECER := Color("f2a07b")

# Cocción (crudo → al punto → quemado)
const CARNE_CRUDA := Color("d9556b")
const CARNE_SELLADA := Color("b0603a")
const CARNE_HECHA := Color("8b4a2b")
const CARNE_QUEMADA := Color("2e1e17")
