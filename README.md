# Fallen Haven: Liberation Day — Linux Wine Setup

Shell scripts to install and run **Fallen Haven: Liberation Day** (GOG edition) on Linux using Wine.

## Requirements

| Dependency | Notes |
|---|---|
| [Lutris](https://lutris.net/) | with **wine-ge-8-26-x86_64** runner installed |
| GOG installer | `setup_fallen_haven_liberation_day_1.0_(21608).exe` — place it in this folder |
| [winetricks](https://github.com/Winetricks/winetricks) | copy `/usr/bin/winetricks` to this folder (see below) |
| `taskset` | part of `util-linux`, available on all major distros |

### Install wine-ge-8-26 via Lutris

Open Lutris → hamburger menu → **Manage runners** → Wine → install **wine-ge-8-26-x86_64**.

The runner will be placed at:
```
~/.local/share/lutris/runners/wine/wine-ge-8-26-x86_64/
```

### Copy winetricks locally

```bash
cp /usr/bin/winetricks ./winetricks
chmod +x ./winetricks
```

## Setup

Place the GOG installer in this folder, then run:

```bash
chmod +x setup_libday_prefix.sh run_libday.sh
./setup_libday_prefix.sh
```

The script will:

1. Create a **win32** Wine prefix at `./fallen-haven-liberation-day-win32/`
2. Set Windows version to **Windows 10** (required by the GOG installer)
3. Launch the GOG installer — **interact with it normally**, choose default install path
4. After the installer closes, switch Wine to **Windows 95** (required by the game)
5. Install `jet40`, `mdac27`, `wsh57` via winetricks
6. Copy and register the bundled **DAO 3.5** DLLs from the game's `DAO/` folder
7. Set DLL overrides to `native` for all DAO/Jet DLLs
8. Enable a **640×480 virtual desktop**

## Running the game

```bash
./run_libday.sh
```

The game runs pinned to CPU core 0 (`taskset -c 0`) for stability.

## File layout

```
LIBDAY/
├── setup_libday_prefix.sh              # one-time setup script
├── run_libday.sh                       # game launcher
├── winetricks                          # local copy (not tracked by git)
├── setup_fallen_haven_liberation_day_1.0_(21608).exe   # GOG installer (not tracked)
└── fallen-haven-liberation-day-win32/  # Wine prefix, created by setup (not tracked)
```

## Troubleshooting

**`libGL error: failed to load driver: radeonsi`** — harmless warning on AMD GPUs with outdated Mesa in Wine's bundled libs; the game still works.

**`wine client error: write: Descrittore di file errato`** — harmless Wine stderr noise when a process exits.

**Game crashes immediately** — make sure the Windows version is set to 95 (the setup script does this automatically after the installer finishes).

**winetricks not found** — copy it manually: `cp /usr/bin/winetricks ./winetricks`

## Why these specific settings

| Setting | Reason |
|---|---|
| `WINEARCH=win32` | The game is a 16/32-bit Win95 game; a 64-bit prefix breaks it |
| Windows 10 for installer | The GOG installer refuses to run on Win95/98 |
| Windows 95 for game | The game checks the OS version at startup |
| `jet40` / `mdac27` / `wsh57` | The game database engine requires Jet 4.0 and MDAC |
| DAO 3.5 DLLs | GOG bundles them in `DAO/`; they must be in `system32` and registered |
| `taskset -c 0` | Prevents multi-core timing issues common in old Win9x games |
| Virtual desktop 640×480 | Keeps the game contained and prevents resolution switching issues |
| `WINEFSYNC=0` / `WINEESYNC=0` | Disabled to avoid sync-related hangs with this old game |

## License

Scripts in this repository are released under the [MIT License](LICENSE).  
Fallen Haven: Liberation Day is © 1997 Take-Two Interactive / 2K Games. This repository contains no game files.
