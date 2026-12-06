---
tipo: decision
fecha: 2026-12-06
hora: 11:57
estado: aceptada
area: Técnico
---

# Un autoload Sonido escucha las señales de evento

**Decisión:** un autoload nuevo, **`Sonido`** (`scripts/sonido/sonido.gd`, clase `EstadoSonido`, se pide con `Globales.sonido()`), escucha por su nombre las 10 señales de evento de juego y pone el sonido que toca. Los utensilios no saben nada del audio.
- Tiene una tabla `EVENTOS` de señal → sonido: `cortado`, `salada`, `prendida`, `volcada`, `vendida`, `limpiada`, `ensuciada`, `comida_tirada`, `cogido` y `soltado`.
- Conecta cualquier nodo que entre en el árbol y tenga una de esas señales. Si un nodo cambia de padre, no se conecta dos veces.
- Los golpes sueltos y los bucles los da la clase `Sonidos` (`scripts/sonido/sonidos.gd`): `reproducir(nombre, posicion)` (con un poco de variación de tono y borrado con temporizador) y `bucle()` / `poner_bucle()`.
- Los sonidos continuos (abanico, magiclick, brasas de la rejilla y la chimenea, chisporroteo de la comida) sí los pone cada nodo, porque dependen de su estado en cada momento.

**Motivo:** el audio queda en un solo sitio y los scripts de juego solo emiten sus eventos, que es para lo que se guardaron esas señales.

**Alternativas descartadas:**
- Conectar el sonido dentro de cada script: mezcla responsabilidades.
- Un bus de eventos global: más cambios en todos los scripts.

**Commit:** `9e531f5` («F2: humo, llamas, chispas y audio»), subido a `origin/dev`.

Relacionado: [[2026-12-04 Las señales de eventos de juego se quedan para el audio]] · [[2026-12-06 Sonidos propios sintetizados con un script]] · [[Arquitectura]] · [[2026-12-06]]
