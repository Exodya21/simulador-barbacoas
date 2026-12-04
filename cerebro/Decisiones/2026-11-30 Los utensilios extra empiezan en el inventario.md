---
tipo: decision
fecha: 2026-11-30
hora: 22:21
estado: aceptada
area: Diseño
---

# Los utensilios extra empiezan en el inventario

**Decisión:** la pala, el magiclick, el cuchillo y el salero ya **no empiezan sueltos** en la mesa: empiezan guardados en el inventario (colgados de la cámara pero escondidos). El cinturón sigue empezando con pinzas, abanico, trapo y chimenea. Para usar uno de los extra se arrastra del inventario (Tab) al cinturón.

Técnico: `INICIALES_INVENTARIO = [cuchillo, salero, pala, magiclick]` en `Cinturon`. Se quitó `empezar_suelto` en el patio de prueba y en la estancia; el export sigue existiendo por si hace falta. Hecho en `dev`, commit `4dce7bb` (subido a `origin/dev`).

**Sustituye a:** [[2026-11-28 Pala y magiclick empiezan sueltos]]

**Motivo:** con el inventario que pidió el usuario ([[2026-11-30 Inventario de 12 huecos con Tab y arrastrar al cinturón]]) ya hay sitio para los 8 utensilios, así que no hace falta dejarlos sueltos en la mesa.

**Alternativas descartadas:**
- Mantenerlos sueltos en la mesa: Motivo: (pendiente de confirmar).
- Ampliar el cinturón: el usuario pidió el inventario en su lugar.

Relacionado: [[2026-11-27 Cinturón de utensilios con 4 huecos]] · [[2026-11-28 Soltar y recoger utensilios con G y F]] · [[2026-11-30]]
