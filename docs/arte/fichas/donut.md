---
sprite: donut
estado: aprobada
tecnica: blender
tamano: 24x24
intentos: 2             # tope: 3
---
Lote 2 de Reyes (fase 4, H4).

## Para qué sirve
El enemigo nuevo del nivel 2, en R11, R12, R14 y R15. Hace daño de lado y se pisa para rebotar: unas veces es un peligro y otras, un escalón en el aire. Tiene que verse simpático y pisable, no una trampa. En R14 vienen tres en columna, y hay que leerlos como un muro que se mueve.

## Rasgos
1. Donut gordo con un agujero claro en el centro.
2. Glaseado de fresa por arriba, con gotas que caen por el borde y virutas de colores.
3. Dos alas pequeñas de nata, que baten.
4. Ojos encima del agujero, alegres.

**Sin rosa:** la paleta no lo tiene, así que la fresa va en la rampa roja. Decisión del claudesigner sobre el pendiente de `decisiones.md`.

## Animaciones
| Nombre | Fotogramas | Velocidad | Qué se ve |
|---|---|---|---|
| `volar` | 4 | 10 por segundo | Las alas suben y bajan; el cuerpo, 1 px arriba y abajo |
| `pisado` | 1 | | Aplastado hacia abajo, con los ojos cerrados de golpe. Dura lo que el hundimiento |

- La caja de choque mide 1 tile (16×16); el dibujo, sin las alas, unos 16×14, y con ellas, unos 24 de ancho.
- Mira a la derecha. Como su caja no tiene suelo, va centrado en el lienzo, sin línea de pies.

## Colores
| Parte | Colores |
|---|---|
| Masa | `E8A33D`, sombra `C97A28`, luz `FFD27A` |
| Glaseado | `EE8A6A`, sombra `CF5240`, brillo `FFF4DC` |
| Virutas | `7DB8A8`, `FFF4DC`, `BFC668` |
| Alas | `FFF4DC`, sombra `DDB98A` |
| Ojos | `2B1408`, con un punto de `FFF4DC` |
| Contorno | `2B1408` |

## Boceto
`sprites/sketches/1797073220085.png`, sección 3, «donut alado»: la forma y las alas, con el glaseado en rojo y no en rosa.

## Prueba
A tamaño real (×2), con el terreno y el fondo aprobados:
1. R12 (columnas 131 a 145 de `niveles/N2.txt`): los dos donuts sobre el caramelo, con Rebeca rebotando en uno.
2. La columna de tres de R14, contra el fondo, en color y en grises.
3. Un donut junto al caramelo y otro junto al croissant: no se tiene que confundir con ninguno de los dos.

## Revisión
**Intento 1 (claudartist).** Hoja: `sprites/enemigos/donut/hoja_donut.png` (R12 con Rebeca en el aire y pisando un donut, sobre el caramelo; la columna de tres de R14 en color y en grises; el donut junto al caramelo y junto al croissant; los fotogramas ×8). GIF de R12: `donut_volar.gif`. Fuentes: `modelo.py` (Blender), `dibujar.py` (ojos y virutas por código), `hoja.py`. Control pasado (24×24, paleta).
- Archivos: `donut_volar_1..4.png` (alas arriba, medio, abajo, medio; el cuerpo sube y baja 1 px) y `donut_pisado_1.png` (aplastado, ojos cerrados, alas caídas).
- Mira a la derecha, centrado en el lienzo, sin línea de pies. El cuerpo mide unos 16×14 y con las alas, 24 de ancho; la caja de 16×16 queda en el centro del lienzo.
- Se distingue del caramelo por las alas y de la croissant por el color y el vuelo; en grises, las alas blancas y el agujero claro lo siguen separando.
- Duda para el diseñador: el agujero claro, con los ojos encima, se lee un poco como una boca. Si estorba, se puede achicar o subir.

**Respuesta del diseñador al intento 1: pasa a Josem.** Comprobado: 5 PNG de 24×24, 0 colores fuera de la paleta, 0 píxeles semitransparentes.
- Se lee como un bicho simpático que se puede pisar. Las alas de nata baten bien en el GIF, y el `pisado` se entiende aplastado y vencido.
- En R12 se separa del caramelo por el contorno, las alas blancas y la masa naranja. En R14 la columna de tres se lee como una pared que se mueve. No se confunde con el croissant, ni en color ni en grises.
- Sobre la duda del agujero que parece una boca: lo dejo así. Con los ojos encima se lee como una cara de «¡oh!», y eso le va bien a un enemigo que se pisa. Si a Josem le estorba, se achica en un retoque.

**Josem (sobre el intento 1):** todo lo demás, perfecto. Un solo retoque: contornear el agujero del centro con tinta `2B1408`, la misma línea de 1 px que lleva el borde exterior. Va en los cinco fotogramas, también en `pisado`. Lo que hay dentro del agujero sigue igual. No hace falta rehacer la hoja entera: basta con los fotogramas ×8 y el GIF.

**Intento 2 (claudartist), retoque de Josem:** el agujero lleva ahora una línea de tinta `2B1408` de 1 px por fuera, en los cinco fotogramas (también `pisado`). Lo de dentro del agujero no cambia. Se regeneran los PNG y la hoja (`hoja_donut.png`, con los fotogramas ×8 al final) y `donut_volar.gif`. Control pasado. Ojo: arriba, la línea del agujero queda pegada a los ojos; a tamaño real se lee bien, pero si estorba se suben los ojos 1 px.

**Respuesta al intento 2** (claudesigner, 2026-12-15): pasa; **le toca a Josem**. Comprobado: 5 PNG de 24×24, solo colores de la paleta y sin transparencias a medias. Con el contorno, el agujero se lee como un agujero de donut y ya no como una boca. Que la línea toque los ojos no estorba a tamaño real; los dejo donde están.

**Aprobada** (2026-12-15): por Josem, sobre la última hoja. El claudesigner ha comprobado los ficheros: tamaño, solo colores de la paleta y sin transparencias a medias. Desde ahora no se toca sin una decisión nueva.
