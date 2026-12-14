# Rebe Bross en la consola

## Preparar el paquete

Desde la raíz del repo, lo de `## Comandos` de `CLAUDE.md`: exportar a `export/nivel1/` y copiar allí el lanzador.

    <godot> --headless --path . --export-pack "Consola arm64" export/nivel1/ports/rebebros/rebebros.pck
    cp "port/Rebe Bross.sh" export/nivel1/ports/

## Copiar a la SD

Con la consola apagada y la tarjeta en el PC:

| De `export/nivel1/` | A la SD |
|---|---|
| `ports/rebebros/` (la carpeta entera) | `ports/rebebros/` |
| `ports/Rebe Bross.sh` | `ROMS/Ports/` (por confirmar el nombre de la carpeta en la consola) |
| `PortMaster-libs/*.squashfs` | `MUOS/PortMaster/libs/` |

- El lanzador y `ports/rebebros/` van en la **misma tarjeta**: PortMaster deduce la ruta del juego a partir de dónde
  está el lanzador. Los runtimes van siempre en la SD1 (`/mnt/mmc`).
- Si ya había un `RebeBros.sh` en la tarjeta, hay que borrarlo: saldría repetido en el menú.
- Los dos runtimes (`godot_4.7.1` y `weston_pkg_0.2`) solo se copian la primera vez.

## En la consola

Sale en Ports como «Rebe Bross». Cruceta mueve, B salta, A embiste (Josem), R1 cambia de héroe, Start pausa y
Start+Select sale.

Si no arranca o va mal, traer `ports/rebebros/log.txt`: lleva el motivo y los fps cada 5 s.

## Sin probar

Nada de esto se ha probado aún en la consola. Antes va la prueba de `pruebas/smoke/README.md`.
