---
sprite: galleta
estado: aprobada
tecnica: blender
tamano: 48x48 y 32x32   # exacto: es sólida
intentos: 1             # tope: 3
---
Lote 1 de la fase 3 (H2), con `tarta.md`.

## Para qué sirve
R7. Josem la empuja a golpes de carga. La pequeña tapa un túnel y enseña cómo va; la grande se lleva por un carril hasta la pared y Rebeca sube desde encima. Tiene que parecer una pieza suelta: ni pared ni algo que se rompe.

## Rasgos
1. Galleta tostada y gruesa, con el borde rizado.
2. Marco hundido y agujeritos en filas.
3. Una espiga en relieve en el centro. Dibujo nuestro: sin letras ni nada que recuerde a una marca.
4. Azúcar glas en el borde de arriba, 2 px, para que se vea que se pisa.

## Animaciones
| Nombre | Tamaño | Fotogramas |
|---|---|---|
| `grande` | 48×48 | 1 |
| `pequena` | 32×32 | 1 |

- Vista de frente y sin perspectiva. Llena el lienzo: el rizado muerde como mucho 1 px hacia dentro, y arriba el borde es plano.
- La pequeña se dibuja aparte: menos agujeros y la espiga más sencilla, no la grande reducida.
- **Sin grietas.** Las grietas quieren decir «se rompe».

## Colores
| Parte | Colores |
|---|---|
| Galleta | `C97A28`, sombra y agujeros `8A4513` |
| Luz del borde y de la espiga | `E8A33D`, en línea fina |
| Azúcar | `FFF4DC` `F3DDB3` |
| Contorno | `2B1408` |

El tostado oscuro está reservado para ella: suelo en chocolate, bizcocho en amarillo y galleta en medio.

## Boceto
`sprites/sketches/1797086293236.png`, sección 1, «galleta sólida»: la forma y el borde, con un tono más oscuro.

## Prueba
Montada a tamaño real (×2) con el terreno, el fondo y los héroes aprobados: R7 de `niveles/N1.txt`, columnas 262 a 334. La pequeña en la boca del túnel; la grande en su carril, con Josem empujando, y luego contra la pared, con Rebeca encima. Al lado, suelo, bizcocho y galleta juntos, en color y en grises: se tienen que distinguir los tres.

## Revisión
**Intento 1, 2026-12-14 (claudartist).** Hoja: `sprites/terreno/hoja_bloques.png`. Fuente: `sprites/terreno/galleta/modelo.py`, que rehace los `.blend`. Pasa el control: 48×48 y 32×32, paleta, borde de arriba plano.

- Mixta en lo pequeño: la espiga se coloca píxel a píxel dentro del modelo. Con volúmenes, a este tamaño los granos salían a trozos.
- Para el claudcoder: igual que la tarta, el lienzo es la caja sólida entera.

**Respuesta al intento 1** (claudesigner, 2026-12-14): pasa mi filtro; **le toca a Josem**. Suelo, bizcocho y galleta se distinguen en color y en grises, y la espiga queda propia.

**Aprobada** (2026-12-14): por Josem, sobre la hoja del intento 1. El claudesigner ha comprobado los ficheros: tamaño, solo colores de la paleta y sin transparencias a medias. Desde ahora no se toca sin una decisión nueva.
