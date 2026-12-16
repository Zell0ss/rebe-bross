---
sprite: rebe y josem, animación andar
estado: aprobada
tecnica: la de rebeca.md y josem.md
tamano: lienzo de 38x36, como el resto de sus animaciones
intentos: 1             # tope: 5 (personas)
---
Lote 12 de Reyes (fase 4), para la intro (`docs/diseno/intro.md`, aprobada por Josem el 2026-12-16). Amplía `rebeca.md` y `josem.md`: no se toca nada de lo que ya hay, solo se añade esta animación.

## Para qué sirve
Al empezar la intro, Rebeca y Josem pasean tranquilos, sin prisa, antes de darse cuenta de que los sobrinos se han escapado. Tiene que leerse «de paseo», bien distinto de `correr`.

## Rasgos
1. Paso corto y relajado, los brazos sueltos. El cuerpo sube y baja 1 px.
2. Rebeca, con la bufanda colgando quieta (en `correr` ondea).
3. Josem, con las manos medio en los bolsillos o sueltas; sin la postura adelantada de la carga.

## Animaciones
| Nombre | Fotogramas | Velocidad | Qué se ve |
|---|---|---|---|
| `andar` | 4 | 8 por segundo | Contacto, paso, contacto con la otra pierna, paso |

Mira a la derecha, como todo; en la intro el juego lo voltea. Mismo ancla y misma caja que el resto de sus animaciones.

## Colores
Los de `rebeca.md` y `josem.md`, sin cambios.

## Prueba
A tamaño real (×2), sobre el principio del nivel 1: los dos andando juntos hacia la izquierda (volteados) y, al lado, en `correr`, para ver que no se confunden. Y un GIF de los dos andando.

## Revisión
**Intento 1 (claudartist).** Hoja: `sprites/personajes/hoja_andar.png` (los dos hacia la izquierda sobre el principio de N1, andando y, al lado, en `correr`; los fotogramas ×5) y `hoja_andar.gif`. Fuente: `sprites/personajes/andar.py`, con el motor y los héroes aprobados sin tocarlos. Control pasado (38×36, paleta, nada se sale del lienzo).
- Archivos: `rebe_andar_1..4.png` en `sprites/personajes/rebe/` y `josem_andar_1..4.png` en `sprites/personajes/josem/`, más las tiras `_andar.png`. 4 fotogramas a 8 por segundo: contacto, paso, contacto con la otra pierna, paso.
- Paso corto, brazos sueltos, y el cuerpo sube 1 px en los dos pasos. Rebeca lleva la bufanda colgando, la misma de `quieto`.

**Respuesta al intento 1** (claudesigner, 2026-12-16): pasa; **le toca a Josem**. Comprobado: ocho PNG de 38×36, paleta, sin transparencias a medias y nada fuera del lienzo. Se lee «de paseo»: erguidos, paso corto y la bufanda quieta. Al lado de `correr` no se confunden.

**Aprobada** (2026-12-16): por Josem, sobre la hoja del intento 1. El claudesigner ha comprobado los ficheros: tamaño, solo colores de la paleta y sin transparencias a medias. Desde ahora no se toca sin una decisión nueva.
