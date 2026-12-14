---
sprite: fondo
estado: lista
tecnica: codigo
tamano: 320x240
intentos: 0             # tope: 3
---
Se adelanta al nivel con cajas porque no depende de él.

## Para qué sirve
El fondo del nivel 1, detrás de todo. Da profundidad, dice «Mundo Dulce, tarde de domingo» y nunca compite con lo que se juega. No sale en ningún reto: si el jugador lo mira en vez de mirar el suelo, está mal.

## Rasgos
1. Cielo de atardecer en franjas planas, más claro hacia el horizonte.
2. Montañas lejanas con forma de postre: flanes, merengues y algún cucurucho del revés.
3. Colinas oliva más cerca, con unos pocos árboles de piruleta.

De lejos son montañas y colinas; los postres se descubren al fijarse.

## Capas
| Capa | Tamaño | Se mueve respecto al nivel | Notas |
|---|---|---|---|
| cielo | 320×240 | Nada | Opaca. Tres o cuatro franjas, un sol bajo y dos o tres nubes de algodón |
| lejos | 640×120 | 0,2 en horizontal y 0,1 en vertical | Montañas. Transparente por encima |
| piruli | lo que pida, hasta 110 de alto | Igual que `lejos` | Pieza aparte, transparente. Ver «El Pirulí» |
| cerca | 640×110 | 0,45 en horizontal y 0,2 en vertical | Colinas. Transparente por encima |

- Las capas `lejos` y `cerca` encajan consigo mismas a los lados. Por debajo, el juego sigue con su color de base hasta el final de la pantalla.
- El nivel tiene 24 filas y la pantalla 15, así que la cámara también sube: hay que ver cómo quedan las capas abajo, a media altura y arriba del todo.
- Las velocidades son de partida y se ajustan en el juego.

## Colores
| Capa | Colores |
|---|---|
| Cielo | `E88A5A` arriba, `F6B680` en medio y `FBD9A8` solo junto al horizonte |
| Sol y nubes | `FBD9A8` `F3DDB3` |
| Lejos | `85607F`, con `B893A4` para la luz |
| Pirulí | Los mismos que Lejos |
| Cerca | `5C6B2A`, con `8C9A3E` para la luz |

**No se usan:** `C8604A`, que se acerca al caramelo; `FFF4DC`, que es la nata del suelo; ni los tonos claros de masa y rojo. Sin contorno y con dos tonos por capa como mucho, más lo que pida el cielo. Sin tramado ni degradados.

**Ojo:** `FBD9A8` es también la piel. La altura normal de las cabezas tiene que caer sobre las colinas o las montañas, no sobre esa franja.

## Pruebas para la hoja
1. Tres pantallas de 320×240 a tamaño real, con el terreno, los dos héroes y el croissant: R4, el río de R5 y la balda de la cosa 2 con la cámara arriba.
2. Las mismas en grises: héroes, croissant, bizcocho y caramelo tienen que destacar sobre el fondo.
3. Un GIF recorriendo unos 60 tiles, para ver el movimiento de las capas y que no se note la repetición.

## Boceto
La escena A de `docs/paletas/comparativa.png`, la que eligió Josem: cielo en franjas, montañas uva y colinas oliva. De ahí salen la composición y los colores; las formas de postre son nuevas.

## El Pirulí
Guiño elegido por Josem el 2026-12-14: la silueta de Torrespaña, la torre de Madrid que todos llaman «el Pirulí». En un mundo de dulces se esconde sola.

- **Silueta:** fuste largo y fino; arriba, un cuerpo ancho de varios pisos redondos apilados; y encima, una antena delgada que se estrecha a tramos. Compárala con fotos de la torre: tiene que reconocerla alguien de Madrid, y no parecer un árbol de piruleta ni otra torre.
- **Dónde:** asoma entre dos montañas, que le tapan la base. Detrás de las colinas, sin que nada de lo que se pisa la imite.
- **Una sola vez en el nivel.** Por eso es una pieza aparte y no va dentro de `lejos`, que se repite. La idea es que se vea hacia el banco, a mitad del nivel; el sitio exacto se ajusta en el juego.
- **Real, no disfrazada:** sin cara, sin colores de caramelo y sin texto ni logotipos.
- **Prueba:** en la hoja, una pantalla más, la del banco, con el Pirulí detrás; y su silueta sola en negro, a tamaño real.

## Revisión
_(vacío)_
