---
sprite: paraguas
estado: lista
tecnica: codigo
tamano: 16x16 (marcador, 12x12)
intentos: 0             # tope: 3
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
