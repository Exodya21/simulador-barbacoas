---
tipo: decision
fecha: 2026-11-30
hora: 23:09
estado: aceptada
area: Técnico
---

# Un shader de cocción común a todos los alimentos

**Decisión:** el shader por caras de la hamburguesa (`shaders/coccion.gdshader`, de crudo a sellado, dorado, pasado y quemado) se generaliza para servir a todos los alimentos. Cada alimento pone sus colores en su material y ajusta parámetros propios:
- `intensidad_grano` y `escala_grano` (la mazorca tiene granos grandes; el pimiento es casi liso).
- `intensidad_marcas` (marcas de la parrilla).
- Veta de grasa con `grasa_desde_z`: crema en crudo y dorada al hacerse (la usa el filete).
- `tumbado`, para piezas alargadas con la malla girada (chorizo, muslito, mazorca): pasa a coordenadas del cuerpo para saber qué cara es la de arriba.
- Sal: motas blancas en las caras saladas, con los instance uniforms `sal_arriba` y `sal_abajo`.

Hecho en `dev`, commit `4dce7bb` (subido a `origin/dev`), a falta del playtest del usuario.

**Motivo:** el usuario pidió empezar por los 5 alimentos y el shader de cocción; con un solo shader la lógica de las caras se escribe una vez.

**Alternativas descartadas:**
- Un shader por alimento: habría duplicado la lógica de las caras.

Relacionado: [[2026-11-22 Cocción por caras con superficie e interior]] · [[2026-11-30 Cinco alimentos con primitivas y tiempos propios]] · [[2026-11-30 Filete cortado del lomo alto y salado por las dos caras]] · [[Arquitectura]] · [[Roadmap]] · [[2026-11-30]]
