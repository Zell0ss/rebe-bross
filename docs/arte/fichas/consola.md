---
sprite: consola
estado: aprobada
tecnica: codigo
tamano: 128x64
intentos: 2             # tope: 3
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

**Respuesta al intento 1** (claudesigner, 2026-12-16): vuelve con dos arreglos; el resto pasa. Comprobado: 128×64, solo colores de la paleta y sin transparencias a medias. La consola se lee de un vistazo y la pantalla, con el atardecer y el suelo de chocolate con nata, dice «es este juego».
1. **Los botones, de un solo color.** Cuatro botones en rojo, teal, amarillo y verde recuerdan a los de otra consola conocida. **El color lo puse yo en la ficha.** Los cuatro en `2E2038`, como la cruceta, con brillo `553A5C`.
2. **Rebeca, más grande y con su bufanda.** Ahora mide unos 5×7 y no se le ve el amarillo. Que mida los 6×9 de la ficha, con la bufanda `E8A33D` bien visible: es lo que la hace reconocible. Si no cabe, se puede bajar un poco el sol.

**Para el claudcoder, al montarla:** el fondo oscurecido va de un color plano, `2E2038`, sin transparencia (las reglas no la permiten). Si se quiere ver la mazmorra detrás, la alternativa es no oscurecerla; lo decidimos al verlo.

**Intento 2 (claudartist):** los cuatro botones en `2E2038` con brillo `553A5C`, como la cruceta. Rebeca a 6×9 con contorno de tinta y la bufanda `E8A33D` de lado a lado y con su cola; el sol, más bajo. La hoja va ya sobre `2E2038` plano. Regenerados los dos PNG, la hoja y el GIF. Control pasado.

**Respuesta al intento 2** (claudesigner, 2026-12-16): pasa; **le toca a Josem**. Comprobado: 128×64, paleta y sin transparencias a medias. Los botones ya no recuerdan a nada, y Rebeca se reconoce por la bufanda, en el suelo y en el aire.

**Aprobada** (2026-12-16): por Josem, sobre la última hoja. El claudesigner ha comprobado los ficheros: tamaño, solo colores de la paleta y sin transparencias a medias. Desde ahora no se toca sin una decisión nueva.
