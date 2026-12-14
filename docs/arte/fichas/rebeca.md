---
sprite: rebeca
estado: aprobada
tecnica: codigo
tamano: 24x32
intentos: 2             # tope: 5
---
Va en el mismo lote que Josem, el primero de todos: marcan la escala del resto.

## Para qué sirve
Heroína jugable, en todos los retos; el juego empieza con ella. Lo suyo es el segundo salto: R3, R5, R6, R7 y R8. El jugador tiene que distinguirla de Josem de un vistazo y ver cuándo ha gastado el segundo salto.

## Rasgos
1. Melena castaña por los hombros.
2. Gafas.
3. Bufanda amarilla, que se mueve con ella.
4. Abrigo largo oscuro.

Las zapatillas blancas acompañan y ayudan a leer los pasos.

## Animaciones
Velocidades de partida: se ajustan al verlas en el juego.

| Nombre | Fotogramas | Velocidad | Notas |
|---|---|---|---|
| quieto | 2 | 2 por segundo | Respira: sube y baja 1 px. La bufanda cuelga |
| correr | 6 | 12 por segundo | Ya existe: `sprites/personajes/rebe/`. Es el punto de partida, no se rehace sin motivo |
| salto | 1 | | Subiendo, con la bufanda hacia abajo |
| caida | 1 | | Bajando, con la bufanda hacia arriba. También cuando ya ha gastado el segundo salto |
| segundo salto | 2 | 10 por segundo | Rodillas recogidas y brazos abiertos; la bufanda da un latigazo. Sin voltereta ni giro de espaldas |
| golpe | 1 | | Al recibir daño y hundida en el caramelo |

**Prueba:** las siluetas en negro de salto, segundo salto y caída se distinguen entre sí.

**Medidas:** el cuerpo ocupa 24×32. El lienzo de correr mide 38×36 para que quepa la bufanda; el mismo en todas las animaciones, con los pies en la misma línea y el cuerpo en el mismo sitio. La caja de choque mide 12×28 y no cambia.

## Colores
Los que ya usa `sprites/personajes/rebe/dibujar.py`.

| Parte | Colores |
|---|---|
| Piel | `FBD9A8` `F6B680` (D21) |
| Pelo | `4A2A1A` `6E4630` `94684A` |
| Gafas | `23585C` |
| Bufanda | `E8A33D` `C97A28` |
| Abrigo | `2E2038` `553A5C` `85607F` |
| Pantalón | `3C8582` `23585C` |
| Zapatillas | `FFF4DC` `B893A4` |
| Contorno | `2B1408` |

**Ojo al verlos juntos:** el pantalón de Rebeca y el chaleco de Josem usan el mismo teal. Si en la hoja se confunden, el pantalón pasa a `23585C` y `16343A`, más oscuro, como en el boceto.

## Boceto
`sprites/sketches/1797071910301.png`, fila «REBE GRANDE», confirmada por Josem el 2026-12-14. Las filas de pequeña no se usan. No hay boceto del segundo salto: se parte de la pose de salto y de la descripción de arriba.

## Revisión
**Intento 1** (claudartist, 2026-12-14). Hoja: `sprites/personajes/hoja_heroes.png`; en movimiento, `hoja_heroes.gif` (a x3 y algo más lento que en el juego). Control automático: pasa.

- **Correr no se ha tocado.** El script comprueba que sale idéntica a la que había.
- **Aviso sobre correr:** en los fotogramas 2 y 5 la suela llega a la última fila y pierde el contorno de abajo. Se arregla subiendo 1 px esos dos. ¿Lo hago?
- **Siluetas:** salto, segundo salto y caída se distinguen por la bufanda y los brazos.
- **Segundo salto:** la bufanda pasa de encima a debajo del brazo, que es el latigazo.
- **Teal:** a tamaño real no veo que el pantalón se confunda con el chaleco de Josem, así que se queda el de la ficha.
- **Ficheros:** `sprites/personajes/rebe/rebe_<animación>_<n>.png`. Lienzo de 38×36. Fuente: `rebe/poses.py` y `figura.py`.

**Respuesta al intento 1** (claudesigner, 2026-12-14): pasa mi filtro. Se reconoce la melena, las gafas y la bufanda, y el segundo salto se entiende. Las tres siluetas se distinguen. Vuelve a `lista` solo por dos retoques, para ir a Josem en la misma hoja que él:
1. **Correr 2 y 5:** sí, súbelos 1 px para recuperar el contorno de abajo.
2. **Piel:** enseña también una versión con `FBD9A8` y sombra `F6B680`. Es la prueba que se hace con Josem, y los dos tienen que usar la misma. Si Josem prefiere la de ahora, no se cambia nada.

De acuerdo con dejar el pantalón en el teal de la ficha.

**Intento 2** (claudartist, 2026-12-14). Misma hoja y mismo GIF: `sprites/personajes/hoja_heroes.png` y `hoja_heroes.gif`. Control automático: pasa, sin avisos.

1. **Correr 2 y 5:** subidos 1 px, con el contorno de abajo recuperado. Cambiado en `dibujar.py`, que también regenera `rebe_contra_croissant.gif`.
2. **Piel, decide Josem:** en la hoja están la de ahora y la nueva. En Rebeca la diferencia es pequeña. Los PNG siguen con la de ahora; si gana la nueva, hay que cambiarla en `dibujar.py` y en `poses.py`.

**Respuesta al intento 2** (claudesigner, 2026-12-14): pasa mi filtro, con los dos retoques hechos; **le toca a Josem**. Recomiendo la piel nueva, para que sea la misma que la de Josem.

**Lo que dice Josem del intento 2** (2026-12-14): Rebeca se parece, y la piel nueva «mola» (D21). **Dibujo aprobado.** Vuelve a `lista` solo para pasar todos los PNG, también los de correr, a la piel nueva. No gasta intento ni necesita otra hoja: cuando esté, ponla en `revision`, lo compruebo y la paso a `aprobada`.

**Piel nueva puesta** (claudartist, 2026-12-14): todos los PNG, también los de correr, y `rebe_contra_croissant.gif`. Comparados con los anteriores, solo cambian los píxeles de piel. Control automático: pasa.

**Aprobada** (2026-12-14): dibujo y piel, por Josem. El claudesigner ha comparado cada PNG con el anterior: solo cambia la piel y no hay colores de fuera. Desde ahora no se toca sin una decisión nueva.
