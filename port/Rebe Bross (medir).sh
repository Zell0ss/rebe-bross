#!/bin/bash
# Lanzador de Rebe Bross (medir): rejuega solo el nivel 1 (la grabacion del bot) y escribe los fps en log_medir.txt. Sin guardar. Estructura estandar de los ports Godot 4 + Westonpack de PortMaster.
XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
for controlfolder in /opt/system/Tools/PortMaster /opt/tools/PortMaster "$XDG_DATA_HOME/PortMaster" /roms/ports/PortMaster; do
  [ -d "$controlfolder" ] && break
done
source "$controlfolder/control.txt"
[ -f "$controlfolder/mod_${CFW_NAME}.txt" ] && source "$controlfolder/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR="/$directory/ports/rebebros"
godot_runtime="godot_4.7.1"
godot_bin="godot471.$DEVICE_ARCH"
weston_runtime="weston_pkg_0.2"
godot_dir=/tmp/godot
weston_dir=/tmp/weston

cd "$GAMEDIR" || exit 1
mkdir -p conf
> log_medir.txt && exec > >(tee log_medir.txt) 2>&1
echo "REBEBROS cfw=$CFW_NAME dispositivo=$DEVICE_NAME pantalla=${DISPLAY_WIDTH}x${DISPLAY_HEIGHT}"
free -m

# La consola no tiene Wi-Fi: los runtimes se copian a mano, no se descargan.
for r in "$godot_runtime" "$weston_runtime"; do
  if [ ! -f "$controlfolder/libs/$r.squashfs" ]; then
    echo "REBEBROS falta $controlfolder/libs/$r.squashfs"
    pm_message "Falta el runtime $r.squashfs en PortMaster/libs"
    sleep 8
    exit 1
  fi
done

desmontar() {
  [ "$PM_CAN_MOUNT" = "N" ] && return
  $ESUDO umount "$godot_dir" 2>/dev/null
  $ESUDO umount "$weston_dir" 2>/dev/null
}
$ESUDO mkdir -p "$godot_dir" "$weston_dir"
desmontar
$ESUDO mount "$controlfolder/libs/$godot_runtime.squashfs" "$godot_dir"
$ESUDO mount "$controlfolder/libs/$weston_runtime.squashfs" "$weston_dir"

$GPTOKEYB2 "godot471" -x &
pm_platform_helper "$godot_dir/$godot_bin"

$ESUDO env CRUSTY_BLOCK_INPUT=1 \
  "$weston_dir/westonwrap.sh" headless noop kiosk crusty_x11egl \
  XDG_DATA_HOME="$GAMEDIR/conf" "$godot_dir/$godot_bin" \
  --resolution "${DISPLAY_WIDTH}x${DISPLAY_HEIGHT}" -f \
  --rendering-driver opengl3_es --audio-driver ALSA --main-pack "$GAMEDIR/rebebros.pck" -- --medir

$ESUDO "$weston_dir/westonwrap.sh" cleanup
desmontar
pm_finish
