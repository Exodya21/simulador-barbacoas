---
tipo: decision
fecha: 2026-12-09
hora: 19:48
estado: propuesta
area: Diseño
---

# Nota, propina y ritmo del asado

**Decisión:**
- **Nota de 1 a 5** = 5 × punto × caras × sal × espera:
  - Punto: exacto 1; uno al lado 0,6; dos 0,3; tres 0,15.
  - Caras de arriba y abajo (`BandejaVenta.factor_caras`): quemada 0,3, pasada 0,75, sin sellar 0,6.
  - Sal: 0,8 si la pieza lleva sal y le falta en una cara. Así la sal ya cuenta en la puntuación de los pedidos.
  - Espera: de 0,7 sin paciencia a 1 con más de la mitad de la paciencia.
- **Pago** = `precio_venta` × nota / 5; propina de +10 % con nota 4 y +30 % con 5; redondeado a 50.
- No se acepta la comida cruda, sucia ni de otro alimento. Si se acaba la paciencia, el invitado se va enfadado con nota 0.
- **Ritmo:** 3 invitados por asado, uno cada 25 s, paciencia de 6 min (360 s); al atender a los 3, resumen (nota media y lo cobrado) y otro asado al minuto si sigue habiendo brasas.

**Motivo:** primeros valores para tener el bucle completo de pedido, punto y cobro. Todo queda para balancear en playtest. Propuesta a falta del playtest del usuario.

**Alternativas descartadas:** (pendiente de confirmar)

**Estado:** en `dev`, commit `9b8fc6d`, subido a `origin/dev` el 09-12-2026; a falta del playtest del usuario.

Relacionado: [[Roadmap]] · [[Arquitectura]] · [[Mecánicas]] · [[2026-12-09 Los invitados llegan solos cuando hay brasas]] · [[2026-12-09 La nota se escribe sin estrellas]] · [[2026-12-09]]
