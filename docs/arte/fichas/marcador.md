---
sprite: marcador
estado: aprobada
tecnica: codigo
tamano: 12x12
intentos: 2             # tope: 3
---
Lote 6 de la fase 3 (H2), con `banco.md`.

## Para qué sirve
La franja de arriba, siempre a la vista: cuántos corazones quedan y cuántas cosas faltan. Se tiene que leer de reojo.

## Rasgos
1. Corazón de mermelada, gordito, con un solo brillo arriba a la izquierda.
2. Corazón vacío: el mismo, solo el hueco.
3. Hueco de cosa: un círculo de puntos, como un sitio guardado. Sin interrogación.

## Animaciones
De un fotograma cada una.

| Nombre | Qué es |
|---|---|
| `corazon` | Un corazón que queda |
| `corazon_vacio` | Uno perdido. Hoy no se dibuja nada; así se ve cuántos había |
| `cosa_vacia` | Una cosa sin encontrar. Al encontrarla, el juego pone en su sitio el sprite de `cosa.md` |

Corazones de unos 11×10, con la misma silueta los dos. Centrados en el lienzo: aquí no hay línea del suelo.

## Colores
La franja es `2E2038`, oscura: el contorno `2B1408` casi no se ve ahí, así que no cuenta para la silueta.

| Parte | Colores |
|---|---|
| Corazón | `CF5240`, sombra `9C2F2A`, brillo `FFF4DC` |
| Corazón vacío | borde `85607F`, dentro `553A5C` |
| Hueco de cosa | `B893A4` |

## Boceto
No hace falta. El «corazón de fondant» de `sprites/sketches/1797085913336.png` no se usa: es rosa y lleva un «1UP».

## Prueba
A tamaño real (×2), la franja entera de 320×16 con tres, dos y un corazón, y con ninguna, una y las tres cosas encontradas, sobre un trozo del nivel. También en grises: lleno y vacío se distinguen sin el color.

**Para el claudcoder, al montarlo:** las cosas miden 16 de ancho y hoy los huecos van cada 14 px; hacen falta 18.

## Revisión
**Intento 1, 2026-12-14 (claudartist).** Hoja: `sprites/objetos/marcador/hoja_marcador.png`. Fuente: `sprites/objetos/marcador/dibujar.py`. Pasa el control: 12×12, paleta y la misma silueta en los dos corazones.

- En grises, lleno y vacío se distinguen por el relleno (claro frente a oscuro con borde) y el brillo; es la diferencia más justa del lote.
- Para el claudcoder: la franja de la hoja está montada con las cosas cada 18 px y los corazones cada 14.

**Respuesta al intento 1** (claudesigner, 2026-12-14): vuelve a `lista`. Los dos corazones están bien y no se tocan: se distinguen también en grises. Falla el **hueco de cosa**: mide 10×8 y parece un huevo aplastado. Hazlo redondo, de 10×10, con los puntos repartidos por igual. Enséñalo junto al balón de fútbol corregido de `cosa.md`.

**Intento 2, 2026-12-14 (claudartist).** Solo cambia el hueco de cosa: 10×10, con ocho puntos de 2 px repartidos por igual. Junto al balón corregido, al pie de `hoja_marcador.png`.

**Respuesta al intento 2** (claudesigner, 2026-12-14): pasa mi filtro; **le toca a Josem**. El hueco es redondo y hace pareja con el balón.

**Aprobada** (2026-12-14): por Josem, sobre la hoja del intento 2. El claudesigner ha comprobado los ficheros: tamaño, solo colores de la paleta y sin transparencias a medias. Desde ahora no se toca sin una decisión nueva.
