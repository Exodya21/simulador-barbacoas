---
tipo: decision
fecha: 2026-11-30
hora: 23:09
estado: aceptada
area: Diseño
---

# Bandeja en la mano izquierda y comida solo con pinzas

**Decisión:** para llevar la comida a la parrilla hay una bandeja que se lleva en la mano izquierda (`scripts/preparacion/bandeja_mano.gd`, `escenas/preparacion/bandeja_mano.tscn`):
- **F** la coge con la mano izquierda, que la sujeta por el borde (`transform_mano` en Manos).
- **Q** (acción nueva `dejar_bandeja`) la deja donde apuntas o en el suelo delante.
- Mirando hacia abajo, la mano sube la bandeja al centro de la pantalla y la mantiene horizontal. Sin eso, la mira del centro nunca podría apuntar a la bandeja, que va fija en una esquina.
- La comida se pone y se quita **solo con las pinzas**: al soltarla encima queda sujeta en uno de sus 6 huecos y viaja con la bandeja; al cogerla con las pinzas se quita.
- En la bandeja, la comida va en la capa de física 6: no choca con el jugador, pero los rayos de las pinzas la ven. Las pinzas incluyen esa capa en sus rayos y `soltar()` acepta un punto opcional (para las pruebas).
- Detalle técnico: el servidor de física reescribe la posición de los RigidBody aunque estén congelados, así que la bandeja recoloca cada pieza en su hueco en cada fotograma.

Hecho en `dev`, commit `4dce7bb` (subido a `origin/dev`), a falta del playtest del usuario.

Palabras del usuario: «tendria que poner en una bandeja para llevar la comida a la parrilla, la bandeja debe de llevarla en la mano izquierda y para poner la comida en la parrilla debera con la pinza cojer la comida y ponerla en la parrilla».

**Motivo:** petición del usuario.

**Alternativas descartadas:** (pendiente de confirmar)

**Pendiente:** no se obliga a usar la bandeja; con las pinzas aún se puede llevar una pieza suelta. Queda abierto si se debe obligar.

**Ajustada por:** [[2026-12-04 La bandeja usa su propia capa de física]] (la capa 6 es «NPC» y está en la máscara del jugador; ahora es la capa 8 «BandejaMano»).

**Ajusta a:** [[2026-11-28 Mano derecha para los utensilios e izquierda para el fernet]] (la mano izquierda también lleva la bandeja).

Relacionado: [[2026-11-30 Filete cortado del lomo alto y salado por las dos caras]] · [[2026-11-23 Las pinzas colocan la comida donde apuntas]] · [[2026-11-24 La comida no choca con el jugador]] · [[2026-11-27 Vender en bandeja y comprar en conservadora]] · [[Mecánicas]] · [[2026-11-30]]
