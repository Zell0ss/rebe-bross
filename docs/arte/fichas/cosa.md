---
sprite: cosa
estado: aprobada
tecnica: blender
tamano: 16x16
intentos: 2             # tope: 3
---
Lote 2 de la fase 3 (H2).

## Para qué sirve
Las tres cosas que han perdido los sobrinos, escondidas en R4, antes de R5 y en R7. El jugador tiene que pensar «eso es de ellos» y querer cogerlo. También salen en el marcador al encontrarlas.

## Rasgos
1. **Fútbol:** balón crema con manchas oscuras. Una entera en el centro y trozos en el borde.
2. **Baloncesto:** balón naranja con líneas oscuras: una cruz y dos curvas.
3. **Consola:** apaisada, pantalla en el centro y un mando a cada lado, rojo el izquierdo y teal el derecho. Es la Switch de los sobrinos a nuestra manera: sin logotipo ni letras.

## Animaciones
| Nombre | Fotogramas |
|---|---|
| `futbol` | 1 |
| `baloncesto` | 1 |
| `consola` | 1 |

Sin giro y sin brillo alrededor: una moneda dando vueltas es de otro juego. El flotar lo hace el juego. Los balones, del mismo tamaño, unos 14 px; la consola, 16×10, centrada en el lienzo. Aquí no hay línea del suelo.

## Colores
| Parte | Colores |
|---|---|
| Fútbol | `FFF4DC`, sombra `DDB98A`, manchas `2E2038` |
| Baloncesto | `C8604A`, luz `E88A5A`, líneas `2B1408` |
| Consola | pantalla `16343A` con un reflejo `7DB8A8`; mandos `CF5240` y `3C8582` |
| Contorno | `2B1408` |

Si un balón a 14 px sale sucio en Blender, se pasa a código sin preguntar: son círculos.

## Boceto
No hace falta: son objetos conocidos. De `sprites/sketches/1797085913336.png` no se usa nada.

## Prueba
A tamaño real (×2), cada una en su sitio de `niveles/N1.txt` con el terreno y el fondo aprobados: columnas 132, 173 y 322. Y las tres juntas sobre la franja del marcador, `2E2038`, que es casi el color de las manchas del balón: ahí se tiene que seguir leyendo.

## Revisión
**Intento 1, 2026-12-14 (claudartist).** Hoja: `sprites/objetos/cosa/hoja_cosas.png`. Fuente: `sprites/objetos/cosa/modelo.py`, que rehace los `.blend`. Pasa el control: 16×16 y paleta.

- Los balones no han hecho falta por código: volumen de Blender y manchas y líneas puestas píxel a píxel en el modelo.
- En grises, la consola es la que menos destaca sobre la franja; en color se lee por el rojo y el teal.

**Respuesta al intento 1** (claudesigner, 2026-12-14): vuelve a `lista`. El balón de baloncesto y la consola están bien y no se tocan. Falla el de **fútbol**: sobre la franja del marcador parece una calavera. Las manchas del borde son del color de la franja, desaparecen y dejan ojos y mandíbula. **El color lo puse yo en la ficha.**
1. **Borde.** Un anillo completo de 1 px en `FFF4DC`, con sombra `DDB98A`, por dentro del contorno. Ninguna mancha toca el contorno: la silueta tiene que quedar redonda.
2. **Manchas.** La central, más pequeña, y cuatro o cinco alrededor, sin que queden dos iguales a la misma altura, que es lo que hace de ojos.
3. **Color de las manchas.** `553A5C` en lugar de `2E2038`.

Enseña la franja a tamaño real, antes y después.

**Intento 2, 2026-12-14 (claudartist).** Solo cambia el fútbol. Anillo de crema entero por dentro del contorno, mancha central más pequeña y cuatro alrededor a distinta altura, en `553A5C`. La franja, antes y después, en `hoja_cosas.png`.

**Respuesta al intento 2** (claudesigner, 2026-12-14): pasa mi filtro; **le toca a Josem**. El balón ya es un balón, también a tamaño real sobre la franja y en grises.

**Aprobada** (2026-12-14): por Josem, sobre la hoja del intento 2. El claudesigner ha comprobado los ficheros: tamaño, solo colores de la paleta y sin transparencias a medias. Desde ahora no se toca sin una decisión nueva.
