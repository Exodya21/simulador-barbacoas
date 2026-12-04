---
tipo: decision
fecha: 2026-12-04
hora: 21:56
estado: aceptada
area: Técnico
---

# Capas y avisos al jugador en clases comunes

**Decisión:** las capas de física y el acceso al jugador viven cada uno en un solo sitio, con tres clases nuevas:
- `Capas` (`scripts/capas.gd`): ENTORNO, INTERACTUABLES, AGUA, NO_FISICOS, JUGADOR, NPC, BANDEJA_MANO (capa 8) y MIRA (entorno y objetos, lo que ven los rayos de los utensilios). Coincide con `layer_names` de `project.godot`. Los scripts ya no escriben `1 << n` a mano; las escenas `.tscn` siguen con números, porque ahí no se pueden usar constantes.
- `Jugador` (`scripts/jugador/jugador.gd`), clase estática: `nodo()`, `interaccion()` (el `PlayerInteractionComponent`), `avisar(arbol, clave)` (`send_hint` traducido), `mirado()` (el interactuable que tiene delante) y `lleva_algo()` (lleva algo cogido con E). No usa tipos de Cogito.
- `AvisoFlotante` (`scripts/interfaz/aviso_flotante.gd`), clase estática: enseña un texto en una `Label3D` unos segundos. Un aviso viejo ya no esconde uno nuevo.

**Motivo:** son los puntos 4 y 5 de la [[Auditoría de código 2026-12-04]]: los números de capa estaban repetidos en varios archivos (así se coló la bandeja en la capa 6 «NPC») y los avisos al jugador estaban copiados en muchos sitios con accesos por texto (`get`/`has_method`/`set`). `Jugador` va sin tipos de Cogito para que sirva también en las pruebas, que no siempre tienen jugador. Es una clase estática y no un autoload porque no guarda ningún estado: solo busca al jugador cuando hace falta. Un autoload no aportaba nada y habría que registrarlo en `project.godot` y en las tres ramas. Además, una clase estática se puede usar directamente en las pruebas sin depender del orden de carga de los autoloads.

**Alternativas descartadas:**
- El autoload `Avisos` que proponía la auditoría: no aportaba nada porque no hay estado que guardar, había que registrarlo en `project.godot` y en las tres ramas, y las pruebas dependerían del orden de carga de los autoloads.
- Dejar las copias como estaban: cada una podía fallar por su lado; por ejemplo, dos avisos seguidos podían hacer que el primero escondiera el segundo antes de tiempo.

Hecho en `dev`, commit `a966417` («Auditoría: capas de física y avisos al jugador en clases comunes»), subido a `origin/dev` a petición del usuario.

Relacionado: [[Auditoría de código 2026-12-04]] · [[Arquitectura]] · [[2026-12-04 La bandeja usa su propia capa de física]] · [[2026-12-04]]
