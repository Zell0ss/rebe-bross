# Estado

**Fase 0 (visión, sin código)** — cerrada el 2026-12-14, salvo la prueba en la consola.

Hecho: visión, decisiones D1-D14, mecánicas y retos del primer nivel (`docs/diseno/`), flujo de trabajo (`docs/flujo.md`), estilo A elegido (`docs/estilo.md`, `mundo/paleta.hex`), rutina de
sprites con Grok, hojas de prueba en `sprites/sketches/` y un enemigo de prueba hecho con Blender
(`sprites/enemigos/croissant/`, método en `sprites/sketches/automation.md`).

Hoja definitiva de Rebeca y Josem elegida: `sprites/sketches/1797071910301.png`. Sus sprites están aprobados (`docs/arte/fichas/`), a falta de montarlos en el juego. El lote «terreno» (suelo, bizcocho y caramelo) también está aprobado. El fondo, con el Pirulí de Madrid escondido, también. Las demás fichas esperan a que el nivel con cajas divierta.

Preparado: smoke test en `pruebas/smoke/` (D8), pendiente de probar en la consola, que aún no ha llegado (se espera esta semana).

**Fechas (D32, sustituye a D12):** el juego entero, con los tres niveles, se regala el 25. Para Reyes, una actualización con el aspecto nuevo de los héroes (D29).

**Fase 1 (gimnasio y consola)** — abierta el 2026-12-14, rama `fase1-gimnasio`, plan en `docs/fase1/PLAN.md`.
La viabilidad de mecánicas y retos está respondida.

H1 (las reglas) está aprobado, con 38 pruebas.
H2 (la sala jugable) está aprobado, y el export para la consola está preparado y probado en el PC.
Josem ha jugado la sala y solo pide que el caramelo tarde más en devolverte. Ya está hecho y revisado, con 64 pruebas.
El movimiento, el cambio de héroe y la carga le gustan como están (`docs/fase1/H2-informe.md`, anexo 2).
Josem aprueba también la pausa: **H2 está cerrado y las medidas, fijadas**.
Medidas apuntadas (D18) y nivel 1 en papel: `niveles/N1.txt` y `docs/diseno/niveles/N1.md`.
Viabilidad del N1 respondida: se puede montar tal cual.

**Fase 2 (el nivel 1 con cajas)** — abierta el 2026-12-14, rama `fase2-nivel1`, plan en `docs/fase2/PLAN.md`.
Un prototipo desechable ya acaba el nivel con las tres cosas: el mapa se puede completar.
Plan y D20 aprobados por Josem.
H1 (las reglas del nivel y el bot que lo acaba) está aprobado, con 91 pruebas.
H2 (el nivel jugable con cajas) está revisado, con 104 pruebas, y el paquete para la consola está en `export/nivel1/`.
Josem lo ha jugado y lo da por bueno, sin cambios. **La fase 2 está cerrada.**

**Fase 3 (gráficos, música y portada)** — abierta el 2026-12-14, rama `fase3-graficos`, plan en `docs/fase3/PLAN.md`.
Plan y D22 aprobados por Josem.
H1 (héroes, croissant, terreno y fondo) está montado y revisado, con 132 pruebas. Josem lo aprueba: **H1 está cerrado**.
Los ocho dibujos de H2 están aprobados por Josem (2026-12-14): ya se pueden montar.
Música elegida por Josem: A en el nivel y B en la portada (`musica/LICENCIAS.md`).
La música y la portada (H3, tareas 6 y 7) están hechas y revisadas, con 139 pruebas.
Música y efectos, aprobados por Josem sin cambios.
H2 (el resto del arte) está montado y revisado, con 147 pruebas: ya no quedan cajas en el nivel.
El lanzador ya se llama `Rebe Bross.sh`.
Josem pide dos cambios en el final: que el héroe se pare un poco antes de Brote y que Brote hable mientras se escribe cada frase.
Están hechos y revisados, con 157 pruebas, y el paquete final está en `export/nivel1/`.
Título de la portada (`docs/arte/fichas/titulo.md`), aprobado por Josem el 2026-12-15, montado y revisado, con 159 pruebas. El paquete está rehecho.
Josem da el nivel 1 por terminado: **H2 está cerrado**.
Siguiente: solo queda la consola, cuando llegue: `pruebas/smoke/README.md` y luego `port/README.md`.

**Fase 4 (Reyes)** — abierta por Josem el 2026-12-14. Apertura: `docs/fase4/apertura.md`.
Reparto aprobado (D24): tres niveles, y la cebolla se diseña primero.
La pelea, sus textos y el final están aprobados por Josem, con su viabilidad cerrada: `docs/diseno/cebolla.md`.
Los retos del nivel 2 (R9 a R15) también, y su viabilidad está contestada: `docs/diseno/retos.md`.
Mapa del nivel 2 dibujado: `niveles/N2.txt` y `docs/diseno/niveles/N2.md`. Mapa, nombre («La puerta de la cebolla») y textos de Brote, aprobados por Josem.
Plan aprobado por Josem (D25): `docs/fase4/PLAN.md`. Cuatro hitos: la cebolla con cajas (18 dic), el nivel 2 (23), el nivel 3 con el final y el guardado (30) y el arte y la música (3 ene).
H1 (la sala de la cebolla con cajas) está hecho y revisado, con 231 pruebas: el bot gana la pelea.
H2 (el nivel 2 con cajas) está hecho y revisado, con 277 pruebas: el bot lo acaba con las tres cosas (`docs/fase4/H2-revision.md`).
Mapa del nivel 3 («La siesta de la cebolla») y D26 (empezar de cero), aprobados por Josem. Viabilidad del N3 contestada: se monta tal cual; dos tramos no obligan a cambiar de héroe, y eso lo decide el claudesigner.
H3 encargado al claudcoder: `docs/fase4/H3-encargo.md` (guardado, de un nivel al siguiente, la intro aprobada por Josem, el nivel 3 y el final). El muro del N3 ya mide 6.
H3 (guardado, intro, nivel 3 y final, con cajas) está hecho y revisado, con 325 pruebas: el juego se juega de principio a fin (`docs/fase4/H3-revision.md`).
Josem lo ha jugado entero en el PC y abre H4 (2026-12-16). Encargo: `docs/fase4/H4-encargo.md`. Todo el arte de Reyes está aprobado, salvo los sobrinos.
La cebolla de verdad (lote 1) está montada y revisada, con 338 pruebas. La música que pesaba 30 MB se reduce con Godot (D27).
Josem dio la cebolla por buena, con la frase ya arriba. El arte del nivel 2 (lote 2) está montado y revisado, con 353 pruebas.
Josem dio el nivel 2 por bueno. Lote 3 (puertas, mazmorra, sobrinos, consola y final) montado y revisado, con 366 pruebas.
Intro con los cuatro dibujados (lote 4) y música de Reyes (tarea 13), montadas y revisadas, con 377 pruebas. El paquete dejaba fuera el hojaldre (filtro `*hoja*`): arreglado y revisado, con 379 pruebas.
Josem aprueba la música. Paquete de Reyes en `export/reyes/` (tarea 14), revisado: arranca desde una carpeta vacía sin que falte nada. La partida se guarda en `ports/rebebros/conf/` de la SD.
La música se quita desde la pausa (D30), revisado con 398 pruebas; el paquete de `export/reyes/` ya lo lleva. Rampa azul en la paleta (D28), montada. D29 (aspecto nuevo de los héroes) espera a la consola y a la fábrica.
**Primera prueba en la consola (2026-12-18): arranca, los botones responden y el guardado funciona, pero va a unos 15 fps (mediana) en lugar de 60.** La prueba de humo va a 115 fps con 550 sprites, así que la consola sirve. Lo lento es nuestro suelo, que se repinta celda a celda en cada fotograma (75 % del tiempo). D31 (el suelo por trozos), hecho en Reyes: **en la consola, de 27,8 a 60,0 fps**. Llevado también al paquete del 25, que Josem ha jugado en la consola a 60,0: **listo para Navidad** (`export/nivel1/`). Con D32 ese paquete ya no se regala. **En la tarjeta (2026-12-19), el juego entero:** el `.pck` de `export/reyes/` (7 856 712 bytes, con D30 y D31), solo «Rebe Bross», sin partida, registros ni lanzadores de prueba. `fase3-graficos` cerrada y unida (2026-12-20, con el «sí» de Josem): `main` = `fase4-reyes` = `c0bd561`, subidas a GitHub. La unión se quedó con el código de Reyes (`-s ours`), que ya tenía D31 completo.
Siguiente: **Josem** juega el juego entero en la consola, de la portada al «FIN» (para pasar H4), y antes de regalarla borra `ports/rebebros/conf/` si la consola lo ha creado. La actualización con D29 (el aspecto nuevo) está hecha y aprobada en código (`docs/fase4/H5-revision.md`: 420/420, grabaciones iguales, paquete en `export/actualizacion/` sin `falta`). En la consola va a 60 (anexo 1 de la revisión de H5: partida de verdad, el peor informe da 59,3). **Fallo del 25** (`docs/fase4/fallo-camara-sala.md`): en la pelea de la cebolla del nivel 3, la cámara sube y no se ve el suelo. Arreglado y aprobado en `docs/fase4/H6-revision.md`: la rama es `navidad-camara` y `export/reyes/` ya está rehecho. Merges hechos y subidos, y `export/actualizacion/` rehecho. En la tarjeta está el `.pck` del regalo. Falta que Josem juegue en la consola la pelea y la mazmorra hasta el «FIN». Antes de regalarla, borrar `ports/rebebros/conf/`, `ports/rebebros/log.txt` y `ROMS/Ports/Rebe Bross (medir).sh`.
Siguiente: **Josem** juega el juego entero en la consola (`pruebas/smoke/README.md`, «El juego entero»). Para el 25 se copia `export/nivel1/`; el de Reyes lo sustituye.
El código de Reyes va en la rama `fase4-reyes`. El nivel del 25 se queda en `fase3-graficos`.

Lo que queda de la fase 1: H3 es la consola: su prueba técnica pasa delante en cuanto llegue.

**2026-12-20, D33:** solo dos versiones, `main` (la que funciona) y `trabajo` (en curso), y un único paquete, `export/consola/`. El aspecto nuevo entra en el juego que se regala. Encargado H7 (`docs/fase4/H7-encargo.md`): el muro roto no se dibujaba al volver a empezar por morir; y el paquete único. Regla nueva en `docs/errores.md`: todo arreglo deja su prueba contra retrocesos. Falta de Josem: `git push origin main trabajo`.

**2026-12-20, H7 aprobado** (`docs/fase4/H7-revision.md`): el muro se vuelve a dibujar al morir, y `export/consola/` ya está en la tarjeta. Falta de Josem: probarlo en la consola y, con su «vale», unir `trabajo` a `main`.

**2026-12-20, Josem: «todo va bien»** en la consola (muro, pelea y mazmorra hasta el «FIN»). `main` pasa a `trabajo` (dcd9adb): lo que hay en la tarjeta es `main`. Falta de Josem: `git push origin main trabajo`. Antes de regalarla, borrar de la tarjeta `ports/rebebros/conf/`, los `log*.txt` y `ROMS/Ports/Rebe Bross (medir).sh`.
