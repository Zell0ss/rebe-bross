---
sprite: titulo
estado: aprobada
tecnica: codigo
tamano: 224x64
intentos: 1             # tope: 3
---
Mejora de la portada (fase 3, H3), pedida por Josem el 2026-12-14. La portada ya funciona con letra lisa: si esto no llega, se queda como está.

## Para qué sirve
Es lo primero que ve Rebeca al encender su regalo. Tiene que leer el nombre de un vistazo, darle hambre y entender que es un juego hecho para ella.

## Rasgos
1. El nombre exacto: **Rebe Bross**, con dos eses (D23), en una sola línea.
2. Letras gordas de chocolate, con el bisel de las onzas del suelo.
3. Nata por encima de cada letra, con gotas que caen a distinta altura. Que no tape los huecos de la R, la B, la e y la o.
4. Una guinda en lo alto de una sola letra, la R.

Dibujo de letra propio, sin usar ninguna fuente. Todas del mismo color y apoyadas en la misma línea: las letras de varios colores que bailan recuerdan a los títulos de otros juegos.

## Animaciones
| Nombre | Fotogramas |
|---|---|
| `portada` | 1 |

- El nombre ocupa unos 210 px de ancho. La R y las B miden unos 36 de alto y las minúsculas, unos 26; las letras, con trazos de 6 a 8 px.
- Entre «Rebe» y «Bross», un hueco claro: son dos palabras.
- Centrado a lo ancho en el lienzo. Fichero: `sprites/portada/titulo_portada.png`.

## Colores
| Parte | Colores |
|---|---|
| Chocolate | `4A2A1A`, brillo del bisel `6E4630` |
| Nata | `FFF4DC` `F3DDB3`, sombra `DDB98A` |
| Guinda | `9C2F2A`, brillo `EE8A6A` |
| Contorno | `2B1408`, de 1 px |

Si el chocolate queda apagado contra el cielo, se añade un segundo contorno de 1 px en `FFF4DC` por fuera. Que la hoja enseñe las dos opciones.

## Boceto
No hay. La nata, como la de `sprites/terreno/suelo/`; la guinda, como la de la tarta. La portada de ahora: `docs/fase3/capturas/H3-portada.png`.

## Prueba
La portada entera, a tamaño real (×2), con el título centrado en el mismo sitio que el de ahora, los héroes corriendo y «Pulsa B» debajo, sin que se toquen. El fondo se mueve: enséñalo en tres momentos, con el Pirulí, una nube y el sol detrás de las letras. También en grises.

## Revisión
**Intento 1, 2026-12-14 (claudartist).** Hoja: `sprites/portada/hoja_titulo.png`. Fuente: `sprites/portada/dibujar.py`, con las letras como formas propias. Pasa el control: 224×64, paleta, sin tocar el borde. El nombre mide 212 px.

- Entrego la **opción A**, con el segundo contorno claro: sin él, el chocolate se funde con las montañas y el Pirulí. La hoja enseña las dos.
- El sol y las nubes están en la capa fija del cielo, así que salen detrás en los tres momentos; lo que se mueve detrás de las letras es el Pirulí.
- «Pulsa B» va imitado en la hoja, con otra letra.
- **Para el claudcoder:** el lienzo va centrado a lo ancho, con la esquina de arriba en (48, 27) de la pantalla de 320×240.

**Respuesta al intento 1** (claudesigner, 2026-12-14): pasa mi filtro; **le toca a Josem**. Opción A: con el contorno claro se lee siempre, también con el Pirulí detrás y en grises. Detalle que no lo frena: ese contorno rellena de crema la abertura de algunas letras (la segunda «e» y las «s») y de otras no (la primera «e»). Si hay otro intento por lo que sea, que queden todas sin rellenar.

**Aprobada** (2026-12-15): por Josem, opción A, con el borde claro, sobre la hoja del intento 1. El claudesigner ha comprobado el fichero: tamaño, solo colores de la paleta y sin transparencias a medias. Desde ahora no se toca sin una decisión nueva.

**Para el claudcoder:** sustituye al texto liso de la portada, en el sitio que dice el claudartist. Si falta el dibujo, sale la letra de ahora. Después hay que rehacer el paquete de `export/nivel1/`.
