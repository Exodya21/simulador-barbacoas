class_name Capas
extends RefCounted
## Capas de física del proyecto, en un solo sitio. Son las de
## project.godot → layer_names (las seis primeras las define Cogito).
## Usa estas constantes en vez de escribir `1 << n` a mano: así se ve qué
## capa es y no se cuela una que no toca (como pasó con la bandeja y la 6).
##
## Ojo: el jugador de Cogito choca con ENTORNO y NPC (máscara 33).

const ENTORNO := 1 << 0
const INTERACTUABLES := 1 << 1
const AGUA := 1 << 2
const NO_FISICOS := 1 << 3
const JUGADOR := 1 << 4
const NPC := 1 << 5
## La bandeja de la mano izquierda y lo que lleva: ninguna máscara la
## incluye, así que no choca con nada; solo la ven los rayos que la piden.
const BANDEJA_MANO := 1 << 7

## Lo que ven los rayos de los utensilios: el escenario y los objetos.
const MIRA := ENTORNO | INTERACTUABLES
