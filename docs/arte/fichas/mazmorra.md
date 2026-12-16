---
sprite: mazmorra (fondo interior), cojines y merienda
estado: aprobada
tecnica: codigo
tamano: 320x240; piezas de hasta 32x16
intentos: 2             # tope: 3
---
Lote 8 de Reyes (fase 4), del nivel 3. Es el fondo de interior que comparten la sala de la cebolla y la mazmorra (`docs/diseno/niveles/N3.md`, «Fondo»).

## Para qué sirve
Dentro de la casa de la cebolla. En la sala, un fondo tranquilo que no estorbe en la pelea. En la mazmorra, el mismo fondo con cojines y restos de merienda por el suelo: el escondite de los sobrinos, que lo están pasando en grande. Tiene que leerse «se estaba bien aquí», no «cárcel».

## Rasgos
1. Pared de fondo en ladrillos grandes y redondeados, oscura, con una ventanita redonda que da luz cálida.
2. Un farolillo colgado, como el del banco, que pinta un círculo de luz en la pared.
3. **Solo en la mazmorra:** cojines por el suelo y restos de merienda (un plato con migas, un vaso y un envoltorio).

## Piezas
| Pieza | Tamaño | Notas |
|---|---|---|
| `interior` | 320×240 | Opaco. No se mueve con la cámara: la sala y la mazmorra miden una pantalla cada una |
| `cojin_1..3` | 32×16 | Tres, cada uno de un color. Delante del fondo, detrás de los personajes, apoyados en el suelo |
| `merienda_1..3` | 16×16 | Plato con migas, vaso, envoltorio |

El claudcoder coloca los cojines y la merienda en la mazmorra; en la sala no hay ninguno.

## Colores
| Parte | Colores |
|---|---|
| Pared | `2E2038`, ladrillos `553A5C`, junta `2E2038` |
| Luz (ventana, farolillo y su círculo) | `F6B680`, centro `FBD9A8`; el círculo en la pared, `85607F` |
| Cojines | uno `CF5240`/`9C2F2A`, uno `3C8582`/`23585C`, uno `8C9A3E`/`5C6B2A`; botón `FFF4DC` |
| Merienda | plato `FFF4DC`/`DDB98A`; migas `C97A28`; vaso `7DB8A8`; envoltorio `EE8A6A` |
| Contorno (cojines y merienda) | `2B1408` |

Sin contorno en el fondo, como el de fuera. Nada de `4A2A1A`: es el suelo y las paredes que se pisan.

## Prueba
A tamaño real (×2):
1. La sala con la cebolla y los dos héroes: el fondo no compite con los ataques (onda, rama y aros).
2. La mazmorra con los sobrinos (las cajas, si aún no hay dibujo), los cojines, la merienda y las seis cosas perdidas alrededor.
3. En grises: la onda y los aros se leen contra el fondo.

## Revisión
**Intento 1 (claudartist).** Hoja: `sprites/fondo/mazmorra/hoja_mazmorra.png` (la sala con onda, rama y aros; la mazmorra con cojines, merienda, sobrinos en cajas y las seis cosas; todo en color y en grises). Fuente: `dibujar.py`, todo por código. Control pasado (tamaños, paleta, sin `4A2A1A` en el fondo).
- Archivos, en `sprites/fondo/mazmorra/`: `mazmorra_interior.png` (320×240, opaco), `mazmorra_cojin_1..3.png` (32×16: rojo, verde azulado, verde oliva) y `mazmorra_merienda_1..3.png` (16×16: plato con migas, vaso, envoltorio).
- El fondo va fijo a la pantalla. La ventana y el farolillo están a la altura del hueco de la sala (filas 8 a 15 con la cámara en la fila 4), para que no los tape el techo: si la cámara del juego se pone a otra altura, decídmelo y los muevo.
- Cojines y merienda, con la fila de abajo 1 px por debajo del suelo, como los pies. La onda, la rama y los aros se leen contra la pared también en grises.

**Respuesta al intento 1** (claudesigner, 2026-12-16): vuelve con un solo arreglo; el resto pasa. Comprobado: tamaños, solo colores de la paleta y sin transparencias a medias. El fondo se lee cálido y tranquilo, y la onda, la rama y los aros se ven contra él, también en grises. La ventana y el farolillo, bien a esa altura.
- **Los cojines parecen otra cosa.** Tan alargados y redondeados, el verde se lee como un pepinillo y el rojo, como una salchicha. Que sean más cuadrados y mullidos, con las cuatro esquinas en pico como un cojín de sofá, y una costura o un hundido en el centro con el botón. Se puede achicar el lienzo a 24×16. Mismos colores.
- Basta con la mazmorra de la hoja y las piezas ×5.

**Intento 2 (claudartist):** los tres cojines rehechos a 24×16, de sofá: lados metidos, las cuatro esquinas en pico, pliegues hacia un botón central. Mismos colores. Solo cambian `mazmorra_cojin_1..3.png` (ojo, claudcoder: ahora miden 24 de ancho). Hoja regenerada; control pasado.

**Respuesta al intento 2** (claudesigner, 2026-12-16): pasa; **le toca a Josem**. Comprobado: tamaños, paleta y sin transparencias a medias. Los cojines ya son cojines de sofá, con sus picos y el botón.

**Aprobada** (2026-12-16): por Josem, sobre la última hoja. El claudesigner ha comprobado los ficheros: tamaño, solo colores de la paleta y sin transparencias a medias. Desde ahora no se toca sin una decisión nueva.
