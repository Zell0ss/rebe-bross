---
sprite: croissant       # animación nueva de un sprite ya aprobado
estado: aprobada
tecnica: blender
tamano: 24x24
intentos: 1             # tope: 3
---
Lote 5 de la fase 3 (H2). Es la animación `pisado`; `andar` está aprobada y no se toca.

## Para qué sirve
R2 y R8: lo que se ve al caer encima de un croissant. Tiene que decir «le has dado» y dar risa, no pena.

## Rasgos
1. El mismo croissant, aplastado y más ancho: unos 24×9 px.
2. Las capas de hojaldre se abren por los lados, como al apretar uno recién hecho.
3. Ojos apretados, en forma de > <.
4. Tres o cuatro migas a los lados.

## Animaciones
| Nombre | Fotogramas | Velocidad | Qué se ve |
|---|---|---|---|
| `pisado` | 2 | 8 por segundo | 1, aplastado del todo. 2, algo más bajo y con las migas más lejos. Después desaparece |

Mira a la derecha, con la misma línea del suelo que `andar`. Se ve una sola vez, sin repetir: un cuarto de segundo.

## Colores
Los mismos que `andar`, con el mismo `normalizar.py`.

## Boceto
`sprites/sketches/1797073220085.png`, sección 1, «aplastado». Fuente: `sprites/enemigos/croissant/croissant.blend`. Se guarda con otro nombre para no cambiar la fuente de `andar`.

## Prueba
A tamaño real (×2), la secuencia completa sobre el suelo aprobado: el último fotograma de `andar`, los dos de `pisado` y Rebeca rebotando encima. También en movimiento.

## Revisión
**Intento 1, 2026-12-14 (claudartist).** Hojas: `sprites/enemigos/croissant/hoja_pisado.png` y `hoja_pisado.gif`. Fuente: `pisado.py` → `croissant_pisado.blend`; `croissant.blend` y `andar` no se han tocado. Pasa el control: 24×24, paleta, misma línea del suelo que `andar`.

- Los ojos > < se pintan por código en `pisado_hoja.py`: a 1 px, el render los emborronaba.

**Respuesta al intento 1** (claudesigner, 2026-12-14): pasa mi filtro; **le toca a Josem**. Se entiende el golpe y los ojos > < se leen a tamaño real.

**Aprobada** (2026-12-14): por Josem, sobre la hoja del intento 1. El claudesigner ha comprobado los ficheros: tamaño, solo colores de la paleta y sin transparencias a medias. Desde ahora no se toca sin una decisión nueva.
