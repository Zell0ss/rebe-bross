Responde a: 2b6c605

# Fase 4, H5: la actualización para Reyes (el aspecto nuevo, D29)

Josem, 2026-12-20: «tenemos los gráficos nuevos, ¿empezamos ya?». D32 deja D29 como actualización para Reyes, y su ficha está aprobada: `docs/arte/fichas/heroes-nuevo.md`, con las 40, y la bufanda de Rebe retocada (`2b6c605`). La viabilidad está en `docs/decisiones.md`, D29.

## Lo que no se toca

- **El paquete del 25:** `export/reyes/` es el que está en la tarjeta. No se rehace. La actualización va en **`export/actualizacion/`**, con la misma estructura (`ports/rebebros/rebebros.pck` y el lanzador).
- **Las partidas del 25:** la actualización se copia encima, y la partida guardada de los sobrinos tiene que seguir valiendo.

## Contrato

1. **Dibujos:** `sprites/personajes/nuevo/rebe/` y `nuevo/josem/`, con los nombres del clásico. Para el aspecto nuevo, el juego cambia la `carpeta` de `[rebe]` y `[josem]` por la de `nuevo/`, sin tocar `animaciones.cfg`. Valen el nivel, la portada, la intro y los héroes sentados de la mazmorra. La consola en primer plano se queda como está.
2. **Completo o nada:** al cargar, si a `nuevo/` le falta un fichero, o alguno no mide 38×36, el aspecto nuevo no se ofrece y se avisa en el registro.
3. **`Guardado`:** `var aspecto := "clasico"` en `[preferencias]`, junto a `musica`. Un valor raro, o un fichero sin él (el del 25), da «clasico», sin error. `empezar_de_cero()` no lo toca.
4. **Portada:** acciones nuevas `arriba` y `abajo` (la cruceta). Dos filas: la de siempre («Seguir / Empezar de cero», o «Pulsa B» sin partida) y debajo `Aspecto: < Clásico >` / `< Nuevo >`, que se cambia con ← → cuando está elegida. Se guarda al cambiarla. La fila de la música (D30) se queda solo en la pausa.

## Pruebas pedidas

- Con «nuevo», los héroes del nivel cargan de `nuevo/`; con «clásico», como siempre.
- A `nuevo/` le falta un fichero (en una copia temporal): no se ofrece y la portada no enseña la fila.
- **Compatibilidad:** un `partida.cfg` como el del 25 (`[partida]`, `[cosas]` y `[preferencias] musica`) sigue con su partida, su música y aspecto «clasico».
- El aspecto sobrevive a cerrar y abrir, y a «Empezar de cero».
- En la portada, arriba y abajo cambian de fila, y ← → en la fila del aspecto no tocan la otra.
- Las cuatro grabaciones, iguales, y las normativas sin tocar (`test_sprites.gd` sigue exigiendo 38×36 al clásico).

## Para el programador

Responde a: 2b6c605

1. Haz H5 en `fase4-reyes`, prueba primero y código después. Para con el informe.
2. Paquete en `export/actualizacion/`, comprobado desde una carpeta vacía, sin líneas `falta`. **No toques `export/reyes/`.**
3. La medida en la consola, con el lanzador `medir` y el aspecto nuevo, la pido después: los dibujos nuevos no deberían cambiar los 60, pero se comprueba.
