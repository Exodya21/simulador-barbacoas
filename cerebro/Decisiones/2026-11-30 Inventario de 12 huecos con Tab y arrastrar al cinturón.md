---
tipo: decision
fecha: 2026-11-30
hora: 22:21
estado: aceptada
area: Diseño
---

# Inventario de 12 huecos con Tab y arrastrar al cinturón

**Decisión:** además del cinturón (que sigue con 4 huecos), el jugador tiene un **inventario de 12 huecos**.
- **Tab** lo abre y lo cierra; **Esc** también lo cierra.
- Pantalla con los 12 huecos en una rejilla de 4 × 3 y, debajo, los 4 del cinturón.
- Con el ratón se **arrastra** un objeto de un hueco a otro (entre inventario y cinturón, o dentro de cada uno) y se intercambia el contenido de los dos huecos. Si cambia el hueco de la mano, se saca a la mano lo nuevo.
- Con el inventario abierto se ve el ratón, el jugador no se mueve ni mira, los utensilios no responden al clic y las teclas 1–4, la rueda y la G no hacen nada. La barra del cinturón de abajo se esconde.
- Recoger con F: si el cinturón está lleno, el utensilio va al inventario y avisa «Guardado en el inventario (Tab)». Si los dos están llenos, no se recoge y el aviso dice que el cinturón y el inventario están llenos.

Hecho en `dev` (`BARBACOA-dev`), commit `4dce7bb` (subido a `origin/dev`).

**Motivo:** lo pidió el usuario: «crea un inventario con varios huecos, creo que ya hay uno si pulsas el tab y que con el ratón puedas arrastrar el objeto del inventario hacia un hueco espacio del cinturón». No contestó a si se ampliaba el cinturón; en su lugar pidió el inventario, así que el cinturón se queda en 4 huecos y el pendiente «¿se amplía el cinturón?» queda resuelto.

**Alternativas descartadas:**
- Usar el inventario propio de Cogito (el que ya se abría con Tab): trabaja con objetos de su sistema (`InventoryPD` y `WieldableItemPD`); pasar los utensilios a ese sistema era mucho más trabajo y ataba el juego a Cogito. Ahora el Tab lo atrapa antes nuestra pantalla y el de Cogito ya no se abre.
- Ampliar el cinturón: el usuario no lo pidió y prefirió el inventario.

Técnico:
- Autoload `Cinturon` (`scripts/utensilios/cinturon.gd`): `inventario`, `HUECOS_INVENTARIO = 12`, `INICIALES_INVENTARIO`, `EN_INVENTARIO`, flag `inventario_abierto` con la señal `inventario_abierto_cambiado`; funciones `intercambiar(zona_a, a, zona_b, b)`, `objeto_en`, `tiene`; `quitar` también quita del inventario; `guardar()` usa el inventario si el cinturón está lleno.
- Pantalla: `scripts/interfaz/inventario_hud.gd` y `scripts/interfaz/hueco_inventario.gd`, con el arrastrar y soltar de los `Control` de Godot. La crea `CinturonHud`, sin tocar escenas. Usa la acción `inventory` de Cogito y bloquea al jugador apilando una función en su `InputRouter`; `jugador_lleva_algo()` devuelve true mientras está abierta.
- Textos es/en/de: `INVENTARIO_titulo`, `INVENTARIO_cinturon`, `INVENTARIO_ayuda`, `INVENTARIO_guardado`; `CINTURON_lleno` cambia.
- Pruebas: pasan las 12. `test_cinturon` 82 comprobaciones; `test_fuego` 46 (el magiclick se arrastra del inventario al cinturón). Herramienta nueva `herramientas/captura_inventario.gd`.

Relacionado: [[2026-11-27 Cinturón de utensilios con 4 huecos]] · [[2026-11-30 Los utensilios extra empiezan en el inventario]] · [[2026-11-28 Soltar y recoger utensilios con G y F]] · [[Mecánicas]] · [[Arquitectura]] · [[2026-11-30]]
