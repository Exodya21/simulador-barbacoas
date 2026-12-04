---
tipo: decision
fecha: 2026-12-04
hora: 21:36
estado: aceptada
area: Herramientas
---

# Las herramientas de captura usan una partida aparte

**Decisión:** nueva clase `PartidaCaptura` (`herramientas/partida_captura.gd`): todas las herramientas de captura usan una partida aparte, `user://captura_partida.cfg`, que se borra al acabar, igual que hace `PruebaBase` con las pruebas.

**Motivo:** la herramienta `captura_manos.gd` (que tira el trapo y el abanico) escribió el cinturón en la partida real del usuario (`user://estancia.cfg`), porque desde `9dfa29c` el cinturón se guarda con cada cambio ([[2026-12-04 El cinturón y el inventario se guardan en la partida]]). Se detectó por md5 y se arregló quitando la sección `[cinturon]` añadida: el md5 volvió a ser exactamente el original, y el dinero, las reformas y la carta no cambiaron. Se guardó una copia de cómo quedó.

**Alternativas descartadas:** (pendiente de confirmar)

Hecho en `dev`, **sin commit todavía**, junto con el punto 3 de la auditoría → [[2026-12-04 Clases grandes partidas por responsabilidad]]

Relacionado: [[2026-12-04 El cinturón y el inventario se guardan en la partida]] · [[Arquitectura]] · [[2026-12-04]]
