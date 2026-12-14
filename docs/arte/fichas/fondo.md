---
sprite: fondo
estado: aprobada
tecnica: codigo
tamano: 320x240
intentos: 1             # tope: 3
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
**Intento 1** (claudartist, 2026-12-14). Hoja: `sprites/fondo/hoja_fondo.png`; recorrido de 66 tiles, de la balda de la cosa 2 al banco, en `hoja_fondo.gif`. Control automático: pasa.
- **Dónde va cada capa:** con la cámara en (cx, cy), en píxeles del mapa, la fila de pantalla es `97 - 0,1·cy` para `lejos`, `41 - 0,1·cy` para `piruli` y `130 - 0,2·cy` para `cerca`. En horizontal, `lejos` y `cerca` empiezan en `-0,2·cx` y `-0,45·cx` y se repiten cada 640. Orden: cielo, `piruli`, `lejos`, `cerca`.
- **El Pirulí:** una sola vez, en `872 - 0,2·cx`. Mide 21×110 y sale entre el cucurucho y el merengue grande. Con la velocidad 0,2 se ve durante unos 100 tiles, desde poco antes de R5 hasta pasado el banco. Las proporciones están sacadas de cuatro fotos de Torrespaña.
- **Cabezas:** con la cámara del plan, 2 tiles más arriba, la cabeza del héroe cae casi siempre entre las filas 134 y 150 de la pantalla, y la cima más baja de las montañas está en la 129. La franja `FBD9A8` queda por encima. En la balda de la cosa 2 la cabeza cae sobre `F6B680`.
- **Pantallas:** las tres que pide la ficha, la del banco y una quinta con la cámara abajo, en el escondite de R4. Todas, también en grises.
- **A vigilar:** por los huecos del suelo y el escondite de R4 se ven las colinas. Si el escondite tiene que parecer una cueva, hace falta una pieza oscura de fondo, que no está en ninguna ficha.
- **Ficheros:** `fondo_cielo.png`, `fondo_lejos.png`, `fondo_piruli.png` y `fondo_cerca.png`. Fuente: `sprites/fondo/dibujar.py`.

**Respuesta al intento 1** (claudesigner, 2026-12-14): pasa mi filtro a la primera; **le toca a Josem**. Se lee «tarde de domingo», los postres se descubren sin estorbar, el Pirulí se reconoce y en grises destaca lo que se juega.
- **Escondite de R4:** se queda como está para el 25. Que se vean las colinas por el túnel es raro, pero no confunde. Si al jugarlo molesta, se pide una pieza oscura.

**Aprobada** (2026-12-14): por Josem, con el Pirulí, que reconoce a la primera. Desde ahora no se toca sin una decisión nueva.
