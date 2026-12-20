# Decisiones

Formato: **D<n> (fecha) — decisión.** Por qué. Quién.

- **D1 (2026-12-11) — Firmware muOS con PortMaster en la Penny Arcade.** Es el más extendido en la
  RG35XX 2024 y PortMaster corre ports propios. Josem.
- **D2 (2026-12-11) — Motor Godot 4, renderer Compatibility, export `.pck` arm64 lanzado por PortMaster.**
  Ya está instalado en RLyeh con el MCP Toolkit (el agente puede lanzar, simular input y capturar),
  y las escenas son texto. **Condición:** el editor tiene que ir a la misma versión que un runtime
  Godot que exista en PortMaster; si 4.7.2 no existe, se baja el proyecto a la versión que sí.
  Se comprueba en la fase 1. Plan B: LÖVE 11.5. Josem, a propuesta de Claude.
- **D3 (2026-12-11) — Estilo de 16 bits**, resolución lógica 320×240 escalada ×2. Josem.
- **D4 (2026-12-11) — Los sprites de Rebeca y Josem salen de Grok** (Josem los genera desde su
  suscripción) y se normalizan a pixel art con la rutina `docs/rutinas/sprites-con-grok.md`. Josem.
- **D5 (2026-12-11) — Un personaje cada vez, cambio con un botón**; Rebeca doble salto, Josem golpe
  de carga. Josem, a propuesta de Claude.
- **D6 (2026-12-11) — Repo en `D:\data\rebe.bross` con GitHub; dos sesiones de Claude Code:
  arquitecto Opus, programador Sonnet**, según la convención del vault. Josem.
- **D7 (2026-12-13) — Estilo A, «Tarde de domingo»**, con su paleta de 32 colores en `mundo/paleta.hex`
  y las reglas en `docs/estilo.md`. Es la más legible y la que mejor sienta al croissant de prueba. Josem.
- **D8 (2026-12-13) — Smoke test con el editor Godot 4.7.2; si va mal, directos a la 4.3.** Concreta la
  condición de D2: PortMaster no tiene runtime 4.7.2, pero sí 4.7.1 (arm64), y solo cambia el parche.
  Los Godot 4 recientes no arrancan con FRT, sino con **Westonpack** (`weston_pkg_0.2`). Prueba en
  `pruebas/smoke/`. Josem.
- **D9 (2026-12-13) — Dos vías para los sprites, según lo que sean.** Las hojas de Grok fijan el diseño en ambas.
  - **Blender + `normalizar.py`:** enemigos, objetos que giran y plataformas. Da volumen y giros coherentes;
    su punto débil son las caras. Probado con el croissant.
  - **Píxeles por código (Python + Pillow):** Rebeca, Josem y otras personas. A 24×32 la cara ocupa unos
    8 px de ancho y cada uno cuenta; retocar es cambiar una letra. Su punto débil son los volúmenes y las
    vistas giradas. Probado con Rebe corriendo (`sprites/personajes/rebe/dibujar.py`).
  - Los retoques a mano (GIMP o Python) van en script o capa aparte, nunca encima de un PNG generado.
  - Concreta D4: Grok da la referencia de Rebeca y Josem, no los fotogramas. Josem, a propuesta de Claude.
- **D10 (2026-12-13) — Flujo con cuatro roles de Claude** (`docs/flujo.md`): claudesigner, claudquitecto,
  claudcoder y claudartist. El diseño del juego va antes que el arte, hay un gimnasio con cajas para fijar el
  salto y los sprites salen de los niveles ya jugados. Las skills viven en este repo porque son a medida del
  juego. Amplía D6. Josem, a propuesta de los dos.
- **D11 (2026-12-14) — Cerradas las cuatro preguntas abiertas del flujo** (`docs/flujo.md`, §5 y §9). Josem, a propuesta del claudesigner.
  - **Estilo:** el claudesigner filtra y Josem aprueba. Así a Josem no le llegan las versiones fallidas, pero el
    «sí» es suyo, también para cambiar `docs/estilo.md`.
  - **Intentos por sprite:** tres, y cinco para Rebeca, Josem y los sobrinos, porque tienen que reconocerse y la
    cara ocupa unos 8 px. Solo cuentan las hojas que llegan a revisión.
  - **Lotes:** todos los sprites de un reto juntos, para ver si encajan. Rebeca y Josem, primero y aparte.
  - **Música y sonido:** sin quinto rol, que sería mucho para tan poco trabajo. El claudesigner hace la lista, el claudcoder genera y
    monta, y Josem elige de oído. Si hace falta, se buscan sonidos y músicas de fuera, solo CC0 o dominio público.
- **D12 (2026-12-14, sustituida por D32) — Dos entregas: un nivel para el 25 de diciembre y tres o cuatro en total para Reyes.** Josem.
  Concreta el alcance de `docs/vision.md`. El primer nivel mide cuánto cuesta cada uno y decide si en Reyes son
  tres o cuatro. La consola aún no ha llegado (se espera esta semana), así que la prueba técnica de D8 sigue pendiente.
- **D13 (2026-12-14) — Historia: el rescate de los sobrinos** (antes P1). Idea y aprobación de Josem. Cumple el pilar «Somos nosotros».
  - Se han llevado a los sobrinos y Rebeca y Josem van a buscarlos. **Brote** (`sprites/sketches/brote/`) espera al
    final de cada nivel y avisa de que ya no están allí, cada vez más sospechoso.
  - **Coleccionable:** las cosas que los sobrinos pierden por el camino.
  - **Final:** hay pelea con la cebolla. Después se entra en su mazmorra y los sobrinos están allí jugando a la
    consola, tan tranquilos. La cebolla era la víctima: la tienen agotada y no quieren volver a casa.
  - **Arte:** las caricaturas de los sobrinos las hace Josem.
- **D14 (2026-12-14) — Mecánicas y retos del primer nivel aprobados** (`docs/diseno/mecanicas.md` y `retos.md`). Josem, a propuesta del claudesigner.
  - **Tema: Mundo Dulce**, el de los sketches.
  - **La pelea con la cebolla y el final, para Reyes.** El nivel del 25 acaba con Brote y un «continuará».
  - **Escudo en vez de crecer** (antes P2, idea de Josem): un paraguas que aguanta un golpe y sale volando. No cambia
    el tamaño del personaje, así que no toca los huecos ni obliga a redibujarlo. No sirve para planear, porque le
    quitaría valor al doble salto. El objeto definitivo está por cerrar.
  - Los números son puntos de partida: las medidas las fija Josem jugando el gimnasio.
- **D15 (2026-12-14) — Las reglas del juego, en una simulación propia, sin nodos ni física de Godot** (`nucleo/`). Claudquitecto.
  Avanza a pasos fijos de 1/60 s y la escena solo dibuja. Así un bot juega miles de pasos por segundo sin ventana y
  puede comprobar que un reto no se pasa sin su habilidad; volver al banco es rehacer unos datos; y el salto mide lo
  que dice su número. El precio es escribir los choques con los tiles, que en un mapa de cuadros son pocas líneas.
  Se descartó `CharacterBody2D`: ahorra esos choques, pero ata las reglas a la escena.
- **D16 (2026-12-14) — Formato de los mapas:** texto con cabecera, una línea `mapa:` y una letra por tile. Claudquitecto.
  Un símbolo desconocido es un error con línea y columna. Detalle en `docs/fase1/PLAN.md`, tarea 1. El visor y el
  futuro editor usarán el mismo archivo. Los números del juego van en `mundo/parametros.tres`, en tiles y segundos.
- **D17 (2026-12-14) — El paraguas y el guardado, para Reyes; si el nivel del 25 se acaba antes, se adelantan.** Josem, a
  propuesta del claudquitecto. Ningún reto de R1 a R8 pide el paraguas, y con un solo nivel basta el banco.
- **D18 (2026-12-14) — Medidas del movimiento fijadas** (`docs/diseno/mecanicas.md` §7). Josem, tras jugar el gimnasio: le gustan el
  movimiento, el cambio y la carga. Josem sube 3 tiles y cruza 5; Rebeca sube 5 y cruza 9; la carga recorre 4. Pidió que el
  caramelo retenga 0,7 s antes de devolver. Cambiarlas necesita su «sí», porque afecta a todos los mapas.
- **D19 (2026-12-14) — Las cosas perdidas del nivel 1 y su papel en el final.** Pelota de fútbol, pelota de baloncesto y la Switch de
  los sobrinos: las eligió Josem. Como perdieron su consola, en la mazmorra juegan con la Penny Arcade; idea del
  claudesigner, aprobada por Josem. Une el coleccionable con el final (D13). La Switch se dibuja a nuestra manera y sin logotipo.
- **D21 (2026-12-14) — La piel de las personas, de la rampa cielo:** `FBD9A8` con sombra `F6B680` y brillo `FFF4DC`. Josem, a propuesta
  del claudesigner. Con la crema, la calva de Josem parecía una calavera. Vale para Rebeca, Josem y los sobrinos; el
  contorno los separa del cielo del atardecer.
- **D20 (2026-12-14) — La tarta y la galleta, una misma pieza: un rectángulo sólido que se mueve en píxeles, fuera de la cuadrícula.**
  Josem, a propuesta del claudquitecto. En el mapa, las letras que se tocan forman una pieza y tienen que ser un rectángulo. Moverlas de tile en tile
  sería más simple, pero se verían a saltos. El nivel se da por completable cuando un bot lo acaba y una prueba repite su partida.
- **D22 (2026-12-14) — El arte entra por nombre de fichero:** un PNG por fotograma, y `mundo/animaciones.cfg` dice cuántos hay y a qué
  velocidad van. Josem, a propuesta del claudquitecto. Así el claudartist añade o ajusta animaciones sin tocar código, y lo que falte sale como caja.
- **D23 (2026-12-14) — El juego se llama «Rebe Bross»,** con dos eses, como la carpeta del proyecto. Josem. El lanzador pasa a
  llamarse `Rebe Bross.sh`, porque su nombre sale en el menú de la consola. La carpeta interna `rebebros` no cambia: no se ve.

- **D24 (2026-12-15) — Tres niveles para Reyes, y la cebolla se diseña primero.** Josem, a propuesta del claudesigner. El 1 es el del 25;
  el 2 estrena el paraguas, el hojaldre que se rompe y el donut; el 3 es la cebolla con el final. Con tres semanas y fiestas en medio,
  un nivel menos da tiempo a que la pelea y el final salgan bien. Si sobra tiempo, el del cupcake entra en medio.
  - Los sobrinos son dos, de 9 y 11 años, muy deportistas. Su dibujo lo hace Josem (D13).
- **D25 (2026-12-15) — Reyes en su propia rama, y letras nuevas en el mapa** (`docs/fase4/PLAN.md`). Josem, a propuesta del claudquitecto.
  El código de Reyes va en `fase4-reyes`, y el nivel del 25 se queda en `fase3-graficos`, donde van los arreglos de la consola. Letras nuevas:
  `P` paraguas, `|` puerta de la sala, `K` cebolla, `X` puerta de salida, `S` sobrinos, `H` hojaldre, `D` donut, `*` y `!` fin de su ruta.
  La cebolla es parte de `Partida`, como los croissants: así el bot puede demostrar que se le gana.
- **D26 (2026-12-16) — Empezar de cero con partida guardada.** Josem, a propuesta del claudesigner. Si hay guardado, la portada
  ofrece «Seguir» y «Empezar de cero». La segunda pregunta «¿Seguro? Se borra lo guardado» y pide A otra vez; B vuelve atrás. Sin
  guardado, la portada no cambia. Así los sobrinos no borran la partida sin querer.

- **D27 (2026-12-16) — La música que no viene en OGG se reduce con el propio Godot.** Claudquitecto. `F-apple-cider-loop.wav` (30 MB,
  float de 32 bits, estéreo) no se convierte con programas de fuera, porque en este PC no hay ninguno y la consola tiene un solo altavoz.
  Un script de `herramientas/` lo importa con Godot en mono y a 22 050 Hz, y lo guarda con `AudioStreamWAV.save_to_wav()` como WAV
  de 16 bits, de unos 4 MB. Ese sí va a git, y la versión original se queda fuera. En el juego se importa con compresión QOA y su bucle.
  Así cualquiera puede rehacerlo desde la original y el paquete crece menos de 1 MB.

- **D28 (2026-12-16) — Una novena rampa en la paleta: azul.** Josem, a propuesta del claudesigner. Josem quiere a Héctor (sobrino B) de azul,
  y la paleta no tenía ningún azul: el teal claro es el chaleco de Josem. `mundo/paleta.hex` pasa de 32 a 36 colores con la rampa
  azul `1E2F55` `2F4F80` `4D7BB5` `8AB4E0`, al final del fichero, para que no se mueva ningún puesto de `Tono`. La monta el claudcoder,
  porque `escenas/nivel.gd` exige `Tono.TOTAL` colores: el fichero y `TOTAL = 36` cambian en el mismo commit. Por ahora solo la usa
  la camiseta de Héctor.
  - **Viabilidad (claudquitecto, 2026-12-16):** barata, y no cambia ni un píxel de lo que ya hay. Un riesgo: `sprites/comun/reducir.py`
    y `sprites/personajes/figura.py` leen la paleta entera. Si se vuelve a generar con ellos un dibujo ya aprobado, puede salir algo
    azul donde antes había teal o gris. **Regla:** las herramientas de dibujo usan los 32 de antes, salvo para Héctor. También hay
    que poner `docs/estilo.md` en 36.

- **D29 (2026-12-16) — Dos aspectos para los héroes: clásico y nuevo.** Josem, a propuesta del claudesigner, con idea suya. El nuevo lo
  hace la fábrica (`docs/arte/fichas/heroes-nuevo.md`), en `sprites/personajes/nuevo/`, con los mismos nombres de fichero que el
  clásico. Se elige en la portada, debajo de «Seguir» y «Empezar de cero»: «Aspecto: Clásico / Nuevo», con ← →, y se guarda con la
  partida. Sale «Clásico» por defecto. Solo cambia el dibujo: medidas, cajas y grabaciones, iguales. Solo para Reyes; el paquete del 25
  no cambia. Va detrás de la prueba en la consola. Si la primera prueba de la fábrica no convence a Josem, se queda aquí.
  - **Viabilidad (claudquitecto, 2026-12-16):** barata de programar; lo caro es el arte (18 animaciones, 40 fotogramas, a 38×36). Lo que pide:
    1. **Ficheros:** `sprites/personajes/nuevo/rebe/` y `nuevo/josem/`, con los nombres del clásico. El juego cambia la `carpeta` de
       `[rebe]` y `[josem]` sin tocar `animaciones.cfg`. Sin ir mirando fichero a fichero: una prueba exige que el nuevo esté completo,
       con el mismo lienzo y la misma línea de pies, o no se ofrece.
    2. **Guardado:** `Guardado` gana `aspecto` («clasico» o «nuevo»; si viene raro, «clasico»). Se guarda aunque no haya partida
       (`acabado = 0`), y **«Empezar de cero» no lo borra**: borra la partida, no la elección.
    3. **Portada:** el menú ahora es una fila con ← →. Para una segunda fila hacen falta arriba y abajo (acciones nuevas; la cruceta los
       tiene). Sin partida guardada, la portada enseña también la fila del aspecto.
    4. **Dónde se ve:** nivel, portada, intro y mazmorra (sentados). La pantalla de la consola, con Rebeca pequeñita, se queda como está.
    5. **Riesgo:** ninguno para las reglas ni para el bot: solo cambian dibujos.
    **Un choque para Josem:** la ficha dice que él decide si Josem lleva la jarra, y P4 pone de condición que no salga («lo juegan los
    sobrinos»). Que lo aclaren el claudesigner y Josem antes de dibujar.
    **Respuesta del claudesigner (2026-12-16):** manda P4: sin jarra. La ficha ya está corregida, y también las carpetas `nuevo/rebe/` y `nuevo/josem/`.

- **D30 (2026-12-18) — Quitar la música desde la pausa.** Josem lo pide (a Rebe la musiquilla le cansa) y aprueba el diseño del claudesigner, 2026-12-18. En la pausa, debajo de
  «PAUSA», sale `Música: < Sí >` y se cambia con ← →. Con «No» callan todas las músicas: portada, intro, niveles, pelea, mazmorra y
  final. Los efectos siguen sonando, porque avisan de lo que pasa al jugar. Se guarda como el aspecto (D29): aparte de la partida, y
  «Empezar de cero» no lo borra. Sale «Sí» por defecto. Si D29 ya ha puesto arriba y abajo en la portada, la misma fila puede ir allí; si
  no, basta con la pausa.
  - **Viabilidad (claudquitecto, 2026-12-18):** barata, y no depende de la consola ni de la fábrica: va ya. Cómo:
    1. **Un bus de audio `Musica`** (`default_bus_layout.tres`) por el que salen todas las músicas, y los efectos por otro. «No» silencia
       ese bus. Así basta con tocarlo en un sitio, y no en cada escena, y no hay ninguna música que se escape.
    2. **Las preferencias, aparte de la partida:** en el guardado, una sección `[preferencias]` con `musica` (y luego `aspecto`, D29).
       «Empezar de cero» deja de borrar el fichero: pone la partida a cero (`acabado = 0`, sin cosas) y deja las preferencias.
    3. **En la pausa,** ← → solo cambian la fila de la música: el juego está parado y no las usa.
    4. **La portada:** como dice D30, solo si D29 ya ha puesto arriba y abajo.

- **D31 (2026-12-18) — El suelo se dibuja una vez, por trozos, y no en cada fotograma.** Claudquitecto. En la consola el juego iba
  a 15 fps y la prueba de humo, a 115: el coste es el GDScript que repinta celda a celda el suelo y el caramelo en cada fotograma
  (el 75 % del tiempo, medido en el PC). El terreno pasa a trozos fijos en coordenadas del mundo (un nodo por trozo) que se dibujan
  una sola vez y se redibujan solo cuando se rompe algo en ellos. El motor guarda lo dibujado y la cámara solo los mueve, como
  hacía la NES. El caramelo, lo único que se mueve, sigue en cada fotograma, pero solo sus celdas visibles. Y el juego se limita a
  60 fps, porque la consola no tiene sincronización vertical. Va en las dos ramas, porque es un arreglo de la consola (D25).

- **D32 (2026-12-19) — El juego entero se regala el 25; lo de después es una actualización para Reyes.** Josem, a propuesta del
  claudesigner. Sustituye a D12. Los tres niveles funcionan en la consola y vamos una semana por delante, así que el paquete «solo
  el nivel 1» deja de hacer falta, y la rama `fase3-graficos` se cierra sin entrega propia. Para el 25 entra solo lo que ya está en
  marcha y se prueba en la consola: la música desde la pausa (D30), los sobrinos de Hugo y Héctor y el suelo por trozos (D31). El
  aspecto nuevo de los héroes (D29) va después, como actualización para Reyes: se copia el `.pck` nuevo y la partida guardada sigue.
  Antes de regalarla, se borra `ports/rebebros/conf/`.

- **D33 (2026-12-20) — Solo dos versiones: `main` y `trabajo`.** Josem, a propuesta del claudquitecto. Sustituye a la parte de ramas
  de D25 y a la de «actualización para Reyes» de D32. `main` es lo último que Josem ha probado en la consola y da por bueno. `trabajo` es lo
  que está en curso: encargos y arreglos se hacen ahí. Hay un único paquete, `export/consola/`, el que va en la tarjeta. Se hace desde
  `trabajo` para probarlo y, cuando Josem dice «vale», `trabajo` se une a `main`: lo que queda en la tarjeta es `main`. Todo arreglo
  deja una prueba que falla si el error vuelve (`docs/errores.md`). No hay más ramas ni paquetes, y no se habla de «versión
  regalo», «de navidad» ni «de Reyes»: solo de `main` y `trabajo`. Lo antiguo (`fase3-graficos`, `fase4-reyes`, `navidad-camara`,
  `export/reyes/`, `export/actualizacion/`) se queda en git, pero ya no se usa. El aspecto nuevo (D29) entra ya en `main`: el juego que
  se regala lleva la fila «Aspecto: Clásico / Nuevo» y empieza en Clásico. Las ramas y los paquetes los lleva el claudquitecto; los
  merges, Josem (o el programador, si Josem se lo pide).

## Propuestas (sin aprobar)

- **P3 (2026-12-14) — Editor web de sprites para el iPad, con el Apple Pencil.** Idea de Josem, para retocar él mismo. Se decide después del 25.
  - **Qué daría frente a una app ya hecha:** solo los 32 colores de la paleta, el sprite a tamaño real sobre un trozo de nivel y la
    animación en marcha mientras se dibuja.
  - **Lo delicado:** los sprites salen de código, así que un retoque se guarda como capa aparte (D9); si no, se pierde al regenerar.
  - **Relación:** puede ser la misma herramienta que el futuro editor de niveles de `docs/vision.md`.
  - **Antes de hacerlo:** probar una app de iPad o un editor web ya existente, y ver si Josem retoca a menudo.

- **P4 (2026-12-15) — La fábrica de personajes: muñecos 3D (KayKit, CC0) llevados a pixel art con Blender y Python.** Guía en el vault de
  Josem, `00-inbox/gaceta/2026-12-15-character-factory.md`. Se decide en Reyes, si hay tiempo.
  - **Primero, los sobrinos:** base de la fábrica, ropa deportiva y la cara retocada por Josem. KayKit trae la postura de sentado en
    el suelo que pide el final. La prueba la hace el claudartist con un solo sobrino.
  - **2026-12-16:** Josem aprueba la cara de los sobrinos de la fábrica tal como sale, sin retoque («la cara está bárbara»),
    y que se sienten de lado, mirando a la izquierda, en lugar de de espaldas. P4 sigue como propuesta para el resto.
  - **Después, si queda tiempo, rehacer a Rebeca y a Josem:** a Josem le gustan mucho como salen. Sabe que tira trabajo aprobado.
  - **Condiciones:** que salga con los 32 colores de la paleta (las rampas de 4 tonos casan con los 4 tonos de la fábrica), con los
    tamaños y nombres de fichero del juego (D22), con la licencia apuntada y sin la jarra de cerveza: lo juegan los sobrinos.
  - **Sin comprobar aquí:** la guía dice probado en Linux con Blender 5.2; en este PC no se ha ejecutado.

## Pendientes

- Objeto definitivo del escudo (provisional: un paraguas).
- Rosa del cupcake: cambia él o cambia la paleta. Antes de su ficha. (El donut ya está resuelto: glaseado de fresa en la rampa roja, `docs/arte/fichas/donut.md`.)

## Rechazado

_(lo que se propuso y no se quiere volver a oír)_

- Estilos B «Bolsillo» y C «Noche de recreativa» (2026-12-13): se eligió el A (D7).
