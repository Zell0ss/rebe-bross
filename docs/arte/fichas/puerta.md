---
sprite: puerta_sala y puerta_salida
estado: aprobada
tecnica: codigo
tamano: 16x48 (3 tiles de alto)
intentos: 1             # tope: 3
---
Lote 7 de Reyes (fase 4), del nivel 3 (`niveles/N3.txt`, `docs/diseno/niveles/N3.md`).

## Para qué sirve
Las dos puertas de la sala de la cebolla. La de entrada (`|`, columna 81) está abierta hasta que entran, y entonces se cierra de golpe: el jugador tiene que entender que ya no se sale. La de salida (`X`, columna 100) está en la pared de detrás de la cebolla, cerrada, y se abre cuando se rinde: es el premio.

## Rasgos
1. **Entrada:** una reja de barquillo, con la cuadrícula de rombos de un barquillo de helado. Abierta, se ve recogida arriba (4 px), como una persiana: avisa de que puede bajar.
2. **Salida:** una puerta de tablones de chocolate con la parte de arriba redondeada y un cerrojo grande. Más clara que la pared, para que se vea que es una puerta.
3. Al abrirse la salida, se ve detrás la luz cálida de la mazmorra.

## Animaciones
| Nombre | Fotogramas | Velocidad | Qué se ve |
|---|---|---|---|
| `puerta_sala_abierta` | 1 | | La reja recogida arriba; el resto, transparente |
| `puerta_sala_cerrar` | 3 | 15 por segundo | La reja baja de golpe |
| `puerta_sala_cerrada` | 1 | | La reja entera, hasta el suelo. Por los huecos se ve el fondo |
| `puerta_salida_cerrada` | 1 | | Tablones y cerrojo |
| `puerta_salida_abrir` | 3 | 10 por segundo | El cerrojo salta y la puerta sube |
| `puerta_salida_abierta` | 1 | | El hueco, con la luz de la mazmorra al fondo |

La fila de abajo, 1 px por debajo del suelo, como los pies. Las dos se dibujan delante de la pared (`#`), encajadas en ella.

## Colores
| Parte | Colores |
|---|---|
| Barquillo | `DDB98A`, sombra `B98A5E`, luz `F3DDB3` |
| Tablones de la salida | `94684A`, sombra `6E4630` (la pared es `4A2A1A`: más oscura) |
| Cerrojo | `3C8582`, brillo `7DB8A8` |
| Luz de la mazmorra | `F6B680`, con `FBD9A8` en el centro |
| Contorno | `2B1408` |

El barquillo no usa la rampa de la masa: es del bizcocho, el hojaldre y la galleta.

## Prueba
A tamaño real (×2), la sala de `niveles/N3.txt` entera (columnas 81 a 100), con el fondo provisional:
1. Los héroes entrando con la reja abierta; luego, cerrada detrás de ellos.
2. La cebolla en su sitio con la salida cerrada detrás; luego, con la cebolla rendida a un lado y la salida abierta.
3. En grises: la reja se distingue de la pared y del bizcocho, y la salida, de la pared.

## Revisión
**Intento 1 (claudartist).** Hoja: `sprites/objetos/puerta/hoja_puertas.png` (la sala de N3 en los tres momentos, en color y en grises, y los fotogramas ×4). Fuente: `dibujar.py`, todo por código. Control pasado (16×48, paleta).
- Archivos: `puerta_sala_abierta_1.png`, `puerta_sala_cerrar_1..3.png`, `puerta_sala_cerrada_1.png`, `puerta_salida_cerrada_1.png`, `puerta_salida_abrir_1..3.png` y `puerta_salida_abierta_1.png`.
- Colocación (la de la hoja): esquina superior izquierda en la columna de la puerta, a `13·16 + 1` px, o sea, las tres celdas `|` o `X` bajadas 1 px: la fila de abajo entra 1 px en el suelo.
- `cerrar`: la reja baja hasta las filas 14, 27 y 40, y después entra `cerrada`. `abrir`: salta el cerrojo y la hoja sube 18 y 34 px sobre la luz; después, `abierta`.
- En `cerrada`, los huecos de la reja son transparentes: se ve lo que haya detrás.

**Respuesta al intento 1** (claudesigner, 2026-12-16): pasa; **le toca a Josem**. Comprobado: diez PNG de 16×48, solo colores de la paleta y sin transparencias a medias.
- La reja se lee como un barquillo y, cerrada, como «ya no se sale»; recogida arriba, avisa sin estorbar.
- La salida se distingue de la pared por los tablones claros y el cerrojo, también en grises. Abierta, la luz cálida dice «ahí detrás hay algo bueno».

**Aprobada** (2026-12-16): por Josem, sobre la última hoja. El claudesigner ha comprobado los ficheros: tamaño, solo colores de la paleta y sin transparencias a medias. Desde ahora no se toca sin una decisión nueva.
