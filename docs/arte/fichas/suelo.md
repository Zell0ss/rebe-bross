---
sprite: suelo
estado: lista
tecnica: codigo
tamano: 16x16
intentos: 0             # tope: 3
---
Lote «terreno», con `bizcocho.md` y `caramelo.md`. Se adelanta al nivel con cajas porque estas tres cosas ya las ha jugado Josem en el gimnasio y salen en todos los retos.

## Para qué sirve
Todo lo macizo del Mundo Dulce: suelo, paredes, baldas y techos (`#` en el mapa). El jugador tiene que ver de un vistazo dónde se pisa y qué no se puede romper.

**Los tres materiales se leen por color:** lo oscuro aguanta (chocolate), lo claro y agrietado se rompe (bizcocho), lo rojo quema (caramelo). La galleta y la tarta, que se mueven, irán en tostado más adelante.

## Rasgos
1. Tableta de chocolate: onzas de 8×8 con un bisel sencillo.
2. Capa de nata encima de todo lo que se pisa, de 4 a 5 px, con alguna gota que cae.
3. Interior tranquilo: de lejos es una masa oscura, no una rejilla que moleste.

Son onzas alineadas, como una tableta; no filas de ladrillos alternos.

## Piezas
Sin animación. El juego pinta el interior y encima los bordes que den al aire, así que los bordes llevan fondo transparente y se tienen que poder superponer.

| Pieza | Cuántas | Notas |
|---|---|---|
| interior | 2 | La segunda, con un detalle discreto: una almendra o una onza mordida. Saldrá poco |
| arriba | 2 | La nata. Encaja consigo misma y con la otra |
| arriba_fin | 2 | Izquierda y derecha: la nata redondeada donde acaba la balda |
| abajo, izquierda, derecha | 1 de cada | Contorno y sombra |

**Casos que hay que probar:** un suelo largo, una pared de 6, una balda de 1 de alto, un pilar de 1 de ancho, un escalón y un hoyo.

## Colores
| Parte | Colores |
|---|---|
| Chocolate | `4A2A1A` de base, `6E4630` para el brillo del bisel, `2B1408` para la junta |
| Almendra | `94684A` `B98A5E` |
| Nata | `FFF4DC` `F3DDB3`, sombra `DDB98A` |
| Contorno | `2B1408` |

## Boceto
`sprites/sketches/1797086293236.png`, sección 1: «ladrillo chocolate» y «bloque imperforable». La nata, como la de «bizcocho / merengue» de la sección 3. Los bloques con interrogación y los tubos de esa hoja no se usan.

## Revisión
_(vacío)_
