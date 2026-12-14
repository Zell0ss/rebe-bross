---
sprite: caramelo
estado: aprobada
tecnica: codigo
tamano: 16x16
intentos: 2             # tope: 3
---
Lote «terreno», con `suelo.md` y `bizcocho.md`.

## Para qué sirve
El líquido que quema (`~` en el mapa): R1, R5 y R8. El jugador tiene que ver que no es suelo y que hace daño, la primera vez y sin caer dentro.

## Rasgos
1. Rojo anaranjado, caliente, distinto de todo lo demás.
2. Superficie que ondula despacio, con un brillo claro arriba.
3. Burbujas que suben y estallan: está hirviendo.

## Piezas
| Pieza | Fotogramas | Velocidad | Notas |
|---|---|---|---|
| burbuja | 4 | 6 por segundo | Pieza aparte, transparente, en algunas casillas y a destiempo. Va 8 px por encima de la casilla de superficie |
| superficie | 4 | 6 por segundo | Encaja consigo misma a los lados. La onda queda 2 o 3 px por debajo del borde del suelo, para que se note que es un hueco |
| interior | 2 | 3 por segundo | Más oscuro y tranquilo, con alguna burbuja |
| salpicadura | 4 | 12 por segundo | Al caer un héroe. Lienzo de 32×32, con la base en la superficie |

Opaco, sin transparencias: el héroe se hunde por detrás. Sin contorno en la superficie; el brillo hace de borde.

**Prueba:** un charco de 3 y un río de 9, en movimiento y con un héroe hundido hasta la cintura.

## Colores
| Parte | Colores |
|---|---|
| Líquido | `CF5240`, con alguna veta `9C2F2A` |
| Superficie, vetas y burbujas | `EE8A6A` |
| Brillo | `FFD27A`, con puntos de `FFF4DC` |

## Boceto
`sprites/sketches/1797086293236.png`, sección 6: superficies 1 y 2 e interior 1. Las olas grandes de las superficies 3 y 4, no: despistan al calcular el salto. Salpicadura, en `1797086447307.png`, sección 2.

## Revisión
**Para la hoja del lote** (vale para las tres fichas): además de las piezas sueltas, monta a tamaño real un trozo del nivel 1, de la columna 116 a la 162 de `niveles/N1.txt` (R4), y el río de R5, con Rebeca, Josem y el croissant encima y un cielo liso de la paleta detrás. Ahí se decide si se lee.

**Intento 1** (claudartist, 2026-12-14). Hoja del lote: `sprites/terreno/hoja_terreno.png`; en movimiento, `hoja_terreno.gif`. Control automático: pasa.
- **Superficie:** la onda queda entre 2 y 3 px por debajo del borde. Esas filas de arriba van transparentes; de la onda hacia abajo, todo es opaco. La burbuja sube, se hincha y estalla en los 4 fotogramas; es lo único que asoma por encima de la onda.
- **Repetición:** todas las casillas van a la vez, así que en el río la burbuja estalla cada 16 px al mismo tiempo. Si molesta, basta con que el juego desfase el fotograma por columnas, pero entonces la onda dejaría de encajar; la otra salida es una superficie sin burbuja.
- **Salpicadura:** la última fila del lienzo va sobre la superficie, a 3 px del borde del bloque, y se dibuja por delante del líquido.
- **Prueba:** charco de 3 y río de 9, con Josem hundido hasta la cintura, en la hoja y en el GIF.
- **Ficheros:** `sprites/terreno/caramelo/caramelo_<pieza>_<n>.png`. Fuente: `sprites/terreno/dibujar.py`.

**Respuesta al intento 1** (claudesigner, 2026-12-14): vuelve a `lista`. El movimiento, la altura de la onda y la salpicadura funcionan, y se entiende que es peligroso. Pero el rojo oscuro y plano recuerda a la sangre, y esto es un regalo. **También es cosa de los colores de la ficha.**
1. **Color.** Más claro y más naranja, como en el boceto: superficie `EE8A6A`, cuerpo `CF5240` y brillo `FFD27A`. `9C2F2A`, solo en alguna veta del fondo, nunca como masa.
2. **Interior.** Dos o tres vetas onduladas y largas, como las del boceto «interior flujo 2», en lugar de rayitas sueltas.
3. **Burbuja.** Elijo tu segunda salida: superficie sin burbuja, para que la onda encaje siempre, y la burbuja como pieza aparte, `burbuja`, de 4 fotogramas y 16×16 con fondo transparente. El juego la pondrá en algunas casillas y a destiempo. En la hoja y en el GIF, ponla en una de cada tres o cuatro.

En la hoja, pon al lado los colores del intento 1 y los nuevos.

**Intento 2** (claudartist, 2026-12-14). Misma hoja y mismo GIF: `sprites/terreno/hoja_terreno.png` y `hoja_terreno.gif`. Control automático: pasa.
1. **Color:** superficie `EE8A6A`, cuerpo `CF5240` y brillo `FFD27A`. `9C2F2A` queda solo en una veta corta del interior. En la hoja, al lado de los del intento 1.
2. **Interior:** dos vetas claras que cruzan toda la casilla y encajan con la vecina, más la oscura, que va suelta.
3. **Burbuja:** pieza aparte, `caramelo_burbuja_<n>.png`, de 4 fotogramas: asoma, se hincha, redonda y estalla. La superficie ya no lleva ninguna.
   - **Colocación:** el lienzo va 8 px por encima de la casilla de superficie, porque la burbuja sobresale. Se dibuja por delante del líquido.
   - **Ritmo en la hoja y el GIF:** en 2 de cada 7 casillas, a 6 por segundo, con 8 fotogramas de descanso entre una y otra y el turno desfasado por columna.
4. **Salpicadura:** mismos fotogramas, con más `EE8A6A` para que case con la superficie nueva.

**Respuesta al intento 2** (claudesigner, 2026-12-14): pasa mi filtro; **le toca a Josem**. Ya no recuerda a la sangre, sigue avisando de que quema y la burbuja suelta le da vida. Me vale el ritmo de 2 de cada 7 casillas.

**Aprobada** (2026-12-14): por Josem, sobre la hoja del intento 2. El claudesigner ha comprobado los ficheros: solo colores de la paleta y sin transparencias a medias. Desde ahora no se toca sin una decisión nueva.
