---
tipo: decision
fecha: 2026-11-28
hora: 00:24
estado: aceptada
area: Diseño
---

# Soltar y recoger utensilios con G y F

**Decisión:** el jugador puede soltar los utensilios del cinturón y colocarlos donde quiera.
- **G** (acción nueva `soltar_utensilio`) suelta el utensilio de la mano. Cae delante del jugador como cuerpo físico y su hueco del cinturón queda libre.
- **F** sobre un utensilio suelto lo recoge al hueco seleccionado si está libre; si no, al primer hueco libre, y pasa a la mano. Si el cinturón está lleno, sale el aviso «suelta algo con G».
- **Mayús + 1–4** mueve el utensilio de la mano a ese hueco, cambiándolo por el que hubiera.
- La chimenea sigue prendiéndose aunque esté en el suelo.

Técnico: el utensilio suelto es un `RigidBody3D` con el script nuevo `scripts/utensilios/utensilio_suelto.gd`, una caja de colisión calculada del modelo y una `BasicInteraction` «Guardar en el cinturón». El cinturón gana las funciones `quitar`, `guardar` y `mover`. La G ya la usaba Cogito para `inventory_drop_item`, pero solo dentro de su inventario, que no usamos. Comprobado en `test_cinturon`. Hecho en `dev`, commit `63bf953` (subido a `origin/dev`).

**Arreglo (30-11-2026):** F no recogía los utensilios soltados: la `BasicInteraction` creada por código en `UtensilioMano._dejar_en_mundo()` no tenía `owner` y Cogito no la encontraba. Arreglado con `interaccion.owner = cuerpo` (commit `dc9d38f` en `dev`, subido a `origin/dev`). Ahora F lleva el utensilio al hueco elegido, al primero libre o, con el cinturón lleno, al inventario → [[2026-11-30]] · [[Arquitectura]]

**Ajuste (04-12-2026):** el utensilio tirado ya es una escena, `escenas/utensilios/utensilio_suelto.tscn`, con su `BasicInteraction` «Recoger» dentro (su dueño es el objeto sin poner `owner` a mano), en lugar de un `set_script` sobre `RigidBody3D.new()`. En `dev`, commit `82df5fd` (subido a `origin/dev`) → [[2026-12-04 Clases grandes partidas por responsabilidad]]

**Motivo:** lo pidió el usuario en el segundo playtest del encendido: poder soltar las cosas del cinturón y colocarlas como quiera.

**Alternativas descartadas:** (pendiente de confirmar)

Relacionado: [[2026-11-27 Cinturón de utensilios con 4 huecos]] · [[2026-11-28 Pala y magiclick empiezan sueltos]] · [[Mecánicas]] · [[Arquitectura]] · [[2026-11-28]]
