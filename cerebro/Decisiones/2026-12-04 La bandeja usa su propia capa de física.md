---
tipo: decision
fecha: 2026-12-04
hora: 21:48
estado: aceptada
area: Técnico
---

# La bandeja usa su propia capa de física

**Decisión:** la bandeja de mano y la comida que lleva pasan de la capa de física 6 a la **capa 8**, reservada para ellas:
- Constante `BandejaMano.CAPA_EN_MANO = 1 << 7`, con el nombre «BandejaMano» en `layer_names` de `project.godot`.
- Se comprobó que ninguna máscara del proyecto (de Cogito ni nuestra) incluye la capa 8.
- Las pinzas y el salero usan la constante de `BandejaMano` en vez de repetir el número.
- La prueba `test_preparacion` (53 comprobaciones) comprueba ahora de verdad que la capa de la comida y de la bandeja no está en la máscara del jugador ni en la de ningún cuerpo de la escena.

Hecho en `dev`, commit `9dfa29c` («F2: bandeja en su propia capa y cinturón guardado con la partida»), subido a `origin/dev`.

**Motivo:** fallo de prioridad alta de la [[Auditoría de código 2026-12-04]]. La capa 6 es «NPC» y está en la máscara del jugador (33 = capas 1 y 6), así que la bandeja podía chocar con el jugador y con los futuros invitados. La prueba anterior solo miraba el número de capa, no las máscaras.

**Alternativas descartadas:** (pendiente de confirmar)

**Ajusta a:** [[2026-11-30 Bandeja en la mano izquierda y comida solo con pinzas]] (allí se decidió la capa 6).

Relacionado: [[2026-11-24 La comida no choca con el jugador]] · [[Arquitectura]] · [[2026-12-04]]
