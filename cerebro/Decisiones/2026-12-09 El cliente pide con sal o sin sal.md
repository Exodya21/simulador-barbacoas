---
tipo: decision
fecha: 2026-12-09
hora: 22:33
estado: aceptada
area: Diseño
---

# El cliente pide con sal o sin sal

**Decisión:**
- Cada pedido dice si el cliente lo quiere **con sal o sin sal** (`Pedido.con_sal`). Al azar, la mitad de las veces con sal; lo que lleva sal siempre (`TipoAlimento.lleva_sal`, el filete) se pide siempre con sal.
- El texto lo dice: «Hamburguesa · al punto · con sal» / «· sin sal» (claves `PEDIDO_con_sal` y `PEDIDO_sin_sal` en es/en/de). Encima del invitado la sal va en una segunda línea (`Pedido.texto(true)`) para que los bocadillos no se pisen; el aviso del invitado sube a 2,6 m.
- La sal vuelve a contar en la nota: nota = 5 × punto × caras × sal × espera. `Pedido.factor_sal()` cuenta las caras saladas con el salero (sirve para cualquier forma):
  - Pedida con sal: dos caras o más 1; una 0,8; ninguna 0,6.
  - Pedida sin sal y salada: 0,6.
- La sal sigue sin contar en el precio de la bandeja de venta.

**Motivo:** lo pidió el usuario tras el primer playtest: «antes de subir nada haz que la sal vuelva a contar en la nota pero que en el pedido del cliente aparezca especificado si quiere sal o no». Cierra el pendiente «que la sal cuente en la puntuación», que había quedado otra vez abierto en el playtest de hoy.

**Alternativas descartadas:** que la sal cuente solo en el filete (lo que tiene `lleva_sal`); el usuario quiere que cada cliente diga si la quiere.

**Estado:** en `dev`, commit `9b0334b` (encima de `9b8fc6d`, junto con los cambios del primer playtest), subido a `origin/dev` el 10-12-2026, a falta de que el usuario lo pruebe. `test_invitados` (65); pasan las 15 pruebas y la de humo; la partida real no cambia.

Relacionado: [[2026-12-09 Nota, propina y ritmo del asado]] · [[Roadmap]] · [[Arquitectura]] · [[2026-11-30 Filete cortado del lomo alto y salado por las dos caras]] · [[2026-12-09]]
