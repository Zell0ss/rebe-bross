---
sprite: bizcocho
estado: lista
tecnica: codigo
tamano: 16x16
intentos: 0             # tope: 3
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
| Bizcocho | `F3DDB3` `DDB98A`, sombra `B98A5E` |
| Grietas | `6E4630` `4A2A1A` |
| Contorno | `2B1408` |

Sin rampa masa: es la del croissant y, más adelante, la de la galleta.

## Boceto
`sprites/sketches/1797086293236.png`, sección 3: «agrietado» y los tres de rotura. Trozos y migas, en `1797086447307.png`, sección 1.

## Revisión
_(vacío)_
