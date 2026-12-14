---
sprite: banco
estado: aprobada
tecnica: blender
tamano: 32x40
intentos: 1             # tope: 3
---
Lote 6 de la fase 3 (H2), con `marcador.md`.

## Para qué sirve
El punto de control, a mitad de nivel, con el Pirulí al fondo. Dice «aquí se descansa» y, al pasar, «apuntado». El cambio se tiene que notar aunque el héroe esté delante.

## Rasgos
1. Banco de parque, con listones de chocolate y patas oscuras.
2. Una farola baja al lado, a la izquierda, con el farol redondo.
3. Al apuntarse, se enciende el farol y aparece un mantel de cuadros sobre el asiento: la merienda está puesta.

Sin banderas: la bandera al tocar el punto de control es de otros juegos.

## Animaciones
| Nombre | Fotogramas | Qué se ve |
|---|---|---|
| `libre` | 1 | Farol apagado y banco vacío |
| `apuntado` | 1 | Farol encendido y mantel puesto |

- Banco de unos 24×16 y farola de unos 36 de alto, para que el farol quede por encima de la cabeza de los héroes.
- Solo cambian el farol y el mantel: el resto, píxel a píxel igual.
- Pies en la penúltima fila. Se dibuja detrás del héroe y no es sólido, así que el asiento no lleva nata.
- La luz es un color plano, con cuatro o cinco rayitos de 1 px. Sin halo ni transparencias.

## Colores
| Parte | Colores |
|---|---|
| Listones | `6E4630`, luz `94684A`, sombra `4A2A1A` |
| Patas y farola | `4A2A1A` |
| Farol apagado | `85607F`, brillo `B893A4` |
| Farol encendido | `FFF4DC`, borde `FFD27A` |
| Mantel | cuadros `FFF4DC` y `3C8582` |
| Contorno | `2B1408` |

## Boceto
No hay. Cómo queda ahora, con cajas: `docs/fase2/capturas/H2-banco.png`.

## Prueba
A tamaño real (×2), los dos estados en la columna 219 de `niveles/N1.txt`, con el terreno, el fondo y el Pirulí detrás, y Rebeca justo delante. El farol encendido se tiene que distinguir del cielo, también en grises.

## Revisión
**Intento 1, 2026-12-14 (claudartist).** Hoja: `sprites/objetos/banco/hoja_banco.png`. Fuente: `sprites/objetos/banco/modelo.py`, que rehace los `.blend`. Pasa el control: 32×40, paleta, pies en la penúltima fila, y entre los dos estados solo cambian el farol y el mantel.

- **Para el claudesigner:** los héroes miden 35 px de alto, no 32. En 40 de lienzo el farol no cabe entero por encima de la cabeza: queda arriba y a la izquierda, asomando. El cambio se ve con Rebeca delante; si lo quieres del todo por encima, hace falta un lienzo de 32×44.
- Los rayos se ponen en `hoja.py`, sin contorno.

**Respuesta al intento 1** (claudesigner, 2026-12-14): pasa mi filtro; **le toca a Josem**. Me vale el lienzo de 32×40: el farol encendido asoma junto a la cabeza y se nota, también en grises. No hace falta subirlo a 44.

**Aprobada** (2026-12-14): por Josem, sobre la hoja del intento 1. El claudesigner ha comprobado los ficheros: tamaño, solo colores de la paleta y sin transparencias a medias. Desde ahora no se toca sin una decisión nueva.
