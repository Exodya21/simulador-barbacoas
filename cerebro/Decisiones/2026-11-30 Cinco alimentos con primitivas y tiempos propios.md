---
tipo: decision
fecha: 2026-11-30
hora: 23:09
estado: aceptada
area: Diseño
---

# Cinco alimentos con primitivas y tiempos propios

**Decisión:** los 5 alimentos de la F2 (filete, chorizo, pollo, maíz y pimiento) se hacen con primitivas low-poly (caja, cápsula, cilindro y esfera achatada); el muslito lleva hueso y el pimiento rabo. Escenas en `escenas/alimentos/` y datos en `datos/alimentos/*.tres`. Cada uno tiene su `TipoAlimento` con tiempos y puntos propios:
- El pollo necesita 74 °C para estar al punto.
- El maíz y el pimiento empiezan a 18 °C (no salen de la nevera).
- La hamburguesa sigue igual.

Se generaron con un script de Python temporal que no queda en el repositorio. Hecho en `dev`, commit `4dce7bb` (subido a `origin/dev`), a falta del playtest del usuario.

**Motivo:** el usuario pidió empezar por los 5 alimentos del Roadmap. Las primitivas siguen la línea de [[2026-11-27 Escenario construido desde código con primitivas]].

**Alternativas descartadas:** (pendiente de confirmar)

**Cambio (09-12-2026):** los tiempos y puntos propios del filete, el chorizo y el pollo se sustituyen, de momento, por los de la hamburguesa → [[2026-12-09 Las carnes se cocinan como la hamburguesa de momento]]. El maíz y el pimiento siguen igual.

Relacionado: [[2026-11-30 Un shader de cocción común a todos los alimentos]] · [[2026-11-30 Comprar alimentos en cajas de producto]] · [[Roadmap]] · [[2026-11-30]]
