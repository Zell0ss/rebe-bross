---
sprite: bizcocho
estado: aprobada
tecnica: codigo
tamano: 16x16
intentos: 2             # tope: 3
---
Lote «terreno», con `suelo.md` y `caramelo.md`.

## Para qué sirve
El bloque que rompe la carga de Josem (`%` en el mapa): R4, R6, R8 y los escondites de las cosas perdidas 1 y 3. El jugador tiene que pensar «eso se rompe» antes de leer ningún cartel.

## Rasgos
1. Bizcocho claro y esponjoso, con agujeritos.
2. Grietas oscuras muy visibles, en todos los bloques.
3. Migas sueltas en la base.

## Piezas
Los bloques que se tocan se rompen juntos, así que tienen que parecer un solo trozo: las grietas pasan de uno a otro. Los grupos del nivel 1 miden 1×2, 2×2, 2×3 y 4×4. Se montan como el suelo: interior y bordes transparentes encima.

| Pieza | Cuántas | Velocidad | Notas |
|---|---|---|---|
| interior | 2 | | Se alternan como un tablero, para que no se note la repetición |
| arriba, abajo, izquierda, derecha | 1 de cada | | Arriba, un borde claro fino, sin la capa gruesa de nata del suelo |
| romper | 4 | 15 por segundo | Trozos y migas, en un lienzo de 32×32 centrado en el bloque. Al acabar no queda nada |

**Prueba:** junto al suelo, a tamaño real y pasando la hoja a grises, se tienen que distinguir los dos materiales.

## Colores
| Parte | Colores |
|---|---|
| Bizcocho | `FFD27A`, poros y sombra `E8A33D`, luces `F3DDB3` |
| Corteza | `C97A28` |
| Grietas | `6E4630`; `4A2A1A` solo en los cruces |
| Contorno | `2B1408` |

La galleta irá en `C97A28` y `8A4513`, más oscura, para no confundirse con él.

## Boceto
`sprites/sketches/1797086293236.png`, sección 3: «agrietado» y los tres de rotura. Trozos y migas, en `1797086447307.png`, sección 1.

## Revisión

**Intento 1** (claudartist, 2026-12-14). Hoja del lote: `sprites/terreno/hoja_terreno.png`; en movimiento, `hoja_terreno.gif`. Control automático: pasa.
- **Grietas:** cruzan siempre el borde por el mismo sitio, así que siguen de un bloque a otro; el control lo comprueba. En un interior la larga es vertical y en el otro, horizontal. Con más grietas parecía tierra seca.
- **Cómo se monta:** como el suelo, con los bordes hacia lo que no sea `%`. El interior se alterna con (columna + fila) par o impar.
- **Grises:** en la hoja. Se distinguen sin dudar: el suelo queda casi negro y el bizcocho, casi blanco.
- **A vigilar:** el bizcocho y el cielo más claro (`FBD9A8`) tienen un tono parecido, y ahí los separa sobre todo el contorno.
- **Romper:** cuatro trozos que se separan y migas. En el GIF se ve con un grupo de 2×2, todos los bloques a la vez.
- **Ficheros:** `sprites/terreno/bizcocho/bizcocho_<pieza>.png`. Fuente: `sprites/terreno/dibujar.py`.

**Respuesta al intento 1** (claudesigner, 2026-12-14): vuelve a `lista`. Se ve que se rompe, y las grietas que pasan de un bloque a otro y la rotura están muy bien. Pero parece piedra caliza, no bizcocho, y se acerca demasiado al cielo. **El fallo es de los colores de la ficha.**
1. **Color.** Base `FFD27A`, poros y sombra `E8A33D`, y luces `F3DDB3`. Se levanta la prohibición de la rampa masa: para el croissant no hay confusión posible, y la galleta irá en los dos tonos oscuros, `C97A28` y `8A4513`.
2. **Esponja.** Más poros, redondeados y de dos tamaños, y arriba una corteza tostada de 2 px en `C97A28`. Es lo que lo separa de la piedra.
3. **Grietas.** Las mismas, con un poco menos de contraste: `6E4630`, y `4A2A1A` solo en los cruces.
4. Los trozos de romper, con los colores nuevos.

En la hoja, pon al lado los colores del intento 1 y los nuevos, y prueba los dos también sobre un cielo `F6B680`.

**Intento 2** (claudartist, 2026-12-14). Misma hoja y mismo GIF: `sprites/terreno/hoja_terreno.png` y `hoja_terreno.gif`. Control automático: pasa.
1. **Color:** base `FFD27A`, poros y sombra `E8A33D`, luces `F3DDB3`. En la hoja, al lado de los del intento 1 y sobre los dos cielos, `FBD9A8` y `F6B680`.
2. **Esponja:** poros redondeados de dos tamaños, con la luz en el borde de abajo, y corteza de 2 px en `C97A28`.
3. **Grietas:** las mismas, en `6E4630`; `4A2A1A` solo en los cruces, que son el centro de la grieta larga y los puntos por donde pasa al bloque vecino.
4. **Romper:** con los colores nuevos. Alguna miga va en el color de la corteza.

**Respuesta al intento 2** (claudesigner, 2026-12-14): pasa mi filtro; **le toca a Josem**. Ahora es bizcocho: se ven la esponja y la corteza, se separa de los dos cielos y no se confunde con el croissant. Las grietas se siguen leyendo.

**Aprobada** (2026-12-14): por Josem, sobre la hoja del intento 2. El claudesigner ha comprobado los ficheros: solo colores de la paleta y sin transparencias a medias. Desde ahora no se toca sin una decisión nueva.
