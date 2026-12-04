---
tipo: decision
fecha: 2026-12-04
hora: 23:15
estado: aceptada
area: Técnico
---

# Ningún color suelto en el código

**Decisión:** ningún color se escribe suelto en el código (`Color("…")` dentro de una función). Se usa uno de `Paleta` o una constante con nombre; los del escenario van en `EstanciaPiezas`. Para la interfaz con transparencia se usa `Color(Paleta.CARBON, 0.8)`. La regla está escrita en `scripts/paleta.gd` y la vigila `test_ayudantes`. Es el punto 13 de la [[Auditoría de código 2026-12-04]], hecho en `dev` en el commit `9ca841c` («Auditoría: colores de la paleta o con nombre (punto 13)»), subido a `origin/dev`.

**Motivo:** la auditoría vio que la paleta se usaba poco: había colores de la paleta escritos a mano, algunos aproximados con decimales, y muchos colores sueltos sin nombre en las zonas de la estancia.

**Qué cambió:**
- Los colores que eran de la paleta escritos a mano pasan a `Paleta`: `CARBON`, `BRASA`, `MADERA` y `MANTEL` en la bandeja de venta, el cartel de obra, el HUD de la estancia, la caja de producto y la tranquera. Los de la interfaz (barra del cinturón, inventario, barra del minijuego) estaban aproximados con decimales y ahora son `Paleta.X` con su transparencia; el valor cambia menos de un 1 %, así que no se nota. La pala usa `Paleta.BRASA` y `Paleta.LLAMA`.
- Los 28 colores escritos dentro de las zonas de la estancia (y la conservadora) pasan a constantes con nombre en `EstanciaPiezas`: `C_SOGA`, `C_BALDE`, `C_BARRICA`, `C_LATON`, `C_FLECOS`, `C_MIMBRE`, `C_CACTUS`, `C_PASTO_CORTADO(_PUNTA)`, `C_MALEZA(_PUNTA)`, `C_YUYO`, `C_YUYO_SECO`, `C_NEUMATICO`, `C_PASTO_CAMPO(_PUNTA)`, `C_CORTEZA_OMBU`, `C_LAVANDA_OSCURA`, `C_FLOR_AMARILLA`, `C_BLANCO_ROTO`, `C_HOJA_LIMONERO`, `C_VIDRIO`, `C_BOTELLA`, `C_CORDERO`, `C_CARTEL`, `C_CARTEL_VIEJO`, `C_LETRAS_GASTADAS`, `C_CONSERVADORA` y `C_LUZ_FUEGO`. Se reutilizan las que ya había (`C_MADERA_OSCURA`, `C_MADERA_VIEJA`, `C_LUZ`).
- Se quedan como constantes con nombre en su propio archivo `C_TABLA` y `C_AVISO` (cartel de obra) y `C_TINTA` (HUD de la estancia).
- `test_ayudantes` (16 comprobaciones) recorre todos los scripts y falla si encuentra un color hex suelto fuera de una constante, diciendo el archivo y la línea. Se probó con un archivo temporal con un color suelto y lo detectó.
- Comprobado: la huella de la estancia (`herramientas/huella_estancia.gd`) es idéntica a la de antes, con los mismos colores; pasan las 13 pruebas y la partida real del usuario no cambia (md5).

**Alternativas descartadas:**
- Pasar todos los colores del escenario a `Paleta`: `Paleta` es la paleta común del juego (fuego, parrilla, carne, interfaz) y los del escenario son propios de la estancia; mezclarlos haría `Paleta` enorme.

Relacionado: [[Auditoría de código 2026-12-04]] · [[Arquitectura]] · [[2026-12-04 Clases grandes partidas por responsabilidad]] · [[2026-12-04]]
