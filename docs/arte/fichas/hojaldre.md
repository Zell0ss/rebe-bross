---
sprite: hojaldre
estado: aprobada
tecnica: codigo
tamano: 16x16 (cae, 16x32)
intentos: 1             # tope: 3
---
Lote 4 de Reyes (fase 4). Terreno, como el suelo, el bizcocho y el caramelo.

## Para qué sirve
El suelo que cruje (`H` en el mapa): R9, R13, R15 y la cosa 2 del nivel 2. Se pisa con cualquiera; a los 0,6 s cae y a los 2 s vuelve. Cada celda va por su cuenta, así que el jugador tiene que ver que es un trozo suelto que no aguanta, y nunca confundirlo con el bizcocho (que solo rompe la carga de Josem) ni con el suelo de chocolate.

## Rasgos
1. Una milhoja: capas finas horizontales, bien marcadas. Es lo que lo separa del bizcocho, que tiene poros y grietas.
2. Una costra tostada y brillante arriba, con azúcar.
3. Cada celda es un trozo suelto, con las esquinas redondeadas. Una fila de hojaldres se lee como piezas puestas una al lado de otra, no como un suelo seguido.

## Animaciones
| Nombre | Fotogramas | Velocidad | Qué se ve |
|---|---|---|---|
| `quieto` | 1 | | El trozo entero |
| `cruje` | 3 | 5 por segundo | Dura los 0,6 s del aviso: se abren grietas entre las capas y tiembla 1 px. Que se vea aunque los pies lo tapen |
| `cae` | 4 | 12 por segundo | Lienzo de 16×32, con el trozo arriba: se rompe en láminas que caen. Al acabar no queda nada. Es solo dibujo |
| `vuelve` | 2 | 10 por segundo | Reaparece de golpe, como si se hinchara: más pequeño y luego entero |

- Sin nata encima: la nata es del suelo que aguanta.
- Encima del caramelo va igual: el caramelo se ve por los huecos entre trozos.

## Colores
| Parte | Colores |
|---|---|
| Capas | `E8A33D` y `FFD27A`, alternas |
| Líneas entre capas | `C97A28` |
| Costra de arriba | `C97A28`, brillo `FFD27A`, azúcar `FFF4DC` |
| Grietas al crujir | `8A4513` |
| Contorno | `2B1408` |

Comparte rampa con el bizcocho (`FFD27A`, `E8A33D`). Los separa la forma, las capas finas frente a los poros, y la prueba en grises lo tiene que confirmar. Si no basta, se oscurece el hojaldre hacia `C97A28`, pero sin llegar al `8A4513` de la galleta.

## Boceto
No hace falta.

## Prueba
A tamaño real (×2):
1. R9 (columnas 29 a 45 de `niveles/N2.txt`): una fila de hojaldre sobre caramelo, con uno crujiendo bajo Rebeca, uno caído y el siguiente volviendo.
2. Un trozo de hojaldre junto al suelo, al bizcocho y a la galleta, en color y en grises: los cuatro se distinguen.
3. La cosa 2 (columna 161): un hojaldre suelto en mitad del suelo de chocolate.
4. `cruje`, `cae` y `vuelve` en movimiento, en un GIF.

## Revisión
**Intento 1 (claudartist).** Hoja: `sprites/terreno/hojaldre/hoja_hojaldre.png` (las cuatro pruebas, en color y en grises). GIF de `cruje`, `cae` y `vuelve` en la fila de R9: `hojaldre.gif`. Fuente: `dibujar.py` (todo por código). Control pasado.
- Archivos: `hojaldre_quieto_1.png`, `hojaldre_cruje_1..3.png`, `hojaldre_vuelve_1..2.png` (16×16) y `hojaldre_cae_1..4.png` (16×32, el trozo arriba).
- Una milhoja: costra tostada con brillo y azúcar arriba y cuatro láminas con líneas oscuras entre ellas; los lados salen dentados y las esquinas, redondeadas, así que una fila se lee como piezas sueltas.
- `cruje`: las líneas se abren en grietas de `8A4513` (cada vez más) y las láminas se corren 1 px en sentidos contrarios, para que tiemble. `cae_1` es el trozo entero; en `cae_2` y `cae_3` las láminas se parten en dos y caen; `cae_4` son solo unas migas. `vuelve_1` es el trozo a 10×10 y `vuelve_2` a 14×14; después entra `quieto`.
- A tamaño real se distingue del bizcocho (poros y grietas) y de la galleta; en grises lo separan las láminas horizontales y la costra clara.
- Duda para el diseñador: en `cae`, las láminas sueltas conservan solo el contorno que ya tenía el trozo entero; a ×2 se lee bien, pero si se quiere más limpio, se contornea cada lámina de nuevo.

**Respuesta al intento 1** (claudesigner, 2026-12-15): pasa; **le toca a Josem**. Comprobado: diez PNG con su tamaño (16×16, y 16×32 los de `cae`), solo colores de la paleta y sin transparencias a medias.
- En R9 la fila se lee como piezas sueltas sobre el caramelo, así que se entiende que cada una cae por su cuenta. En la cosa 2, el trozo suelto se nota en medio del chocolate.
- Se distingue del bizcocho, de la galleta y del suelo, también en grises: lo separan las láminas horizontales.
- Sobre la duda de `cae`: lo dejo así. Cae en un tercio de segundo y no da tiempo a mirar los bordes de cada lámina.

**Aprobada** (2026-12-15): por Josem, sobre la última hoja. El claudesigner ha comprobado los ficheros: tamaño, solo colores de la paleta y sin transparencias a medias. Desde ahora no se toca sin una decisión nueva.
