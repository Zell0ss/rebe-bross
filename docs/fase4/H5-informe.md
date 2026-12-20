Responde a: e3d0b6a

# Fase 4, H5: el aspecto nuevo de los héroes (D29)

## Hecho

- **Dibujos:** con «nuevo», `[rebe]` y `[josem]` cargan de `sprites/personajes/nuevo/`; `animaciones.cfg` no cambia. Valen nivel, portada, intro y mazmorra (todos leen los dibujos del nivel). La consola, como estaba.
- **Completo o nada:** `Sprites.faltan_del_aspecto_nuevo()` comprueba las 40 y que midan 38×36; si falta algo, la portada no enseña la fila, se juega con el clásico y el registro lo dice (`ASPECTO no se ofrece el nuevo: …`).
- **Guardado:** `aspecto` en `[preferencias]`; raro o ausente, «clasico». «Empezar de cero» no lo toca.
- **Portada:** acciones `arriba` y `abajo` (cruceta); segunda fila `Aspecto: < Clásico >`, se guarda al cambiarla. En esa fila A no elige nada. Sin partida, B empieza desde cualquiera de las dos.
- **Pruebas:** `test_aspecto.gd` (12), con la compatibilidad de un `partida.cfg` del 25. Suite **420/420**; grabaciones y normativas sin tocar.
- **Fotos** en ventana real: portada con Clásico, con Nuevo y el nivel con el nuevo. Bien.
- **Paquete:** `export/actualizacion/` (pck 7 897 200 B, los dos lanzadores). Desde carpeta vacía: `--auto` (avance=162) y `--medir` (`fps=60.0`), 0 líneas `falta` o `ASPECTO`; `nuevo/retoque/` fuera. `export/reyes/` sin tocar.

## Gasto
Ninguno.

## Desviaciones
- Los `.import` del aspecto nuevo (incluidos los de `retoque/`) van en un commit aparte.

## Decisiones que necesito
Ninguna. Falta la medida en la consola con el aspecto nuevo: con `--medir` se usa el aspecto guardado en `conf/`, así que hay que elegir «Nuevo» en la portada antes de lanzar «medir».
