---
tipo: decision
fecha: 2026-12-06
hora: 11:57
estado: aceptada
area: Arte
---

# Sonidos propios sintetizados con un script

**Decisión:** los sonidos del juego son propios, sintetizados con `herramientas/sonidos.py` (numpy, semilla fija), y no se bajan de Freesound ni del pack de Sonniss GDC que decía [[Stack]].
- 15 sonidos en `arte/sonidos/*.wav` (1,1 MB en total): chisporroteo, brasas, llama, abanico, click, encendido, volcado, corte, sal, venta, limpiar, ensuciar, basura, pinzas_coger y pinzas_soltar. Van por el bus SFX.
- Fila nueva en `CREDITS.md` con licencia propia.
- Estuvo **propuesta** hasta que el usuario los escuchara. **Aceptada el 06-12-2026 a las 16:35**: tras probar el segundo ajuste el usuario pidió subirlo (commit `f2203a8`), lo que cuenta como visto bueno a los sonidos sintetizados.

**Motivo:**
- Sin licencias ni créditos que vigilar.
- No hay que descargar nada, y se rehacen igual cada vez.
- `CREDITS.md` ya decía que «el sonido de fuego del juego será propio o CC0».
- Más adelante se pueden cambiar por grabaciones mejores con el mismo nombre de archivo, sin tocar código.

**Alternativas descartadas:**
- Freesound CC0/CC-BY: hay que descargar con cuenta y revisar la licencia de cada sonido.
- Pack de Sonniss GDC: muy grande, para elegir a mano.
- Sintetizar en tiempo real con `AudioStreamGenerator`: gasta CPU y es más complejo.

**Commit:** `9e531f5` («F2: humo, llamas, chispas y audio»), subido a `origin/dev`.

**Ajuste (06-12-2026, 12:42; commit `71ea928` («Audio: sonidos sin saturar y brasas que solo crepitan»), subido a `origin/dev` a las 12:51 tras el «sube los cambios» del usuario):** tras probar el audio el usuario dijo «los sonidos suenan muy saturados y el carbon y la chimenea solo tiene que chisporrotiar».
- Causa: todos los WAV tenían el pico a −1,9 dBFS (nivel medio de −15 a −25 dBFS); con varios a la vez (brasas, varias piezas de carne, abanico…) la mezcla se pasaba. El siseo agudo hasta 9 kHz sonaba áspero.
- `herramientas/sonidos.py`: nivel medio fijo, −30 dBFS RMS los bucles y −24 dBFS los golpes; pico como mucho a −9 dBFS; fuera todo lo que pasa de 9 kHz. Funciones nuevas `nivel()`, `crepito()` y `crepitar()`.
- Brasas (rejilla y chimenea): solo crepitan. Crujidos sueltos de carbón, de tono y largo distintos, algunos graves («toc»), a veces en grupitos de 2 a 4, sin el rumor grave de fondo. Bucle de 4 s a 6 s para que se repita menos.
- Chisporroteo de la carne: siseo más suave (1,8 a 6 kHz en vez de 2,5 a 9 kHz) con chasquidos de grasa pequeños.
- Limitador `AudioEffectHardLimiter` (techo −1 dB) en el bus SFX de `default_bus_layout.tres`.
- Volúmenes en el código: brasas de la rejilla −4 → 0 dB, chimenea −6 → −2, carne −2 → −4, abanico −8 → −4, llama del magiclick −10 → −6, click −4 → 0. Aun así todo suena más bajo que antes, porque los archivos han bajado de 6 a 15 dB.
- Pasan las 14 pruebas; la partida real no cambia (md5). Se le han mandado `brasas.wav` y `chisporroteo.wav` para que los escuche.
- Sigue **propuesta**: el usuario ha subido los cambios, pero aún no ha dicho si le gusta cómo suenan.

**Segundo ajuste (06-12-2026, 13:02; commit `f2203a8` («Sonidos más realistas: pops de banda ancha, sin bucle de llama»), subido a `origin/dev` a las 16:34 a petición del usuario, después de probarlo):** tras probar el commit `71ea928` el usuario dijo: «los sonidos tienen que ser mas realistas, el carbon cuando chisporrotea para que eatas apretando papel aluminio, el abanico no deberia casi ni sonar, el magiclick solamente deberia de escuchase el click del encendido ya que el fuego no suena y las pinzas cada ves que cojes una algo con ella suena a vidrio».
- Causa del papel de aluminio y del vidrio: los crujidos eran ruido en bandas estrechas de 1,2 a 4,5 kHz, en grupitos seguidos, y las pinzas llevaban tonos agudos (2,3 a 5,6 kHz) que duraban 40 ms. Las bandas estrechas y los tonos que suenan un rato resuenan como metal fino o como vidrio.
- `herramientas/sonidos.py`: función nueva `pop()`, un golpe de ruido de banda ancha, sin tono, que se apaga en pocos milisegundos; sustituye a `crepito()`. `crepitar()` ya no hace grupitos y casi todos los pops son flojos (fuerza al cubo).
- Brasas (rejilla y chimenea): unos 3,5 pops por segundo, apagados (corte entre 0,9 y 2,6 kHz), de fuerza muy distinta. Bucle de 8 s.
- Carne: fritura granulada (unas 220 burbujitas por segundo, muy cortas) sobre un siseo suave de 1,5 a 5 kHz, y alguna gota de grasa más gorda de vez en cuando.
- Abanico: aire grave y blando (60–450 Hz). En el juego pasa de −4 a −20 dB: casi no se oye.
- Magiclick: solo suena el click del encendido (un tic seco y el plástico del gatillo). Fuera el siseo de la llama, porque la llama de un magiclick no suena: se quitan `llama.wav` y su `.import`, el bucle de `magiclick.gd` y la función del generador. Quedan **14 sonidos**; `CREDITS.md` ya lo dice.
- Pinzas: un «clac» seco de acero (dos pops, uno por brazo), un cuerpo grave muy corto (620 y 1.130 Hz durante 6 ms) y el golpe blando de la carne, sin campanilla. Soltar: un clic más flojo.
- El autoload `Sonido` tiene una tabla `VOLUMEN` para los eventos que deben sonar más flojos: `pinzas_coger` −6 dB y `pinzas_soltar` −8 dB.
- `test_efectos` pasa a 37 comprobaciones (ya no hay bucle de llama). Pasan las 14 pruebas; la partida real no cambia (md5). Se le han mandado brasas, chisporroteo, click y pinzas_coger para que los escuche.
- Al escribirse seguía **propuesta**; pasó a **aceptada** cuando el usuario, tras probarlo, pidió subirlo (`f2203a8`).
- **Alternativa que se mantiene por ahora — si con síntesis no llegan a sonar lo bastante realistas**, la alternativa es usar grabaciones CC0 (por ejemplo de Freesound) con el mismo nombre de archivo, sin tocar código; habría que apuntar cada una en `CREDITS.md`.

Relacionado: [[Stack]] · [[Arquitectura]] · [[Roadmap]] · [[Licencias y Steam]] · [[2026-12-06]]
