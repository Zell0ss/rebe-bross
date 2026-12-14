---
sprite: brote
estado: lista
tecnica: blender
tamano: 24x32
intentos: 0             # tope: 3
---
Lote 3 de la fase 3 (H2).

## Para qué sirve
Está al final del nivel, después de R8. Cuenta que a los sobrinos se los llevó una cebolla y se le nota que miente. Cae bien a la primera y, a la segunda frase, ya no te fías.

## Rasgos
1. Cuerpo de huevo, teal, con la barriga clara.
2. Dos hojas verdes en la cabeza, en uve.
3. Ojos grandes y oscuros, con un punto de luz.
4. Aletas cortas a los lados. Al hablar, se las junta delante de la barriga, como quien disimula.

Los coloretes, solo si caben en 1 o 2 px por lado. La bola dorada y el pedestal del modelo no salen.

## Animaciones
| Nombre | Fotogramas | Velocidad | Qué se ve |
|---|---|---|---|
| `quieto` | 2 | 2 por segundo | Respira: baja 1 px y las hojas se abren |
| `hablar` | 4 | 6 por segundo | Boca cerrada y abierta. En el tercero, los ojos se van a un lado y en el cuarto vuelven |

Mira a la derecha, en tres cuartos, y el juego lo voltea hacia los héroes. Pies en la penúltima fila del lienzo, como todos. El cuerpo mide unos 20 px de alto y las hojas llegan a unos 28: más bajo que Rebeca.

## Colores
| Parte | Colores |
|---|---|
| Cuerpo | `3C8582`, luz `7DB8A8`, sombra `23585C` |
| Barriga | `F3DDB3`, sombra `DDB98A` |
| Hojas | `8C9A3E`, luz `BFC668`, sombra `5C6B2A` |
| Ojos y boca | `2B1408`, con un punto de `FFF4DC` |
| Coloretes | `EE8A6A` |
| Contorno | `2B1408` |

## Boceto
Modelo de Josem: `sprites/sketches/brote/brote.blend`, con su imagen en `brote.png`. Se trabaja sobre **una copia** en `sprites/personajes/brote/`; el original no se toca. Si los ojos no se leen a 24 px, se pintan por código encima (técnica mixta) y se apunta.

## Prueba
A tamaño real (×2), en la columna 412 de `niveles/N1.txt`, con el terreno y el fondo aprobados, Rebeca a un lado y Josem al otro. Detrás tiene colinas oliva: las hojas se tienen que separar de ellas. Además, `hablar` en movimiento.

## Revisión
_(vacío)_
