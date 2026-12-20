---
sprite: rebe y josem, aspecto nuevo
estado: aprobada
tecnica: fabrica        # P4: los muñecos de Rebe y Josem de la fábrica (character-factory.md §9), llevados a pixel art
tamano: lienzo de 38x36, como el aspecto clásico
intentos: 0             # tope: 5 (personas)
---
Lote 13 de Reyes (fase 4). Idea de Josem (2026-12-16): un segundo aspecto para los héroes, «clásico / nuevo», que se elige en la portada (D29). **El clásico no se toca**: es el que sale por defecto y el único del paquete del 25.

## Para qué sirve
El mismo juego con otra pinta: Rebeca y Josem hechos con la fábrica, como los sobrinos. Saltan, corren y chocan igual; solo cambia el dibujo. Tienen que reconocerse como los mismos héroes del aspecto clásico y no confundirse con los sobrinos.

## Rasgos
1. **Rebeca:** pelo castaño con raya al lado, gafas rectangulares y el pañuelo largo. Abrigo violeta (traje `aventura` de la fábrica).
2. **Josem:** calvo, barba gris, gafas cuadradas negras y cejas pobladas. Lleva el teal de su chaleco, no la túnica verde de la fábrica: es su color en el juego y en el marcador.
3. Las gafas y el pañuelo no se quitan nunca: son lo que los reconoce a este tamaño.
4. Cabeza grande, como los sobrinos, pero tienen que verse más altos que ellos (de pie, 35 px como los clásicos; sentados, por encima de Hugo).

## Animaciones
Las mismas que el aspecto clásico (`mundo/animaciones.cfg`, `[rebe]` y `[josem]`), con los mismos fotogramas y velocidades:

| Rebeca | Josem |
|---|---|
| `quieto` [2,2], `andar` [4,8], `correr` [6,12], `salto` [1], `caida` [1], `segundo_salto` [2,10], `sentado` [2,2], `golpe` [1] | `quieto` [2,2], `andar` [4,8], `correr` [6,12], `salto` [1], `caida` [1], `carga_prep` [1], `carga` [2,15], `choque` [1], `sentado` [2,2], `golpe` [1] |

- Miran a la derecha y el juego los voltea. Mismo ancla y misma línea de pies que el clásico: la caja de choque (12×28) no cambia.
- `segundo_salto` tiene que leerse como un impulso en el aire (de Rebeca), y `carga` como embestida con el hombro (de Josem): es lo que cada uno sabe hacer.
- `sentado`: como en `heroes-sentados.md`, al lado de los sobrinos en la mazmorra.
- **Sin la jarra de cerveza** (condición de P4: lo juegan los sobrinos). Josem va con las manos libres; en `carga`, el puño por delante.

## Colores
Paleta de 32 (D28: el azul es solo de Héctor). Piel de las personas (D21): `FBD9A8`, sombra `F6B680`, luz `FFF4DC`. Contorno `2B1408`.

| Parte | Rebeca | Josem |
|---|---|---|
| Ropa | abrigo, rampa uva: `553A5C`, sombra `2E2038`, luz `85607F` | chaleco o túnica, rampa teal: `3C8582`, sombra `23585C`, luz `7DB8A8`; mangas `16343A` |
| Pelo / barba | `6E4630`, sombra `4A2A1A` | barba `B98A5E`, sombra `94684A` |
| Gafas | `85607F` (violáceas) | `2B1408` |
| Pañuelo | rampa roja: `CF5240`, sombra `9C2F2A`, luz `EE8A6A` | — |
| Pantalón, botas | `4A2A1A`, sombra `2B1408` | igual |

Son de partida: si la fábrica necesita otro tono de la paleta para que algo se lea, avisa y se decide aquí.

## Prueba
**Primero, solo esto** (si no convence, se para aquí y no se gasta más):
1. A tamaño real (×2), sobre el principio del nivel 1: Rebeca y Josem nuevos en `quieto` y `correr`, y a su lado los clásicos en lo mismo.
2. Los dos nuevos de pie junto a Hugo y Héctor en `quieto`, para ver alturas y que no se confunden.
3. En grises: Rebeca y Josem se distinguen.

**Después, si Josem dice que sí:** el resto de animaciones, con una hoja de cada héroe (todas las animaciones ×2) y un GIF de `correr`, `segundo_salto` y `carga`.

**Para la fábrica:** entrega en `sprites/personajes/nuevo/rebe/rebe_<anim>_<n>.png` y `sprites/personajes/nuevo/josem/josem_<anim>_<n>.png` (D29, viabilidad), con los mismos nombres que el clásico, para que el juego solo cambie de carpeta. Tienen que estar todas las animaciones, con el mismo lienzo y la misma línea de pies: si falta una, el juego no ofrece el aspecto. No sobrescribe nada de `personajes/rebe/` ni `personajes/josem/`.

## Revisión

**Intento 1 (fábrica, 2026-12-20).** Las 40 animaciones de una vez, sin la prueba pequeña: 19 PNG en `sprites/personajes/nuevo/rebe/` y 21 en `nuevo/josem/`, sin commit. GIF y hoja ×4 fuera del repo (`D:\data\character-factory\docs\fase3\pruebas\`). La fábrica avisa de tres cosas: el segundo salto de Rebe se lee poco, porque el abrigo le tapa las rodillas; salto y caída se parecen; y en la carga de Josem se ve más la calva que el hombro.

**Respuesta del claudesigner, 2026-12-20:** pasa; **le toca a Josem**. Comprobado:
- Están los mismos ficheros que en el clásico, ni uno más ni uno menos. Miden 38×36, usan la paleta sin el azul de Héctor y no tienen transparencias a medias. Los pies van en la fila de abajo, como en el clásico, y Josem no lleva jarra.
- Hoja ×2, fuera del repo: los clásicos, los nuevos y los nuevos junto a los sobrinos, de pie y sentados, también en grises. Rebeca y Josem se distinguen bien entre sí y de los sobrinos, también en grises.
- **A mirar:** las gafas de Rebeca se leen (una franja violeta), pero las de Josem parecen ojos oscuros. Su barba sale más tostada que gris. Además de las tres cosas que avisa la fábrica.

**Aprobada** (2026-12-20): Josem, en la ventana del claudesigner, las 40 tal como están. Con un matiz para el salto de Rebe: lo retoca el claudartist en `rebe-nuevo-bufanda.md`. Mientras, se montan estas.
