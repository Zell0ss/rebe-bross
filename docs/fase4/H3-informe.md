Responde a: c07b2b3

# Fase 4, H3: el juego entero, con guardado e intro (tareas 9, 10, 10b y 11)

Rama `fase4-reyes`. Pruebas: **325 de 325** (28 scripts). Las grabaciones del nivel 1, del 2 y de la cebolla se rejuegan sin tocarlas. El bot acaba el nivel 3 sin un golpe: `RECORRIDO fin=true cosas=0 segundos=48.4`. El `.pck`, exportado aparte, arranca desde una carpeta vacía; no he tocado `export/nivel1/`.

## Para jugarlo

Doble clic en `jugar.bat`. Flechas, Z = B (saltar), X = A (carga y aceptar), C cambiar, Intro = Start.

1. Sin partida guardada: «Pulsa B», la intro (se salta con X o Intro) y el nivel 1.
2. Al llegar a Brote se guarda. En la pantalla final, B lleva al nivel siguiente. Después de los sobrinos, «FIN» y la portada.
3. Con partida guardada: «Seguir» y «Empezar de cero», con izquierda y derecha, y X para elegir.

## Hecho

- **Tarea 9.** `nucleo/guardado.gd`, con el contrato del encargo. Un fichero roto (vacío, a medias, tipos o rangos mal) da vacío y su error.
- **Tarea 10.** `juego.gd` lleva de N1 a N2 y a N3 y guarda en `user://partida.cfg`. La portada, según D26.
- **Tarea 10b.** `escenas/intro.gd` y `mundo/intro.cfg`, 10 s. Héroes con sus dibujos (sin `andar`, `correr` a la mitad), sobrinos con cajas. Solo la salta una pulsación nueva de A o Start. **Los tiempos y posiciones son un primer guion mío: los ajusta el claudesigner en el `.cfg`.**
- **Tarea 11.** `escenas/nivel3.tscn`, los sobrinos con cajas y, a su alrededor, una cajita por cada cosa guardada de los niveles 1 y 2. Grabación del N3 y prueba de principio a fin por la escena principal: tras cada nivel sube `acabado`, las cosas se suman y en la mazmorra salen seis.

## Gasto

Ninguno. Sin API.

## Desviaciones

1. **El menú de la portada va en una fila** y se elige con izquierda y derecha: el proyecto no tiene acciones de arriba y abajo.
2. **Se guarda al llegar a Brote o a los sobrinos,** antes de que hablen, no al pulsar B en la pantalla final. Así apagar la consola durante las frases no pierde el nivel.
3. **Dos fallos que venían de H1 y el bot no veía,** arreglados con su prueba: la cámara se quedaba clavada en la sala con la salida ya abierta (la mazmorra no se habría visto) y los sobrinos no se dibujaban.
4. **El pendiente menor de la revisión de H1** está hecho: los errores de `cebolla.tres` salen en la escena.
5. **El Start que salta la intro no deja el nivel en pausa** (tiene prueba).
6. **Bot:** orden nueva `entrar` (anda hasta que se cierra la puerta) y los puntos de `pelear` son ahora relativos a la sala. Regrabada con esto, la cebolla sale idéntica; no la he cambiado.
7. **`test_portada.gd`** (no normativa): usa una ruta temporal, pasa de largo la intro y sustituye «después del final se vuelve a la portada» por las pruebas del encadenado.
8. **No he visto las pantallas dibujadas:** las pruebas corren sin ventana. Cómo queda el menú, la intro y la mazmorra lo dirá quien juegue.

## Decisiones que necesito

Ninguna. **PARADA H3:** falta que Josem juegue el juego entero en el PC.
