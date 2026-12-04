---
tipo: tecnico
fecha: 2026-12-04
---

# Auditoría de código 2026-12-04

Petición del usuario: «quiero que hagas una auditoría de código para ver si estamos utilizando buenas prácticas y clean code».

Se revisó el código nuestro de `dev` en el commit `dc9d38f` (unas 7.700 líneas, sin Cogito).

## Lo que está bien
- Nombres y comentarios coherentes en español.
- Tipado estático casi en todo: solo hay 5 variables sin tipo, todas por Cogito.
- Datos en recursos `.tres` (`TipoAlimento`).
- Lógica separada de los nodos (`EstadoCoccion`).
- 12 pruebas headless con unas 500 comprobaciones y `comprobar.sh`.
- Sin `print`, ni código comentado, ni `TODO`.

## Prioridad alta (fallos)
1. **Capa de la bandeja.** Estaba en la capa 6, que es «NPC» y está en la máscara del jugador (33 = capas 1 y 6), así que podía chocar con el jugador y con los futuros invitados. La prueba solo miraba el número de capa. → **Arreglado** → [[2026-12-04 La bandeja usa su propia capa de física]]
2. **Guardado.** El cinturón y el inventario no se guardaban, y lo tirado se perdía al salir. → **Arreglado** → [[2026-12-04 El cinturón y el inventario se guardan en la partida]]

## Prioridad media (diseño)
3. Clases demasiado grandes:
   - `estancia.gd` (938 líneas, 7 funciones de más de 45 líneas y 68 colores escritos a mano): partirla por zonas.
   - `rejilla_calor.gd` (510): separar la simulación de lo que pinta.
   - `utensilio_mano.gd` (256): el estado «suelto» debería ser una escena `.tscn` y no un `set_script` sobre `RigidBody3D.new()`.
   - `pinzas.gd` (320).
   - → **Hecho** (04-12-2026, commit `82df5fd` subido a `origin/dev`): `estancia.gd` 126 líneas (con `PlanoEstancia`, `EstanciaPiezas` y un archivo por zona en `scripts/estancia/zonas/`), `rejilla_calor.gd` 363 (lo que se ve va a `RejillaDibujo`), `utensilio_mano.gd` 194 (escena `utensilio_suelto.tscn`) y `pinzas.gd` 264 (`VueltaEnElAire` y `BarraMinijuego.mostrar_resultado_de()`) → [[2026-12-04 Clases grandes partidas por responsabilidad]]
4. Los números de capa están repetidos en 7 archivos: hay que crear una clase de constantes `Capas`. → **Hecho** (04-12-2026, commit `a966417` subido a `origin/dev`): clase `Capas` → [[2026-12-04 Capas y avisos al jugador en clases comunes]]
5. Los avisos al jugador (`Player → player_interaction_component → send_hint`) están copiados en 9 sitios, con 27 accesos con `get`/`has_method`/`set`: hace falta una función común (un autoload `Avisos`). → **Hecho** (04-12-2026, commit `a966417` subido a `origin/dev`): en vez del autoload, clases estáticas `Jugador` y `AvisoFlotante` → [[2026-12-04 Capas y avisos al jugador en clases comunes]]
6. Los autoloads se buscan por texto con `get_node_or_null("/root/…")` 13 veces para `Cinturon` y más para `Herencia` y `Depuracion`: mejor un acceso tipado. → **Hecho** (04-12-2026, commit `4471b8e` subido a `origin/dev`): clase estática `Globales` y nombres de clase `EstadoCinturon`, `EstadoHerencia`, `EstadoDepuracion` y `EstadoEquipo`; fuera los 24 accesos por texto de 14 archivos → [[2026-12-04 Acceso tipado a los autoloads con Globales]]
7. API engañosa:
   - `Cinturon.seleccionar(i)` deselecciona si el hueco ya estaba elegido: separarlo en `seleccionar` y `alternar`.
   - `jugador_lleva_algo()` ya significa también «inventario abierto»: renombrarla a `puede_usarse()`.
   - → **Hecho** (04-12-2026, commit `4471b8e` subido a `origin/dev`): `seleccionar`, `alternar` y `manos_libres` en `Cinturon`, y `puede_usarse()` en `UtensilioMano` → [[2026-12-04 Seleccionar y alternar separados en el cinturón]]
8. Hay 16 señales que nadie conecta (`cortado`, `salada`, `vendida`, `volcada`…): decidir si se usan para el audio o la puntuación, o quitarlas. → **Hecho** (04-12-2026, commit `2a14581` subido a `origin/dev`): se quitan 6 (`abanicando`, `cargada`, `vaciada`, `comida_puesta`, `comida_quitada` y `estado_cambiado`) y se quedan 10 como eventos de juego para el audio y la puntuación, con su comentario y comprobadas en las pruebas → [[2026-12-04 Las señales de eventos de juego se quedan para el audio]]

## Prioridad baja (limpieza)
9. Ayudantes repetidos en las pruebas (`_esperar_fisica` en 6 archivos, `_utensilio`, `_frames_fisica`): pasarlos a `PruebaBase`. → **Hecho** (04-12-2026, commit `2a14581` subido a `origin/dev`): `PruebaBase` tiene `esperar_fisica(segundos)`, `frames_fisica(n)`, `utensilio(id)` y el nuevo `contar_senal(senal)`; fuera las copias de 8 pruebas (`_esperar_fisica` en 6, `_utensilio` en 2 y `_frames_fisica` en 2)
10. `test_pinzas` falla de vez en cuando (1 de cada 8): fijar la semilla o comprobar «fuera de la parrilla». → **Hecho** (04-12-2026, commit `509fed5` subido a `origin/dev`), con las dos cosas:
    - Causa: el azar de las pinzas no tenía semilla fija, así que el tiro de «mal» salía cada vez hacia un sitio distinto; y la prueba exigía «acaba en el suelo» (y < 0,3), pero la pieza puede quedarse encima de la obra de la parrilla (y = 1,03) o del saco (y = 0,57).
    - La prueba fija la semilla de las pinzas (`SEMILLA = 20261204`): el minijuego y el tiro salen igual en cada ejecución.
    - La comprobación es lo que significa «mal» en el juego: la pieza sale de la parrilla y deja de cocinarse (`cara_apoyada == -1`), caiga donde caiga.
    - 10 de 10 ejecuciones seguidas en verde.
    - Queda una pregunta de diseño: [[Mecánicas]] dice que con «mal» la comida «cae al suelo», pero puede quedar encima de otra cosa. Si se quiere que siempre llegue al suelo, hay que cambiar el juego, no la prueba. → Resuelta el 04-12-2026: se queda donde caiga, como ya está; no se cambia nada → [[2026-12-04 Con mal en las pinzas la comida se queda donde caiga]]
11. Las pruebas dependen de posiciones del patio. → **Hecho** (04-12-2026, commit `509fed5` subido a `origin/dev`):
    - Marcador nuevo `ZonaLibre` (`Marker3D`) en `escenas/patio_prueba.tscn`, en (-2, 0, 1), un sitio del suelo despejado.
    - `PruebaBase.zona_libre(desplazamiento)` da posiciones relativas al marcador y `comprobar_despejado(punto, radio)` comprueba con una consulta de física que allí solo está el suelo; si alguien reordena el patio, la prueba dice qué estorba. Probado: con radio 1 m detecta la `CajaComida` de al lado.
    - Sin coordenadas fijas del patio en `test_cinturon`, `test_jugador_comida`, `test_limpieza`, `test_parrilla` y `test_fuego`. Las pruebas unitarias de `RejillaCalor` siguen con coordenadas locales de la rejilla, que no dependen del patio.
12. `rayo_mira` está duplicado entre `utensilio_mano.gd` y `pinzas.gd`. → **Hecho** (04-12-2026, commit `82df5fd` subido a `origin/dev`): las pinzas usan el `rayo_mira` de `UtensilioMano` → [[2026-12-04 Clases grandes partidas por responsabilidad]]
13. Paleta poco usada. → **Hecho** (04-12-2026, commit `9ca841c` subido a `origin/dev`):
    - Regla nueva en `scripts/paleta.gd`: ningún color suelto en el código; se usa `Paleta` o una constante con nombre (los del escenario, en `EstanciaPiezas`), y para la interfaz con transparencia `Color(Paleta.CARBON, 0.8)`.
    - Los colores de la paleta escritos a mano (bandeja de venta, cartel de obra, HUD de la estancia, caja de producto, tranquera, pala e interfaz) pasan a `Paleta`; en la interfaz el valor cambia menos de un 1 %.
    - Los 28 colores sueltos de las zonas de la estancia y la conservadora pasan a constantes `C_*` en `EstanciaPiezas`.
    - `test_ayudantes` (16) falla si encuentra un color hex suelto fuera de una constante, con el archivo y la línea.
    - La huella de la estancia es idéntica; pasan las 13 pruebas; la partida real no cambia (md5) → [[2026-12-04 Ningún color suelto en el código]]

## Orden recomendado
1. Primero 1 y 2 (hechos el 04-12-2026, commit `9dfa29c` subido a `origin/dev`).
2. Después 4 y 5, que son baratos (hechos el 04-12-2026, commit `a966417` subido a `origin/dev`).
3. Lo demás poco a poco, y partir `estancia.gd` antes de añadir más zonas (3 y 12 hechos el 04-12-2026, commit `82df5fd` subido a `origin/dev`; 6 y 7 hechos el 04-12-2026, commit `4471b8e` subido a `origin/dev`; 8 y 9 hechos el 04-12-2026, commit `2a14581` subido a `origin/dev`; 10 y 11 hechos el 04-12-2026, commit `509fed5` subido a `origin/dev`; 13 hecho el 04-12-2026, commit `9ca841c` subido a `origin/dev`).

**Conclusión:** ya están hechos los 13 puntos de la auditoría. No queda nada pendiente.

Relacionado: [[Arquitectura]] · [[Roadmap]] · [[2026-12-04]]
