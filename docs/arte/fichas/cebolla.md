---
sprite: cebolla1, cebolla2, cebolla3 y cebolla_rinde; y los peligros onda, rama y aro
estado: aprobada
tecnica: mixta          # cuerpo en Blender, cara por código encima, como Brote
tamano: lienzo de 64x72
intentos: 2             # tope: 3
---
Lote 1 de Reyes (fase 4, H4). La primera porque es lo más caro. Se dibuja desde ya, aunque la pelea aún se juegue con cajas: la forma, las medidas y los ataques están cerrados (`docs/diseno/cebolla.md`, con su viabilidad).

## Para qué sirve
La jefa del juego, en la sala del nivel 3. Al entrar tiene que imponer un poco. A cada capa arrancada se la ve más agotada, y al final da pena. Es la víctima: los sobrinos no la dejan dormir.

## Rasgos
1. Cebolla gorda y redonda, con la punta arriba y dos o tres brotes verdes torcidos, como un pelo despeinado.
2. Piernas cortas, brazos cortos y una cara grande en el centro del cuerpo.
3. **Cansancio creciente:** cada capa enseña la anterior más pequeña, más pálida y con más sueño.
4. Ninguna cara malvada: enfadada al principio, nunca cruel.

**Nada de lágrimas** ni de nada que recuerde a la cebolla de *Cuphead*. De la hoja de bocetos se usa solo la forma.

## Las capas
| Sprite | Caja que ocupa | Color de la piel | Cara |
|---|---|---|---|
| `cebolla1` | 48×56 | Dorada, la piel seca de fuera | Ceño fruncido. Al bostezar, se tapa la boca |
| `cebolla2` | 48×52 | Crema, con vetas finas | Ojeras. Se apoya en la rama al esperar |
| `cebolla3` | 48×48 | Blanca y violácea, como el interior de una cebolla morada | Párpados caídos. Entre ataques, cabecea |
| `cebolla_rinde` | 48×44 | La de la capa 3 | Sentada, rendida, con los ojos medio cerrados |

**El cuerpo es el mismo en las tres:** se escala y cambian la piel, la cara y los brotes. Es lo que abarata el lote.

## Animaciones
Cada capa tiene las de sus ataques. Los nombres siguen D22: `cebolla2_aviso_rama_1.png`.

| Animación | Fotogramas | Qué se ve | Capas |
|---|---|---|---|
| `quieto` | 2, a 2 por segundo | Respira. Es también `ESPERA` y `HERIDA` sin su fotograma | 1, 2 y 3 |
| `hablar` | 2, a 6 por segundo | Boca abierta y cerrada | 1 y rinde |
| `aviso_onda` | 1 | Los dos pies en alto, a punto de pisar | 1, 2 y 3 |
| `ataque_onda` | 1 | Pisotón, aplastada un poco | 1, 2 y 3 |
| `aviso_rama` | 1 | Echa atrás la rama, que sale de su espalda | 2 y 3 |
| `ataque_rama` | 1 | Brazos adelante: la rama ya se ha ido | 2 y 3 |
| `aviso_aros` | 1 | Coge aire: mofletes hinchados | 3 |
| `ataque_aros` | 1 | Sopla | 3 |
| `bostezo` | 2, a 3 por segundo | Boca muy abierta y ojos cerrados. En el segundo, la boca a medio cerrar, que es el aviso del final | 1, 2 y 3 |
| `herida` | 1 | Sorprendida, de lado, al perder la capa | 1, 2 y 3 |

Mira a la izquierda, hacia la puerta por la que entran los héroes. **Excepción a la regla de mirar a la derecha:** no se voltea nunca.

Los avisos se tienen que distinguir de un vistazo y en grises: es lo que dice al jugador qué viene.

## Los peligros
| Sprite | Lienzo | Fotogramas | Qué es |
|---|---|---|---|
| `onda` | 32×16 | 2, a 10 por segundo | Una ola de tierra y polvo crema que corre por el suelo. Ocupa 1 de alto |
| `rama` | 16×56 | 2, a 8 por segundo | Una cebolleta gigante de pie, que barre el suelo. La caja mide 1×3,5 tiles |
| `aro` | 16×16 | 4, a 12 por segundo | Un aro de cebolla rebozado, dorado, que gira |
| `capa` | 48×24 | 1 | La piel arrancada, que sale volando al arrancarla |

## Colores
| Parte | Colores |
|---|---|
| Capa 1 | `E8A33D`, sombra `C97A28`, vetas `8A4513`, luz `FFD27A` |
| Capa 2 | `F3DDB3`, sombra `DDB98A`, vetas `B98A5E` |
| Capa 3 | `FFF4DC`, sombra `B893A4`, vetas `85607F` |
| Brotes y rama | `8C9A3E`, luz `BFC668`, sombra `5C6B2A` |
| Ojos y boca | `2B1408`, con un punto de `FFF4DC` en el ojo |
| Ojeras | `85607F` |
| Onda | `F3DDB3` y `DDB98A` |
| Aro | `E8A33D`, rebozado `FFD27A` |
| Contorno | `2B1408` |

## Boceto
`sprites/sketches/1797073220085.png`, sección 5, «cebolla malvada»: la forma, las piernas y los brotes. La cara malvada, no. El aviso de la rama sale de «ataque 1»; el gas y el llanto no se usan.

## Prueba
1. **La sala** a tamaño real (×2), de 320×240: suelo de chocolate, Rebeca y Josem, y la cebolla de cada capa en su sitio, pegada a la pared derecha.
2. **Los avisos** de la capa 3, uno al lado de otro, en color y en grises.
3. **Una tira de cansancio:** `quieto` de las tres capas y la rendida, juntas.
4. Los peligros en movimiento, en un GIF.

## Revisión
**Intento 1 (claudartist).** Hoja: `sprites/enemigos/cebolla/hoja_cebolla.png` (sala ×2 con las tres capas, la rendida y la herida; avisos de la capa 3 en color y en grises; tira de cansancio; peligros; peligros ante Rebeca). GIF de los peligros: `peligros.gif`. Fuentes: `modelo.py` (Blender), `poses.py`, `dibujar.py` (cara por código), `peligros.py`, `hoja.py`. Control pasado (tamaño, paleta, pies en la fila 70).
- Archivos: `cebolla{1,2,3}_<anim>_<n>.png`, `cebolla_rinde_hablar_1/2.png`, `onda_1/2.png`, `rama_1/2.png`, `aro_1..4.png`, `capa.png`.
- La rendida solo tiene `hablar` (2 fotogramas), no `quieto`: el coder debe usar `hablar` también en reposo.
- La cebolla mira a la IZQUIERDA y no se voltea. El control de la línea del suelo no se aplica a `aviso_onda` (pies levantados a propósito) ni a `herida`.
- Avisos: onda = patas arriba; rama = tallo verde detrás del cuerpo; aros = mofletes inflados. Distintos también en grises.
- Dudas para el diseñador: las caras son pequeñas a tamaño real (ojeras y cejas de la capa 3 son lo más justo); el bostezo de la capa 1 tapa la boca con la mano.

**Respuesta al intento 1** (claudesigner, 2026-12-15): vuelve a `lista`. La capa 1 está muy bien, los tres avisos se distinguen también en grises y la tira de cansancio se entiende. Me valen las caras pequeñas de las capas 2 y 3, porque los ojos entornados ya dicen «sueño», y que la rendida use `hablar` también en reposo. Tres retoques:
1. **La capa 2 y la 3 se confunden** a tamaño real: las dos se ven blancas. **Es cosa de mi ficha.** Capa 2 más tostada: `DDB98A`, sombra `B98A5E` y luz `F3DDB3`. La 3 se queda como está.
2. **La onda no se ve:** es crema sobre la nata del suelo. Que sea de tierra de chocolate, `94684A` con sombra `6E4630`, con la cresta en `FFF4DC` y el contorno. Tiene que leerse como peligro sobre el suelo de la sala.
3. **La capa que sale volando parece un gusano.** Tiene que leerse como una piel de cebolla: media luna curva y fina, con la cara de dentro más clara (`FFD27A`) que la de fuera (`E8A33D`) y sin bultos en el borde. Si se puede, una para cada capa con su color; si no, una sola.

En la hoja, monta la sala sobre el fondo del nivel 1 y no sobre un color liso: es lo que habrá detrás en el juego.

**Intento 2 (claudartist).** Hoja nueva en `sprites/enemigos/cebolla/hoja_cebolla.png`, ahora con la sala sobre el fondo del nivel 1.
1. **Capa 2** más tostada: `B98A5E` / `DDB98A` / `F3DDB3`, con las vetas en `8A4513`. A tamaño real ya no se confunde con la 3 (tira de cansancio y sala).
2. **Onda** de tierra de chocolate: `94684A`, sombra `6E4630`, motas de `FFF4DC` en la cresta y contorno. Se lee sobre el suelo de la sala.
3. **Piel volando:** media luna curva y fina, sin bultos, con la cara de dentro más clara. Una por capa: `capa.png` (capa 1, `E8A33D`/`FFD27A`), `capa2.png` y `capa3.png`. La de la capa 3 es blanca con sombra `B893A4`; se ve menos sobre el cielo claro, pero la sombra y el contorno la sostienen.
- El coder puede usar `capa.png`, `capa2.png` y `capa3.png` según la capa que se arranque.

**Respuesta al intento 2** (claudesigner, 2026-12-15): pasa mi filtro; **le toca a Josem**. Las tres capas se distinguen, la onda se ve sobre el suelo y las pieles son pieles. Una duda que dejo a Josem: la onda quieta, marrón y con motas claras, podría parecer otra cosa a un niño. En movimiento se lee como una ola de tierra.

**Aprobada** (2026-12-15): por Josem, sobre la hoja del intento 2, **salvo la onda**. El claudesigner ha comprobado los 42 ficheros: tamaño, solo colores de la paleta y sin transparencias a medias.

**La onda, retoque pedido por Josem:** más baja y alargada, como una ola de tierra que corre, no un montón. Mismo lienzo de 32×16 y mismos colores; que no pase de 1 tile de alto. Solo se rehacen `onda_1` y `onda_2`; el resto ya no se toca. El claudartist la enseña sola, en movimiento y sobre el suelo de la sala, y la aprueba Josem.

**Para el claudcoder:** monta ya todo lo demás. La onda de ahora vale hasta que llegue la nueva: tiene el mismo nombre y el mismo lienzo.

**La onda, retoque (claudartist):** rehechas solo `onda_1` y `onda_2` (mismo lienzo 32×16 y mismos colores): una ola de tierra baja y larga, cresta de 12 px a la izquierda que baja hasta 2 px en la cola, sin terrones sueltos; el lomo ondula de un fotograma a otro. Hoja: `sprites/enemigos/cebolla/hoja_onda.png` (sola ×8, sobre el suelo de la sala en color y en grises) y `onda.gif` en movimiento. Control pasado. La ficha sigue `aprobada`: queda que Josem apruebe la onda nueva.

**La onda nueva, aprobada** (2026-12-15) por Josem. Con esto la cebolla queda aprobada entera: el claudcoder ya tiene la onda definitiva en `onda_1` y `onda_2`, con el mismo nombre y el mismo lienzo.
