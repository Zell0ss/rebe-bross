---
sprite: consola
estado: revision
tecnica: codigo
tamano: 128x64
intentos: 1             # tope: 3
---
Lote 9 de Reyes (fase 4), del final (`docs/diseno/cebolla.md`, «El final»).

## Para qué sirve
El último guiño: la consola de los sobrinos en grande, con este mismo juego en su pantalla. A su tamaño en la escena (unos 4 px) no se reconoce, así que sale en primer plano, en el centro de la pantalla, justo antes de «Fin». El claudcoder la pone encima de la escena, con el fondo oscurecido en `2E2038`.

## Rasgos
1. Una consola de mano apaisada, a nuestra manera: pantalla en el centro, cruceta a la izquierda y cuatro botones redondos a la derecha. Sin logotipo, ni marca, ni letras.
2. En la pantalla, una escena mínima de este juego: el cielo de atardecer, el suelo de chocolate con su nata y una Rebeca diminuta saltando.
3. Esquinas redondeadas y un poco de brillo en el borde de la pantalla.

## Animaciones
| Nombre | Fotogramas | Velocidad | Qué se ve |
|---|---|---|---|
| `jugar` | 2 | 3 por segundo | En la pantalla, Rebeca en el suelo y en el aire. El resto, igual |

Pantalla de unos 56×40 dentro de la consola. La Rebeca de la pantalla mide unos 6×9: dos colores y su bufanda amarilla, que es lo que la hace reconocible.

## Colores
| Parte | Colores |
|---|---|
| Carcasa | `85607F`, sombra `553A5C`, luz `B893A4` |
| Cruceta | `2E2038` |
| Botones | `CF5240`, `3C8582`, `E8A33D`, `8C9A3E` |
| Pantalla | cielo `E88A5A` y `F6B680`; suelo `4A2A1A` con nata `FFF4DC` |
| Rebeca en la pantalla | abrigo `553A5C`, bufanda `E8A33D`, cara `FBD9A8` |
| Contorno | `2B1408` |

## Prueba
A tamaño real (×2), en el centro de la mazmorra oscurecida, con los dos fotogramas en un GIF. Se tiene que reconocer «es este juego» de un vistazo.

## Revisión
**Intento 1 (claudartist).** Hoja: `sprites/objetos/consola/hoja_consola.png` (los dos fotogramas sobre la mazmorra oscurecida) y `consola_jugar.gif`. Fuente: `dibujar.py`, todo por código. Control pasado (128×64, paleta).
- Archivos: `consola_jugar_1.png` (Rebeca en el suelo) y `consola_jugar_2.png` (en el aire). Entre los dos solo cambia ella.
- Centrada en la pantalla: esquina superior izquierda en (96, 88). La pantalla mide 56×40 y empieza en (36, 12) del sprite.
- El oscurecido de la hoja (65 % de `2E2038`) es orientativo: lo pone el juego.
