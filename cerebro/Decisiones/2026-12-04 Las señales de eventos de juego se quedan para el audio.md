---
tipo: decision
fecha: 2026-12-04
hora: 21:53
estado: aceptada
area: Técnico
---

# Las señales de eventos de juego se quedan para el audio

**Decisión:** de las 16 señales que nadie escuchaba (punto 8 de la [[Auditoría de código 2026-12-04]]; commit `2a14581`, subido a `origin/dev`):
- **Se quitan 6** que sobraban:
  - `abanicando` (Abanico): se emitía en cada paso de física; para saber si se abanica ya está `abanicando_ahora`.
  - `cargada` y `vaciada` (PalaMano).
  - `comida_puesta` y `comida_quitada` (BandejaMano).
  - `estado_cambiado` (ChimeneaEncendido): el estado ya se puede leer en `estado`.
- **Se quedan 10**, que son eventos del juego que necesitarán el bloque «Humo, llamas, chispas + audio» de la F2 y la puntuación de los invitados: `cortado` (lomo), `salada` (salero), `prendida` (magiclick), `volcada` (chimenea), `vendida` (bandeja de venta), `limpiada` (mancha), `ensuciada` (suciedad), `comida_tirada` (basura), y `cogido` y `soltado` (pinzas).
  - Cada una lleva el comentario «Evento de juego, para el sonido y la puntuación (aún nadie lo escucha)» y dice cuándo se emite.
  - Las pruebas comprueban que cada una se emite cuando toca (con el nuevo `PruebaBase.contar_senal`), así que ya no son código muerto sin verificar.

**Motivo:** el bloque de audio es el siguiente; las 10 que se quedan son justo los momentos que tendrán sonido o puntuación, y las 6 que se quitan no aportaban nada o se emitían en cada fotograma.

**Alternativas descartadas:**
- Quitarlas todas: habría que volver a ponerlas en el bloque de audio, que es el siguiente.
- Dejarlas todas: varias no aportaban nada o se emitían en cada fotograma.

**Pruebas:** pasan las 13. Comprobaciones nuevas de señales en `test_preparacion` (56), `test_fuego` (48), `test_estancia` (53) y `test_limpieza` (27). La partida real del usuario no cambia (md5).

Relacionado: [[Auditoría de código 2026-12-04]] · [[Arquitectura]] · [[Roadmap]] · [[2026-12-04]]
