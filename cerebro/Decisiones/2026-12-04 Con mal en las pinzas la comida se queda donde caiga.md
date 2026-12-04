---
tipo: decision
fecha: 2026-12-04
hora: 23:28
estado: aceptada
area: Diseño
---

# Con «mal» en las pinzas la comida se queda donde caiga

**Decisión:** si el minijuego de dar la vuelta con las pinzas sale «mal», la comida sale disparada y se queda donde caiga: en el suelo, encima de la obra de la parrilla (y = 1,03) o encima del saco de carbón (y = 0,57). Lo que cuenta es que sale de la parrilla y deja de cocinarse (`cara_apoyada == -1`), que es lo que ya comprueba `test_pinzas` con la semilla fija (commit `509fed5` en `dev`). No se cambia ni el código ni la prueba. En palabras del usuario: «que se quede como ya está».

**Motivo:** así ya funciona bien y es físicamente creíble. Forzarla a llegar al suelo daría un comportamiento artificial.

**Alternativas descartadas:**
- Obligar a que la comida llegue siempre al suelo, por ejemplo apuntando el lanzamiento lejos de la obra y del saco: comportamiento artificial y cambio de juego innecesario.

Relacionado: [[Mecánicas]] · [[Auditoría de código 2026-12-04]] · [[2026-11-23 Comida caída al suelo sucia, mancha y basura]] · [[2026-12-04]]
