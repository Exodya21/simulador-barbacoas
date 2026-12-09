---
tipo: decision
fecha: 2026-12-09
hora: 23:59
estado: aceptada
area: Técnico
---

# El medidor de luz de Cogito se salta la medición sin imagen

**Decisión:** en el medidor de luz de Cogito (`addons/cogito/Components/Attributes/cogito_light_meter_attribute.gd`), `update_lightmeter_attribute()` pide la imagen del `SubViewport` una sola vez; si es `null` o está vacía, se salta la medición; si no, la reduce a 1×1 y lee el color ahí mismo. Antes `get_average_color()` hacía `get_image()` sin comprobar nada. Es un cambio en el addon de Cogito, marcado con un comentario «Simulador de Barbacoas». Lo pidió el usuario («si arréglalo»).

**Motivo:** al cerrar el juego salían decenas de «SCRIPT ERROR: Attempt to call function 'resize' in base 'null instance'» desde `get_average_color()`. El 06-12-2026 se achacó a que se había perdido la tarjeta gráfica (DXGI 0x887a0005), pero volvió a salir en una partida normal: pasa siempre que el `SubViewport` no tiene imagen (ventana minimizada, sin tarjeta gráfica o en headless). En el editor cada SCRIPT ERROR para el juego y parece que se congela.

**Alternativas descartadas:**
- Quitar el medidor de luz del jugador: Cogito lo usa para el atributo de luz.
- Dejarlo como estaba: ensucia el registro y para el juego al jugar desde el editor.

**Prueba:** `test_ayudantes` sube a 18 comprobaciones; llama a `update_lightmeter_attribute()` en headless, sin imagen. Con el código antiguo da el SCRIPT ERROR (comprobado) y con el arreglo no. Pasan las 15 pruebas y la de humo. Está en `dev`, commit `9b0334b` (junto con los cambios de los invitados, encima de `9b8fc6d`), subido a `origin/dev` el 10-12-2026.

Relacionado: [[Arquitectura]] · [[2026-11-22 Cogito como base del proyecto]] · [[2026-12-09]]
