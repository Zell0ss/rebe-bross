# Estilo: «Tarde de domingo»

Propuesta A, elegida por Josem el 2026-12-13 (D7). Cálida y clásica, de 16 bits.
Lámina: `docs/paletas/comparativa.png`.

## Medidas

| Qué | Valor |
|---|---|
| Resolución lógica | 320×240, escalada ×2 sin filtrado |
| Tile | 16×16 |
| Rebeca y Josem | 24×32, proporción 1:2,5. Si las caras no se reconocen, 32×32 |
| Enemigo básico | 24×24, aprobado por Josem con el croissant (2026-12-13) |
| Andar de enemigo básico | 4 fotogramas a 10 por segundo, avanzando a 50 px/s |
| Fondo | parallax de 2-3 capas |

## Paleta

Fuente única: `mundo/paleta.hex` (36 colores, uno por línea, en el orden de esta tabla). La rampa azul (D28) es solo para Héctor: las herramientas de dibujo (`reducir.py`, `figura.py`, la fábrica) usan los 32 de antes, para que un dibujo aprobado no salga azul al rehacerlo.
Ningún sprite usa un color de fuera.

| Rampa | Oscuro → claro | Uso |
|---|---|---|
| tinta | `2B1408` `4A2A1A` `6E4630` `94684A` | contorno, chocolate, madera |
| masa | `8A4513` `C97A28` `E8A33D` `FFD27A` | galleta, hojaldre, dorados |
| crema | `B98A5E` `DDB98A` `F3DDB3` `FFF4DC` | nata, luces, brillo de la piel |
| cielo | `C8604A` `E88A5A` `F6B680` `FBD9A8` | atardecer; y la piel de las personas, `FBD9A8` con sombra `F6B680` (D21) |
| oliva | `36401C` `5C6B2A` `8C9A3E` `BFC668` | vegetación, colinas |
| rojo | `5E1B1B` `9C2F2A` `CF5240` `EE8A6A` | peligro, fruta, daño |
| teal | `16343A` `23585C` `3C8582` `7DB8A8` | chaleco de Josem, agua |
| uva | `2E2038` `553A5C` `85607F` `B893A4` | montañas, sombras, abrigo de Rebeca |
| azul | `1E2F55` `2F4F80` `4D7BB5` `8AB4E0` | camiseta de Héctor (D28) |

## Reglas

1. **Contorno** de 1 px en `2B1408`, nunca negro puro, en todo lo que se toca. Los fondos van sin contorno.
2. **Luz** desde arriba a la izquierda. Tonos planos, sin tramado ni degradados.
3. **Contraste con el suelo:** el borde superior de lo pisable va en crema, para que un enemigo color masa no se confunda con él.
4. **Fondos apagados:** las capas lejanas usan uva, oliva y cielo; los tonos más claros de masa y rojo se reservan para lo que importa al jugar.
5. **Orientación:** los sprites miran a la derecha y se voltean en el juego.
6. **Legibilidad:** se aprueba a tamaño real (×2), no ampliado.
