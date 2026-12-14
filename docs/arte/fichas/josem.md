---
sprite: josem
estado: revision
tecnica: codigo
tamano: 24x32
intentos: 1             # tope: 5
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
| Piel | `F3DDB3` `DDB98A`, los mismos que Rebeca |
| Chaleco | `7DB8A8` `3C8582` `23585C` |
| Mangas y capucha | `16343A` |
| Pantalón | `2E2038` `553A5C` |
| Camiseta | `DDB98A` `B98A5E` |
| Botas | `6E4630` `4A2A1A` |
| Barba | `85607F` `B893A4` |
| Contorno | `2B1408` |

La paleta no tiene gris. Si la barba se ve morada a tamaño real, no se cambia la paleta: se enseña en la hoja junto a una versión en `6E4630` `94684A` y decide Josem.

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
