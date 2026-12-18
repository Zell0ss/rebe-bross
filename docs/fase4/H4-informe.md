Responde a: d2dae57

# Fase 4, H4: informe

## Lote 1: la cebolla

Rama `fase4-reyes`. Pruebas: **338 de 338** (29 scripts). `nucleo/` sin tocar y las grabaciones iguales.
Para verla: `jugar.bat cebolla` (flechas, Z saltar, X carga, C cambiar, R reinicia).

### Hecho

- Las tres capas con sus avisos, ataques, bostezo y herida; habla mientras salen sus frases; la rendida, con `hablar` también en reposo; la dormida con el mantel.
- Onda, rama y aros con su dibujo, apoyado en la caja de cada peligro. Al arrancar una capa sale volando la piel de su color.
- No se voltea. Los pies, en la fila 70 del lienzo.
- `test_arte_cebolla.gd`, 13 pruebas. Mirado además con ventana, rejugando la pelea del bot: onda, piel, rama, aros, bostezo y dormida.
- Antes, el punto 2 del encargo: las dos pruebas que decían `final: FIN` (`test_nivel3.gd` y `test_textos_cebolla.gd`) esperan ya las dos líneas.
- Las tres músicas elegidas están en `musica/candidatas/` con su licencia (59478e8), descargadas con el permiso de Josem. Sin montar.

### Gasto

Ninguno.

### Desviaciones

1. **Cuándo se duerme.** El encargo no lo dice: está rendida mientras el héroe siga en la sala y pasa a dormida en cuanto sale por la puerta. Si con la mazmorra (lote 3) tiene que ser al sentarse con los sobrinos, se cambia ahí.
2. **`Sprites` entiende la animación `solo`,** para los ficheros sin nombre de animación (`onda_1.png`, `aro_1.png`, `capa.png`). No he renombrado ningún PNG.
3. **Solo la capa 1 tiene `hablar`,** que es la única con la que habla antes de rendirse.
4. **`F-apple-cider-loop.wav` pesa 30 MB,** no viene en OGG y aquí no hay con qué convertirla. No está en git. Hay que decidir cómo se comprime antes de la tarea 13.

### Decisiones que necesito

Ninguna para seguir. **PARADA:** Josem quiere ver la cebolla en el PC antes del lote 2.

## Anexo: la frase, arriba

Responde a: 9ce7582

**Hecho** (6ddde35). La frase sale de 18 a 50, debajo del marcador, en las cinco escenas. La posición está una sola vez: `frase_en`, en `escenas/nivel.gd`, y se ha quitado de los cinco `.tscn`. Prueba nueva: `pruebas/unidad/test_frase_arriba.gd` (posición en las cinco, la sala y el cierre de Brote; antes fallaban las dos primeras, la de Brote ya pasaba y queda de guarda). 341 de 341, en 30 ficheros. `nucleo/` y las grabaciones, sin tocar. Visto en ventana en la sala: no tapa a nadie.

**Gasto:** ninguno. **Desviaciones:** ninguna. **Decisiones que necesito:** ninguna. Falta que Josem vuelva a mirar la sala; el lote 2 sigue sin empezar.

## Lote 2: el arte del nivel 2

Responde a: 9ce7582. Lo pide Josem en el chat el 16 de diciembre, después de ver la sala: «Pues perfecto! sigue metiendo el arte del nivel 2». Se levanta así la parada del lote 1.

**Hecho** (348454c, más 5e72001).
- Donut: `volar` y `pisado`, centrado en su caja y mirando hacia donde va.
- Hojaldre: `quieto`, `cruje` de una pasada mientras avisa, `cae` como efecto y `vuelve` al reaparecer. La cuenta es de la escena; `Partida` no sabe nada.
- Paraguas: en el suelo, a la espalda (`paraguas_espalda`, en datos, con los números de la hoja), el icono del marcador y `roto` saliendo volando atrás y arriba.
- Cosas: zapatilla, medalla y botella.
- Dos fallos arreglados de paso: el icono del paraguas salía debajo del nombre (lo vio Josem, 5e72001) y el marcador enseñaba las cosas del nivel 1 al coger las del 2.
- 353 de 353, en 31 ficheros; prueba nueva `test_arte_nivel2.gd`. `nucleo/` y `pruebas/recorridos/` sin tocar. Visto en ventana, salvo `roto`, que solo está probado sin ventana.

**Gasto:** ninguno.

**Desviaciones:** dos pruebas mías no normativas buscaban el icono del paraguas por su segundo campo; ahora es `["paraguas", "marcador"]` y lo buscan por el primero.

**Decisiones que necesito:** ninguna. Falta que Josem lo juegue. No empiezo el lote 3.

## Lote 3: la mazmorra, los sobrinos y el final

Responde a: 1df1f0a. Josem da el nivel 2 por bueno en el chat el 16 de diciembre: «dale con la mazmorra y los sobrinos. esta perfecto».

**Hecho** (ba80973).
- Fondo de interior de la reja en adelante, fijo a la pantalla. La reja baja de golpe y la puerta de salida sube.
- Mazmorra: cojines, merienda y las cosas que se cogieron en los niveles 1 y 2, cada una con su dibujo. Sitios, en datos.
- Los sobrinos juegan; al llegar levantan la cabeza y dicen sus dos frases.
- Después de hablar: los cuatro sentados 5 s, la consola en primer plano 5 s y «FIN». B adelanta cada uno pasado 1 s. Los tiempos, en datos (grupo «Final»).
- 366 de 366, en 32 ficheros; prueba nueva `test_arte_mazmorra.gd`. `nucleo/` y `pruebas/recorridos/` sin tocar. Visto en ventana: sala, salida abierta, frases, sentados, consola y «FIN».

**Gasto:** ninguno.

**Desviaciones**
1. Las dos frases de los sobrinos no estaban en ningún `.txt`. Las he puesto en `niveles/cebolla-textos.txt`, que es del claudesigner, copiadas tal cual de `docs/diseno/cebolla.md`, «El final».
2. Los 5 s, 5 s y 1 s me los he puesto yo; el diseño no dice cuánto dura cada cosa.
3. Dos pruebas mías no normativas daban por hecho que tras los sobrinos salía «FIN» directamente; ahora pasan por las dos escenas.
4. La cebolla no ha cambiado: se duerme al salir de la sala, así que al sentarse ya está dormida.

**Decisiones que necesito:** ninguna. Falta que Josem lo vea. Queda el lote 4 (los héroes andando en la intro).

## Lote 4: la intro

Responde a: la revisión del lote 3.

**Hecho** (68b6c35). Rebeca y Josem pasean con su `andar` y los dos sobrinos salen con sus dibujos (estaban en cajas). Solo cambian `escenas/intro.gd` y `animaciones.cfg`; el guion no se ha tocado. 367 de 367, en 32 ficheros. Visto en ventana: paseo, sobrinos parándose, saltitos y carrera.

**Gasto:** ninguno. **Desviaciones:** ninguna. **Decisiones que necesito:** ninguna. Sigo con la tarea 13 y paro después.

## Tarea 13: música y sonidos

Responde a: la revisión del lote 3.

**Hecho** (178ab48).
- Música: «Children's March» en el nivel 2 y el camino del 3; «OMG the big bad has awakened» con la puerta de la sala cerrada (al volver al banco vuelve la del camino); «Apple Cider» desde que la cebolla se rinde y hasta «FIN». Qué suena en cada momento sale de tres rutas en cada escena.
- D27: `herramientas/reducir_musica.gd` deja la de 30 MB en 3,8 MB (86 s, mono, 22 050 Hz), importada con QOA y bucle hacia delante.
- Sonidos propios para `donut`, `hojaldre_tiembla` y `hojaldre_cae`, que sonaban con uno prestado (se quita `SUENA_COMO`). `sonidos.py --comprobar` pasa.
- 377 de 377, en 33 ficheros; prueba nueva `test_musica_reyes.gd`.

**Gasto:** ninguno.

**Desviaciones:** la música del final entra al abrirse la salida, con la cebolla recién rendida, y no al pisar la mazmorra. Y no se calla en la pantalla de «FIN».

**Sin comprobar:** cómo suena. No puedo oír: ni el bucle de «Apple Cider», ni los cambios de canción, ni los tres sonidos nuevos. Lo dice Josem.

**Decisiones que necesito:** ninguna. Paro aquí hasta que Josem la escuche. La tarea 14 sigue sin empezar.

## Arreglo: el filtro del paquete

Responde a: c4b0c68

**Hecho** (f789cd6). Las hojas de revisión se excluyen por su nombre (`hoja_*`, `hoja.*`, `*_hoja.py`) y no con `*hoja*`. Prueba nueva `test_paquete.gd`: ningún dibujo de `animaciones.cfg` queda fuera del filtro (fallaba con los diez del hojaldre) y las hojas siguen fuera. 379 de 379, en 34 ficheros. Paquete de prueba en temporal, abierto desde una carpeta vacía: arranca, avanza y **ninguna línea `falta`** (7,8 MB).

**Gasto:** ninguno. **Desviaciones:** ninguna. **Decisiones que necesito:** ninguna. `export/reyes/` espera a que Josem escuche la música.

## Tarea 14: el paquete

Responde a: ca9f539. Josem escucha la música en el chat el 16 de diciembre: «musicas perfectas».

**Hecho** (9baae46, más 4e0ba53).
- Paquete en `export/reyes/` (7,8 MB, con el lanzador y los dos runtimes, iguales a los de `export/nivel1/`, que no se ha tocado). Los niveles 1, 2 y 3 arrancan de ese `.pck` desde una carpeta vacía, avanzan y no sale ninguna línea `falta`.
- Copia a la SD y qué probar, en `pruebas/smoke/README.md`.
- A petición de Josem, `jugar.bat final` (4e0ba53): atajo para ver el final, con su prueba. 380 de 380, en 34 ficheros.

**Gasto:** ninguno. **Desviaciones:** el atajo `--final` no estaba en el plan.

**Decisiones que necesito:** ninguna. Para pasar H4 falta que Josem lo juegue entero en la consola.

## Anexo: la rampa azul (D28)

Responde a: 28908ae

**Hecho** (119b066). Los cuatro azules al final de `paleta.hex`, `AZUL_SOMBRA` a `AZUL_CLARO` en los puestos 32 a 35 de `Tono` y `TOTAL = 36`, en el mismo commit. Prueba nueva `test_paleta.gd`. 383 de 383, en 35 ficheros, con las grabaciones iguales y `test_sprites.gd` sin tocar.

**Lo que pedías mirar:** ni en `herramientas/` ni en los `.py` de `sprites/` hay un 32 escrito. Lo que hay es que leen la paleta entera (`len(PAL)`), que es el riesgo que ya pone D28: por ejemplo `sprites/personajes/hoja.py:76`, `sprites/personajes/rebe/dibujar.py:155`, `sprites/terreno/hoja.py:142` y `sprites/fondo/hoja.py:79`. No los he tocado. `docs/estilo.md` tampoco.

**Gasto:** ninguno. **Desviaciones:** ninguna. **Decisiones que necesito:** ninguna. `export/reyes/` se rehará cuando la camiseta de Héctor esté aprobada.

## Anexo: quitar la música (D30)

Responde a: 95dafb2

**Hecho** (5eaa75d), los cinco puntos del encargo.
1. Bus `Musica` en `default_bus_layout.tres`; toda la música sale por él (`voz_en_bucle`) y los efectos, no. «No» lo silencia con `AudioServer.set_bus_mute`.
2. `Guardado.musica`, en `[preferencias]`; un valor raro es «Sí», sin error, y un fichero de antes sin la sección conserva la partida. `empezar_de_cero()` pone la partida a cero y deja las preferencias; `juego.gd` lo usa y escribe el fichero, y `borrar` se queda para las pruebas.
3. Pausa: «PAUSA» y debajo `Música: < Sí >` / `< No >`, que cambian ← →. Se guarda al cambiarla y el juego la aplica al abrirse. Visto en ventana.
4. Pruebas: `test_musica_apagable.gd` (nuevo), seis en `test_guardado.gd` y una en `test_portada.gd`. 398 de 398, en 36 ficheros. `nucleo/` y las grabaciones, sin tocar.
5. `export/reyes/` rehecho: arranca desde una carpeta vacía, sin líneas `falta`, y el bus `Musica` existe dentro del `.pck`.

**Un detalle que añadí:** si el fichero de la partida está roto, la partida empieza de cero pero se respeta lo que se eligió de la música (con prueba).

**Desviaciones**
1. `test_portada.gd` (mía, no normativa) afirmaba que tras «Empezar de cero» el fichero no existía; con D30 sí existe, con la partida a cero. Cambiada esa línea.
2. No he tocado la portada: D30 dice que solo va allí si D29 ya ha puesto arriba y abajo.

**Gasto:** ninguno. **Decisiones que necesito:** ninguna. El paquete se rehará otra vez con la camiseta de Héctor cuando esté aprobada.
