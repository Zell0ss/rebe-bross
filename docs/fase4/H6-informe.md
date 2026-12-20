Responde a: 325eb73

# Fase 4, H6: la cámara de la sala de la cebolla

## Hecho
- Rama `navidad-camara` desde `main` (c0bd561), en el worktree de navidad. Con la sala cerrada, la altura de la cámara es `(fila de la última | + 2) * TILE - PANTALLA.y`, con el `clamp` de siempre; la x, igual. `Mapa.sala()` no cambia. En N3 da y = 32; en `cebolla.txt`, (192, 0).
- Pruebas en `test_nivel3.gd`: N3 (y = 32) y mapa de prueba más alto, las dos fallaban antes; la de la mazmorra (anexo 1) **ya pasaba antes** del arreglo. Suite **411/411**; grabaciones, normativas y `test_cebolla_escena.gd` sin tocar.
- Foto en ventana real de la sala del N3: se ven el héroe, la cebolla y el suelo abajo.
- `export/reyes/` (en `D:/data/rebe.bross`): solo cambia `rebebros.pck` (7 857 688 B). Desde carpeta vacía, `--auto` (avance=162) y `--medir` (`fps=60.0`), 0 líneas `falta`. Sin la fila «Aspecto».

## Gasto
Ninguno.

## Desviaciones
- Había borrado la carpeta `rebe.bross-navidad` (Josem lo pidió) antes de llegar el encargo; la he vuelto a crear.

## Decisiones que necesito
Ninguna. Pendiente de Josem: copiar el `.pck` a la tarjeta y unir `navidad-camara` a `main` y `main` a `fase4-reyes`. Después rehago `export/actualizacion/`.

## Anexo: merges y la actualización

Responde a: 7a1bc46

- Josem pidió que hiciera yo los merges (2026-12-20): `navidad-camara` → `main` (avance rápido, 8cd47a1) y `main` → `fase4-reyes` (3137527). Sin conflictos. Sin push.
- Copiado el `rebebros.pck` del regalo (`export/reyes/`) a la tarjeta (`F:`), comprobado con sha256. La tarjeta llevaba el de la actualización; `conf/` sin tocar.
- En `fase4-reyes`: **423/423**. `export/actualizacion/` rehecho (7 897 360 B); desde carpeta vacía, `--auto` (avance=162) y `--medir` (`fps=60.0`), 0 líneas `falta`.
- Queda de Josem: probar en la consola la pelea del N3 y la mazmorra hasta «FIN», y borrar `ports/rebebros/conf/` antes de regalarla.
