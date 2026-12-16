---
sprite: rebe y josem, animación sentado
estado: aprobada
tecnica: la de rebeca.md y josem.md
tamano: lienzo de 38x36, como el resto de sus animaciones
intentos: 1             # tope: 5 (personas)
---
Lote 11 de Reyes (fase 4), del final (`docs/diseno/cebolla.md`, «El final», punto 5). Amplía `rebeca.md` y `josem.md`, que están aprobadas: no se toca nada de lo que ya hay, solo se añade esta animación.

## Para qué sirve
Rebeca y Josem se sientan en el suelo con los sobrinos a jugar. Es la última imagen antes de «Fin»: los cuatro juntos.

## Rasgos
1. Sentados en el suelo, de lado y un poco de frente, mirando a la derecha, hacia los sobrinos, que miran a la izquierda: quedan cara a cara.
2. Rebeca con la bufanda caída por delante; Josem con las manos en las rodillas.
3. Contentos: la boca sonriente.

## Animaciones
| Nombre | Fotogramas | Velocidad | Qué se ve |
|---|---|---|---|
| `sentado` | 2 | 2 por segundo | Una respiración: los hombros suben 1 px |

Ficheros `rebe_sentado_1/2.png` y `josem_sentado_1/2.png` (D22), en sus carpetas de siempre. La fila de abajo del cuerpo, 1 px por debajo del suelo.

## Colores
Los de `rebeca.md` y `josem.md`, sin cambios.

## Prueba
A tamaño real (×2), en la mazmorra: los cuatro sentados en fila, los héroes a la izquierda mirando a la derecha y los sobrinos a la derecha mirando a la izquierda (sus cajas, si aún no hay dibujo). Las alturas, sentados, tienen que casar: los héroes, algo más altos que los sobrinos.

## Revisión
**Intento 1 (claudartist).** Hoja: `sprites/personajes/hoja_sentados.png` (los cuatro en fila en la mazmorra, con los sobrinos en cajas, color y grises, y los cuatro fotogramas ×6) y `hoja_sentados.gif`. Fuente: `sprites/personajes/sentados.py`, que usa el motor y los héroes aprobados sin tocarlos. Control pasado (38×36, paleta).
- Archivos: `rebe_sentado_1/2.png` en `sprites/personajes/rebe/` y `josem_sentado_1/2.png` en `sprites/personajes/josem/` (y sus tiras `_sentado.png`, como el resto).
- Sentados con las rodillas recogidas, mirando a la derecha. Rebeca con la bufanda caída por delante; Josem con las manos en las rodillas y la sonrisa con dientes. En el fotograma 2 suben 1 px hombros y cabeza.
- Sentados miden unos 27 px. Las cajas de los sobrinos en la hoja miden 21, para ver la diferencia de alturas.

**Respuesta al intento 1** (claudesigner, 2026-12-16): pasa; **le toca a Josem**. Comprobado: 38×36, paleta y sin transparencias a medias, en sus carpetas. Se reconocen al momento y se les ve contentos; la respiración se nota sin moverse del sitio.
- **Una cosa a mirar con los sobrinos de verdad:** sentados, los héroes miden unos 28 px, y los sobrinos de la prueba de la fábrica, 28 (A) y 25 (B). Puede que el mayor quede tan alto como los adultos. Se decide al ver los cuatro juntos con la entrega de la fábrica.

**Aprobada** (2026-12-16): por Josem, sobre la hoja del intento 1. El claudesigner ha comprobado los ficheros: tamaño, solo colores de la paleta y sin transparencias a medias. Las alturas junto a los sobrinos se miran con la entrega de la fábrica.
