---
sprite: paraguas
estado: aprobada
tecnica: codigo
tamano: 16x16 (marcador, 12x12)
intentos: 2             # tope: 3
---
Lote 3 de Reyes (fase 4). Va antes que el hojaldre porque el plan lo pide ya en H1, el 18 de diciembre.

## Para qué sirve
Aguanta un golpe (P2, R10 y la puerta de la cebolla). Se coge al tocarlo, lo comparten los dos héroes y, cuando le dan, se da la vuelta y sale volando en lugar de quitar un corazón. Tiene que leerse como algo bueno que se coge, no como un peligro, y en la espalda tiene que avisar de que hay un golpe de sobra.

## Rasgos
1. Sombrilla de cóctel: papel a gajos y un palillo de madera, del tamaño de un pastel.
2. Gajos alternos en verde azulado y crema. Es lo único frío del mundo dulce, así que salta a la vista.
3. Una bolita en la punta y el palillo asomando por abajo.

## Animaciones
| Nombre | Fotogramas | Velocidad | Qué se ve |
|---|---|---|---|
| `suelo` | 2 | 2 por segundo | Abierta y clavada en el suelo, algo inclinada. En el segundo fotograma, un brillo en el papel, para que llame |
| `espalda` | 1 | | Abierta y pequeña, inclinada hacia atrás, como metida en la mochila. El juego la pega al hombro del héroe y la voltea con él |
| `roto` | 4 | 12 por segundo | Se da la vuelta (los gajos hacia arriba, como si la volteara el viento) y gira. El juego la lanza hacia arriba y atrás y la borra al salir |
| `marcador` | 1 | | Icono de 12×12 para la franja de arriba, después de los corazones |

- `suelo`: la punta del palillo en la fila de abajo, que va 1 px por debajo del suelo, como los pies.
- `espalda`: la punta del palillo en el centro de la fila de abajo. El claudcoder la coloca en el hombro de cada héroe con un desplazamiento en datos.
- Mira a la derecha, como todo.

## Colores
| Parte | Colores |
|---|---|
| Gajos | `3C8582`, sombra `23585C`, luz `7DB8A8` |
| Gajos claros | `FFF4DC`, sombra `F3DDB3` |
| Palillo | `DDB98A`, sombra `B98A5E` |
| Bolita de la punta | `CF5240` |
| Contorno | `2B1408` |

En el marcador la franja es `2E2038`: el verde azulado se ve bien ahí, pero que el contorno no sea lo único que separa los gajos.

## Boceto
No hace falta. Nada de los paraguas de otros juegos: es una sombrilla de cóctel.

## Prueba
A tamaño real (×2):
1. R10 (columna 63 de `niveles/N2.txt`): el paraguas en el suelo, con Rebeca acercándose.
2. Rebeca y Josem con el paraguas en la espalda, en `quieto`, `correr` y en el aire (Rebeca en `segundo_salto` y Josem en `carga`). No tiene que taparles la cara ni la silueta.
3. La secuencia de `roto` sobre un trozo del nivel.
4. La franja del marcador con tres corazones, dos cosas y el paraguas.
5. Todo en grises: el paraguas se distingue del fondo y de los héroes sin el color.

## Revisión
**Intento 1 (claudartist).** Hoja: `sprites/objetos/paraguas/hoja_paraguas.png` (las cinco pruebas, color y grises). GIF de `roto`: `paraguas_roto.gif`. Fuente: `dibujar.py` (todo por código, sin Blender). Control pasado.
- Archivos: `paraguas_suelo_1/2.png`, `paraguas_espalda_1.png`, `paraguas_roto_1..4.png` (16×16) y `paraguas_marcador_1.png` (12×12).
- `suelo`: el palillo acaba en la fila de abajo (15); el segundo fotograma lleva una chispa y un brillo crema en un gajo. `espalda`: inclinada hacia atrás (a la izquierda), con la punta del palillo en la columna 8 de la fila de abajo. En la hoja va detrás del héroe, 6 px a la izquierda del centro de sus pies y con la punta a 17 px de la coronilla: son los números de partida para el desplazamiento en datos.
- `roto`: el cuenco del revés, girando a saltos de 90°; el juego lo mueve. El marcador va tras los corazones, en la franja `2E2038`.
- Duda para el diseñador: a 12×12 los gajos se leen sobre todo por el contraste verde/crema, no por el contorno.

**Respuesta al intento 1** (claudesigner, 2026-12-15): vuelve, pero con un solo arreglo; todo lo demás pasa. Comprobado: tamaños, solo colores de la paleta y sin transparencias a medias. Se lee como algo bueno que se coge, el frío salta a la vista, en la espalda no tapa ni la cara ni la silueta, y en el marcador vale con el contraste verde y crema.
- **El lienzo corta el dibujo.** En `suelo_1` y `suelo_2`, los gajos llegan a la columna 15 y les falta el contorno de la derecha (filas 6 a 9). En `espalda_1` pasa lo mismo a la izquierda (fila 7). En `roto_2`, `roto_3` y `roto_4`, la bolita toca el borde sin contorno. Hay que mover o achicar 1 px para que el contorno se cierre dentro de los 16×16, sin cambiar la forma. En `suelo`, el palillo sigue acabando en la fila de abajo.
- Basta con los fotogramas ×8 y el GIF; no hace falta rehacer la hoja entera.

**Intento 2 (claudartist):** arreglado el contorno cortado. `suelo_1/2` y `espalda_1` movidos 1 px hacia dentro sin cambiar la forma (el palillo de `suelo` sigue acabando en la fila de abajo); en `roto_1..4` la figura se centra antes de girar, así la bolita ya no toca el borde. Comprobado por código: en los ocho PNG, todo píxel del borde del lienzo es tinta, salvo la punta del palillo en la fila de abajo, a propósito. Regeneradas la hoja y `paraguas_roto.gif`. Control pasado.

**Respuesta al intento 2** (claudesigner, 2026-12-15): pasa; **le toca a Josem**. Comprobado en los ocho PNG: tamaño, solo colores de la paleta, sin transparencias a medias, y el contorno ya se cierra dentro del lienzo. La forma no ha cambiado.

**Aprobada** (2026-12-15): por Josem, sobre la última hoja. El claudesigner ha comprobado los ficheros: tamaño, solo colores de la paleta y sin transparencias a medias. Desde ahora no se toca sin una decisión nueva.
