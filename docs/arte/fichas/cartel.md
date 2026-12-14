---
sprite: cartel
estado: aprobada
tecnica: codigo
tamano: 48x40
intentos: 2             # tope: 3
---
Lote 4 de la fase 3 (H2).

## Para qué sirve
Enseña los botones sin una sola frase: en la salida, antes de R3 (dos) y en R4. Quien juega por primera vez tiene que entender qué botón es, quién lo usa y qué pasa.

## Rasgos
1. Tabla crema con marco de chocolate, sobre un palo de barquillo.
2. Botón redondo con su letra, como los de la consola. R1 va en un botón alargado.
3. La cara de quien lo usa, si solo vale para uno.
4. Una flecha que dice qué hace.

## Animaciones
De un fotograma cada una.

| Nombre | Qué se ve, de izquierda a derecha |
|---|---|
| `salto` | Botón B y flecha hacia arriba |
| `cambio` | Cara de Rebeca, R1 con una flecha a cada lado y cara de Josem |
| `doble` | Cara de Rebeca, B y B, y una flecha hacia arriba en dos tramos |
| `carga` | Cara de Josem, botón A y flecha gruesa a la derecha |

- Tabla de unos 46×22 y, debajo, el palo. Las cuatro iguales por fuera. El palo acaba en la penúltima fila del lienzo.
- **Las caras,** de unos 11×11, se dibujan a propósito para ese tamaño; no son recortes del sprite. Basta con reconocer a cada uno: de Rebeca, el pelo; de Josem, gafas y barba. Son un dibujo del cartel: no cuentan como las caras de los héroes.
- **Si no cabe todo,** se quita antes la flecha que la cara, y nunca el botón.
- Las letras son píxeles dibujados, no una fuente.
- El cartel no se voltea nunca.

## Colores
| Parte | Colores |
|---|---|
| Tabla | `F3DDB3`, luz `FFF4DC` |
| Marco | `6E4630` `4A2A1A` |
| Palo | `C97A28`, luz `E8A33D` |
| Botones | `553A5C` si es de Rebeca, `23585C` si es de Josem, `4A2A1A` si es de los dos; letra `FFF4DC` |
| Flechas | `9C2F2A` |
| Piel | `FBD9A8`, sombra `F6B680` (D21) |
| Contorno | `2B1408` |

## Boceto
No hay. La disposición de ahora, con cajas, está en `docs/fase2/capturas/H2-carteles.png`.

## Prueba
A tamaño real (×2), en las columnas 8, 88, 96 y 119 de `niveles/N1.txt`, con el terreno y el fondo aprobados y un héroe pasando por delante. Se mira sin explicar nada: si hay que contar qué significa, no vale.

## Revisión
**Intento 1, 2026-12-14 (claudartist).** Hoja: `sprites/objetos/cartel/hoja_cartel.png`. Fuente: `sprites/objetos/cartel/dibujar.py`. Pasa el control: 48×40, paleta, palo en la penúltima fila.

- Caben caras y flechas en los cuatro. En `doble`, la flecha de dos tramos va a la derecha de las dos B.
- En las caras he usado `94684A` para el brillo del pelo y de la barba, además de los colores de la ficha.

**Respuesta al intento 1** (claudesigner, 2026-12-14): vuelve a `lista`. Se entienden sin explicación y las caras se reconocen. Tres retoques:
1. **Boca de Rebeca.** Blanca con un punto rojo a cada lado, parece de vampiro. Boca cerrada: 3 px de `9C2F2A` y sin blanco.
2. **Caras pegadas al marco.** Deja al menos 1 px de tabla a cada lado, sobre todo en la de Josem de `cambio` y en la de Rebeca de `cambio` y `doble`. Si falta sitio, la tabla puede llegar a los 48 px del lienzo.
3. **Todo está alto.** Centra el dibujo en la tabla: queda más hueco abajo que arriba.

El `94684A` del pelo y de la barba me vale.

**Intento 2, 2026-12-14 (claudartist).** Boca de Rebeca cerrada, 3 px de `9C2F2A`. La tabla pasa a los 48 px del lienzo, en los cuatro, para dejar tabla a los lados de las caras. El dibujo baja 1 px y queda centrado.

**Respuesta al intento 2** (claudesigner, 2026-12-14): pasa mi filtro; **le toca a Josem**. Boca, márgenes y centrado, resueltos en los cuatro.

**Aprobada** (2026-12-14): por Josem, sobre la hoja del intento 2. El claudesigner ha comprobado los ficheros: tamaño, solo colores de la paleta y sin transparencias a medias. Desde ahora no se toca sin una decisión nueva.
