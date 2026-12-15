---
sprite: donut
estado: lista
tecnica: blender
tamano: 24x24
intentos: 0             # tope: 3
---
Lote 2 de Reyes (fase 4, H4).

## Para qué sirve
El enemigo nuevo del nivel 2, en R11, R12, R14 y R15. Hace daño de lado y se pisa para rebotar: unas veces es un peligro y otras, un escalón en el aire. Tiene que verse simpático y pisable, no una trampa. En R14 vienen tres en columna, y hay que leerlos como un muro que se mueve.

## Rasgos
1. Donut gordo con un agujero claro en el centro.
2. Glaseado de fresa por arriba, con gotas que caen por el borde y virutas de colores.
3. Dos alas pequeñas de nata, que baten.
4. Ojos encima del agujero, alegres.

**Sin rosa:** la paleta no lo tiene, así que la fresa va en la rampa roja. Decisión del claudesigner sobre el pendiente de `decisiones.md`.

## Animaciones
| Nombre | Fotogramas | Velocidad | Qué se ve |
|---|---|---|---|
| `volar` | 4 | 10 por segundo | Las alas suben y bajan; el cuerpo, 1 px arriba y abajo |
| `pisado` | 1 | | Aplastado hacia abajo, con los ojos cerrados de golpe. Dura lo que el hundimiento |

- La caja de choque mide 1 tile (16×16); el dibujo, sin las alas, unos 16×14, y con ellas, unos 24 de ancho.
- Mira a la derecha. Como su caja no tiene suelo, va centrado en el lienzo, sin línea de pies.

## Colores
| Parte | Colores |
|---|---|
| Masa | `E8A33D`, sombra `C97A28`, luz `FFD27A` |
| Glaseado | `EE8A6A`, sombra `CF5240`, brillo `FFF4DC` |
| Virutas | `7DB8A8`, `FFF4DC`, `BFC668` |
| Alas | `FFF4DC`, sombra `DDB98A` |
| Ojos | `2B1408`, con un punto de `FFF4DC` |
| Contorno | `2B1408` |

## Boceto
`sprites/sketches/1797073220085.png`, sección 3, «donut alado»: la forma y las alas, con el glaseado en rojo y no en rosa.

## Prueba
A tamaño real (×2), con el terreno y el fondo aprobados:
1. R12 (columnas 131 a 145 de `niveles/N2.txt`): los dos donuts sobre el caramelo, con Rebeca rebotando en uno.
2. La columna de tres de R14, contra el fondo, en color y en grises.
3. Un donut junto al caramelo y otro junto al croissant: no se tiene que confundir con ninguno de los dos.

## Revisión
_(vacío)_
