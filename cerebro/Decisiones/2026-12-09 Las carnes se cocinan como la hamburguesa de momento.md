---
tipo: decision
fecha: 2026-12-09
hora: 22:17
estado: aceptada
area: Diseño
---

# Las carnes se cocinan como la hamburguesa de momento

**Decisión:** el filete, el chorizo y el pollo copian los valores de cocción de la hamburguesa en `datos/alimentos/*.tres`:
- `segundos_por_grado` 25, `calentamiento` 0,5, `enfriamiento` 0,15, `temperatura_inicial` 5 y `conduccion` 0,008.
- Temperaturas de punto 52 / 60 / 70 / 77 °C (poco hecho, al punto, hecho, pasado).
- `puntos_pedido`: poco hecho, al punto y hecho. El chorizo y el pollo, que antes solo se pedían «hecho», ahora también se pueden pedir poco hechos o al punto.

Matiz: el chorizo y el pollo mantienen su `peso_caras` (0,3 / 0,3 / 0,05 / 0,05 / 0,15 / 0,15). Son cilíndricos y pueden quedar apoyados de lado; con el reparto de la hamburguesa (0,025 a los lados) apenas se harían por dentro. El maíz y el pimiento no cambian (no son carne).

Es provisional («de momento»): las carnes se podrán diferenciar más adelante.

**Motivo:** lo pidió el usuario tras el primer playtest de los invitados: «Hay que hacer que todas las carnes lleven el mismo sistema de cocinado que las hamburguesas de momento».

**Alternativas descartadas:**
- Copiar también el `peso_caras` de la hamburguesa al chorizo y al pollo: apoyados de lado casi no se harían por dentro.
- Mantener los tiempos y puntos propios de cada carne (pollo al punto a 74 °C, etc.): el usuario prefiere de momento un único sistema.

**Sustituye en parte a:** [[2026-11-30 Cinco alimentos con primitivas y tiempos propios]] (los tiempos y puntos propios de las carnes; las primitivas y el maíz y el pimiento siguen igual).

**Estado:** en `dev`, commit `9b0334b` (encima de `9b8fc6d`), subido a `origin/dev` el 10-12-2026, a falta de que el usuario lo pruebe. `test_invitados` comprueba que las carnes cuecen como la hamburguesa.

Relacionado: [[Arquitectura]] · [[Roadmap]] · [[2026-11-22 Cocción por caras con superficie e interior]] · [[2026-12-09 Nota, propina y ritmo del asado]] · [[2026-12-09]]
