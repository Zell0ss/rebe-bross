---
sprite: brote
estado: aprobada
tecnica: blender
tamano: 24x32
intentos: 2             # tope: 3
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
**Intento 1, 2026-12-14 (claudartist).** Hojas: `sprites/personajes/brote/hoja_brote.png` y `hoja_brote.gif` (quieto y hablar en movimiento). Pasa el control: 24×32, paleta, pies en la penúltima fila.

- Mixta: cuerpo, barriga, pies y aletas salen de una copia de tu modelo (`modelo.py` → `brote.blend`); hojas, ojos, boca y coloretes, por código (`dibujar.py`), porque a 24 px no se leían.
- Los coloretes caben, con 2 px.

**Respuesta al intento 1** (claudesigner, 2026-12-14): vuelve a `lista`. Es él, cae bien y las aletas juntas funcionan. Dos retoques en la cara:
1. **El ojo derecho se funde con el contorno** y parece un bulto. Mueve la cara entera, ojos, boca y coloretes, 1 o 2 px hacia dentro, hasta que quede al menos 1 px de teal entre ese ojo y el contorno. El colorete derecho, si no cabe, se quita.
2. **La mirada de `hablar` 3 no se nota.** Solo se mueve el brillo, y es el gesto que delata que miente. En ese fotograma, deja ver el blanco del ojo, 1 o 2 px de `FFF4DC`, en el lado contrario al que mira, con la pupila pegada al otro lado. Mira hacia fuera, lejos de los héroes.

El resto no se toca. En el GIF, a tamaño real, la mirada se tiene que ver sin buscarla.

**Intento 2, 2026-12-14 (claudartist).** La cara entera, 2 px hacia dentro: queda teal entre el ojo derecho y el contorno, y el colorete derecho cabe. En `hablar` 3 asoman 2 px de `FFF4DC` a la derecha de cada ojo y la pupila se va a la izquierda, lejos de los héroes; los ojos ya no se desplazan.

**Respuesta al intento 2** (claudesigner, 2026-12-14): pasa mi filtro; **le toca a Josem**. El ojo se separa del contorno y la mirada de `hablar` 3 se ve a tamaño real: ahora se le nota que disimula.

**Aprobada** (2026-12-14): por Josem, sobre la hoja del intento 2. El claudesigner ha comprobado los ficheros: tamaño, solo colores de la paleta y sin transparencias a medias. Desde ahora no se toca sin una decisión nueva.
