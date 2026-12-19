# Instalar muOS en la tarjeta y meter el smoke test

Hecho y comprobado el 2026-12-18: el smoke test **funciona en la Penny Arcade** (RG35XX 2024, muOS con PortMaster 2026.06.23).
El mismo procedimiento sirve para `export/nivel1/` y `export/reyes/` (ver el final).

La tarjeta con el sistema de fábrica de Anbernic **no sirve**: el proyecto exige muOS (D1). Guarda la copia de fábrica
(la nuestra está en `D:\ROMS\OriginalGames`) y no la toques; es el seguro por si algo sale mal.

## 1. Instalar muOS en una tarjeta vacía

1. En https://muos.dev/devices elegir el dispositivo **RG35XX 2024** y bajar la imagen.
2. Grabarla con **Raspberry Pi Imager** (o balenaEtcher/Rufus):
   - Sistema operativo: abajo del todo, **«Usar personalizado»**, y el fichero de muOS (descomprimido si es `.zip`).
   - Almacenamiento: la tarjeta **vacía**. Comprobar letra y tamaño: se borra todo.
   - Si ofrece «personalización» (Wi-Fi, usuario…), decir que **no**: es cosa de Raspberry Pi.
3. Windows dirá que hay unidades sin formato. **Cancelar, no formatear.** Solo se ve la partición grande
   (exFAT, etiqueta `MustardOS`).
4. Tarjeta en la ranura **SD1** (la de arranque) y encender. Sale el **instalador de muOS**, no el sistema:
   seis iconos (Date & Time, Language, Profiles, Input Tester, Shutdown, Install).
5. Ajustar fecha y hora, y elegir **Install**. Tarda unos minutos: no apagar ni sacar la tarjeta.
   Después arranca el menú normal de muOS.
6. **PortMaster ya viene dentro**, en Applications. No hay que instalarlo.

## 2. Copiar el smoke test

Apagar desde el menú de muOS (Shutdown), sacar la tarjeta y mirarla en el PC (aquí es la unidad `F:`).
Desde `export/smoke/`:

| De | A la tarjeta |
|---|---|
| `ports/rebesmoke/` (carpeta entera) | `ports/rebesmoke/` |
| `ports/RebeSmoke.sh` | `ROMS/Ports/` |
| `PortMaster-libs/*.squashfs` (los dos) | `MUOS/PortMaster/libs/` |

**La carpeta `ROMS/Ports/` no existe en una muOS recién instalada: hay que crearla a mano**, con esa
mayúscula. Es la única carpeta que hubo que crear; `ports/` y `MUOS/PortMaster/libs/` ya existen.

- El `.sh` y `ports/rebesmoke/` van en la **misma tarjeta**.
- Los dos `.squashfs` (`godot_4.7.1` y `weston_pkg_0.2`) son necesarios: la consola no tiene Wi-Fi y no los descarga.
  Si faltan, el lanzador lo dice en pantalla y en `log.txt`.

## 3. Probar

1. Expulsar la tarjeta desde Windows, ponerla en SD1 y encender.
2. Buscar «RebeSmoke» en el menú de ports (Explore content → Ports).
   Si no aparece: abrir la app PortMaster, salir y reiniciar la consola (muOS reescanea al arrancar).
3. Controles y criterio de «pasa»: ver `pruebas/smoke/README.md`.
4. Si falla: apagar, sacar la tarjeta y leer `ports/rebesmoke/log.txt`.

## El juego entero

Igual, con `export/reyes/` (o `export/nivel1/`): `ports/rebebros/` → `ports/rebebros/`,
`ports/Rebe Bross.sh` → `ROMS/Ports/`, y los `.squashfs` solo si no están ya.
Antes de regalarla, borrar `ports/rebebros/conf/` (ahí se guarda la partida).
