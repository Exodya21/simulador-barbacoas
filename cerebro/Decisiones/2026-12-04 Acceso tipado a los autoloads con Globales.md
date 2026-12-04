---
tipo: decision
fecha: 2026-12-04
hora: 21:44
estado: aceptada
area: Técnico
---

# Acceso tipado a los autoloads con Globales

**Decisión:** los autoloads nuestros tienen nombre de clase (`EstadoCinturon` para `Cinturon`, `EstadoHerencia` para `Herencia`, `EstadoDepuracion` para `Depuracion` y `EstadoEquipo` para `Equipo`; no puede ser el mismo nombre que el autoload) y se piden a la clase estática nueva `Globales` (`scripts/globales.gd`): `cinturon()`, `herencia()`, `depuracion()`, `equipo()`, `depurando()` (si F3 está activa) e `input_router()` (el de Cogito, sin tipo). Devuelven el autoload con su clase, o `null`, y funcionan también antes de entrar en el árbol (usan `Engine.get_main_loop()`), así que valen para pruebas y herramientas. Es el punto 6 de la [[Auditoría de código 2026-12-04]]. Commit `4471b8e`, subido a `origin/dev`.

**Motivo:** los autoloads se buscaban por texto con `get_node_or_null("/root/…")` en muchos sitios (24 accesos en 14 archivos), sin tipo y repitiendo la ruta.

**Alternativas descartadas:**
- Usar directamente los nombres globales de los autoloads (`Cinturon.guardar(…)`): las clases con `class_name` que usan las pruebas se compilan antes de que existan los autoloads, y eso habría roto las pruebas. Con `Globales` el autoload se busca cuando se usa.

**Detalles:**
- Ya no queda ningún `get_node_or_null("/root/…")` en los scripts.
- `_herencia()` y `_cinturon()` devuelven ahora su clase.
- `HERENCIA.formatear` (con `preload` del script) pasa a ser `EstadoHerencia.formatear`.
- Las pruebas siguen usando `root.get_node("…")` sin tipo; funciona igual.
- `test_ayudantes` (15) comprueba que `Globales` da cada autoload con su clase.

Relacionado: [[Auditoría de código 2026-12-04]] · [[Arquitectura]] · [[2026-12-04 Capas y avisos al jugador en clases comunes]] · [[2026-12-04]]
