#!/bin/bash
# Marvel vs. Capcom 2, native port (github.com/g-guthrie/mvc2-port-and-decomp), 32-bit build.
# Needs the player's own PlayStation 2 disc, SLUS-20486, as a .bin or .iso file in
# /roms/ports/mvc2, /roms/arcade or /roms/ps2.
# Quit: hold Select and press Start. The port's settings: press the left stick.
# Settings and the memory card: ~/.local/share/mvc2-port/
DIR="$(dirname "$(readlink -f "$0")")/mvc2"
DATA="$HOME/.local/share/mvc2-port"

controlfolder="/opt/system/Tools/PortMaster"
source "$controlfolder/control.txt"
get_controls

mkdir -p "$DATA/memcard"
exec > "$DATA/log.txt" 2>&1

DISC=
for d in "$DIR" /roms/arcade /roms/ps2 /roms2/arcade /roms2/ps2; do
  for f in "$d"/*20486*.bin "$d"/*20486*.iso; do [ -f "$f" ] && { DISC=$f; break 2; }; done
done
if [ -z "$DISC" ]; then
  echo "no disc found"
  printf '\e[2J\e[HMarvel vs. Capcom 2 needs its PlayStation 2 disc:\n\nSLUS-20486 as a .bin file in /roms/ports/mvc2\n' > /dev/tty1
  sleep 6; exit 1
fi

cd "$DATA" || exit 1
export MVC2_MEMCARD="$DATA/memcard"
export SDL_VIDEODRIVER=kmsdrm
# the menu names its own 64-bit graphics libraries, which a 32-bit program cannot load
unset SDL_VIDEO_EGL_DRIVER LD_LIBRARY_PATH LD_PRELOAD
# Select and Start close the game here, so the port's own menu moves to the left stick
c=$(sed 's/guide:[^,]*,//; s/leftstick:/guide:/' <<< "$sdl_controllerconfig")
export SDL_GAMECONTROLLERCONFIG="$c"

echo "VAR=mvc2" > ~/.config/KILLIT
sudo systemctl restart killer_daemon.service
"$DIR/mvc2" --iso "$DISC"
r=$?
sudo systemctl stop killer_daemon.service
echo "ended with $r"
