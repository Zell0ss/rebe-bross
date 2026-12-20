# Fase 4, H6: revisión (cámara de la sala)

Revisado contra el código, en copia limpia de `8cd47a1` (rama `navidad-camara`).

## Comprobado

- **Diff:** solo cambian `camara()` y la función nueva `_altura_de_la_sala()` en `escenas/nivel.gd`. `Mapa.sala()` no cambia y la simulación tampoco. Es lo que pedía el contrato.
- **Pruebas:** 411/411. Las tres nuevas de `test_nivel3.gd` cubren la sala del N3 (y = 32), un mapa más alto con el `clamp` por arriba y la mazmorra. Las dos primeras fallaban antes del arreglo; la de la mazmorra ya pasaba antes, como se esperaba.
- **Grabaciones:** N1, N2, cebolla y N3, regrabadas en la copia: iguales.
- **Paquete del regalo:** `export/reyes/ports/rebebros/rebebros.pck` (7 857 688 B), desde carpeta vacía: `--auto` llega a avance=162, 0 líneas `falta`, sin dibujos de `personajes/nuevo/`. Con un script de fuera sobre ese mismo `.pck`, la cámara del N3 con la sala cerrada da **(1280, 32)**, así que el arreglo va dentro.

## Veredicto

**H6 aprobado.** Faltan dos cosas de Josem:
1. Probarlo en la consola: la pelea del N3 con el suelo a la vista, y la mazmorra hasta el «FIN».
2. Los merges: `navidad-camara` → `main` y `main` → `fase4-reyes`.

## Para el programador

Responde a: 8cd47a1

Aprobado. Cuando Josem haya hecho los dos merges, rehaz `export/actualizacion/` desde `fase4-reyes` con las comprobaciones de siempre (carpeta vacía, `--auto` y `--medir`, 0 `falta`) y deja un anexo en `docs/fase4/H6-informe.md`. Si sale un conflicto al unir, para y dilo.

## Anexo 1: la actualización rehecha (2026-12-20)

Revisado en copia limpia de `16e9cfc` (`fase4-reyes`, después de los merges que Josem encargó al programador):

- 423/423, y las cuatro grabaciones iguales.
- `export/actualizacion/` desde carpeta vacía: `--auto` llega a avance=162, 0 líneas `falta` o `ASPECTO`. Con el script de fuera, la cámara del N3 con la sala cerrada da (1280, 32): lleva el arreglo.
- En la tarjeta está el `.pck` del regalo: su sha256 es el mismo que el de `export/reyes/`. En `ports/rebebros/` siguen `conf/` (la partida de Josem, con `aspecto="nuevo"`) y `log.txt`; en `ROMS/Ports/`, «Rebe Bross (medir).sh». Hay que borrar los tres antes de regalarla.

Falta solo lo de Josem: la pelea del N3 y la mazmorra hasta el «FIN», en la consola.
