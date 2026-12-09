---
tipo: decision
fecha: 2026-12-09
hora: 19:48
estado: propuesta
area: Diseño
---

# Se sirve en el plato de cada invitado

**Decisión:** para servir un pedido se suelta la pieza en el plato del invitado, en la mesa del patio. Si la comida pasa 0,8 s en el plato, el invitado la prueba: si no la acepta (cruda, sucia u otro alimento), avisa y la deja; si la acepta, se la come en 4 s, paga y se va. La bandeja de venta se queda para vender lo que sobre.

**Motivo:** así la pieza va a un invitado concreto y se puede comparar con lo que pidió. Propuesta a falta del playtest del usuario.

**Alternativas descartadas:**
- Servir por la bandeja de venta: no hay relación con el invitado.

**Cambio tras el primer playtest (09-12-2026, 22:17; aceptado por el usuario, que lo pidió):** «No se llega al plato del cliente desde el otro lado de la mesa». Los platos pasan al borde de la mesa del lado del quincho (z −0,42 respecto a `PlanoEstancia.MESA`; antes +0,32, en el lado sur) y los invitados se ponen de ese mismo lado (`DE_PIE_Z` −1,6; antes +1,6), mirando a la mesa. El camino rodea la mesa por el oeste con un punto nuevo en (12, 0, −5,6).
- Motivo: el jugador viene del quincho con la comida; las pinzas alcanzan 1,8 m y desde el otro lado no llegaba.
- Alternativa descartada: dejar los platos al sur y subir el alcance de las pinzas, porque cambiaría el resto del juego.

**Estado:** la mecánica, en `dev`, commit `9b8fc6d`, subido a `origin/dev` el 09-12-2026. El cambio de lado de los platos, en `dev`, commit `9b0334b`, subido a `origin/dev` el 10-12-2026, a falta de que el usuario lo pruebe. La decisión sigue propuesta en lo demás; la posición de los platos la ha pedido el usuario.

Relacionado: [[Roadmap]] · [[Arquitectura]] · [[Mecánicas]] · [[2026-11-27 Vender en bandeja y comprar en conservadora]] · [[2026-12-09 Los invitados llegan solos cuando hay brasas]] · [[2026-12-09]]
