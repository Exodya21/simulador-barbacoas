---
tipo: decision
fecha: 2026-11-30
hora: 23:09
estado: aceptada
area: Diseño
---

# Comprar alimentos en cajas de producto

**Decisión:** hay una caja por alimento (chorizo, pollo, maíz y pimiento) con muestras encima (`scripts/preparacion/caja_producto.gd`, `escenas/preparacion/caja_producto.tscn`). Con F se compra una pieza con el dinero de la `Herencia`, como en la conservadora. El filete no tiene caja: sale del lomo alto.

Colocación:
- **Estancia:** la tabla con el lomo, el cuchillo y el salero (sueltos) y la bandeja en la mesada de obra a la izquierda de la parrilla; las 4 cajas junto a la conservadora.
- **Patio de prueba:** todo en la mesa (la pala y el magiclick se han movido un poco) y las cajas en el suelo al lado.

Hecho en `dev`, commit `4dce7bb` (subido a `origin/dev`), a falta del playtest del usuario.

**Motivo:** mismo sistema que la conservadora ([[2026-11-27 Vender en bandeja y comprar en conservadora]]), para poder comprar los alimentos nuevos.

**Alternativas descartadas:** (pendiente de confirmar)

Relacionado: [[2026-11-30 Cinco alimentos con primitivas y tiempos propios]] · [[2026-11-30 Filete cortado del lomo alto y salado por las dos caras]] · [[2026-11-30]]
