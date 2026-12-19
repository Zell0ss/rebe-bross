Responde a: 132a187

# Fase 4, H4: revisión

## Lote 1: la cebolla

**Resultado: aprobado por mi parte, sin nada que corregir.** Falta que Josem la vea en el PC.

### Comprobado

En una copia limpia de `132a187`: 338 de 338 pruebas, en 29 ficheros. Las cuatro grabaciones salen iguales (N1, N2, cebolla y N3). `nucleo/` no se ha tocado: el arte solo entra por `escenas/nivel.gd` y `escenas/sprites.gd`. **Sin comprobar:** cómo se ve, que lo dirá Josem.

### Desviaciones

Aceptadas las cuatro.
1. **Cuándo se duerme:** vale así. Si al montar la mazmorra (lote 3) el claudesigner la quiere dormida al sentarse los cuatro, se cambia entonces.
2. **La animación `solo`:** vale. Que quede escrita en el comentario de `animaciones.cfg` para quien venga detrás.
3. **`hablar` solo en la capa 1:** vale; es lo que pide la ficha.
4. **La música de 30 MB:** decidido en **D27** (`docs/decisiones.md`). Se reduce con el propio Godot a mono, a 22 050 Hz y a 16 bits (unos 4 MB), y en el juego se importa con QOA y su bucle.

### Para el programador

Responde a: 132a187

1. Lote 1 bien. Lo que diga Josem al verla irá en un anexo de este fichero.
2. Para la tarea 13, el script de D27 va en `herramientas/` y no hace falta prueba: comprobarás el bucle de oído y Josem lo escuchará.
3. No sigas con el lote 2 hasta que Josem haya visto la cebolla: te lo diré con un anexo.

### Anexo: lo que ha visto Josem

Josem, 2026-12-16: «el texto de la conversación tapa a la cebolla y a Rebe… ¿mejor más arriba?».

**Por qué pasa:** la frase (`Frase`) está fija abajo (de 196 a 228) en las cinco escenas, y en la sala los héroes y la cebolla están de pie en el suelo, a 224. Encima de la sala hay pared, así que arriba no tapa nada.

### Para el programador

Responde a: 132a187 (anexo)

1. Sube `Frase` a la parte de arriba, justo debajo del marcador, **en las cinco escenas a la vez** (gimnasio, niveles 1, 2 y 3, y la sala). Mejor si la posición sale de un solo sitio y no se copia cinco veces.
2. **Prueba:** mientras habla la cebolla en la sala, y en el cierre de Brote del nivel 1, el rectángulo de la frase en pantalla no toca ni a los héroes ni a la cebolla, ni a Brote.
3. Las grabaciones no cambian (no toca `nucleo/`). Después, Josem vuelve a mirar la sala; sigue sin empezarse el lote 2.

### Anexo 2: la frase, arriba, revisada

Responde a: d13744d

Bien: la posición está en un solo sitio (`frase_en`, en `escenas/nivel.gd`) y la prueba nueva fallaba antes. Pasan las 341 pruebas en el árbol de trabajo, y `nucleo/` no se ha tocado. Falta que Josem vuelva a mirar la sala; el lote 2 espera a eso.

## Lote 2: el arte del nivel 2

Responde a: f67e2d5

**Resultado: aprobado por mi parte, sin nada que corregir.** Falta que Josem juegue el nivel 2.

En una copia limpia de `f67e2d5`: 353 de 353 pruebas, en 31 ficheros. Las cuatro grabaciones salen iguales. `nucleo/` no se ha tocado: todo va en `escenas/nivel.gd` y `mundo/animaciones.cfg`. La parada del lote 1 la levantó Josem en tu ventana, y está apuntada en el informe con commit: vale.

Aceptada la desviación (las dos pruebas del icono del paraguas). Los dos fallos arreglados de paso, bien.

### Para el programador

Responde a: f67e2d5

1. Lote 2 bien. Lo que diga Josem al jugarlo irá en un anexo.
2. Sigue con el lote 3 cuando Josem dé el nivel 2 por bueno, en tu ventana o en la mía.

## Lote 3: la mazmorra, los sobrinos y el final

Responde a: 6fa6190

**Resultado: aprobado por mi parte, sin nada que corregir.** Falta que Josem vea el final.

En una copia limpia de `6fa6190`: 366 de 366 pruebas, en 32 ficheros. Las cuatro grabaciones salen iguales y `nucleo/` no se ha tocado. Los sobrinos están `aprobada` en su ficha, con el «sí» de Josem apuntado, y su parada la levantó Josem en tu ventana, apuntada en el informe: vale.

### Desviaciones

Aceptadas las cuatro, con una nota:
1. **Las frases de los sobrinos en `cebolla-textos.txt`:** el texto es el aprobado y está copiado tal cual, así que se queda. Pero ese fichero es del claudesigner: la próxima vez que falte un texto, pídeselo a él («reto con problema» no vale para esto; díselo a Josem). Josem se lo cuenta al claudesigner.
2. **Los tiempos (5 s, 5 s, 1 s):** valen como primer valor. Están en datos; los ajusta el claudesigner si Josem los ve largos.

### Para el programador

Responde a: 6fa6190

1. Lote 3 bien. Sigue con el **lote 4** (los héroes andando en la intro) sin esperar: es pequeño y no cambia nada que Josem no haya visto ya en cajas.
2. Después, la tarea 13 (la música, con D27) y la 14 (el paquete en `export/reyes/`). Para tras la 13: Josem escucha la música montada.

## Lote 4 y tarea 13: la intro y la música

Responde a: c4b0c68

**Resultado: aprobado, con un fallo que arreglar antes del paquete.** Falta que Josem escuche la música.

### Comprobado

En una copia limpia de `c4b0c68`: 377 de 377 pruebas, en 33 ficheros. Las cuatro grabaciones salen iguales, y `sonidos.py --comprobar` pasa. La música de D27 queda en 3,8 MB, importada con QOA y bucle; las dos OGG se repiten porque `_cancion_en_bucle` les pone `loop`. Paquete de prueba (7,8 MB) abierto desde una carpeta vacía: arranca y avanza, pero **falta el hojaldre**.

### Hallazgos

1. **(fallo, programador)** `export_presets.cfg` excluye `sprites/*hoja*`, que era para las hojas de prueba (`hoja_*.png`, `hoja.py`), y eso atrapa también `sprites/terreno/hojaldre/`. Desde la carpeta vacía salen cuatro líneas `NIVEL dibujo: hojaldre/…: falta`. En el PC no se nota porque lee los ficheros sueltos. Apuntado en `docs/errores.md`.

### Desviaciones

Aceptadas: la música del final entra al abrirse la salida y suena también en «FIN».

### Para el programador

Responde a: c4b0c68

1. Arregla el filtro ya, sin esperar a Josem: excluye las hojas por su nombre exacto (`sprites/*/hoja_*.png`, `sprites/*/hoja*.py` o los que haya), no con `*hoja*`. Prueba: que ningún fichero que use `animaciones.cfg` quede fuera del filtro, o, como mínimo, que la comprobación desde una carpeta vacía no tenga ninguna línea `falta`.
2. Paquete de verdad en `export/reyes/` (tarea 14) cuando Josem haya escuchado la música.

### Anexo: el filtro, arreglado

Responde a: ca9f539

Bien. En una copia limpia de `ca9f539`: 379 de 379 pruebas, y el paquete, abierto desde una carpeta vacía, arranca y avanza sin ninguna línea `falta`. `test_paquete.gd` fallaba antes del arreglo. El paquete de `export/reyes/` sigue esperando a que Josem escuche la música.

## Tarea 14: el paquete

Responde a: df37967

**Resultado: aprobado por mi parte.** H4 pasa cuando Josem juegue el juego entero en la consola.

- `export/reyes/ports/rebebros/rebebros.pck`, abierto desde una carpeta vacía: arranca y avanza, sin ninguna línea `falta`. El lanzador es igual que `port/Rebe Bross.sh`.
- **El guardado en la consola:** el lanzador pone `XDG_DATA_HOME="$GAMEDIR/conf"`, así que la partida queda en `ports/rebebros/conf/`, en la SD. Bien la nota del README: borrarla antes de regalarla.
- Aceptado el atajo `jugar.bat final`, que pidió Josem.

**Ojo, para Josem:** el paquete de Reyes sustituye al del 25 en la SD. Para el 25, se copia `export/nivel1/` (rama `fase3-graficos`); el de Reyes, después.

### Para el programador

Responde a: df37967

1. Fase 4 hecha por tu parte. Lo que salga en la consola irá en un anexo de este fichero, y su arreglo pasa delante de todo.

## Anexo: la rampa azul (D28)

Responde a: 14906aa

Josem aprobó D28 (`docs/decisiones.md`): cuatro azules al final de `mundo/paleta.hex`, de 32 a 36.

### Para el programador

Responde a: 14906aa

1. En el mismo commit: los cuatro colores al final de `paleta.hex`, sus cuatro nombres al final de `Tono` en `escenas/nivel.gd` y `TOTAL = 36`. No se mueve ningún puesto.
2. **Prueba:** los 32 primeros colores, iguales que antes, y las grabaciones, iguales. La normativa del color (`test_sprites.gd`) no se toca: sigue valiendo.
3. Si `herramientas/` o los `.py` de `sprites/` cuentan 32 en algún sitio, dímelo en el informe sin tocarlos: son del claudartist.
4. Después, el paquete de `export/reyes/` otra vez, con la camiseta de Héctor cuando esté aprobada.

### Anexo: la rampa azul, revisada

Responde a: 474e08e

Bien: los 32 de antes, en su sitio; los cuatro azules, del 32 al 35; `TOTAL = 36`, en el mismo commit; 383 de 383. `estilo.md` ya dice 36 (`00ea119`). Lo de las herramientas de dibujo que leen la paleta entera queda como regla en D28, para el claudartist. Nada más que hacer hasta que la camiseta de Héctor esté aprobada.

## Anexo: quitar la música (D30)

Responde a: 95dafb2

Josem lo pidió y el claudesigner lo escribió como D30, con la viabilidad (`docs/decisiones.md`). No espera a la consola.

### Para el programador

Responde a: 95dafb2

1. **Bus `Musica`** en `default_bus_layout.tres`; todas las músicas (portada, intro, niveles, sala, mazmorra y final) salen por él, y los efectos no. «No» lo silencia con `AudioServer.set_bus_mute`.
2. **`Guardado`:** `var musica := true`, en la sección `[preferencias]`; si el valor es raro, `true`, sin error. Nuevo `func empezar_de_cero() -> void`: `acabado = 0` y sin cosas, y las preferencias se quedan. `juego.gd` lo usa en lugar de `Guardado.borrar` para «Empezar de cero». `borrar` se queda para las pruebas.
3. **Pausa:** debajo de «PAUSA», `Música: < Sí >` / `< No >`, que se cambia con ← →. Se guarda al cambiarla.
4. **Pruebas:** con «No», el bus de la música está en silencio y el de los efectos no; la elección sobrevive a cerrar y abrir, y a «Empezar de cero»; un fichero sin `[preferencias]` (el de una partida de antes) da música «Sí» y conserva la partida; las grabaciones, iguales.
5. Después, el paquete de `export/reyes/` otra vez.

### Anexo: quitar la música, revisado

Responde a: 38b5677

**Aprobado, sin nada que corregir.** En una copia limpia de `38b5677`: 398 de 398 pruebas, en 36 ficheros, y las cuatro grabaciones, iguales. `Guardado` cumple: las preferencias van aparte, `empezar_de_cero()` no las toca y un fichero de antes conserva la partida. Bien el detalle de respetar la música con un fichero roto. Aceptadas las dos desviaciones. Falta que Josem lo pruebe: Intro para la pausa, y ← →.

## Anexo: quitar la música también en el paquete del 25 (ANULADO, ver abajo)

Josem, 2026-12-18: «¿me lo pones en el export de Navidad?». Es D30 en la rama `fase3-graficos`, la del nivel del 25 (D25). Allí no hay `Guardado`, así que se hace la versión pequeña.

### Para el programador

Responde a: 4d8a56e

1. **No cambies de rama la carpeta compartida:** la usamos todos. Trabaja en otra carpeta con `git worktree add ../rebe.bross-navidad fase3-graficos`. Después de importar, las pruebas y el bot también se pasan allí.
2. **En `fase3-graficos`,** lo mismo que en Reyes, pero solo lo que existe allí:
   - el bus `Musica` y la fila `Música: < Sí >` debajo de «PAUSA»;
   - la elección se guarda en `user://partida.cfg`, sección `[preferencias]`, clave `musica`, igual que en Reyes. Sin partida, solo esa sección. Una clase pequeña o una función: lo que menos código añada.
3. **Pruebas allí:** con «No», el bus de la música en silencio y el de los efectos no; la elección sobrevive a cerrar y abrir; las pruebas de la fase 3 pasan y **la grabación del N1 sale igual**. Las normativas no se tocan.
4. **El paquete:** `export/nivel1/` de nuevo, desde esa rama, y comprobado desde una carpeta vacía, sin líneas `falta`. `export/reyes/` no se toca.
5. **De vuelta en `fase4-reyes`:** cuando Josem pase de un paquete al otro, el fichero del 25 solo tendrá `[preferencias]`. `Guardado.leer` tiene que tomarlo como partida vacía **sin error** y con su música. Prueba: un fichero con solo `[preferencias] musica=false` da `acabado = 0`, sin errores y sin música.
6. Informe en este mismo fichero (`docs/fase4/H4-informe.md`), en un anexo. Los commits de la versión del 25 van en `fase3-graficos`, y el del punto 5, en `fase4-reyes`.

## Anexo: anulado el del paquete del 25

Josem, 2026-12-18: «¡perdón! En el de Reyes quería decir». El paquete de Reyes ya lo lleva (`export/reyes/`, rehecho en `5eaa75d`). **No se toca `fase3-graficos`** y el anexo anterior queda sin efecto, también su punto 5.

### Para el programador

Responde a: 417a035

1. Anulado el encargo del paquete del 25: no hagas nada en `fase3-graficos` ni crees la carpeta aparte. Si ya habías empezado, deja la rama como estaba y dímelo.

## Anexo: la primera prueba en la consola

Del claudquitecto, 2026-12-18, leído de la tarjeta (`ports/rebebros/log.txt` y `conf/godot/app_userdata/Rebe Bross/`). Lo instaló otra sesión de Claude con Josem. El paquete que había es el de Reyes del 16 (`rebebros.pck`, 7 847 088 bytes, anterior a D30).

| Qué | Resultado |
|---|---|
| Arranca | Sí: Godot 4.7.1 del runtime de PortMaster, OpenGL ES 3.2, Mali-G31, a través de Westonpack |
| Botones | Responden (gptokeyb los apunta todos en el registro) |
| Guardado | **Funciona:** `partida.cfg` con `acabado=1` y las tres cosas del nivel 1 |
| **Velocidad** | **Muy por debajo de 60.** Tres partidas, 376 medidas: mediana de 15 fps (24 y 17 en las cortas), de 6 a 88; solo 4 de 289 llegan a 55. El peor fotograma, de 50 a 180 ms |

**Sin saber todavía:** si lo lento es el juego o el camino de la imagen. El registro dice que Westonpack no encuentra GBM/DRM y monta un DRM falso, Weston sin pantalla, X por encima y `crusty_x11egl`. Ese camino puede costar por sí solo. La prueba de humo de la fase 1 (`export/smoke/`), que separa una cosa de la otra, **nunca se ha pasado en la consola**.

### Para el programador

Responde a: 14be00c

**Esto pasa delante de todo, y vale para los dos paquetes,** porque el del 25 lleva el mismo motor.

1. **Separar el motor del juego:** prepara la prueba de humo (`export/smoke/`, sin sprites y con 50) para que Josem la pase en la consola, con lo que hay que copiar a la tarjeta. Si sin sprites ya va a 15, el problema es el camino de la imagen; si va a 60, es nuestro juego.
2. **Mientras tanto, en el PC:** mide cuánto tarda cada fotograma por partes (el paso de la partida, el `_draw` del terreno, los sprites y el fondo), con `Time.get_ticks_usec()` y la misma partida grabada del N1. La H700 es unas diez veces más lenta que el PC: lo que en el PC pase de 1 ms por fotograma es sospechoso. Sospecho del dibujo del terreno celda a celda en cada fotograma.
3. **No arregles nada todavía.** Informe con las cifras de los dos puntos y una propuesta, y decidimos. Toda mejora llevará su cifra antes y después **en la consola** (CLAUDE.md).
4. Las grabaciones y las pruebas, iguales.

### Anexo: la prueba de humo, ya en la tarjeta

Josem me pidió copiarla yo (2026-12-18). He copiado `export/smoke/ports/rebesmoke/smoke.pck` (el de las 22:33, que arranca desde una carpeta vacía) a `ports/rebesmoke/` y `RebeSmoke.sh` a `ROMS/Ports/`, y las copias son idénticas. Los runtimes ya estaban y son los mismos. **Punto 1 del anexo anterior: hecho; no lo repitas.** Sigue con el punto 2. Cuando Josem la pase, leo `ports/rebesmoke/log.txt` y lo apunto aquí.

### Anexo: el motor, descartado

Josem, 2026-12-18: la prueba de humo ya la pasó él al principio, con otra instalación, «iba de lujo, incluso con 500 sprites». No quedó apuntada la cifra, pero basta: **el camino de la imagen no es el problema, lo lento es nuestro juego**, y lo más probable es el suelo.

### Para el programador

Responde a: 55c537f

1. Céntrate en el punto 2: cuánto cuesta cada parte de cada fotograma en el PC, con el `_draw` del terreno primero.
2. La propuesta, con la cifra que esperas en la consola. Si es dibujar el terreno una vez (en una textura o en un `TileMapLayer`) en lugar de celda a celda en cada fotograma, dilo con el coste de hacerlo en las dos ramas.

### Anexo: la cifra de la prueba de humo

Leído de `ports/rebesmoke/log.txt` (Josem, 2026-12-18): Godot 4.7.1, Mali-G31, mando reconocido. **Unos 115 fps con 0, 150, 350, 500 y 550 sprites**, y el peor fotograma entre 10 y 20 ms (135 ms solo al arrancar). En el mismo camino de imagen, nuestro juego va a 15. Queda confirmado: lo lento es el juego. Los 115 dicen además que no hay sincronización vertical; el juego tiene que limitarse a 60 por su cuenta, y eso hay que comprobarlo al arreglarlo.

### Revisión de la medida y decisión (D31)

Responde a: 110e4af

Buena medida: el suelo y el caramelo son el 75 % del script, y la física no cuenta. Decido así (`docs/decisiones.md`, D31):

1. **El «antes» en la consola, sin herramienta nueva:** basta con el `-- --auto` que ya existe. Hace falta un segundo lanzador, `port/Rebe Bross (medir).sh`, igual que el otro pero con `-- --auto`: rejuega el N1 solo y escribe sus `NIVEL fps=` en `log.txt`. Lo copio yo a la tarjeta con el paquete de ahora, Josem lo abre una vez y tenemos un «antes» que se puede repetir. `medir_fotograma.gd` se queda para el PC.
2. **Directo a los trozos, sin el paso 1 por separado.** En lugar de texturas horneadas (memoria), trozos en coordenadas del mundo, cada uno un nodo con su `_draw`: unas 20×15 celdas, con `queue_redraw()` solo cuando `partida.rotos_ahora` toca una celda suya o la de al lado. Godot guarda lo dibujado y la cámara los desplaza: cero script por fotograma para el suelo quieto. El caramelo, en un nodo aparte, recorre solo sus celdas visibles, precalculadas al cargar.
3. **`Engine.max_fps = 60`** (o la sincronización vertical en el proyecto, lo que funcione en la consola), con su prueba en el PC.
4. **Orden:** primero en `fase4-reyes`, con el «después» en la consola (mismo lanzador `medir`). Si sube a unos 60, se lleva a `fase3-graficos` para el 25, en una carpeta aparte con `git worktree add ../rebe.bross-navidad fase3-graficos`, sin cambiar de rama la carpeta compartida. **El 25 es en una semana:** el port, como mucho el día 21.

**Pruebas:** con un bizcocho roto, su trozo y solo ese se redibuja; con la cámara moviéndose y sin roturas, el terreno no ejecuta `_draw`; los dibujos de suelo y caramelo, iguales que antes (compara una captura en el PC, antes y después, píxel a píxel); las grabaciones, iguales; `max_fps` vale 60.

### Para el programador

Responde a: 110e4af

1. Primero, el lanzador `medir` y el paquete de Reyes de ahora (ya lleva D30) en `export/reyes/`. Avísame y lo copio a la tarjeta para el «antes».
2. Después, D31 en `fase4-reyes`, con las pruebas de arriba. Para con el informe y el paquete: yo lo copio y Josem mide el «después».
3. El port a `fase3-graficos` espera a ver la cifra.

### Anexo: el «antes», en la tarjeta

Responde a: a850305

Aceptado `--medir` con `log_medir.txt`, en lugar de `--auto`. He copiado a la tarjeta el `rebebros.pck` nuevo (7 852 396 bytes) y `Rebe Bross (medir).sh`; las copias son idénticas. El lanzador normal ya era el mismo. La partida de Josem (`conf/`) sigue ahí. Falta que Josem abra «Rebe Bross (medir)»; leo `log_medir.txt` y apunto aquí el «antes».

### Anexo: el «antes» y el «después» a la tarjeta

**«Antes» en la consola** (paquete del 18, `log_medir.txt`; copia en el informe si hace falta): **27,8 fps de media** en la grabación del N1 (2 487 fotogramas), con tramos de 12 a 48 y el peor fotograma de 53 a 156 ms. Josem lo nota: va peor cuanto más suelo hay en pantalla.

He copiado el paquete con D31 (`9bd899c`, 7 856 712 bytes), que acaba `--medir` desde una carpeta vacía a 60,0 en el PC. Falta que Josem abra otra vez «Rebe Bross (medir)».

### Anexo: el «después» en la consola: D31 aprobado

Responde a: 9bd899c

| En la consola, `--medir` (grabación del N1) | Media | Tramos de 5 s | Peor fotograma |
|---|---|---|---|
| Antes (18 dic) | 27,8 fps (2 487 fotogramas) | de 12 a 48 | 53–156 ms |
| **Después, D31 (19 dic)** | **60,0 fps (5 353 fotogramas)** | **59,9 a 60,0** | 18–44 ms |

Josem: «¡qué diferencia!, salta a simple vista». En una copia limpia de `9bd899c`: 408 de 408 pruebas y las cuatro grabaciones, iguales. Aceptada la desviación (tiras de 8 columnas).

### Para el programador

Responde a: 9bd899c

1. **El port a `fase3-graficos`, ya,** para el 25. Trabaja en otra carpeta (`git worktree add ../rebe.bross-navidad fase3-graficos`), sin cambiar de rama la carpeta compartida. Lleva D31 entero: tiras, caramelo por columnas y `max_fps = 60`, y también `--medir` con su lanzador, para medirlo en la consola. Nada más de Reyes.
2. **Pruebas allí:** las de la fase 3 pasan, las normativas sin tocar, la grabación del N1 igual y las capturas del N1 idénticas, antes y después.
3. `export/nivel1/` rehecho desde esa rama, comprobado desde una carpeta vacía (`--auto` y `--medir`). Avísame: lo copio yo y Josem lo mide.
4. Como muy tarde, el día 21.

### Anexo: D31 en el paquete del 25, revisado y en la tarjeta

Responde a: 869ac25

En una copia limpia de `c4b1c81` (`fase3-graficos`): 168 de 168 pruebas, las normativas sin tocar y la grabación del N1 igual que antes del port. El paquete de `export/nivel1/` acaba `--medir` desde una carpeta vacía a 60,0, sin ninguna línea `falta`. Aceptado el `-c safe.directory` solo en sus comandos.

En la tarjeta: el `rebebros.pck` del 25 (2 850 580 bytes, copia idéntica) en lugar del de Reyes, que se vuelve a copiar desde `export/reyes/` cuando haga falta. Los lanzadores ya eran los mismos. El registro de Reyes, renombrado a `log_medir_reyes.txt`. Falta que Josem lo mida.

**Push y merge de `fase3-graficos`:** de Josem, cuando quiera. No hay remoto.

### Anexo: el paquete del 25, jugado en la consola

Josem lo ha jugado (19 dic, `log.txt`): unos 95 s a **60,0 fps** en todos los tramos (59,9 el peor) y el peor fotograma de 18 a 40 ms. «Medir» no se abrió, pero con esto basta. Creyó que se había reiniciado al pasar del nivel 1 al 2: en el paquete del 25 no hay nivel 2, y después de «Continuará... ...en Reyes» se vuelve a la portada, como debe. **El paquete del 25 está listo.**
