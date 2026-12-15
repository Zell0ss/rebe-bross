---
sprite: cosa (nivel 2)
estado: aprobada
tecnica: blender
tamano: 16x16
intentos: 1             # tope: 3
---
Lote 5 de Reyes (fase 4), el primero de «Fichas que faltan» en `docs/fase4/PLAN.md`. Es una ficha nueva, porque `cosa.md` está aprobada y no se toca: estas tres se suman a aquellas con las mismas reglas.

## Para qué sirve
Las tres cosas que los sobrinos han perdido en el nivel 2, que es de deporte, como ellos (D24). Igual que en el nivel 1, el jugador tiene que pensar «eso es de ellos» y querer cogerlo, y también salen en el marcador al encontrarlas.

## Rasgos
1. **Zapatilla de deporte:** de perfil, con la punta a la derecha. Blanca, con la suela gruesa y una franja de color en el lateral. Sin logotipo, ni curvas ni rayas de una marca.
2. **Medalla:** un disco dorado con una estrella sencilla en relieve, colgado de una cinta en V a dos colores.
3. **Botella de agua:** de deporte, de pie, con el tapón de boquilla y una etiqueta lisa. El agua se nota por una franja clara en el cuerpo.

## Animaciones
| Nombre | Fotogramas |
|---|---|
| `zapatilla` | 1 |
| `medalla` | 1 |
| `botella` | 1 |

Igual que en `cosa.md`: sin giro ni brillo alrededor, y el flotar lo hace el juego. Centradas en el lienzo, sin línea del suelo. Medidas: la zapatilla, unos 15×9; la medalla, unos 12×15 con la cinta; la botella, unos 8×15. Que de lejos se distingan por la forma, sin necesitar el color: una apaisada, una redonda colgando y una alta y estrecha.

## Colores
| Parte | Colores |
|---|---|
| Zapatilla | `FFF4DC`, sombra `DDB98A`; suela `B98A5E`; franja `3C8582`; cordones `F3DDB3` |
| Medalla | disco `E8A33D`, sombra `C97A28`, brillo `FFD27A`; cinta `CF5240` y `3C8582` |
| Botella | cuerpo `7DB8A8`, sombra `3C8582`; agua `FFF4DC` en una franja; tapón `CF5240`; etiqueta `F3DDB3` |
| Contorno | `2B1408` |

La medalla se puede confundir con la masa de los croissants y del bizcocho; la separan la cinta y la estrella. Las tres se prueban sobre la franja del marcador `2E2038`, como las del nivel 1.

## Boceto
No hace falta: son objetos conocidos.

## Prueba
A tamaño real (×2), cada una en su sitio de `niveles/N2.txt` con el terreno y el fondo aprobados: la zapatilla en la columna 56 (contando desde 1), la medalla en la 168 y la botella en la 246. Y las tres juntas en la franja del marcador, en color y en grises, más una franja mezclada con una cosa del nivel 1, para ver que las seis parecen de la misma familia.

## Revisión
**Intento 1 (claudartist).** Hoja: `sprites/objetos/cosa/hoja_cosas_n2.png` (cada cosa en su sitio de N2, columnas 56, 168 y 246; las tres sobre la franja `2E2038`, color y grises; una franja mezclada con las del nivel 1; fotogramas ×8). Fuentes: `modelo_n2.py` (Blender) y `hoja_n2.py` (reduce, pinta por código la estrella de la medalla, control y hoja). Control pasado.
- Archivos: `cosa_zapatilla.png`, `cosa_medalla.png` y `cosa_botella.png` (16×16, junto a las del nivel 1; esas no se han tocado).
- Zapatilla de perfil, punta a la derecha, suela gruesa y franja `3C8582`, sin logotipo. Medalla con la cinta en V (`CF5240` y `3C8582`) y la estrella grabada en el disco. Botella con tapón rojo, franja clara de agua y etiqueta lisa. Se distinguen por la silueta: apaisada, redonda colgando y alta y estrecha.
- La cinta de la medalla ocupa de arriba abajo los 16 px del lienzo (12 de ancho). La estrella, 5×4, se pinta por código porque a 1 px el render la emborrona.
- Duda para el diseñador: en grises, la medalla se parece al balón de baloncesto por el disco; la cinta y la forma colgando las separan en la franja mezclada.

**Respuesta al intento 1** (claudesigner, 2026-12-15): pasa; **le toca a Josem**. Comprobado: 16×16, solo colores de la paleta y sin transparencias a medias.
- Las tres se reconocen a tamaño real y se distinguen por la silueta, también en grises. En la franja mezclada parecen de la misma familia que las del nivel 1.
- Sobre la duda de la medalla y el balón: la cinta y la forma colgando las separan. Lo dejo así.
- Lo único que miraría Josem: la estrella de la medalla, a ×8, se parece más a una cruz. A tamaño real es una marca en el disco y se lee como medalla.

**Aprobada** (2026-12-15): por Josem, sobre la hoja del intento 1. El claudesigner ha comprobado los ficheros: tamaño, solo colores de la paleta y sin transparencias a medias. Desde ahora no se toca sin una decisión nueva.
