---
tipo: diseño
estado: borrador
actualizado: 2026-11-27 22:33
---

# Mecánicas

Lista de mecánicas, sacada de la [[Demo jardín con parrilla]]. Cada una se puede convertir en su propia nota cuando se diseñe en detalle.

## Fuego
- Cantidad de **leña en el brasero** (%).
- **Avivar** el fuego.
- **Brasas** que caen bajo el brasero.
- **Pala**: pasar brasas del brasero a la zona de la parrilla.
- **Calor en la parrilla** según brasas y altura.
- **Encendido con chimenea** (F2): llenar la chimenea junto al saco de carbón, encenderla, esperar 45 s a que esté al rojo y volcar las brasas donde apuntas en la parrilla. Desde el 27-11-2026 es un utensilio del cinturón (tecla 4) que se usa con el clic izquierdo; sigue prendiendo aunque se guarde (antes se cogía con E y se usaba con F) → [[2026-11-25 Encendido con chimenea y abanico]] · [[2026-11-27 Los utensilios de la mano se usan con el clic izquierdo]]
- **Abanico** (F2, tecla 2 del cinturón): manteniendo el clic izquierdo apuntando a la parrilla aviva las brasas de ese punto que se van apagando, a cambio de gastar el carbón más rápido.
- **Magiclick** (F2, en `dev`, commit `63bf953`): obligatorio para prender la chimenea. Hay que soltar la chimenea llena (G) en el suelo o en la mesa y hacer clic en ella con el magiclick; mientras se mantiene el clic sale una llama con luz → [[2026-11-28 Magiclick obligatorio para prender la chimenea]]
- **Pala de mano** (F2, en `dev`, commit `63bf953`): vacía, un clic en la parrilla coge brasas de ese sitio con su fuego (hasta 1,2 celdas en 0,18 m) o un clic en el saco coge carbón crudo; cargada, un clic en la parrilla lo echa donde apuntas. Las brasas de la pala se apagan en 90 s → [[2026-11-28 Pala de mano para mover el carbón]]
- **Brasas vivas** (F2): el carbón se gasta, el fuego baja a un reposo si no se aviva, se pasa a las celdas vecinas con carbón, el carbón crudo enfría las brasas y al acabarse se apaga.

## Parrilla
- **Altura regulable** con manivela (clic + ratón, rueda, o R / F).
- **Módulos intercambiables** en los huecos izquierdo y derecho (teclas 1–5) → ver [[Referencias visuales#Módulos]].

## Comida
- Añadir comida.
- Dar la vuelta → **minijuego de precisión** con las pinzas (hecho en la F1). Con la comida cogida (clic izquierdo mantenido), el clic derecho abre una barra con una línea que sube y baja, y una zona perfecta aleatoria. Al soltar el clic izquierdo, la línea se para:
  - Perfecto: vuelta perfecta en el sitio.
  - Bien: se escurre de las pinzas y cae del lado bueno con una probabilidad del 80 % junto a la zona perfecta al 30 % en el borde.
  - Mal: sale despedida y **la comida cae al suelo**, o se queda donde caiga (encima de la obra de la parrilla o del saco de carbón): lo que cuenta es que sale de la parrilla y deja de cocinarse → [[2026-12-04 Con mal en las pinzas la comida se queda donde caiga]]
  - Al soltar, la comida da un **salto con dos vueltas** (0,65 s) y cae según el resultado → [[2026-11-23 Animación de salto al dar la vuelta]]
  - → [[2026-11-23 Minijuego de dar la vuelta]] · [[2026-11-23 Coger con clic mantenido]]
- Mover con las pinzas: la comida va al punto al que apuntas (hasta 1,8 m) y se queda ahí al soltar → [[2026-11-23 Las pinzas colocan la comida donde apuntas]]
- Comida caída al suelo (hecho en la F1): queda **sucia** y hay que tirarla al **cubo de basura**. Si ha pasado por la parrilla encendida, deja en el suelo una **mancha de grasa resbaladiza** ([[2026-11-23 Solo mancha la comida que ha pasado por la parrilla]]) que no desaparece hasta que se limpia manteniendo F con el **trapo viejo**, 4 s por mancha ([[2026-11-23 Trapo viejo como utensilio de limpieza]]) → [[2026-11-23 Comida caída al suelo sucia, mancha y basura]] · [[2026-11-23 Limpiar manchas manteniendo F]] · [[2026-11-23 Resbalar bajando el agarre de Cogito]]
- Texto de la comida (F2, commit `d172f22` en `dev`, a falta de la prueba del usuario): solo al mirarla o llevarla con las pinzas; enseña el término y cómo están las dos caras, sin temperaturas ni números (los números, solo con F3) → [[2026-11-27 Texto de la comida solo al mirarla y sin números]]
- **5 alimentos** (F2, en `dev`, commit `4dce7bb`): filete, chorizo, muslito de pollo, mazorca de maíz y pimiento, cada uno con sus tiempos y puntos; la hamburguesa sigue → [[2026-11-30 Cinco alimentos con primitivas y tiempos propios]]
- **Preparar el filete** (F2, en `dev`, commit `4dce7bb`): cortar un filete del lomo alto con el cuchillo (mantener el clic 0,9 s), salar la cara de arriba con el salero, darle la vuelta con las pinzas y salar la otra. El texto de la comida dice si está sin sal, con una cara o salado por las dos → [[2026-11-30 Filete cortado del lomo alto y salado por las dos caras]]
- **Bandeja en la mano izquierda** (F2, en `dev`, commit `4dce7bb`): F la coge, Q la deja; la comida se pone y se quita con las pinzas (6 huecos). Mirando abajo, la bandeja sube al centro de la pantalla → [[2026-11-30 Bandeja en la mano izquierda y comida solo con pinzas]]
- **Comprar** chorizo, pollo, maíz y pimiento en sus cajas con F → [[2026-11-30 Comprar alimentos en cajas de producto]]
- Servir a la mesa.

## Cinturón de utensilios
- F2, commit `d172f22` en `dev`, a falta de la prueba del usuario: 4 huecos, 1 pinzas · 2 abanico · 3 trapo · 4 chimenea de encendido. Las teclas 1–4 sacan el utensilio a la mano; pulsar la del que llevas lo guarda (manos libres para coger con E); la rueda pasa al siguiente. Se empieza con las pinzas. Las manchas solo se limpian con el trapo en la mano → [[2026-11-27 Cinturón de utensilios con 4 huecos]]
- Segundo playtest (28-11-2026, en `dev`, commit `63bf953`): la rueda va en las dos direcciones (arriba anterior, abajo siguiente) → [[2026-11-28 El cinturón lee la rueda del ratón directamente]]. **G** suelta el utensilio de la mano (cae delante y su hueco queda libre), **F** lo recoge al hueco seleccionado o al primero libre, y **Mayús + 1–4** lo cambia de hueco → [[2026-11-28 Soltar y recoger utensilios con G y F]]. La pala y el magiclick empiezan sueltos; para usarlos hay que soltar algo (pendiente de confirmar) → [[2026-11-28 Pala y magiclick empiezan sueltos]]
- Manos: la derecha lleva el utensilio y hace todas las interacciones; la izquierda queda para el futuro vaso de fernet → [[2026-11-28 Mano derecha para los utensilios e izquierda para el fernet]]. Desde el 30-11-2026 la izquierda también lleva la bandeja → [[2026-11-30 Bandeja en la mano izquierda y comida solo con pinzas]]
- 30-11-2026 (en `dev`, commit `4dce7bb`): el cuchillo y el salero se suman como utensilios y empiezan sueltos; ya hay 8 utensilios para 4 huecos. **Pendiente de que el usuario decida si amplía el cinturón.**
- 30-11-2026 (en `dev`, commit `4dce7bb`): **inventario de 12 huecos** con **Tab** (Esc también lo cierra). Pantalla con una rejilla de 4 × 3 y debajo los 4 huecos del cinturón; con el ratón se arrastra un objeto a otro hueco y se intercambian. Mientras está abierto, el jugador no se mueve ni usa utensilios. El cinturón sigue con 4 huecos. La pala, el magiclick, el cuchillo y el salero empiezan en el inventario, no sueltos. Si el cinturón está lleno, lo recogido con F va al inventario → [[2026-11-30 Inventario de 12 huecos con Tab y arrastrar al cinturón]] · [[2026-11-30 Los utensilios extra empiezan en el inventario]]

## Ambiente
- Hora del día: día / atardecer / noche.
- Sonido.
- Zonas: parrilla, mesa, jardín.

## Controles (primera persona)
Ratón mirar · WASD caminar · Mayús correr · Clic o E usar · 1–5 cambiar módulo · R/F manivela · P pala · Esc menú.

> [!note] Desde el 27-11-2026 las teclas 1–4 y la rueda del ratón son del cinturón de utensilios ([[2026-11-27 Cinturón de utensilios con 4 huecos]]), así que "1–5 cambiar módulo" de la demo tendrá que ir a otras teclas.

## Del core loop y la arquitectura (tablero)
- Combustibles: carbón, leña, gas. Zonas de calor directa (fuerte) e indirecta (suave).
- Acciones sobre la comida: girar, mover, salar, tapar, controlar llamaradas (la grasa que gotea las provoca).
- Saber el punto: termómetro, color, sonido; reposo al retirar.
- Cocción por cara: crudo → sellado → al punto → pasado → quemado.
- Invitados con pedido, punto deseado y paciencia; propinas, estrellas, desbloqueos.
- Utensilios: pinzas, espátula, salero, tapa.
→ [[Core loop]], [[Arquitectura]]

## Ideas por explorar
- [x] Puntos de cocción por alimento → definido en [[Arquitectura#🥩 Sistema de Cocción]].
- [x] Comensales con pedidos → [[Arquitectura#🧑‍🤝‍🧑 Invitados y Pedidos]].
- [ ] Clima: el viento ya está en el sistema de fuego; ¿lluvia?
- [ ] ¿Cómo encajan la manivela y los módulos de la demo con el core loop del tablero?
- [x] ¿Qué pasa con la comida que cae al suelo (sucia, se tira, penaliza la nota)? → resuelto: [[2026-11-23 Comida caída al suelo sucia, mancha y basura]]
- [x] Con «mal» en el minijuego, ¿la comida tiene que llegar siempre al suelo? Ahora sale de la parrilla y deja de cocinarse, pero puede quedarse encima de la obra de la parrilla o del saco de carbón. Si tiene que llegar siempre al suelo, hay que cambiar el juego (pregunta para el usuario, salió del punto 10 de la [[Auditoría de código 2026-12-04]]) → resuelto (04-12-2026): no, se queda donde caiga, como ya está → [[2026-12-04 Con mal en las pinzas la comida se queda donde caiga]]
- [ ] ¿La velocidad de la línea del minijuego sube con la dificultad o con el tipo de comida? → [[Comida en el suelo y dificultad del minijuego]]
- [ ] Perro callejero que se pasea, pilla comida al vuelo y roba si no le das (para más adelante) → [[Perro callejero]]
- [ ] Escopeta de balines heredada del abuelo para cazar palomas (muslitos para la parrilla) y palomas que vienen a robar comida, a espantar o matar; sin decidir, toca la clasificación por violencia → [[Escopeta de balines y palomas]]
- [x] Trapo para limpiar las manchas → hecho: [[2026-11-23 Trapo viejo como utensilio de limpieza]]
- [ ] Comprar cepillo y mocho con balde, cada uno más rápido (para el futuro) → [[Ruta de mejora de la limpieza]]
- [ ] Cubo de basura realista que necesita bolsa, y sacar la bolsa llena al contenedor de la calle (para más adelante) → [[Cubo de basura realista con bolsa]]
- [ ] Cortar una pieza para comprobar el punto → [[Referencias visuales]]
- [ ] Marcas de parrilla en la cara que ha tocado las varillas → [[Referencias visuales]]
- [ ] Bandeja para llevar varias piezas a la mesa (ya hay una bandeja de mano para llevar la comida a la parrilla → [[2026-11-30 Bandeja en la mano izquierda y comida solo con pinzas]]) (pedido para compartir frente a plato individual) → [[Referencias visuales]]
- [ ] Guarniciones: patatas, ensalada, pimientos asados en la parrilla → [[Referencias visuales]]
- [ ] Mesa de acompañamientos y salsas en el patio, que el jugador repone (sencilla: el GDD deja fuera la gestión de restaurante) → [[Referencias visuales]]
- [ ] Servir en la mesa con las pinzas, pieza a pieza, con reacción del invitado → [[Referencias visuales]] → en parte (09-12-2026, en `dev`, commit `9b8fc6d`, subido a `origin/dev`): se suelta la pieza en el plato de cada invitado, que la acepta o la rechaza con un aviso → [[2026-12-09 Se sirve en el plato de cada invitado]]. Desde el primer playtest (09-12-2026, en `dev`, commit `9b0334b`, subido a `origin/dev` el 10-12-2026) los platos están del lado del quincho, al alcance de las pinzas
- [ ] Servir por tandas: la carne recién salida de la parrilla puntúa más → [[Referencias visuales]]
- [ ] Embutidos (chorizo, morcilla) que sueltan grasa y provocan llamaradas; la morcilla revienta si se pasa → [[Referencias visuales]]
- [ ] Pieza de cocción larga en el kamado o el ahumador (pernil a baja temperatura) que se vigila durante la partida → [[Referencias visuales]]
- [ ] La comida hecha se enfría si no se sirve; una zona templada o una lámpara de calor la mantiene → [[Referencias visuales]]
- [ ] Entrantes (patatas, aros de cebolla, pan, pizza a la parrilla) mientras se espera la carne → [[Referencias visuales]]
- [ ] El plato del invitado se llena pieza a pieza: pide "una más" o dice "ya basta" → [[Referencias visuales]]
- [ ] Escenario o DLC gratuito de parrilla argentina con fútbol en la tele e invitados que reaccionan al partido; sin jugadores, escudos ni marcas reales → [[Referencias visuales]]

Relacionado: [[Core loop]]
