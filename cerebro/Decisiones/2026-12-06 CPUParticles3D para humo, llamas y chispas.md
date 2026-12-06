---
tipo: decision
fecha: 2026-12-06
hora: 11:57
estado: aceptada
area: Técnico
---

# CPUParticles3D para humo, llamas y chispas

**Decisión:** el humo, las llamas y las chispas usan **CPUParticles3D**, no GPUParticles3D como decía [[Arquitectura]] («VFX: GPUParticles3D»).
- La fábrica es `EfectosFuego` (`scripts/fuego/efectos_fuego.gd`).
- La intensidad se cambia con los puntos de salida (`EMISSION_SHAPE_POINTS`) o con `color.a`, nunca con `amount`, porque cambiar `amount` reinicia las partículas.

**Motivo:**
- Funcionan en las pruebas headless y con cualquier gráfica.
- Son pocas partículas.
- La estancia ya usaba CPUParticles3D para el humo de su chimenea.

**Alternativas descartadas:**
- GPUParticles3D: no se pueden comprobar en headless y no hacen falta para tan pocas partículas.

**Commit:** `9e531f5` («F2: humo, llamas, chispas y audio»), subido a `origin/dev`.

Relacionado: [[Arquitectura]] · [[Stack]] · [[2026-12-06]]
