---
tipo: decision
fecha: 2026-12-04
hora: 22:44
estado: aceptada
area: Técnico
---

# Seleccionar y alternar separados en el cinturón

**Decisión:** API más clara en el cinturón y los utensilios (punto 7 de la [[Auditoría de código 2026-12-04]]; commit `4471b8e`, subido a `origin/dev`):
- `Cinturon.seleccionar(i)` siempre saca a la mano el del hueco `i`; ya no lo guarda si ya estaba en la mano.
- Nuevo `Cinturon.alternar(i)`, que es lo que hacen las teclas 1–4: si ya lo llevas, lo guarda. Para el jugador no cambia nada.
- Nuevo `Cinturon.manos_libres()`, y `sacar(id)` se simplifica.
- En `UtensilioMano`, `jugador_lleva_algo()` pasa a ser `puede_usarse()`: devuelve true si va en la mano, el inventario está cerrado y no se lleva nada cogido con E. La usan todos los utensilios (abanico, chimenea, magiclick, pala, cuchillo, salero y pinzas).

**Motivo:** la auditoría las marcó como API engañosa: `seleccionar(i)` deseleccionaba si el hueco ya estaba elegido, y `jugador_lleva_algo()` ya significaba también «inventario abierto».

**Alternativas descartadas:**
- Dejar `seleccionar(i)` como estaba y solo explicarlo mejor en el comentario: el nombre seguiría engañando (ya hizo fallar una prueba).
- Un parámetro, `seleccionar(i, alternar := false)`: un booleano esconde en la llamada lo que hace; dos funciones con nombre propio se leen mejor.
- Para `puede_usarse()`, mantener `jugador_lleva_algo()` y añadir aparte `inventario_abierto()`: habría que comprobar dos cosas en cada utensilio y es fácil olvidarse de una; una sola función con todas las condiciones es más segura.

**Pruebas:** `test_cinturon` (93) tiene una comprobación nueva: seleccionar dos veces el mismo hueco lo deja en la mano.

Relacionado: [[Auditoría de código 2026-12-04]] · [[Arquitectura]] · [[2026-11-27 Cinturón de utensilios con 4 huecos]] · [[2026-12-04]]
