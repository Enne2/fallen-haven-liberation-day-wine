#!/bin/bash
# Setup prefix per Fallen Haven: Liberation Day
# Usa wine-ge-8-26 di Lutris e winetricks locale.
set -e

SCRIPT_DIR="$(dirname "$(realpath "$0")")"
INSTALLER="$SCRIPT_DIR/setup_fallen_haven_liberation_day_1.0_(21608).exe"

WINE_DIR="$HOME/.local/share/lutris/runners/wine/wine-ge-8-26-x86_64"
export WINE="$WINE_DIR/bin/wine"
WINESERVER="$WINE_DIR/bin/wineserver"
WINETRICKS="$SCRIPT_DIR/winetricks"

export WINEPREFIX="$SCRIPT_DIR/fallen-haven-liberation-day-win32"
export WINEARCH=win32
export WINEFSYNC=0
export WINEESYNC=0
export LD_LIBRARY_PATH="$WINE_DIR/lib:$WINE_DIR/lib64${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

if [ ! -f "$INSTALLER" ]; then
    echo "ERRORE: installer non trovato: $INSTALLER"
    exit 1
fi

# [1/8] Inizializza il prefix
echo "[1/8] Inizializzazione prefix win32..."
"$WINE" wineboot --init
"$WINESERVER" --wait

# [2/8] Impostare Windows 10 (necessario per l'installer GOG)
echo "[2/8] Impostazione Windows 10 per l'installer..."
"$WINE" reg add "HKLM\\Software\\Microsoft\\Windows NT\\CurrentVersion" \
    /v ProductName /t REG_SZ /d "Microsoft Windows 10" /f
"$WINE" reg add "HKLM\\Software\\Microsoft\\Windows NT\\CurrentVersion" \
    /v CurrentVersion /t REG_SZ /d "10.0" /f
"$WINE" reg add "HKLM\\Software\\Microsoft\\Windows NT\\CurrentVersion" \
    /v CurrentBuildNumber /t REG_SZ /d "19041" /f
"$WINE" reg add "HKLM\\Software\\Microsoft\\Windows\\CurrentVersion" \
    /v ProductName /t REG_SZ /d "Microsoft Windows 10" /f
"$WINE" reg add "HKLM\\Software\\Microsoft\\Windows\\CurrentVersion" \
    /v CurrentVersion /t REG_SZ /d "10.0" /f
"$WINESERVER" --wait

# [3/8] Installare il gioco tramite il GOG installer
echo "[3/8] Avvio installer GOG - seguire le istruzioni a schermo..."
"$WINE" "$INSTALLER"
"$WINESERVER" --wait

GAME_DIR="$WINEPREFIX/drive_c/GOG Games/Fallen Haven Liberation Day"
if [ ! -d "$GAME_DIR" ]; then
    echo "ERRORE: la cartella del gioco non è stata trovata dopo l'installazione."
    echo "Percorso atteso: $GAME_DIR"
    exit 1
fi
echo "Gioco installato in: $GAME_DIR"

# [4/8] Impostare Windows 95 (necessario per il gioco)
echo "[4/8] Impostazione Windows 95 per il gioco..."
"$WINE" reg add "HKLM\\Software\\Microsoft\\Windows NT\\CurrentVersion" \
    /v ProductName /t REG_SZ /d "Microsoft Windows 95" /f
"$WINE" reg add "HKLM\\Software\\Microsoft\\Windows NT\\CurrentVersion" \
    /v CurrentVersion /t REG_SZ /d "4.0" /f
"$WINE" reg add "HKLM\\Software\\Microsoft\\Windows NT\\CurrentVersion" \
    /v CurrentBuildNumber /t REG_SZ /d "950" /f
"$WINE" reg add "HKLM\\Software\\Microsoft\\Windows\\CurrentVersion" \
    /v ProductName /t REG_SZ /d "Microsoft Windows 95" /f
"$WINE" reg add "HKLM\\Software\\Microsoft\\Windows\\CurrentVersion" \
    /v CurrentVersion /t REG_SZ /d "4.0" /f
"$WINESERVER" --wait

# [5/8] Installare winetricks: jet40, mdac27, wsh57
echo "[5/8] Installazione Jet 4.0..."
"$WINETRICKS" -q jet40
echo "[5/8] Installazione MDAC 2.7..."
"$WINETRICKS" -q mdac27
echo "[5/8] Installazione WSH 5.7..."
"$WINETRICKS" -q wsh57

# [6/8] Copiare e registrare le DLL DAO 3.5 dal gioco installato
echo "[6/8] Installazione DLL DAO 3.5 dal gioco..."
DAO_DIR="$GAME_DIR/DAO"
SYS32="$WINEPREFIX/drive_c/windows/system32"

cp "$DAO_DIR/DAO350.DLL"   "$SYS32/dao350.dll"
cp "$DAO_DIR/DAO2535.TLB"  "$SYS32/dao2535.tlb"
cp "$DAO_DIR/MSJET35.DLL"  "$SYS32/msjet35.dll"
cp "$DAO_DIR/MSJINT35.DLL" "$SYS32/msjint35.dll"
cp "$DAO_DIR/MSJTER35.DLL" "$SYS32/msjter35.dll"
cp "$DAO_DIR/MSRD2X35.DLL" "$SYS32/msrd2x35.dll"
cp "$DAO_DIR/MSREPL35.DLL" "$SYS32/msrepl35.dll"
cp "$DAO_DIR/MSXBSE35.DLL" "$SYS32/msxbse35.dll"
cp "$DAO_DIR/MSPDOX35.DLL" "$SYS32/mspdox35.dll"
cp "$DAO_DIR/MSTEXT35.DLL" "$SYS32/mstext35.dll"
cp "$DAO_DIR/MSEXCL35.DLL" "$SYS32/msexcl35.dll"
cp "$DAO_DIR/MSLTUS35.DLL" "$SYS32/msltus35.dll"
cp "$DAO_DIR/MSEXCH35.DLL" "$SYS32/msexch35.dll"

"$WINE" regsvr32 /s "C:\\windows\\system32\\dao350.dll"
"$WINE" regsvr32 /s "C:\\windows\\system32\\msjet35.dll"
"$WINE" regsvr32 /s "C:\\windows\\system32\\oleaut32.dll"
"$WINE" regsvr32 /s "C:\\windows\\system32\\olepro32.dll"
"$WINESERVER" --wait

# [7/8] Impostare gli override DLL
echo "[7/8] Configurazione DLL overrides..."
for dll in dao350 msexch35 msexcl35 msjet35 msjint35 msjter35 msltus35 mspdox35 msrd2x35 msrepl35 mstext35 msxbse35; do
    "$WINE" reg add "HKCU\\Software\\Wine\\DllOverrides" /v "$dll" /t REG_SZ /d native /f
done

# [8/8] Desktop virtuale 640x480
echo "[8/8] Desktop virtuale 640x480..."
"$WINE" reg add "HKCU\\Software\\Wine\\Explorer\\Desktops" /v Default /t REG_SZ /d 640x480 /f
"$WINESERVER" --wait

echo ""
echo "=== Prefix configurato e gioco installato! ==="
echo "Prefix: $WINEPREFIX"
