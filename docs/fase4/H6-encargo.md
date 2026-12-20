# Fase 4, H6: la cámara de la sala de la cebolla, con el suelo abajo (para el 25)

El fallo es `docs/fase4/fallo-camara-sala.md`. Lo vio Josem en la consola, y la lectura del claudesigner es correcta.

**Atribución:** es un hueco del plan (arquitecto). En H3 encargué «la cámara se queda en la sala» sin decir a qué altura. La prueba `test_nivel3.gd` solo mira la x, y `cebolla.txt` mide justo una pantalla de alto, así que con ese mapa no se podía ver el fallo.

## Contrato

- `Mapa.sala()` **no cambia**. La usan `Cebolla` y `Partida` para decidir qué está dentro de la sala, y si cambiara se moverían las grabaciones.
- Solo cambia la **altura** de la cámara con la sala cerrada: el suelo de la sala va en la última fila de la pantalla, igual que en `cebolla.txt`. El suelo es la fila de debajo de la última celda de `|`:
  - `y = (fila de la última | + 2) * TILE - PANTALLA.y`, con el mismo `clamp` a `[0, tope]` de ahora. La x se queda igual.
  - Si lo pones en `Mapa` (por ejemplo, `vista_de_sala() -> Vector2`), que no haya números sueltos: `TILE` y la pantalla salen de sus constantes.
- Con `cebolla.txt` sale (192, 0), como ahora, y `test_cebolla_escena.gd` no cambia. Con `N3.txt`, la última `|` está en la fila 15 (contando desde 0), así que y = 17·16 − 240 = **32**: se ven las filas 2 a 16, del techo de la sala (fila 7) al suelo (fila 16).

## Pruebas (TDD: tienen que fallar antes del arreglo)

1. En `test_nivel3.gd`, con la sala cerrada, `camara()` vale `(sala().position.x, 32)`.
2. Una prueba con un mapa pequeño de prueba, más alto que la pantalla y con la sala más abajo: el suelo de la sala sale en la última fila de la pantalla, sin dejar de cumplir el `clamp`.
3. Siguen igual: las 4 grabaciones (N1, N2, cebolla y N3), las normativas y `test_cebolla_escena.gd`.

## Ramas y paquetes (D32: es un fallo del regalo del 25)

- **El arreglo va en el código del 25,** no encima de H5. Trabaja en el worktree `D:/data/rebe.bross-navidad` (allí está `main` en c0bd561), en una rama nueva `navidad-camara` hecha desde `main`. No hagas commits en `main` ni merges: los hace Josem.
- **El paquete del regalo** se regenera desde esa rama en `D:/data/rebe.bross/export/reyes/` (solo se cambia `rebebros.pck`) y se comprueba desde una carpeta vacía con `--auto` y `--medir`: cero líneas `falta`. La partida del 25 es la de siempre: sin la fila «Aspecto».
- **Después,** cuando Josem haya unido `navidad-camara` a `main` y `main` a `fase4-reyes`, regenera `export/actualizacion/` desde `fase4-reyes` con las mismas comprobaciones. Si al unir sale un conflicto en `escenas/nivel.gd`, para y dilo en el informe.

## Para el programador

Responde a: 325eb73

Arregla la cámara de la sala según el contrato de arriba, en la rama `navidad-camara` (sale de `main`, en el worktree de navidad), con TDD. Regenera `export/reyes/` y compruébalo desde una carpeta vacía. Para con informe en `docs/fase4/H6-informe.md`, en esa rama. La parte de `export/actualizacion/` la haces después de los merges de Josem.

## Anexo 1: la mazmorra de los sobrinos (pregunta de Josem)

Al acabar la pelea, la cámara vuelve a seguir al héroe, como en el resto del nivel, y no se queda fija. En N3 el héroe pisa la fila 15. Con `mirar_arriba_tiles = 2`, la cámara queda en y ≈ 88 (el tope es 144), y el suelo (fila 16) sale en la fila 10 de las 15 de la pantalla, así que se ve. El fondo de la mazmorra (`_dibujar_interior`) va fijo a la pantalla y ocupa todo su alto, así que no depende de la altura del mapa.

Aun así, que lo demuestre una prueba (la regla nueva de `errores.md`):

4. En `test_nivel3.gd`, con la salida abierta y el héroe de pie junto a los sobrinos (la `S`), la fila del suelo de la sala sale en pantalla: `camara().y <= 16 * 16` y `17 * 16 - camara().y <= 240`.

## Para el programador

Responde a: 325eb73

Lo mismo que arriba, más la prueba 4 del anexo 1. Esa prueba debería pasar ya antes del arreglo. Si no pasa, para y dilo en el informe.
