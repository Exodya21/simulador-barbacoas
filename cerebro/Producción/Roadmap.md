---
tipo: produccion
estado: definido
fuente: Tablero FigJam, sección 6
actualizado: 2026-11-24 00:13
---

# Roadmap

**~30 semanas, equipo de 2–3 personas.** Las semanas son orientativas.

> [!important] Regla de oro
> No pasar de fase sin cumplir el hito. Si el prototipo gris no divierte, se itera ahí antes de producir arte.

| Fase | Semanas | Hito |
|---|---|---|
| F0 · Preproducción ✅ | 1–2 | GDD aprobado y repo funcionando |
| F1 · Prototipo gris ✅ | 3–6 | ¿Es divertido girar una hamburguesa? |
| F2 · Vertical slice 👉 en curso | 7–12 | 1 nivel completo y bonito de 10 min |
| F3 · Producción de contenido | 13–20 | Alpha con todo el contenido |
| F4 · Pulido y QA | 21–25 | Beta estable |
| F5 · Lanzamiento | 26–30 | 1.0 publicada 🎉 |

## F0 · Preproducción — semanas 1–2
- [x] GDD de 1 página (público, plataforma, modos) → [[GDD]] aprobado ([[2026-11-22 GDD aprobado]])
- [x] Referencias: parrilla real y juegos de cocina → [[Referencias de parrilla y juegos]] · [[Referencias visuales]] (quedan vídeos concretos de YouTube por guardar a mano)
- [x] Elegir estilo visual low-poly + paleta → [[GDD#Estilo visual]], aprobado ([[2026-11-22 Paleta low-poly]])
- [x] Crear repo Godot 4 + importar Cogito → Godot 4.7.2 + Cogito 1.2.0 en `dev` ([[2026-11-22 Godot 4.7.2 versión fija]]), escena `escenas/patio_prueba.tscn`
- [x] Lista de assets y licencias → `CREDITS.md` en `dev` · [[Modelos 3D]], [[Licencias y Steam]]

🏁 **Hito:** GDD aprobado y repo funcionando → ✅ **F0 cerrada el 22-11-2026** → [[2026-11-22 F0 cerrada]]
- [x] GDD aprobado → [[2026-11-22 GDD aprobado]]
- [x] Repo funcionando → Godot 4.7.2 + Cogito en `dev`, probado en el editor por el usuario

## F1 · Prototipo gris — semanas 3–6
Empezada el 22-11-2026 (commit `0a44ab6` en `dev`) y ✅ **cerrada el 24-11-2026** → [[2026-11-24 F1 cerrada]]
- [x] Parrilla con rejilla de zonas de calor → `RejillaCalor`, 8×4 celdas ([[2026-11-22 Rejilla de calor por celdas]])
- [x] 1 alimento (hamburguesa) con cocción por caras → [[2026-11-22 Cocción por caras con superficie e interior]]
- [x] Pinzas: coger, girar, mover → pinzas modeladas en Blender: mantener el clic izquierdo coge y soltarlo suelta ([[2026-11-23 Coger con clic mantenido]]); la vuelta se da con un minijuego de precisión ([[2026-11-23 Minijuego de dar la vuelta]])
- [x] Termómetro y valores de depuración → versión de depuración con F3 ([[2026-11-22 Depuración visible en desarrollo]]); el termómetro como utensilio queda para más adelante
- [x] Playtest interno → dos rondas de comentarios del usuario, todos arreglados (último arreglo: commit `7893a8f` en `dev`)

Arrastrado de la F0 (no bloquea el hito) → [[2026-11-22 F0 cerrada]]:
- [ ] Guardar vídeos de YouTube de parrilla y gameplay → pasa a la F2
- [ ] Concretar el tipo de violencia (clasificación) → pasa a la F2
- [x] ~~Revisar la licencia de las banderas de Freepik de Cogito~~ → sustituidas por banderas propias ([[2026-11-23 Banderas propias]])

🏁 **Hito:** ¿es divertido girar una hamburguesa? → ✅ **sí, según el playtest del usuario. F1 cerrada el 24-11-2026** → [[2026-11-24 F1 cerrada]]

## F2 · Vertical slice — semanas 7–12
👉 **En curso**, empezada el 25-11-2026 por el encendido de carbón → [[2026-11-25 F2 empieza por el encendido de carbón]]
- [ ] Encendido de carbón y brasas → **hecho en `dev` (commit `cba34da`, subido a `origin/dev` el 27-11-2026), a falta del playtest del usuario**, que dirá qué hay que acabar y mejorar: brasas vivas en la `RejillaCalor`, chimenea de encendido, saco de carbón y abanico; prueba nueva `test_fuego` (29 comprobaciones) → [[2026-11-25 Encendido con chimenea y abanico]]
  - Primer playtest del usuario (27-11-2026): nada en contra del encendido. Hechos sus comentarios en `dev` (commit `d172f22`, subido a `origin/dev` el 27-11-2026), **pendientes de que los pruebe**: cinturón de 4 utensilios (pinzas, abanico, trapo, chimenea) que se usan con el clic izquierdo y texto de la comida solo al mirarla y sin números; 10 pruebas en verde → [[2026-11-27 Cinturón de utensilios con 4 huecos]] · [[2026-11-27 Los utensilios de la mano se usan con el clic izquierdo]] · [[2026-11-27 Texto de la comida solo al mirarla y sin números]]
  - Segundo playtest del usuario (28-11-2026, tras probar `d172f22`). Hechos sus comentarios en `dev` (commit `63bf953`, subido a `origin/dev` el 28-11-2026), **pendientes de que los pruebe**: manos (derecha para los utensilios, izquierda para el fernet), números de la carne solo con F3, soltar y recoger utensilios (G, F, Mayús + 1–4), rueda en las dos direcciones, pala de mano y magiclick obligatorio para prender la chimenea; prueba de humo arreglada; 11 pruebas en verde → [[2026-11-28 Mano derecha para los utensilios e izquierda para el fernet]] · [[2026-11-28 La depuración empieza apagada]] · [[2026-11-28 Soltar y recoger utensilios con G y F]] · [[2026-11-28 El cinturón lee la rueda del ratón directamente]] · [[2026-11-28 Pala de mano para mover el carbón]] · [[2026-11-28 Magiclick obligatorio para prender la chimenea]] · [[2026-11-28 Pala y magiclick empiezan sueltos]]
- [ ] Nivel: la estancia heredada del abuelo → **hecho en `dev` (commit `69fdde1`, subido a `origin/dev` el 27-11-2026), a falta del playtest del usuario**: escena principal `escenas/estancia/estancia.tscn` levantada desde código con primitivas low-poly, 8 reformas con cartel de obra (mantener F), conservadora para comprar carne, bandeja de venta con precio según el punto, autoload `Herencia` (dinero y guardado), carta del abuelo y HUD de dinero; prueba nueva `test_estancia` (52), 11 pruebas en verde → [[2026-11-27 Historia de la estancia heredada del abuelo]] · [[2026-11-27 Escenario construido desde código con primitivas]] · [[2026-11-27 Ocho reformas con requisitos en cadena]] · [[2026-11-27 Pagar reformas manteniendo F en un cartel de obra]] · [[2026-11-27 Vender en bandeja y comprar en conservadora]] · [[2026-11-27 La parrilla del abuelo funciona desde el principio]] · [[2026-11-27 La estancia es la escena principal]]
  - Pendiente: balancear los precios de las reformas y la venta en playtest, y que el usuario apruebe los cambios del [[GDD]].
- [ ] 5 alimentos (filete, chorizo, pollo, maíz, pimiento) → **hecho en `dev` (commit `4dce7bb`, subido a `origin/dev` el 30-11-2026), a falta del playtest del usuario**: primitivas low-poly con `TipoAlimento` propio; el filete se corta de un lomo alto con el cuchillo, se sala por las dos caras con el salero y se lleva en una bandeja en la mano izquierda, poniéndolo y quitándolo con las pinzas; cajas de producto para comprar el resto; prueba nueva `test_preparacion` (51) → [[2026-11-30 Cinco alimentos con primitivas y tiempos propios]] · [[2026-11-30 Filete cortado del lomo alto y salado por las dos caras]] · [[2026-11-30 Bandeja en la mano izquierda y comida solo con pinzas]] · [[2026-11-30 Comprar alimentos en cajas de producto]]
  - Pendiente: comprar otro lomo, que la sal cuente en la puntuación y el precio (en la puntuación, hecho el 09-12-2026 en `dev`, commit `9b0334b`, subido a `origin/dev` el 10-12-2026 → [[2026-12-09 El cliente pide con sal o sin sal]]; en el precio, aún no), decidir si se obliga a usar la bandeja y que el usuario decida si amplía el cinturón (ya hay 8 utensilios para 4 huecos).
  - Resuelto lo del cinturón (30-11-2026, commit `4dce7bb` en `dev`, a falta del playtest del usuario): sigue con 4 huecos y hay un inventario de 12 con Tab, arrastrando con el ratón; los utensilios extra empiezan en el inventario; 12 pruebas en verde → [[2026-11-30 Inventario de 12 huecos con Tab y arrastrar al cinturón]] · [[2026-11-30 Los utensilios extra empiezan en el inventario]]
- [ ] Shader crudo → hecho → quemado → **hecho en `dev` (commit `4dce7bb`, subido a `origin/dev` el 30-11-2026), a falta del playtest del usuario**: el shader por caras de la hamburguesa sirve ya a todos los alimentos → [[2026-11-30 Un shader de cocción común a todos los alimentos]]
- [ ] Humo, llamas, chispas + audio → **hecho en `dev` (commit `9e531f5`, subido a `origin/dev` el 06-12-2026), a falta del playtest del usuario**: llamas, chispas y humo en las brasas y la chimenea, humo y chisporroteo de la comida según su punto, 15 sonidos propios y autoload `Sonido`; prueba nueva `test_efectos` (38), pasan las 14 pruebas → [[2026-12-06 CPUParticles3D para humo, llamas y chispas]] · [[2026-12-06 El humo y el chisporroteo dicen el punto de la comida]] · [[2026-12-06 Sonidos propios sintetizados con un script]] · [[2026-12-06 Un autoload Sonido escucha las señales de evento]]
  - Pendiente: ~~que el usuario escuche y apruebe los sonidos~~ (aprobados el 06-12-2026, commit `f2203a8` en `dev` → [[2026-12-06 Sonidos propios sintetizados con un script]]); sonido de ambiente del patio y música; sliders de volumen.
  - Fuera de este punto: las llamaradas cuando gotea grasa son mecánica de juego ([[Mecánicas]], [[Arquitectura]]).
- [ ] 3 invitados con pedidos y puntuación → **hecho en `dev`, commit `9b8fc6d` (subido a `origin/dev` el 09-12-2026), a falta del playtest del usuario**: el asado empieza solo con brasas; llegan 3 invitados low-poly a la mesa del patio, cada uno con su pedido (alimento + punto) y su paciencia; se sirve soltando la pieza en su plato; nota de 1 a 5 (punto, caras, sal y espera), pago con propina y resumen al final; panel «Comandas» en el HUD; prueba nueva `test_invitados` (47), pasan las 15 pruebas → [[2026-12-09 Los invitados llegan solos cuando hay brasas]] · [[2026-12-09 Se sirve en el plato de cada invitado]] · [[2026-12-09 El filete queda fuera del menú de los invitados]] · [[2026-12-09 La nota se escribe sin estrellas]] · [[2026-12-09 Nota, propina y ritmo del asado]]
  - La sal ya cuenta en la nota de los pedidos (punto pendiente de los 5 alimentos); en el precio de la bandeja de venta, aún no.
  - **Comentarios del primer playtest (09-12-2026): hechos en `dev`, commit `9b0334b` (subido a `origin/dev` el 10-12-2026), pendientes de probar.** Platos al borde de la mesa del lado del quincho e invitados de ese lado (desde el otro no se llegaba con las pinzas); paciencia de 5 min; nota = punto × caras × espera, sin sal y con la espera bajando hasta 0,5; filete, chorizo y pollo se cocinan como la hamburguesa de momento. `test_invitados` (55); pasan las 15 pruebas y la de humo. Con esto **la sal vuelve a no contar** en la nota: el pendiente «que la sal cuente en la puntuación» queda otra vez abierto, si el usuario lo quiere → [[2026-12-09 Se sirve en el plato de cada invitado]] · [[2026-12-09 Nota, propina y ritmo del asado]] · [[2026-12-09 Las carnes se cocinan como la hamburguesa de momento]]
  - **Más cambios pedidos por el usuario (09-12-2026, 22:33; en `dev`, commit `9b0334b` con los del playtest, subido a `origin/dev` el 10-12-2026, pendientes de probar):** cada cliente pide **con sal o sin sal** (al azar la mitad; el filete, siempre con sal) y lo dice su pedido; **la sal vuelve a contar en la nota** (nota = punto × caras × sal × espera), lo que **cierra el pendiente «que la sal cuente en la puntuación»**; en el precio de la bandeja de venta sigue sin contar. Las comandas muestran el tiempo con **una barra que baja** de verde a roja, sin porcentaje. `test_invitados` (65); pasan las 15 pruebas y la de humo → [[2026-12-09 El cliente pide con sal o sin sal]] · [[2026-12-09 Nota, propina y ritmo del asado]]
  - Pendiente: balancear nota, propina, paciencia y ritmo en playtest; el filete vuelve al menú cuando se pueda comprar otro lomo.

Arrastrado de la F0 y la F1 (no bloquea el hito) → [[2026-11-24 F1 cerrada]]:
- [ ] Guardar vídeos de YouTube de parrilla y gameplay (búsquedas en [[Referencias de parrilla y juegos]]) → **en parte**: guardado el vídeo elegido por el usuario, sin revisar
- [ ] Concretar el tipo de violencia (clasificación) → [[2026-11-22 GDD aprobado]]
  - A tener en cuenta: la idea de matar palomas con una escopeta de balines (sin decidir) → [[Escopeta de balines y palomas]]

🏁 **Hito:** 1 nivel completo y bonito de 10 min

## F3 · Producción de contenido — semanas 13–20
- [ ] 15–20 alimentos y recetas (marinados, salsas)
- [ ] Idea sin decidir, probablemente para esta fase: escopeta de balines heredada, cazar palomas (muslitos) y palomas ladronas → [[Escopeta de balines y palomas]]
- [ ] 3 parrillas: carbón, gas, kamado/ahumador
- [ ] 3 escenarios (patio, playa, camping) → la estancia pasa a ser el escenario principal; playa y camping quedan por decidir ([[2026-11-27 Historia de la estancia heredada del abuelo]], pendiente de aprobar)
- [ ] Modo carrera + modo libre → carrera = reformar la estancia con el dinero de vender comida (primer paso ya en la F2)
- [ ] Tienda de mejoras y desbloqueos (idea: [[Ruta de mejora de la limpieza]]) → las reformas ya se pagan en carteles de obra ([[2026-11-27 Pagar reformas manteniendo F en un cartel de obra]])

🏁 **Hito:** Alpha con todo el contenido

## F4 · Pulido y QA — semanas 21–25
- [ ] Tutorial y onboarding
- [ ] UI/HUD final y accesibilidad
- [ ] Optimización (Steam Deck / PCs modestos)
- [ ] Playtests externos y balanceo
- [ ] Corrección de bugs

🏁 **Hito:** Beta estable

## F5 · Lanzamiento — semanas 26–30
- [ ] Página de Steam y wishlists
- [ ] Demo en itch.io / Steam Next Fest
- [ ] Tráiler y capturas
- [ ] Lanzamiento 1.0
- [ ] Parches y feedback de la comunidad

🏁 **Hito:** 1.0 publicada 🎉

## 👉 Próximos pasos esta semana
- [ ] 1. Instalar Godot 4 y Blender
- [x] 2. Clonar Cogito y probar su demo (importado y probado en modo headless; probado en el editor con Godot 4.7.2)
- [ ] 3. Descargar Kenney Food Kit
- [x] 4. Escribir el GDD de 1 página (aprobado → [[GDD]])
- [x] 5. Prototipar la rejilla de calor con cubos (hecho en la F1 → [[2026-11-22 Rejilla de calor por celdas]])

## Ya hecho (fuera del plan)
- [x] Demo web del concepto → [[Demo jardín con parrilla]]
- [x] Repositorio y documentación → [[Repositorio y ramas]]

![[figjam-6-hoja-de-ruta.webp]]
