---
tipo: decision
fecha: 2026-11-30
hora: 22:09
estado: aceptada
area: Diseño
---

# Filete cortado del lomo alto y salado por las dos caras

**Decisión:** el filete se prepara a mano, como pidió el usuario:
- **Lomo alto** (`scripts/preparacion/lomo_alto.gd`, `escenas/preparacion/tabla_lomo.tscn`): un trozo grande con su capa de grasa sobre una tabla de cortar. Da 8 filetes de 2,8 cm y se acorta con cada corte; el filete sale tumbado sobre la tabla.
- **Cuchillo** (`scripts/preparacion/cuchillo.gd`, `escenas/utensilios/cuchillo.tscn`, id `cuchillo`): utensilio del cinturón. Manteniendo el clic sobre el lomo 0,9 s, con un vaivén del cuchillo, se corta un filete. Para cortar otro hay que soltar el clic y empezar de nuevo.
- **Salero** (`scripts/preparacion/salero.gd`, `escenas/utensilios/salero.tscn`, id `salero`): utensilio del cinturón. Un clic sobre una pieza sala la cara de arriba, con partículas de sal y una sacudida. Para la otra cara hay que darle la vuelta con las pinzas (minijuego del clic derecho) y volver a salar.
- `TipoAlimento.lleva_sal` está a true en el filete; el texto del jugador añade una línea: sin sal, una cara o salado por las dos caras. El shader pinta motas de sal en las caras saladas.

Hecho en `dev`, commit `4dce7bb` (subido a `origin/dev`), a falta del playtest del usuario.

Palabras del usuario: «el del filete tiene que [ser] un trozo grande del lomo alto de la vaca y que el jugador tenga que cortar con un cuchillo un filete luego tiene que ponerle sal por las 2 caras».

**Motivo:** petición del usuario.

**Alternativas descartadas:** (pendiente de confirmar)

**Pendiente:**
- Comprar otro lomo cuando se acaba (ahora no se puede).
- Que la sal cuente en la puntuación y el precio; queda para los invitados con pedidos.

Relacionado: [[2026-11-30 Bandeja en la mano izquierda y comida solo con pinzas]] · [[2026-11-30 Un shader de cocción común a todos los alimentos]] · [[2026-11-23 Minijuego de dar la vuelta]] · [[2026-11-28 Pala y magiclick empiezan sueltos]] · [[Mecánicas]] · [[2026-11-30]]
