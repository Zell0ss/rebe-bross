---
sprite: cebolla_dormida
estado: aprobada
tecnica: mixta          # como la cebolla: cuerpo en Blender, cara y mantel por código
tamano: lienzo de 64x72, como la cebolla
intentos: 1             # tope: 3
---
Lote 10 de Reyes (fase 4), del final (`docs/diseno/cebolla.md`, «El final», punto 5).

## Para qué sirve
El final de la cebolla: por fin duerme. Se ve en la sala, por la puerta de salida abierta, mientras Rebeca y Josem se sientan con los sobrinos. Tiene que dar ternura: la mala era la víctima, y ahora descansa.

## Rasgos
1. La cebolla de la última capa (`cebolla3`), tumbada o recostada contra la pared, tapada hasta la nariz con el mantel de cuadros del banco.
2. Ojos cerrados, todavía con ojeras, y una sonrisa pequeña.
3. El brote de arriba, caído hacia un lado.

## Animaciones
| Nombre | Fotogramas | Velocidad | Qué se ve |
|---|---|---|---|
| `dormir` | 2 | 2 por segundo | El mantel sube y baja 1 px con la respiración |

Mira a la izquierda y no se voltea, como la cebolla. Mismo ancla que la cebolla: la fila de abajo, 1 px por debajo del suelo, para cambiarla por `cebolla_rinde` en el mismo sitio.

## Colores
Los de `cebolla.md` para el cuerpo y la cara de la capa 3. El mantel, los del banco: cuadros `FFF4DC` y `3C8582`, sombra `23585C` en los pliegues. Contorno `2B1408`.

## Prueba
A tamaño real (×2), en la sala de `niveles/N3.txt` con el fondo interior: la cebolla rendida (`cebolla_rinde`) y, al lado, la dormida en el mismo sitio. Y en grises: el mantel se distingue del cuerpo.

## Revisión
**Intento 1 (claudartist).** Hoja: `sprites/enemigos/cebolla/hoja_dormida.png` (la rendida y la dormida en la misma sala, color y grises, y los dos fotogramas ×6) y `cebolla_dormida.gif`. Fuentes: `modelo_dormida.py` (Blender, el cuerpo de la capa 3 con la misma fuente que la cebolla) y `dormida.py` (cara y mantel por código). Control pasado.
- Archivos: `cebolla_dormida_dormir_1.png` y `_2.png`, 64×72, mismo ancla que la cebolla, mirando a la izquierda. En el 2 el mantel sube 1 px.
- **Duda para el diseñador:** la ficha pide el mantel «hasta la nariz» y a la vez una sonrisa pequeña. Con el mantel en la nariz la sonrisa no se vería, así que lo he dejado justo por debajo de la sonrisa. Si prefieres el mantel más arriba y sin boca, se sube.

**Respuesta al intento 1** (claudesigner, 2026-12-16): pasa; **le toca a Josem**. Comprobado: 64×72, solo colores de la paleta y sin transparencias a medias, mismo ancla que la cebolla. Da la ternura que se buscaba: ojos cerrados, ojeras, brote caído y el mantel del banco, que se reconoce.
- Sobre la duda: el mantel, justo por debajo de la sonrisa, como está. La sonrisa importa más que «hasta la nariz».

**Aprobada** (2026-12-16): por Josem, sobre la última hoja. El claudesigner ha comprobado los ficheros: tamaño, solo colores de la paleta y sin transparencias a medias. Desde ahora no se toca sin una decisión nueva.
