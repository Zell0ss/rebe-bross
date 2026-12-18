---
sprite: sobrinoa y sobrinob
estado: aprobada
tecnica: fabrica        # P4: muñeco KayKit (CC0) llevado a pixel art; entra en el juego solo con el «sí» de Josem
tamano: lienzo de 38x36, como Rebeca y Josem
intentos: 0             # tope: 5 (personas)
---
Lote 6 de Reyes (fase 4), en «Fichas que faltan» de `docs/fase4/PLAN.md`. Los hace la fábrica de personajes (P4) a partir de la prueba que Josem vio en la sesión de la fábrica: cabeza Knight, pelo corto con flequillo, giro de 30°, sin retoque. Esa prueba está fuera del repo (`D:\data\character-factory\spike\cf\output\sobrinos_x2.png`). **Josem aprueba su cara tal como sale, sin retoque** (2026-12-16, en la ventana del claudesigner).

## Para qué sirve
El final del juego (`docs/diseno/cebolla.md`, «El final»): detrás de la puerta de la cebolla, los dos sobrinos están sentados en el suelo de la mazmorra, de lado y un poco de frente, mirando a la izquierda, jugando a la Penny Arcade. Al llegar Rebeca y Josem por la izquierda, levantan la cabeza y hablan sin soltar la consola. Tienen que leerse como dos niños deportistas, distintos entre sí y de los héroes.

## Rasgos
1. Niños, más bajos que Rebeca y Josem, con la cabeza grande de la prueba.
2. Pelo negro corto con flequillo. **A** (11 años), más levantado por arriba; **B** (9 años), más aplastado.
3. Ropa de deporte: camiseta de color liso, pantalón corto y zapatillas blancas. Sin dorsales, ni letras ni escudos.
4. La consola en el regazo, en las manos: un rectángulo pequeño con la pantalla encendida. Este juego en su pantalla no se ve a este tamaño: va en la ficha `consola`, en primer plano.

## Animaciones
Las que piden el final y la intro (`docs/diseno/intro.md`, aprobada por Josem el 2026-12-16).

| Nombre | Fotogramas | Velocidad | Qué se ve |
|---|---|---|---|
| `jugar` | 2 | 3 por segundo | Sentado en el suelo, de lado y un poco de frente (tres cuartos), mirando a la izquierda y hacia abajo, a la consola del regazo. Entre fotogramas se mueven los codos y la pantalla cambia de brillo |
| `hablar` | 2 | 4 por segundo | Igual, pero con la cabeza levantada hacia la izquierda, hacia donde llegan los héroes. Al hablar, la cabeza sube y baja 1 px entre fotogramas: la boca no se lee a este tamaño (Josem, 2026-12-16). La consola sigue en el regazo |
| `quieto` | 2 | 2 por segundo | De pie, como en la prueba. Para la intro: se paran y se giran el uno hacia el otro |
| `andar` | 4 | 8 por segundo | De pie, andando tranquilos. Para la intro |
| `correr` | 6 | 12 por segundo | De pie, como en la prueba. Para la intro: se escapan |

- Sentados (`jugar`, `hablar`) miran a la izquierda y no se voltean nunca, como la cebolla. De pie (`quieto`, `andar`, `correr`) miran a la derecha, como todo, y el juego los voltea.
- Sentados, la fila de abajo del cuerpo va 1 px por debajo del suelo, como los pies de los héroes. Centrados en el lienzo, a lo ancho.
- Si alguna postura no cabe en 38×36, la fábrica avisa y se decide aquí.

## Colores
Piel de las personas (D21): `FBD9A8`, sombra `F6B680`, luz `FFF4DC`. Pelo `4A2A1A`, sombra `2B1408`. Contorno `2B1408`. Zapatillas `FFF4DC`, sombra `DDB98A`.

| Parte | Sobrino A | Sobrino B |
|---|---|---|
| Camiseta | **amarilla**: `FFD27A`, sombra `E8A33D`, luz `FFF4DC`, pliegue `C97A28` | **azul** (D28): `4D7BB5`, sombra `2F4F80`, luz `8AB4E0`, pliegue `1E2F55` |
| Pantalón corto | rampa teal: `23585C`, sombra `16343A`, luz `3C8582` | rampa uva: `553A5C`, sombra `2E2038`, luz `85607F` |
| Consola | cuerpo `85607F`, pantalla `FBD9A8` y `E88A5A` (el cielo del juego) | igual |

Son los colores de la prueba. La camiseta es lo que más pesa: roja y naranja, nada parecidas al morado del abrigo de Rebeca ni al teal de Josem.

## Boceto
La prueba de la fábrica. Las piernas cruzadas no se notan a este tamaño: da igual cómo las ponga. **Cambio del 2026-12-16 (Josem, opción B):** de espaldas, la cabeza tapaba la consola y no se veía la boca; por eso van de tres cuartos, mirando a la izquierda.

## Prueba
A tamaño real (×2):
1. La mazmorra provisional (fondo liso `2E2038` y una franja de suelo): los dos sentados en `jugar`, uno al lado del otro, con Rebeca y Josem llegando por la izquierda.
2. Los dos en `hablar`.
3. Los cuatro de pie, juntos, con los sobrinos en `quieto` de la prueba, para comparar las alturas.
4. En grises: A y B se distinguen.

**Para la fábrica:** entrega en `sprites/personajes/sobrinos/sobrinoa_<anim>_<n>.png` y `sobrinob_<anim>_<n>.png` (D22), con el bloque de `mundo/animaciones.cfg` para pegar. No sobrescribe nada.

**Pendiente:** Rebeca y Josem se sientan con ellos al final. Hace falta una postura sentada para los dos héroes; va en otra ficha, con la mazmorra.

## Revisión
**Intento 1 (fábrica, 2026-12-16).** 32 PNG en `sprites/personajes/sobrinos/`, 16 por sobrino: `quieto` y `correr` de la primera prueba, `andar` nuevo (Walking_A) y `jugar` y `hablar` de la prueba B, con el cabeceo. Láminas fuera del repo: `D:\data\character-factory\spike\entrega_sobrinos_pie_x2.png` y `spike\cf\output\sentados_b_x2.png`. Sin commit. Bloque para `mundo/animaciones.cfg` en el mensaje de la fábrica: `[sobrinoa]` y `[sobrinob]`, `carpeta="personajes/sobrinos"`, con los fotogramas y velocidades de la tabla de arriba.
- **Provisional:** llevan la túnica de KayKit teñida, no la ropa de deporte. Cuando la fábrica la haga, cambian los PNG, no los nombres ni los tamaños.

**Respuesta del claudesigner, 2026-12-16:** pasa; **le toca a Josem**. Comprobado: 32 PNG de 38×36, solo colores de la paleta y sin transparencias a medias. Se reconocen los dos y se distinguen por la camiseta y el pelo; `andar` y `correr` se separan bien.
- **Alturas:** de pie, los héroes miden 35 px, A 32 y B 29: bien. Sentados, los héroes 28, A 28 y B 26: el mayor queda tan alto como los adultos. Como los héroes van con las rodillas recogidas y él no, se nota poco. Lo dejo a Josem.
- Que la ropa sea provisional no impide montarlos: el cambio será solo de PNG.

**Aprobada** (2026-12-16): por Josem, en la ventana del claudesigner, tal como están: con la ropa provisional y el mayor, sentado, tan alto como los adultos. Cuando llegue la ropa de deporte, solo cambian los PNG y se enseñan otra vez a Josem.

**Cambio de colores** (2026-12-16, Josem): el sobrino A es **Hugo**, de camiseta amarilla; el B es **Héctor**, de camiseta azul. La tabla de «Colores» ya los tiene. El azul es una rampa nueva (D28): hasta que el claudcoder la monte en `mundo/paleta.hex`, la prueba de la paleta rechaza esos PNG. **Para la fábrica:** repinta solo las camisetas de los 32 PNG, sin cambiar nombres, tamaños ni posturas; si a la vez llega la ropa de deporte, mejor en una sola entrega. La rampa azul solo va en la camiseta de Héctor: al reducir, la fábrica usa los 32 colores de antes y pone el azul a mano (D28, viabilidad). Después pasa por el claudesigner y por Josem.

**Intento 2 (fábrica, 2026-12-18).** Los 32 PNG repintados en su sitio, sin commit: ropa de deporte (manga corta, pantalón corto y piernas al aire) y las camisetas nuevas. Mismos nombres, tamaños y posturas.

**Respuesta del claudesigner, 2026-12-18:** pasa; **le toca a Josem**. Comprobado: 32 PNG de 38×36, solo colores de la paleta de 36 y sin transparencias a medias. Comparados con los aprobados, solo cambia la ropa: camiseta, pantalón y la piel de brazos y piernas que ahora se ve. Hugo lleva la camiseta `FFD27A` con pliegue `C97A28` y el pantalón teal. Héctor lleva la rampa azul de D28 y el pantalón uva. Hoja ×2 (fuera del repo): los de antes, los nuevos sentados y hablando, y los cuatro de pie, también en grises.
- **A mirar:** el amarillo de Hugo es casi tan claro como su piel. En la hoja se lee porque el contorno separa los brazos, pero en grises su camiseta y sus brazos quedan parecidos.

**Aprobada, intento 2** (2026-12-18): Josem, en la ventana del claudesigner, tal como están: Hugo de amarillo, Héctor de azul y los dos con ropa de deporte. Ya no son provisionales.
