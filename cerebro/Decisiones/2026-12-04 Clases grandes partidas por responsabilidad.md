---
tipo: decision
fecha: 2026-12-04
hora: 21:36
estado: aceptada
area: Técnico
---

# Clases grandes partidas por responsabilidad

**Decisión:** las cuatro clases demasiado grandes de la auditoría se parten en piezas con una sola tarea, sin cambiar lo que hace el juego:
- **`estancia.gd`** (938 → 126 líneas) solo dirige la construcción:
  - `PlanoEstancia` (`scripts/estancia/plano_estancia.gd`): las posiciones (MITAD, CASA, QUINCHO…) y `sin_pasto()`.
  - `EstanciaPiezas` (`scripts/estancia/estancia_piezas.gd`): los colores `C_*` y las piezas (caja, poste, letrero, `poner_luz`, bombilla, guirnalda, `poner_fuego`, `poner_humo`, tapiado, escombro, árbol, álamo, `camino_losas`, plano, ventana). También guarda las luces del fuego que parpadean.
  - `scripts/estancia/zonas/`: un archivo por zona (desbroce, tranquera, quincho, mesa, aljibe, jardin, bodegon, casa) más `fijo.gd`, cada uno con su función estática `construir()`.
  - `Estancia` los llama con `CONSTRUCTORES[id].construir(...)`, en lugar del antiguo `call("_zona_" + id)`.
  - Todo es `@tool`, para que se vea en el editor. El código se movió tal cual con un script, sin reescribirlo.
- **`rejilla_calor.gd`** (510 → 363) se queda solo con la simulación. Lo que se ve (barras, brasas, luz y la depuración con F3) va a `RejillaDibujo` (`scripts/fuego/rejilla_dibujo.gd`), que la rejilla crea como hijo «Dibujo». Las barras usan `Paleta.METAL` en vez de un color escrito a mano.
- **`utensilio_mano.gd`** (256 → 194): el utensilio tirado es una escena, `escenas/utensilios/utensilio_suelto.tscn`, con su `BasicInteraction` «Recoger» dentro (su dueño ya es el objeto, sin poner `owner` a mano), en lugar de un `set_script` sobre `RigidBody3D.new()`. Meter el utensilio y calcular su caja de colisión pasa a `utensilio_suelto.gd` (`envolver()` y `caja_mallas()`).
- **`pinzas.gd`** (320 → 264): la animación de dar la vuelta va a `VueltaEnElAire` (`scripts/utensilios/vuelta_en_el_aire.gd`) y el mensaje del resultado a `BarraMinijuego.mostrar_resultado_de()`. Además, las pinzas usan el `rayo_mira` de `UtensilioMano` y ya no tienen su propio `_rayo_mira` (punto 12 de la auditoría).

**Motivo:** son los puntos 3 y 12 de la [[Auditoría de código 2026-12-04]], a petición del usuario («arregla ahora el punto 3 de la auditoría»). La auditoría recomendaba partir `estancia.gd` antes de añadir más zonas, separar en la rejilla la simulación de lo que pinta, y que el estado «suelto» fuera una escena `.tscn`. Con la interacción dentro de la escena ya no se puede repetir el fallo del `owner` que impedía recoger con F ([[2026-11-28 Soltar y recoger utensilios con G y F]]).

**Cómo se comprobó que el juego no cambia:**
- Pasan las 13 pruebas.
- Herramienta nueva `herramientas/huella_estancia.gd`: calcula una huella de la estancia construida (cada nodo, posición, malla, color, forma de colisión, luz y texto), en ruinas y reformada. En ruinas sale idéntica con el código de antes (`a966417`) y con el nuevo. Reformada alterna entre dos valores de una ejecución a otra por algo que cambia con el tiempo, pero igual en las dos versiones: las dos dan siempre los mismos valores.
- Capturas antes y después: la parrilla sale idéntica píxel a píxel (0,000 %); en la estancia las diferencias son iguales al ruido entre dos capturas del mismo código (pasto con viento, humo y fuego).

**Alternativas descartadas:**
- Dejarlas como estaban: cuanto más crecieran, más difícil sería tocarlas.
- Pasar la estancia a escenas `.tscn` hechas en el editor: es mucho más trabajo y se pierde lo de construir el escenario desde código, decidido el 27-11 ([[2026-11-27 Escenario construido desde código con primitivas]]).
- Reescribir las zonas a mano: más riesgo de cambiar algo sin querer. Por eso se movió el código tal cual con un script y se comprobó con la huella.

Hecho en `dev`, commit `82df5fd` («Auditoría: partir las clases grandes (punto 3) y quitar el rayo duplicado»), subido a `origin/dev` a petición del usuario.

Relacionado: [[Auditoría de código 2026-12-04]] · [[Arquitectura]] · [[2026-11-27 Escenario construido desde código con primitivas]] · [[2026-11-28 Soltar y recoger utensilios con G y F]] · [[2026-12-04]]
