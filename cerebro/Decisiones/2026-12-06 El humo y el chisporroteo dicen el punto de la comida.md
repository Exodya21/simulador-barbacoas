---
tipo: decision
fecha: 2026-12-06
hora: 11:57
estado: aceptada
area: Diseño
---

# El humo y el chisporroteo dicen el punto de la comida

**Decisión:** en la parrilla caliente la comida chisporrotea y echa humo, y los dos dicen cómo va (`CoccionEfectos`, `scripts/coccion/coccion_efectos.gd`, hijo «Efectos» de `CoccionComponente`):
- El chisporroteo suena de 90 °C a 230 °C de rejilla, más fuerte cuanto más caliente. Cada pieza tiene un tono algo distinto.
- El humo es claro (`Paleta.HUMO`) mientras se hace y se vuelve oscuro y más espeso (`Paleta.HUMO_QUEMADO`) cuando la cara apoyada pasa del grado 2,6 (pasado o quemado).

**Motivo:** el [[GDD]] pide «Leer la comida»: el punto se sabe por el color, el sonido y el termómetro, no por una barra. Así se lee también por el oído y el humo.

**Alternativas descartadas:** (pendiente de confirmar)

**Commit:** `9e531f5` («F2: humo, llamas, chispas y audio»), subido a `origin/dev`.

Relacionado: [[GDD]] · [[Mecánicas]] · [[2026-12-06 Un autoload Sonido escucha las señales de evento]] · [[2026-12-06]]
