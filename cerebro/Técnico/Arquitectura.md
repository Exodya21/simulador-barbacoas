---
tipo: tecnico
estado: definido
fuente: Tablero FigJam, sección 2
actualizado: 2026-11-23 23:15
---

# Arquitectura

Cada sistema es una **escena/nodo independiente** en Godot que se comunica por **señales**. Los datos (alimentos, parrillas, recetas) viven en **Resources editables** sin tocar código.

```mermaid
flowchart TD
  M["Motor: Godot 4.x · GDScript (+ C# opcional)<br/>Física Jolt · Renderer Forward+ · Export PC / Web"] --> G["GameManager (autoload)<br/>Estado de partida, ronda, reloj, eventos globales"]
  G --> F[🔥 Fuego]
  G --> C[🥩 Cocción]
  G --> I[✋ Física e Interacción]
  G --> P[🧑‍🤝‍🧑 Invitados y Pedidos]
  G --> S[⭐ Puntuación y Progresión]
  G --> V[✨ Presentación]
```

## Sistemas

### 🔥 Sistema de Fuego
- Combustible: carbón, leña, gas
- Temperatura por zonas (rejilla de celdas de calor) → hecho en la F1: `RejillaCalor`, 8×4 celdas ([[2026-11-22 Rejilla de calor por celdas]])
- Brasas vivas (F2, commit `cba34da` en `dev`): cada celda tiene `carbon` y `fuego`; calor = fuego × min(1, carbón × 2). Funciones `echar_carbon`, `avivar`, `encender_dos_zonas`, `carbon_total` y `calor_medio`; export `empezar_encendida`. Brasas visibles con un MultiMesh y el shader `shaders/brasas.gdshader`; la rejilla se dibuja con barras (`crear_barras`) → [[2026-11-25 Encendido con chimenea y abanico]]
- Objetos de encendido: `chimenea_encendido`, `saco_carbon` y `abanico`. Primero (commit `cba34da`) eran objetos de Cogito en `escenas/fuego/` que leían F ellos mismos ([[2026-11-25 Chimenea y abanico leen F mientras se llevan]], sustituida). Desde el 27-11-2026 (commit `d172f22` en `dev`) la chimenea y el abanico son utensilios de mano en `escenas/utensilios/` que se usan con el clic izquierdo → [[2026-11-27 Los utensilios de la mano se usan con el clic izquierdo]]
- Cinturón (commit `d172f22` en `dev`): autoload `Cinturon` (`scripts/utensilios/cinturon.gd`) con 4 huecos, barra `scripts/interfaz/cinturon_hud.gd` y base `UtensilioMano` (`scripts/utensilios/utensilio_mano.gd`) de la que heredan los cuatro utensilios; se esconden los huecos rápidos de Cogito → [[2026-11-27 Cinturón de utensilios con 4 huecos]]
- Segundo playtest (28-11-2026, commit `63bf953` en `dev`):
  - Manos: `scripts/jugador/manos.gd` y `escenas/jugador/manos.tscn` (cajas y cilindros desde código). `UtensilioMano` gana los exports `punto_agarre`, `eje_agarre` y `brazo_agarre` y la función `transform_mano()`; la mano izquierda tiene un `Marker3D` «Sujecion» → [[2026-11-28 Mano derecha para los utensilios e izquierda para el fernet]]
  - `Depuracion` empieza siempre apagado → [[2026-11-28 La depuración empieza apagada]]
  - Utensilio suelto: `RigidBody3D` con `scripts/utensilios/utensilio_suelto.gd`, caja de colisión calculada del modelo y `BasicInteraction` «Guardar en el cinturón». Acción nueva `soltar_utensilio` (G). `Cinturon` gana `quitar`, `guardar` y `mover` → [[2026-11-28 Soltar y recoger utensilios con G y F]]
  - El cinturón lee la rueda directamente, sin las acciones (un botón de Cogito las dejó las dos en la rueda abajo, también en el `options.cfg` del usuario) → [[2026-11-28 El cinturón lee la rueda del ratón directamente]]
  - Pala: `scripts/fuego/pala_mano.gd`, `escenas/utensilios/pala_mano.tscn` y `RejillaCalor.sacar_carbon` → [[2026-11-28 Pala de mano para mover el carbón]]
  - Magiclick: `scripts/fuego/magiclick.gd`, `escenas/utensilios/magiclick.tscn` → [[2026-11-28 Magiclick obligatorio para prender la chimenea]]
  - Inventario (30-11-2026, commit `4dce7bb` en `dev`): `Cinturon` gana `inventario` (12 huecos), `INICIALES_INVENTARIO`, `EN_INVENTARIO`, `inventario_abierto` y la señal `inventario_abierto_cambiado`, y las funciones `intercambiar`, `objeto_en` y `tiene`. Pantalla en `scripts/interfaz/inventario_hud.gd` y `scripts/interfaz/hueco_inventario.gd` (arrastrar y soltar de los `Control`), creada por `CinturonHud`. Usa la acción `inventory` de Cogito y bloquea al jugador con una función apilada en su `InputRouter`; el inventario de Cogito ya no se abre. Herramienta `herramientas/captura_inventario.gd` → [[2026-11-30 Inventario de 12 huecos con Tab y arrastrar al cinturón]]
  - Guardado (04-12-2026, commit `9dfa29c` en `dev`): `Herencia` guarda los huecos del cinturón y el inventario en `user://estancia.cfg`, sección `[cinturon]`, al cambiar (`Cinturon.cambiado`) y al cerrar la ventana; no guarda mientras carga (`_cargando`). `Cinturon.restaurar()` ignora ids desconocidos o repetidos y devuelve al inventario lo que falte. `Herencia.reiniciar()` reinicia también el cinturón. `PruebaBase` hace que las pruebas usen `user://prueba_partida.cfg`, que empieza de cero y se borra al acabar. `test_cinturon` (92) → [[2026-12-04 El cinturón y el inventario se guardan en la partida]]
  - La prueba de humo (`pruebas/humo.gd`) busca la `CajaComida` en el patio de prueba, no en la escena principal (fallaba desde `69fdde1`). Herramienta nueva `herramientas/captura_manos.gd`.
  - Clases partidas (04-12-2026, commit `82df5fd` en `dev`; punto 3 y 12 de la auditoría) → [[2026-12-04 Clases grandes partidas por responsabilidad]]:
    - `RejillaCalor` se queda con la simulación; lo que se ve (barras con `Paleta.METAL`, brasas, luz y la depuración con F3) está en `RejillaDibujo` (`scripts/fuego/rejilla_dibujo.gd`), hijo «Dibujo» que crea la rejilla.
    - El utensilio tirado es la escena `escenas/utensilios/utensilio_suelto.tscn`, con su `BasicInteraction` «Recoger» dentro (el dueño ya es el objeto, sin `owner` a mano); `utensilio_suelto.gd` tiene `envolver()` y `caja_mallas()`.
    - Las pinzas usan `VueltaEnElAire` (`scripts/utensilios/vuelta_en_el_aire.gd`) para la animación de dar la vuelta, `BarraMinijuego.mostrar_resultado_de()` para el mensaje y el `rayo_mira` de `UtensilioMano`.
  - `Herencia._cinturon()` busca el autoload desde la raíz del árbol (`Engine.get_main_loop()`) y no con una ruta absoluta, que fallaba cuando las pruebas o las herramientas cambian la partida en `_initialize()` (04-12-2026, commit `82df5fd` en `dev`).
  - Herramientas de captura: `PartidaCaptura` (`herramientas/partida_captura.gd`) hace que usen `user://captura_partida.cfg`, que se borra al acabar → [[2026-12-04 Las herramientas de captura usan una partida aparte]]. Herramienta `herramientas/huella_estancia.gd`: huella de la estancia construida (nodos, posiciones, mallas, colores, colisiones, luces y textos) en ruinas y reformada, para comprobar que un cambio no altera el escenario.
- Encendido, apagado, viento
- Llamaradas cuando gotea grasa

### 🥩 Sistema de Cocción
- Cada alimento: temperatura interna y superficie por cara → hecho en la F1: `EstadoCoccion` y `TipoAlimento` ([[2026-11-22 Cocción por caras con superficie e interior]])
- Estados: crudo → sellado → al punto → pasado → quemado
- Shader que mezcla texturas según cocción → en `dev` (commit `4dce7bb`), `shaders/coccion.gdshader` es común a todos los alimentos: colores por material, `intensidad_grano`/`escala_grano`, `intensidad_marcas`, veta de grasa (`grasa_desde_z`), `tumbado` para mallas giradas y sal con los instance uniforms `sal_arriba`/`sal_abajo` → [[2026-11-30 Un shader de cocción común a todos los alimentos]]
- Alimentos (en `dev`, commit `4dce7bb`): `escenas/alimentos/{filete,chorizo,pollo,maiz,pimiento}.tscn` y `datos/alimentos/*.tres`; `TipoAlimento.lleva_sal` → [[2026-11-30 Cinco alimentos con primitivas y tiempos propios]]
- Preparación (en `dev`, commit `4dce7bb`; la capa 8 de la bandeja, en `9dfa29c`): `scripts/preparacion/` con `lomo_alto.gd`, `cuchillo.gd`, `salero.gd`, `bandeja_mano.gd` y `caja_producto.gd`; escenas en `escenas/preparacion/` y `escenas/utensilios/`. En la bandeja la comida va en la capa de física 8 «BandejaMano» (`BandejaMano.CAPA_EN_MANO = Capas.BANDEJA_MANO`, antes `1 << 7`; ninguna máscara la incluye, así que no choca con el jugador ni con los invitados; los rayos de las pinzas y el salero sí la ven y usan esa constante). Hasta el 04-12-2026 era la capa 6, que es «NPC» y está en la máscara del jugador → [[2026-12-04 La bandeja usa su propia capa de física]]. La comida se recoloca en su hueco cada fotograma, porque el servidor de física mueve los RigidBody aunque estén congelados. Acción nueva `dejar_bandeja` (Q). Prueba `test_preparacion` (53 desde el 04-12-2026; comprueba que esa capa no está en la máscara del jugador ni de ningún cuerpo) y herramienta `herramientas/captura_preparacion.gd` → [[2026-11-30 Filete cortado del lomo alto y salado por las dos caras]] · [[2026-11-30 Bandeja en la mano izquierda y comida solo con pinzas]]
- Tablas de cocción por tipo de carne → de momento, todas las carnes usan la de la hamburguesa (09-12-2026, en `dev` sin commit): filete, chorizo y pollo con `segundos_por_grado` 25, `calentamiento` 0,5, `enfriamiento` 0,15, `temperatura_inicial` 5, `conduccion` 0,008 y puntos 52/60/70/77 °C. El chorizo y el pollo conservan su `peso_caras` (0,3/0,3/0,05/0,05/0,15/0,15) por ser cilíndricos; maíz y pimiento sin cambios → [[2026-12-09 Las carnes se cocinan como la hamburguesa de momento]]

### ✋ Física e Interacción
- Primera persona (plantilla [[Juegos de referencia#Cogito|Cogito]])
- Pinzas, espátula, salero, tapa
- RigidBody + Jolt para coger, girar, tirar
- Raycast para apuntar
- **Regla (30-11-2026):** toda interacción de Cogito creada por código necesita `owner` = el `CogitoObject`. `CogitoObject.find_interaction_nodes()` busca con `find_children(..., owned = true)` y no ve las interacciones sin dueño: Cogito muestra el objeto, pero sin acciones. Por eso F no recogía los utensilios soltados con G; arreglado en `UtensilioMano._dejar_en_mundo()` con `interaccion.owner = cuerpo` (commit `dc9d38f` en `dev`). Las pruebas deben pasar por el sistema de interacción de Cogito (mirar el objeto y pulsar `interact`), no llamar a `recoger()` directamente → [[2026-11-28 Soltar y recoger utensilios con G y F]]
- **Regla (06-12-2026):** con objetos que pueden haberse borrado, siempre `is_instance_valid()` antes de `is`, sobre todo con lo que devuelve Cogito (`interactable` del `PlayerInteractionComponent`). En Godot, `is` con un objeto ya borrado da el SCRIPT ERROR «Left operand of 'is' is a previously freed instance», y al jugar desde el editor el depurador para el juego (parece que se congela). Pasaba al recoger con F un utensilio soltado: su `UtensilioSuelto` se borra pero Cogito lo sigue apuntando, y `Jugador.mirado()` (llamado desde `CoccionComponente._mirado()`) hacía `objeto is Node and is_instance_valid(objeto)`. Arreglado en `Jugador.mirado()` y `Jugador.interaccion()` (commit `00c407b` en `dev`); `test_ayudantes` (17) lo vigila → [[2026-12-06]]
- **Ayudantes comunes (04-12-2026, commit `a966417` en `dev`):** `Capas` (`scripts/capas.gd`) tiene las capas de física con los nombres de `layer_names` (ENTORNO, INTERACTUABLES, AGUA, NO_FISICOS, JUGADOR, NPC, BANDEJA_MANO y MIRA = entorno + objetos, para los rayos); en los scripts no se escribe `1 << n` a mano, en las `.tscn` siguen los números. `Jugador` (`scripts/jugador/jugador.gd`, estática y sin tipos de Cogito) da `nodo()`, `interaccion()`, `avisar(arbol, clave)`, `mirado()` y `lleva_algo()`. `AvisoFlotante` (`scripts/interfaz/aviso_flotante.gd`) enseña un texto unos segundos en una `Label3D`. Prueba `test_ayudantes` (11) → [[2026-12-04 Capas y avisos al jugador en clases comunes]]
- **Acceso a los autoloads (04-12-2026, commit `4471b8e` en `dev`):** los autoloads nuestros tienen nombre de clase (`EstadoCinturon`, `EstadoHerencia`, `EstadoDepuracion`, `EstadoEquipo`) y se piden a la clase estática `Globales` (`scripts/globales.gd`): `cinturon()`, `herencia()`, `depuracion()`, `equipo()`, `depurando()` e `input_router()` (Cogito, sin tipo). Usa `Engine.get_main_loop()`, así que vale antes de entrar en el árbol. En los scripts no se escribe `get_node_or_null("/root/…")`; las pruebas sí usan `root.get_node("…")`. `test_ayudantes` (15) → [[2026-12-04 Acceso tipado a los autoloads con Globales]]
- **API del cinturón (04-12-2026, commit `4471b8e` en `dev`):** `Cinturon.seleccionar(i)` siempre saca a la mano; `alternar(i)` (teclas 1–4) lo guarda si ya estaba; `manos_libres()`. `UtensilioMano.puede_usarse()` (antes `jugador_lleva_algo()`): en la mano, inventario cerrado y nada cogido con E. `test_cinturon` (93) → [[2026-12-04 Seleccionar y alternar separados en el cinturón]]
- **Señales de eventos de juego (04-12-2026, commit `2a14581` en `dev`):** `cortado` (lomo), `salada` (salero), `prendida` (magiclick), `volcada` (chimenea), `vendida` (bandeja de venta), `limpiada` (mancha), `ensuciada` (suciedad), `comida_tirada` (basura), y `cogido` y `soltado` (pinzas) quedan para el audio y la puntuación. Desde el 06-12-2026 (commit `9e531f5` en `dev`) las escucha el autoload `Sonido` → [[2026-12-06 Un autoload Sonido escucha las señales de evento]]; la puntuación aún no. Se quitaron `abanicando` (usar `abanicando_ahora`), `cargada`, `vaciada`, `comida_puesta`, `comida_quitada` y `estado_cambiado` (usar `estado`) → [[2026-12-04 Las señales de eventos de juego se quedan para el audio]]
- **Ayudantes de las pruebas (04-12-2026, commit `2a14581` en `dev`):** `PruebaBase` tiene `esperar_fisica(segundos)`, `frames_fisica(n)`, `utensilio(id)` y `contar_senal(senal)` (cuenta cuántas veces se emite una señal); las pruebas no los copian (punto 9 de la [[Auditoría de código 2026-12-04]])
- **Posiciones de las pruebas (04-12-2026, commit `509fed5` en `dev`):** el marcador `ZonaLibre` (`Marker3D` en `escenas/patio_prueba.tscn`, en (-2, 0, 1)) marca un sitio del suelo despejado. `PruebaBase.zona_libre(desplazamiento)` da posiciones relativas a él y `comprobar_despejado(punto, radio)` comprueba con una consulta de física que allí solo está el suelo, y si no dice qué estorba. Las pruebas no usan coordenadas fijas del patio; las de `RejillaCalor` usan coordenadas locales de la rejilla. `test_pinzas` fija la semilla de las pinzas (`SEMILLA = 20261204`) (puntos 10 y 11 de la [[Auditoría de código 2026-12-04]])
- **Colores (04-12-2026, commit `9ca841c` en `dev`):** ningún color se escribe suelto en el código (`Color("…")` dentro de una función). Se usa uno de `Paleta` (`scripts/paleta.gd`, donde está escrita la regla) o una constante con nombre: los del escenario, `C_*` en `EstanciaPiezas`; `C_TABLA` y `C_AVISO` en el cartel de obra y `C_TINTA` en el HUD de la estancia. Interfaz con transparencia: `Color(Paleta.CARBON, 0.8)`. `test_ayudantes` (16) lo vigila y dice el archivo y la línea (punto 13 de la [[Auditoría de código 2026-12-04]]) → [[2026-12-04 Ningún color suelto en el código]]

### 🧑‍🤝‍🧑 Invitados y Pedidos
- Cola de pedidos con punto deseado
- Paciencia / humor de cada invitado
- NPCs low-poly con animaciones simples
- Idea para más adelante: un perro callejero como NPC → [[Perro callejero]]
- **Hecho (09-12-2026, en `dev`, commit `9b8fc6d` subido a `origin/dev`, a falta del playtest del usuario)** en `scripts/invitados/`:
  - `Pedido` (`pedido.gd`, `RefCounted`): alimento + punto pedido. `al_azar(menu, rng)`; `texto()` da «Hamburguesa · al punto» (con «·» para que no choque el género); `evaluar(comida, paciencia 0–1)` devuelve `{aceptada, motivo, nota, pago}` (fórmula en [[#⭐ Puntuación y Progresión]]).
  - `TipoAlimento.puntos_pedido`: hamburguesa y filete piden poco hecho, al punto o hecho; chorizo y pollo, hecho (desde el 09-12-2026, en `dev` sin commit, también poco hecho, al punto o hecho, como la hamburguesa → [[2026-12-09 Las carnes se cocinan como la hamburguesa de momento]]); maíz y pimiento, al punto (valor por defecto). El filete queda fuera del menú hasta poder comprar otro lomo → [[2026-12-09 El filete queda fuera del menú de los invitados]]
  - `Invitado` (`invitado.gd`, `AnimatableBody3D` en la capa NPC): low-poly con cajas y una bola (piel, camisa de color al azar, a veces sombrero), sin animaciones salvo un balanceo al andar. Fases `LLEGANDO` → `ESPERANDO` → `COMIENDO` → `YENDOSE`. Camina desde la tranquera por (0,0,30) → (0,0,16) → (4,0,2), sin pasar por el aljibe, hasta su sitio. Pedido en un `Label3D` encima y barra de paciencia de verde a roja. La comida que pasa 0,8 s en su plato la prueba: si no la acepta avisa y la deja; si la acepta la congela, se la come en 4 s y se va. Sin paciencia se va enfadado con nota 0. Señales `servido` (evento de juego: el autoload `Sonido` pone «venta»), `atendido` y `sentado` → [[2026-12-09 Se sirve en el plato de cada invitado]]
  - `Asado` (`asado.gd`, nodo «Asado» en `escenas/estancia/estancia.tscn`, con `rejilla` = `Parrilla/RejillaCalor`): pone 3 platos en la mitad de la mesa del patio que sigue en pie aunque esté en ruinas (x −5,14, −3,43 y −1,71 respecto a `PlanoEstancia.MESA`). Empieza solo cuando alguna celda tiene brasas ≥ 0,4; llegan 3 invitados, uno cada 25 s, con 360 s de paciencia; al atender a los 3, aviso de resumen (nota media y lo cobrado) y, a los 60 s, otro asado si sigue habiendo brasas. El pago va a `Herencia.ganar` y los avisos al HUD por `Herencia.aviso` → [[2026-12-09 Los invitados llegan solos cuando hay brasas]] · [[2026-12-09 Nota, propina y ritmo del asado]]
  - `HudPedidos` (`hud_pedidos.gd`, `CanvasLayer` que crea `Asado`): panel «Comandas» arriba a la izquierda con cada pedido y su paciencia en %.
  - Textos nuevos `INVITADO_*` y `ASADO_*` en `idiomas/juego_es.po`, `juego_en.po` y `juego_de.po`.
  - Prueba `pruebas/test_invitados.gd` (47 comprobaciones); pasan las 15 pruebas y la de humo; la partida real no cambia (md5). Herramienta `herramientas/captura_invitados.gd`.
  - **Cambios del primer playtest (09-12-2026, en `dev` sin commit encima de `9b8fc6d`, pedidos por el usuario, a falta de probarlos):** en `asado.gd`, los platos pasan al borde de la mesa del lado del quincho (`PLATO` z −0,42; antes +0,32, lado sur), porque las pinzas alcanzan 1,8 m y desde el otro lado no se llegaba; los invitados se ponen de ese lado (`DE_PIE_Z` −1,6; antes +1,6) mirando a la mesa, y el `CAMINO` la rodea por el oeste con un punto nuevo (12, 0, −5,6). Paciencia 300 s (antes 360). `test_invitados` sube a 55 comprobaciones (platos al alcance, carnes como la hamburguesa, espera); pasan las 15 pruebas y la de humo; la partida real no cambia. `captura_invitados.gd` mira ahora desde el sur → [[2026-12-09 Se sirve en el plato de cada invitado]] · [[2026-12-09 Nota, propina y ritmo del asado]]

### ⭐ Puntuación y Progresión
- Nota por punto, tiempo y presentación
- **Nota de los pedidos (09-12-2026, en `dev`, commit `9b8fc6d` subido a `origin/dev`, a falta del playtest del usuario)**, en `Pedido.evaluar()` → [[2026-12-09 Nota, propina y ritmo del asado]]:
  - Nota de 1 a 5 = 5 × punto (exacto 1; uno al lado 0,6; dos 0,3; tres 0,15) × caras de arriba y abajo × sal (0,8 si lleva sal y le falta en una cara) × espera (de 0,7 sin paciencia a 1 con más de la mitad). No acepta comida cruda, sucia ni de otro alimento.
  - **Desde el 09-12-2026 (en `dev` sin commit, pedido por el usuario tras el primer playtest):** nota = 5 × punto × caras × espera. Sin sal; la espera, en la función estática `Pedido.factor_espera(paciencia)`, vale 1 con más de media paciencia y baja hasta 0,5 al acabarse (antes 0,7). La sal ya no cuenta en ninguna nota ni precio.
  - `BandejaVenta` tiene ya `class_name` y la función estática `factor_caras(estado)` (quemada 0,3, pasada 0,75, sin sellar 0,6), compartida por la bandeja de venta y `Pedido`.
  - Pago = `precio_venta` × nota / 5, con propina de +10 % con nota 4 y +30 % con 5, redondeado a 50.
  - Se escribe «Nota: 4/5», sin estrellas → [[2026-12-09 La nota se escribe sin estrellas]]
- Dinero → nuevas parrillas, utensilios, recetas (idea: [[Ruta de mejora de la limpieza]], trapo → cepillo → mocho)
- Modo carrera + modo libre (sandbox)
- Estancia (commit `69fdde1` en `dev`): autoload `Herencia` (`scripts/estancia/herencia.gd`) con el dinero, las reformas hechas y la carta leída, guardado en `user://estancia.cfg`; con F3 activa, F4 da 10.000 $. Reformas como Resources `Reforma` en `datos/estancia/*.tres`; cartel de obra, conservadora y bandeja de venta en `escenas/estancia/`; HUD `scripts/estancia/hud_estancia.gd`. `TipoAlimento` gana `precio_venta` y `coste_compra` → [[2026-11-27 Ocho reformas con requisitos en cadena]] · [[2026-11-27 Vender en bandeja y comprar en conservadora]]
- Escenario: `Estancia` (`scripts/estancia/estancia.gd`, @tool) y `Geo` (`scripts/estancia/geo.gd`) lo levantan desde código; escena principal `escenas/estancia/estancia.tscn` → [[2026-11-27 Escenario construido desde código con primitivas]] · [[2026-11-27 La estancia es la escena principal]]
  - Desde el 04-12-2026 (commit `82df5fd` en `dev`) `Estancia` solo dirige: `PlanoEstancia` (`plano_estancia.gd`) tiene las posiciones y `sin_pasto()`, `EstanciaPiezas` (`estancia_piezas.gd`) los colores `C_*`, las piezas y las luces del fuego que parpadean, y `scripts/estancia/zonas/` un archivo por zona más `fijo.gd`, cada uno con `construir()` estática, llamados con `CONSTRUCTORES[id].construir(...)`. Todo `@tool` → [[2026-12-04 Clases grandes partidas por responsabilidad]]

### ✨ Presentación
- VFX (06-12-2026, commit `9e531f5` en `dev`): **CPUParticles3D** (humo, llamas, chispas), no GPUParticles3D → [[2026-12-06 CPUParticles3D para humo, llamas y chispas]]
  - `EfectosFuego` (`scripts/fuego/efectos_fuego.gd`) fabrica humo (bocanadas redondas), llamas (conos de 4 caras, de amarillo a naranja) y chispas (cubitos). La intensidad se cambia con los puntos de salida (`EMISSION_SHAPE_POINTS`) o con `color.a`, nunca con `amount` (reinicia las partículas).
  - `RejillaEfectos` (`scripts/fuego/rejilla_efectos.gd`), hijo «Efectos» que crea `RejillaCalor` (como `RejillaDibujo`): llamas bajas entre las brasas según el fuego por encima del reposo, llamas altas y chispas donde se aviva (`RejillaCalor.avivado_celda(i)`), un velo fino de humo, el bucle de brasas según el calor medio y `chispas_en(punto)` al volcar la chimenea.
  - `CoccionEfectos` (`scripts/coccion/coccion_efectos.gd`), hijo «Efectos» que crea `CoccionComponente`: chisporroteo de 90 °C a 230 °C de rejilla y humo claro, oscuro y más espeso desde el grado 2,6 de la cara apoyada → [[2026-12-06 El humo y el chisporroteo dicen el punto de la comida]]
  - Chimenea de encendido: mucho humo blanco al prender, que va a menos; desde la mitad, llamas por la boca y crepitar. Vacía, nada.
  - Colores nuevos de `Paleta`: `HUMO` (`dcd6cf`), `HUMO_QUEMADO` (`4a4541`) y `CHISPA` (`ffb347`).
- Audio (06-12-2026, commit `9e531f5` en `dev`): 15 sonidos propios en `arte/sonidos/*.wav`, hechos con `herramientas/sonidos.py`, por el bus SFX → [[2026-12-06 Sonidos propios sintetizados con un script]]
  - `Sonidos` (`scripts/sonido/sonidos.gd`): `reproducir(nombre, posicion)` para golpes sueltos y `bucle()` / `poner_bucle()` para los continuos.
  - Autoload `Sonido` (`scripts/sonido/sonido.gd`, clase `EstadoSonido`, `Globales.sonido()`): tabla `EVENTOS` de señal → sonido; conecta las 10 señales de eventos de juego de cualquier nodo que entre en el árbol, sin conectar dos veces si cambia de padre → [[2026-12-06 Un autoload Sonido escucha las señales de evento]]
  - Bucles en cada nodo: abanico, brasas de la rejilla y de la chimenea, y chisporroteo de cada pieza de comida. El magiclick solo hace el click del encendido: desde el 06-12-2026 a las 13:02 (commit `f2203a8` en `dev`) ya no tiene bucle de llama, porque la llama de un magiclick no suena; se quitaron `llama.wav` y su `.import`. Quedan 14 sonidos.
  - Tabla `VOLUMEN` en el autoload `Sonido` (06-12-2026, commit `f2203a8` en `dev`): volumen propio para los eventos que deben sonar más flojos, `pinzas_coger` −6 dB y `pinzas_soltar` −8 dB. El abanico baja en su nodo de −4 a −20 dB (casi no se oye).
  - Síntesis (mismo ajuste): los crujidos son `pop()`, golpes de ruido de banda ancha sin tono que se apagan en pocos milisegundos. Las bandas estrechas y los tonos que duran (lo que había antes) suenan a papel de aluminio o a vidrio.
  - Niveles (06-12-2026, commit `71ea928` en `dev`): los WAV salen de `sonidos.py` con nivel medio fijo, −30 dBFS RMS los bucles y −24 dBFS los golpes, pico como mucho a −9 dBFS y nada por encima de 9 kHz. Antes tenían el pico a −1,9 dBFS y la mezcla saturaba. El volumen de cada uno se ajusta en el código (`volume_db`), no en el archivo.
  - El bus SFX (`default_bus_layout.tres`) lleva un limitador `AudioEffectHardLimiter` con techo −1 dB, para que muchos sonidos a la vez no saturen. Desde `71ea928`, `project.godot` dice de forma explícita `[audio] buses/default_bus_layout` apuntando a ese archivo (lo escribió el editor de Godot al abrirse; es el mismo archivo de siempre).
  - Godot 4.7 no lee el punto de bucle del WAV al importar: los bucles (chisporroteo, brasas, abanico; antes también llama) llevan `edit/loop_mode=2` en su `.import`.
  - Pruebas: `test_efectos` (38; 37 desde el ajuste de las 13:02, sin bucle de llama) y `test_fuego` (52). `PruebaBase.contar_senal` ya no llama a `unbind(0)` con señales sin argumentos. Herramienta `herramientas/captura_fuego.gd`.
- HUD: termómetro, pedidos, tutorial

## Capa de datos
- 📦 **Datos** (Resources `.tres`): alimentos, parrillas, combustibles, recetas, niveles
- 💾 **Guardado**: JSON / ConfigFile

Relacionado: [[Stack]], [[Core loop]], [[Skills de Claude]]

![[figjam-2-arquitectura.webp]]
