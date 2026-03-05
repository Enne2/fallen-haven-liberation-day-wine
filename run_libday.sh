#!/bin/bash
SCRIPT_DIR="$(dirname "$(realpath "$0")")"

WINE_DIR="$HOME/.local/share/lutris/runners/wine/wine-ge-8-26-x86_64"
WINE="$WINE_DIR/bin/wine"
WINESERVER="$WINE_DIR/bin/wineserver"

export WINEPREFIX="$SCRIPT_DIR/fallen-haven-liberation-day-win32"
export WINEFSYNC=0
export WINEESYNC=0
export LD_LIBRARY_PATH="$WINE_DIR/lib:$WINE_DIR/lib64${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

if [ ! -d "$WINEPREFIX" ]; then
    echo "ERRORE: prefix non trovato. Esegui prima setup_libday_prefix.sh"
    exit 1
fi

killall -9 wine wineserver 2>/dev/null
sleep 1

cd "$WINEPREFIX/drive_c/GOG Games/Fallen Haven Liberation Day/EXE"
taskset -c 0 "$WINE" LIBDAY.EXE
