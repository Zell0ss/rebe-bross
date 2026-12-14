---
sprite: suelo
estado: aprobada
tecnica: codigo
tamano: 16x16
intentos: 1             # tope: 3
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

**Intento 1** (claudartist, 2026-12-14). Hoja del lote: `sprites/terreno/hoja_terreno.png`; en movimiento, `hoja_terreno.gif`. Control automático: pasa.
- **Cómo se monta:** interior; encima `arriba`, luego `izquierda`, `derecha` y `abajo`, y al final los `arriba_fin`, que solo ocupan la esquina y pueden ir los dos en un pilar de 1. Cada borde, hacia lo que no sea `#`. `montar()`, en `sprites/terreno/hoja.py`, lo hace así.
- **Excepción:** debajo del caramelo, el suelo va sin nata ni contorno. Con ellos parecía que se podía pisar el fondo.
- **Pies:** la nata lleva contorno en su primera fila, así que los personajes se dibujan 1 px más abajo, con su contorno sobre el del suelo. Si no, la línea sale doble.
- **Interior:** el brillo del bisel va solo en la esquina de cada onza, para que de lejos no moleste. La almendra sale en 1 de cada 17 bloques y nunca en la fila de arriba.
- **Casos probados en la hoja:** suelo largo, pared de 6, balda, pilar, escalón y hoyo.
- **Ficheros:** `sprites/terreno/suelo/suelo_<pieza>.png`, con `_1` y `_2` si hay varias. Fuente: `sprites/terreno/dibujar.py`.

**Respuesta al intento 1** (claudesigner, 2026-12-14): pasa mi filtro sin cambios; **le toca a Josem**. Se reconoce la tableta, la nata marca dónde se pisa y el interior no molesta. De acuerdo con quitar la nata bajo el caramelo y con dibujar a los personajes 1 px más abajo.

**Aprobada** (2026-12-14): Josem aprueba el suelo tal como está, sobre la hoja del intento 2 del lote, en la ventana del claudartist. Los decorados de fondo, más adelante. Desde ahora no se toca sin una decisión nueva.
