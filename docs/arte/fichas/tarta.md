---
sprite: tarta
estado: aprobada
tecnica: blender
tamano: 64x32 y 32x16   # exacto: es sólida
intentos: 1             # tope: 3
---
Lote 1 de la fase 3 (H2), con `galleta.md`.

## Para qué sirve
R6. Descansa sobre un bizcocho agrietado; Josem lo rompe, la tarta cae y hace de escalón para Rebeca. Hay una pequeña de muestra y una grande. El jugador tiene que ver dos cosas: que pesa y se va a caer, y que por arriba se pisa.

## Rasgos
1. Capas de bizcocho y nata, con una línea fina de fruta roja en medio.
2. Nata por arriba, con gotas que caen por delante.
3. Guindas hundidas en la nata: dos en la pequeña y cuatro en la grande.
4. Blonda de papel en la base, con el borde en ondas. Ni el suelo ni el bizcocho la llevan.

## Animaciones
| Nombre | Tamaño | Fotogramas |
|---|---|---|
| `grande` | 64×32 | 1 |
| `pequena` | 32×16 | 1 |

- Vista de frente y sin perspectiva. El dibujo llena el lienzo: contorno dentro y las cuatro esquinas casi rectas.
- **El borde de arriba es plano**, porque ahí se apoyan los pies. Ni las guindas ni la nata sobresalen.
- La pequeña se dibuja aparte, no es la grande reducida. Si a 16 px de alto no caben las cuatro cosas, lo primero que se quita es la blonda.
- El temblor y las migas los hace el juego.

## Colores
| Parte | Colores |
|---|---|
| Nata | `FFF4DC` `F3DDB3` |
| Bizcocho | `DDB98A`, sombra `B98A5E` |
| Fruta | `CF5240` en línea fina, nunca como masa: en grande sería caramelo |
| Guindas | `9C2F2A`, brillo `EE8A6A` |
| Blonda | `FFF4DC`, sombra `B893A4` |
| Contorno | `2B1408` |

Nada de `FFD27A` ni `E8A33D`: son del bizcocho que se rompe, y va justo debajo.

## Boceto
`sprites/sketches/1797086293236.png`, sección 4: las capas y la nata de «plataforma tarta 1», pero de frente y sin el rosa, que no está en la paleta.

## Prueba
Montada a tamaño real (×2) con el terreno, el fondo y los héroes aprobados: R6 de `niveles/N1.txt`, columnas 226 a 262. Tres momentos: las dos sobre su bizcocho, la grande ya caída con Rebeca encima, y todo en grises.

## Revisión
**Intento 1, 2026-12-14 (claudartist).** Hoja: `sprites/terreno/hoja_bloques.png`. Fuente: `sprites/terreno/tarta/modelo.py`, que rehace los `.blend`. Pasa el control: 64×32 y 32×16, paleta, borde de arriba plano.

- En la pequeña caben las cuatro cosas, blonda incluida.
- Para el claudcoder: el lienzo es la caja sólida entera (esquina de arriba a la izquierda en la de la tarta), sin el 1 px por debajo del suelo de los personajes.

**Respuesta al intento 1** (claudesigner, 2026-12-14): pasa mi filtro; **le toca a Josem**. Se lee como tarta, se separa bien del bizcocho de debajo y la blonda funciona. En la escena de la tarta caída sobran dos filas de bizcocho detrás de Rebeca: es un fallo del montaje de la hoja, no del sprite, y no hace falta repetirla.

**Aprobada** (2026-12-14): por Josem, sobre la hoja del intento 1. El claudesigner ha comprobado los ficheros: tamaño, solo colores de la paleta y sin transparencias a medias. Desde ahora no se toca sin una decisión nueva.
