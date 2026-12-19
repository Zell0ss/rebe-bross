# Smoke test de la fase 1

Prueba desechable: ¿corre Godot a 60 fps en la Penny Arcade y responden los botones? No es código del juego.

Desde esta carpeta, con el Godot 4.7.2 de consola:

    <godot> --headless --path . --import
    <godot> --headless --path . -- --auto          # test: salta sola y sale con 0 o 1
    <godot> --headless --path . --export-pack "Consola arm64" <repo>/export/smoke/ports/rebesmoke/smoke.pck

## Copia a la SD

| De `export/smoke/` | A la SD |
|---|---|
| `ports/rebesmoke/` | `ports/rebesmoke/` |
| `ports/RebeSmoke.sh` | `ROMS/Ports/` (esta carpeta hay que crearla a mano; ver `docs/rutinas/instalar-muos-y-smoke.md`) |
| `PortMaster-libs/*.squashfs` | `MUOS/PortMaster/libs/` |

El lanzador y `ports/rebesmoke/` van en la **misma tarjeta**: PortMaster deduce la ruta del juego a partir
de dónde está el lanzador. Los runtimes van siempre en la SD1 (`/mnt/mmc`).

## Comprobado en el PC (2026-12-13)

El `.pck` exportado con Godot 4.7.2 carga y pasa el test en Godot 4.7.1 (Windows), sin ventana y con
Compatibility. No dice nada del rendimiento ni de los botones en la consola.

## En la consola

Cruceta mueve, A o B saltan, R1 añade 50 sprites, L1 los quita, Start+Select sale.

1. Jugar un minuto sin sprites. 2. Pulsar cada botón y ver qué número sale. 3. Pulsar R1 hasta que baje de 60 fps.
4. Salir y traer `ports/rebesmoke/log.txt`.

**Pasa** si mantiene unos 60 fps sin sprites y con 50, arranca en un tiempo razonable y los botones responden.
**Si no pasa,** se prueba con Godot 4.3 (D8).

## El juego entero (Reyes)

El paquete está en `export/reyes/`. Se copia igual que el del nivel 1, en el mismo sitio, así que **lo sustituye**:

| De `export/reyes/` | A la SD |
|---|---|
| `ports/rebebros/rebebros.pck` | `ports/rebebros/` |
| `ports/Rebe Bross.sh` | `ROMS/Ports/` |
| `PortMaster-libs/*.squashfs` | `MUOS/PortMaster/libs/` (si ya están del nivel 1, no hace falta) |

Qué probar:

1. Los tres niveles seguidos, hasta «FIN».
2. Al acabar el nivel 1, salir con Start+Select, volver a entrar y elegir «Seguir»: empieza en el 2.
3. Que suene la música en cada parte: nivel 2, la cebolla y los sobrinos.
4. Traer `ports/rebebros/log.txt`: ahí salen los fps (`NIVEL fps=`). Pasa con unos 60.

**Antes de regalarla, borra `ports/rebebros/conf/`:** ahí se guarda la partida, y si no, se encontrarán la tuya empezada.
