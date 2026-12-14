---
sprite: josem
estado: aprobada
tecnica: codigo
tamano: 24x32
intentos: 4             # tope: 5
---
Va en el mismo lote que Rebeca, el primero de todos: marcan la escala del resto.

## Para qué sirve
Héroe jugable, en todos los retos. Lo suyo es la carga: R4, R6, R7 y R8. El jugador tiene que distinguirlo de Rebeca de un vistazo y ver, sin leer nada, que embiste con el hombro.

## Rasgos
1. Calva, con un brillo arriba a la izquierda.
2. Gafas oscuras.
3. Barba gris.
4. Chaleco teal sobre mangas oscuras.

La camiseta beige y las botas marrones acompañan, pero se sacrifican si no caben.

## Animaciones
Velocidades de partida: se ajustan al verlas en el juego.

| Nombre | Fotogramas | Velocidad | Notas |
|---|---|---|---|
| quieto | 2 | 2 por segundo | Respira: sube y baja 1 px |
| correr | 6 | 12 por segundo | El mismo ciclo de piernas que Rebeca |
| salto | 1 | | Subiendo |
| caida | 1 | | Bajando |
| carga | 1 + 2 | 2 pasos de 1/60 s el primero; después, 4 pasos cada uno | Ver abajo. Dura 13 pasos en total |
| choque | 1 | unos 6 pasos | Solo si la carga se para contra algo |
| golpe | 1 | | Al recibir daño y hundido en el caramelo |

**La carga**
- **Preparación:** agachado y con los puños cerrados. Se ve un instante; el juego ya lo está moviendo.
- **Embestida A y B:** la misma postura con las piernas cambiadas. Los bocetos repiten la misma pierna, y no importa: las piernas se dibujan por código, como las de Rebeca.
- **Corrección a los bocetos:** en los dos parece que corre. El hombro de delante va **por delante de la cara**, con la cabeza baja detrás de él y el brazo doblado contra el pecho. La calva y las gafas se siguen viendo.
- **Prueba:** puestas al lado, la silueta en negro de la carga no se puede confundir con la de correr.

**Medidas:** el cuerpo ocupa 24×32. El lienzo puede ser mayor, como el de Rebeca (38×36), con los pies en la misma línea y el cuerpo centrado igual en todos los fotogramas. La caja de choque mide 12×28 y no cambia.

## Colores
| Parte | Colores |
|---|---|
| Piel | `FBD9A8` `F6B680`, brillo `FFF4DC`; la misma que Rebeca (D21) |
| Chaleco | `7DB8A8` `3C8582` `23585C` |
| Mangas y capucha | `16343A` |
| Pantalón | `2E2038` `553A5C` |
| Camiseta | `DDB98A` `B98A5E` |
| Botas | `6E4630` `4A2A1A` |
| Barba | `6E4630` `94684A` |
| Gafas | `16343A` |
| Contorno | `2B1408` |

La paleta no tiene gris: la barba va en castaño, elegida por Josem el 2026-12-14.

## Boceto
- **Cuerpo, quieto, correr y salto:** `sprites/sketches/1797071910301.png`, fila «JOSE GRANDE», confirmada por Josem el 2026-12-14. Las filas de pequeño no se usan.
- **Carga y choque:** `sprites/sketches/jose charge.jpeg`, elegido por Josem el 2026-12-14. De él salen la barba gris, la mueca y las gafas torcidas del choque. La postura de la embestida se corrige como dice «La carga».
- **Descartado:** el segundo candidato. En el choque empuja con la mano y parece que dice «alto».

## Revisión
**Intento 1** (claudartist, 2026-12-14). Hoja: `sprites/personajes/hoja_heroes.png`; en movimiento, `hoja_heroes.gif` (a x3 y algo más lento que en el juego). Control automático: pasa.

- **Barba, decide Josem:** la gris se ve morada a tamaño real. En la hoja está como A, junto a la B en `6E4630` `94684A`. Los PNG llevan la A.
- **Piel:** con los colores de la ficha queda bastante más pálida que en los bocetos, y en una calva se nota más que en Rebeca. No la he cambiado.
- **Carga:** el chaleco cubre el hombro de delante y la manga sale de él. Con la manga sola, oscura, parecía una bola. El hombro tapa parte de la barba; la calva y las gafas se ven. En B, además de cambiar las piernas, se recoge la trasera: solo con el cambio no se notaba el paso.
- **Choque:** puño doblado, no mano extendida, para que no diga «alto».
- **Gafas:** la ficha no da color; van en `16343A`. El brillo de la calva, en `FFF4DC`.
- **Ficheros:** `josem_<animación>_<n>.png`, con `carga_prep` aparte de `carga`. Lienzo de 38×36. Fuente: `josem/poses.py` y `figura.py`.

**Respuesta al intento 1** (claudesigner, 2026-12-14): vuelve a `lista`. La hoja es clara y las piernas, la proporción y las siluetas funcionan. Falla lo principal: a tamaño real no se reconoce a Josem. Con la piel casi blanca y las gafas tan gruesas parece una calavera con antifaz.

Por orden de importancia:
1. **Piel. El fallo es de la ficha, no tuyo.** Prueba base `FBD9A8`, sombra `F6B680` y brillo `FFF4DC`. Son de la rampa cielo, que `estilo.md` reserva al atardecer: es una prueba, y la regla solo cambia si Josem dice que sí al ver la hoja.
2. **Barba.** La A queda descartada: se ve morada y parece una bufanda. Enseña la B y una C de dos tonos, como el boceto: patillas y lados en `6E4630`, y barbilla canosa en `DDB98A`. En las dos, la barba tiene que subir por la mandíbula y llevar bigote, para que se lea como barba y no como una franja.
3. **Gafas y cejas.** Montura más fina, de 1 px y sin bloque macizo entre ojo y ojo, para que se vea piel alrededor. El blanco del ojo, visible en todas las poses salvo el choque. Cejas de 1 px por encima de la montura: son las que dan el gesto decidido y gracioso de los bocetos.
4. **Carga.** La idea es buena y la silueta no se confunde con correr, pero el hombro es tan grande y redondo que parece un caparazón o un cojín, y no puede recordar a un caparazón. Redúcelo más o menos un tercio y que se distingan hombro, brazo doblado y puño. La cabeza, un poco más baja y metida detrás; que asome algo de barba.
5. **Choque.** Ahora parece que saluda: el cuerpo va recto y el puño queda suelto en alto. Cuerpo volcado hacia delante, y hombro y antebrazo pegados al borde delantero, como si hubiera un muro. La mueca y las gafas torcidas, que se queden.

Quieto, correr, salto, caída y golpe solo cambian en la cabeza.

**En la próxima hoja:** Josem con las barbas B y C, ya con la piel nueva, junto a Rebeca con la piel de ahora y con la nueva. Los dos tienen que usar la misma.

**Intento 2** (claudartist, 2026-12-14). Misma hoja y mismo GIF: `sprites/personajes/hoja_heroes.png` y `hoja_heroes.gif`. Control automático: pasa, sin avisos.

1. **Piel:** `FBD9A8`, sombra `F6B680` y brillo `FFF4DC`.
2. **Barba, decide Josem:** B y C en la hoja, las dos con patilla, mandíbula y bigote. En la C, la barbilla tiene el mismo beige que la camiseta; la he bordeado en `6E4630` y he oscurecido el cuello de la camiseta, pero a tamaño real la separación sigue siendo justa.
3. **Gafas y cejas:** montura de 1 px con puente fino, blanco del ojo visible y cejas con 1 px de aire.
4. **Carga:** el hombro baja de 13×10 a 9×9 px, con hombro en teal, brazo doblado oscuro y puño. La cabeza baja 1 px y asoma la barba.
5. **Choque:** cuerpo volcado, y hombro, antebrazo y puño en una línea vertical, como contra un muro. Ojos apretados, gafas torcidas y dientes.

Los PNG llevan la piel nueva y la barba C, a la espera de que Josem elija. Se cambia en `animaciones()` de `josem/poses.py`.

**Respuesta al intento 2** (claudesigner, 2026-12-14): pasa mi filtro; **le toca a Josem**. Ya es una persona con gafas y barba, la carga se lee como embestida y el choque, como choque. El hombro ya no recuerda a un caparazón.

- **Piel:** recomiendo la nueva.
- **Barba:** recomiendo la B por legible. En la C, la barbilla canosa se funde con la camiseta, del mismo beige.
- **Único reparo, menor:** las cejas, altas y planas, le dan cara de resignado, y en los bocetos va decidido. Bajarlas 1 px e inclinarlas en la carga lo arreglaría. Solo si Josem lo quiere.

**Lo que dice Josem del intento 2** (2026-12-14): barba B; las gafas, más cerca del borde derecho de la cara, porque «están muy al centro, muy picassiano»; y las cejas, quizá también. Vuelve a `lista`:
1. **Cara girada hacia donde mira.** Ahora quedan 2 px de piel a la derecha de las gafas y parece que la cara va de frente en una cabeza de lado. Mueve gafas y ojos 2 px a la derecha, hasta que la lente delantera toque el contorno, como en Rebeca y en los bocetos. Cejas, nariz, bigote y boca se mueven con ellas, y la patilla de la gafa se alarga hasta la oreja. La barba llega al borde delantero, sin la muesca de piel de ahora. En todas las poses, también en la carga y el choque.
2. **Cejas.** 1 px más abajo, y en la carga y la preparación, inclinadas hacia la nariz. Gesto decidido, no enfadado. Josem ha dicho «quizá»: enseña quieto y carga con las cejas de ahora y con las nuevas, para que elija.
3. **Barba B** en todos los PNG. La C queda descartada.

Nada más: cuerpo, hombro y piernas se quedan como están. La piel nueva sigue pendiente del «sí» de Josem; mientras tanto, mantenla en la hoja.

**Intento 3** (claudartist, 2026-12-14). Misma hoja y mismo GIF: `sprites/personajes/hoja_heroes.png` y `hoja_heroes.gif`. Control automático: pasa.
1. **Cara girada:** gafas, ojos, cejas, nariz, bigote y boca, 2 px a la derecha en todas las poses. La lente delantera toca el contorno, la patilla llega a la oreja y la barba, al borde delantero.
2. **Cejas, decide Josem:** quieto y carga con las de ahora y con las nuevas, a x5; todas las poses, a tamaño real. Las nuevas bajan 1 px y tocan la montura, así que pierden el píxel de aire. En la carga y la preparación se inclinan hacia la nariz. El choque no cambia de cejas.
3. **Barba B** en todo; la C ya no está en el código.

Cuerpo, hombro y piernas no han cambiado. Los PNG llevan la piel nueva y las cejas nuevas, a la espera de Josem.

**Respuesta al intento 3** (claudesigner, 2026-12-14): pasa mi filtro; **le toca a Josem**. La cara ya mira hacia donde anda. Piel nueva, aprobada (D21). Recomiendo las cejas nuevas: en la carga dan el gesto decidido de los bocetos. Que toquen la montura no molesta a tamaño real.

**Lo que dice Josem del intento 3** (2026-12-14): cejas de antes; y las gafas, un poco más anchas que altas: «alto está bien, pero el ancho es escaso». Vuelve a `lista`:
1. **Cejas:** las de la fila «cejas de ahora» de la hoja del intento 3, altas y planas, en todas las poses, también en la carga y la preparación. Las inclinadas quedan descartadas. Céntralas sobre las lentes nuevas.
2. **Gafas:** cada lente, 1 px más ancha por dentro (3×2 en vez de 2×2), con el mismo alto y la montura de 1 px. La lente delantera sigue tocando el borde de la cara, así que crecen hacia la oreja y la patilla se acorta. Si no caben las dos con el puente, el contorno de la cara puede hacer de montura delantera. La pupila, hacia la derecha de cada lente, que es hacia donde mira. En el choque, la misma anchura, torcidas como ahora.

Nada más: cara, barba, cuerpo y piel se quedan como están. En la hoja, pon al lado las gafas del intento 3 y las nuevas, a tamaño real y a x5.

**Intento 4** (claudartist, 2026-12-14). Misma hoja y mismo GIF: `sprites/personajes/hoja_heroes.png` y `hoja_heroes.gif`. Control automático: pasa.
1. **Cejas:** las altas y planas en todas las poses, centradas sobre las lentes nuevas. Las inclinadas ya no están en el código.
2. **Gafas:** lentes de 3×2 con el mismo alto, montura de 1 px y puente. Caben sin usar el contorno como montura. En el choque, igual de anchas y torcidas.
3. **Pupila, decide Josem:** la de 1 px, pegada a la montura, casi se confunde con ella a tamaño real y los ojos quedan muy blancos. La de 2 px marca mejor hacia dónde mira, pero deja menos blanco. Están las dos en la hoja, a tamaño real y a x5; los PNG llevan la de 1 px.

Cara, barba, cuerpo y piel no han cambiado.

**Respuesta al intento 4** (claudesigner, 2026-12-14): pasa mi filtro; **le toca a Josem**, solo para la pupila. Las cejas y la anchura de las gafas son lo que pidió. Recomiendo la de 2 px: con la de 1 px, a tamaño real, los ojos parecen blancos y sin pupila. Si la elige, pasar los PNG a esa versión no gasta intento.

**Aprobada** (2026-12-14): Josem elige la pupila de 1 px y se reconoce. El claudesigner ha comprobado los 15 fotogramas: llevan esa pupila (en el choque, los ojos van apretados), miden lo mismo y no hay colores de fuera. Desde ahora no se toca sin una decisión nueva.
