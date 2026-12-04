---
tipo: decision
fecha: 2026-12-04
hora: 21:48
estado: aceptada
area: Técnico
---

# El cinturón y el inventario se guardan en la partida

**Decisión:** el cinturón y el inventario se guardan con la partida, y las pruebas usan un archivo de partida propio:
- `Herencia` guarda en `user://estancia.cfg`, en la sección `[cinturon]`, los huecos del cinturón y el inventario. Guarda cada vez que cambian (conectada a `Cinturon.cambiado`) y al cerrar la ventana.
- `Cinturon.restaurar()` los recupera al cargar:
  - ignora ids desconocidos o repetidos;
  - lo que falte (lo que estaba tirado en el suelo al salir) vuelve al inventario, así que no se pierde ningún utensilio.
- `Herencia.reiniciar()` (partida nueva) también reinicia el cinturón.
- Mientras carga, `Herencia` no vuelve a guardar (`_cargando`).
- **Protección de la partida del jugador:** `PruebaBase` pasa todas las pruebas a un archivo propio (`user://prueba_partida.cfg`) que empieza de cero y se borra al acabar. Se comprobó con md5 que la partida real del usuario no cambia al pasar todas las pruebas.
- `test_cinturon` tiene 92 comprobaciones: guardar y cargar hueco a hueco, ids desconocidos, que no se pierde nada y que no se toca la partida real. Pasan las 12 pruebas (proyecto OK).

Hecho en `dev`, commit `9dfa29c` («F2: bandeja en su propia capa y cinturón guardado con la partida»), subido a `origin/dev`.

**Motivo:** fallo de prioridad alta de la [[Auditoría de código 2026-12-04]]: el cinturón y el inventario no se guardaban, y lo tirado se perdía al salir.

**Alternativas descartadas:** (pendiente de confirmar)

Relacionado: [[2026-11-30 Inventario de 12 huecos con Tab y arrastrar al cinturón]] · [[2026-11-27 Cinturón de utensilios con 4 huecos]] · [[2026-11-28 Soltar y recoger utensilios con G y F]] · [[Arquitectura]] · [[2026-12-04]]
