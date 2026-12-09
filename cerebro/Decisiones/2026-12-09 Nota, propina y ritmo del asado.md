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

**Cambios tras el primer playtest (09-12-2026, 22:17; aceptados por el usuario, que los pidió):**
- **Paciencia de 5 min (300 s)**, antes 6 min (360 s). El usuario: «El tiempo de espera se podría bajar a 5 minutos».
- **Nota = 5 × punto × caras × espera.** Se quita la sal de la nota de los pedidos (antes ×0,8 si le faltaba sal en una cara). El usuario: «Las notas tienen que depender de cómo esté hecha la carne y si esperó mucho tiempo».
- **La espera pesa más:** 1 con más de media paciencia y baja hasta 0,5 al acabarse (antes hasta 0,7). Función estática `Pedido.factor_espera()`.
- Con esto la sal no cuenta en ninguna nota ni precio: el pendiente «que la sal cuente en la puntuación» vuelve a quedar abierto, si el usuario lo quiere.
- Lo anterior de la lista de arriba (sal 0,8, espera desde 0,7, paciencia 360 s) queda sustituido por esto.

**Cambio de las 22:33 (09-12-2026; aceptado por el usuario, que lo pidió):** la sal vuelve a contar, pero según lo que pide cada cliente → [[2026-12-09 El cliente pide con sal o sin sal]].
- **Nota = 5 × punto × caras × sal × espera.** Sal (`Pedido.factor_sal()`, cuenta las caras saladas): pedida con sal → dos caras o más 1, una 0,8, ninguna 0,6; pedida sin sal y salada → 0,6.
- Sustituye a la nota sin sal de las 22:17. La sal sigue sin contar en el precio de la bandeja de venta.

**Estado:** lo inicial, en `dev`, commit `9b8fc6d`, subido a `origin/dev` el 09-12-2026. Los cambios del playtest y la sal en el pedido, en `dev`, commit `9b0334b`, subido a `origin/dev` el 10-12-2026, a falta de que el usuario los pruebe. Paciencia y fórmula de la nota, aceptadas por el usuario; propina y ritmo (3 invitados, uno cada 25 s, otro asado al minuto) siguen propuestos.

Relacionado: [[Roadmap]] · [[Arquitectura]] · [[Mecánicas]] · [[2026-12-09 Los invitados llegan solos cuando hay brasas]] · [[2026-12-09 La nota se escribe sin estrellas]] · [[2026-12-09]]
