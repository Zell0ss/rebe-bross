---
sprite: rebe, aspecto nuevo: la bufanda en el aire
estado: lista
tecnica: retoque a mano sobre los PNG de la fábrica (heroes-nuevo.md), en capa aparte (D9)
tamano: lienzo de 38x36, sin cambiar
intentos: 0             # tope: 3 (retoque)
---
Retoque de `heroes-nuevo.md`, pedido por Josem al aprobarla (2026-12-20). En el aire, el segundo salto de Rebe nueva se lee poco, porque el abrigo le tapa las rodillas, y el salto y la caída se parecen. La bufanda puede arreglar las dos cosas.

## Qué cambia
Solo la punta de atrás de la bufanda, en los fotogramas del aire de `sprites/personajes/nuevo/rebe/`:

| Fotograma | La punta de atrás |
|---|---|
| `rebe_caida_1` | **Flota hacia arriba**, por detrás de la cabeza: cae ella y la bufanda se queda arriba. Es lo que pide Josem |
| `rebe_salto_1` | Cuelga hacia abajo y hacia atrás, por detrás de la espalda. Así no se confunde con la caída |
| `rebe_segundo_salto_1` y `_2` | Sale hacia atrás, casi horizontal, y ondea entre los dos fotogramas: es el impulso |

- **Siempre atada al cuello:** sale del nudo que ya tiene, y no se separa del cuerpo.
- Rebe mira a la derecha, así que «atrás» es la izquierda del lienzo. Tiene que caber en 38×36, sin tocar el borde. Que no tape la cara ni las gafas.
- La punta de delante y el resto del dibujo no se tocan. Los fotogramas de suelo tampoco.
- Ancho, de 2 a 3 px, como la bufanda que ya tiene.

## Colores
Los de la bufanda de la fábrica, la rampa roja: `CF5240`, sombra `9C2F2A`, luz `EE8A6A`, y el contorno `2B1408`. Paleta de 32, sin el azul.

## Prueba
A tamaño real (×2), sobre el principio del nivel 1:
1. Los cuatro fotogramas, antes y después, uno al lado del otro.
2. Rebe nueva saltando un hueco: salto, segundo salto y caída en fila, para ver que se distinguen.
3. Un GIF de salto → segundo salto → caída, a la velocidad del juego.

Entrega: los mismos cuatro PNG, en su sitio y con el mismo nombre. La capa del retoque, aparte (D9), para que no se pierda si la fábrica vuelve a generar.

## Revisión
