# UnRen-forall-performance

A high-performance, offline edition of the multilingual **UnRen** toolkit for [Ren'Py](https://www.renpy.org/) visual novels (Ren'Py 6, 7, and 8+).

Forked from [Lurmel/UnRen-forall](https://github.com/Lurmel/UnRen-forall) (`la_0.92 / le_9.8.26 / cu_9.8.26`).  
Original UnRen script creation and maintenance credits go to **JoeLurmel**, **Sam**, **Gideon**, and **VepsrP** on F95zone.

---

## Quick Start

1. Download the repository files (keep `UnRen-cfg.txt` in the same folder as the `.bat` scripts if you want custom defaults).
2. Run **`UnRen-current.bat`** (Ren'Py 8+; automatically hands off to **`UnRen-legacy.bat`** if Ren'Py ≤ 7 is detected), **`UnRen-legacy.bat`** (Ren'Py ≤ 7), or **`UnRen-forall.bat`** (auto-detects version):
   * **Option A:** Place the `.bat` file in the game's root folder (the folder containing `game/` and the game `.exe`) and double-click it.
   * **Option B:** Run the script from anywhere and drag & drop the game folder into the console window.
   * **Option C (Right-Click Menu):** Run option **`+`** from the script menu to add **Run UnRen** to the Windows Explorer folder context menu (use **`-`** to remove it).
3. Enter one or more option keys (for example `12` or `12acefg`), or press **Enter** to run the configured default sequence.

---

## Repository Files

| Path | Purpose |
| :--- | :--- |
| **`UnRen-current.bat`** | High-performance toolkit for modern Ren'Py games (Ren'Py 8+, Python 3, `unrpyc` v2.0.4). Automatically launches `UnRen-legacy.bat` if Ren'Py ≤ 7 is detected. |
| **`UnRen-legacy.bat`** | High-performance toolkit for legacy Ren'Py games (Ren'Py ≤ 7, Python 2, `unrpyc` v1.3.2). |
| **`UnRen-forall.bat`** | All-in-one launcher that detects the Ren'Py version and invokes the matching script, plus version-independent tweaks. |
| **`UnRen-cfg.txt`** | Optional configuration file loaded from the script's directory to customize language, defaults, and automation flags. |
| **`src/`** | Modular source templates (`src/bat/`) and raw Python, Ren'Py, and `unrpyc` payloads (`src/payloads/`). |
| **`build.py`** | Deterministic build script that packs CABs, Base64-encodes payloads, validates syntax/labels/translations, and generates the three `.bat` files. |
| **`AGENTS.md`** | Technical architecture, build instructions, and batch/payload maintenance guide for contributors and AI agents. |

---

## Key Performance & Reliability Improvements

### 1. Instant Startup (< 1s vs ~8–10s)
* **Reordered batch layout across all three scripts:** Hot subroutines (`:elog`, `:center`, `:CheckLanguage`, `:CheckPythonSystem`, `:CheckRenpyVersion`, etc.) sit ahead of embedded Base64 payloads, eliminating linear `cmd.exe` `call :label` file seeking.
* **Slimmed version-specific payloads:** Each worker script embeds only its matching Python/Ren'Py payloads (`UnRen-current.bat` carries Python 3 `rpatool` + `unrpyc` v2.0.4; `UnRen-legacy.bat` carries Python 2 `rpatool` + `unrpyc` v1.3.2).
* **Zero-spawn OS, time, and path checks:** Replaced `wmic`/`powershell` timestamp calls with native `%DATE%`/`%TIME%`, fast-pathed Windows 10/11 detection via `curl.exe`, and added an in-memory path pre-check skipping up to 28 `findstr.exe` calls on clean paths.
* **Faster console formatting & Python lookup:** Replaced `call set` ANSI stripping with delayed expansion, replaced `:center`'s linear scan with an 8-step binary search, and probed standard Python install directories before calling `py.exe --list` or `where.exe`.

### 2. Multi-Threaded Sequential RPA Extraction (`rpatool`)
* **100% sequential disk reads:** Sorts archive entries by byte offset before reading.
* **Async parallel writes:** Decouples reads from disk writes using 6 worker threads and a bounded 64 MB queue (`threading.Condition` + `collections.deque`), with destination directories pre-created once up-front.
* **Fast Option `5` (`1 + 2`) & `altrpatool.py` fallback:** Option `5` uses Option `1`'s fast multi-threaded `rpatool` (falling back to `altrpatool` automatically on modified archives), leaving Option `3` dedicated to `renpy.loader` (`rpatool2`). Standard `-o <dir> -x <archive>` calls skip heavy stdlib imports; `altrpatool.py` caches open file handles and is decoded on demand.
* **Mixed-extension archive support:** Scans all archive extensions together (`.rpa`, `.jas`, and custom `RPA-`/`RWA-`/`SVAC-` archives) without stopping at the first extension, while automatically skipping `0x52_URM.rpa`.
* **Pre-unpack disk space warnings:** Reads archive index footers up-front (falling back to archive file size for encrypted/custom formats) to estimate unpacked on-disk size before extracting. Warns if free space is insufficient, offers to switch to deleting archives after extraction when doing so makes the biggest archive fit on the same drive, and checks each chosen archive individually in Select (`S`) mode.
* **Out-of-space recovery & rollback:** Eliminates the multi-threaded writer deadlock when disk space runs out (even when the log file sits on the same full drive). Across all extractors (`rpatool`, `rpatool2`, `altrpatool`), pauses cleanly on disk-full errors and lets you free space and press **Y** to resume where extraction stopped, or press **N** to cancel and remove newly extracted files and folders (listing any created folders that remain if some files cannot be deleted automatically) while keeping original `.rpa` archives intact.

### 3. Single-Invocation Batch Decompilation (`unrpyc`)
* **Directory batch streaming (v2.0.4 & v1.3.2):** Passes `"game"` to `unrpyc.py` (`--unren`) in a single invocation instead of spawning `python.exe` per `.rpyc`/`.rpymc` file—now supported on both Ren'Py 8+ (`v2.0.4`) and Ren'Py ≤ 7 (`v1.3.2`).
* **Always-on custom SL displayable discovery:** Automatically scans `game/` for `renpy.register_sl_displayable` definitions before decompiling and fixes an upstream `sl2decompiler.py` `NoneType` crash when unregistered displayables appear alongside custom names.
* **Upstream regression & reliability fixes:**
  * Fixed the `unrpyc` v2.0.3 `run_workers` regression that spawned `multiprocessing.Pool(1)` and IPC pipes for single-worker runs, and fixed single-core CPU `choices` handling in `v1.3.2`.
  * Capped `pickle_detect_python2` in `renpycompat.py` to the first 512 bytes (previously disassembled 100% of every Python 3 `.rpyc` pickle, ~15× slower than unpickling).
  * Added `.rpymc` handling in `--unren` mode, fixed Python 3 `decrypt_hex`, added safe single-threaded fallback when embedded game Python lacks `multiprocessing`, and ensured `unrpyc.py` returns a non-zero exit code when any file fails decompilation.

### 4. Path Safety, Auto-Detection & Clean Offline Operation
* **Special characters in folder names:** Safely handles parentheses, `&`, and `!` in game paths via delayed expansion, flat `goto` guards, and safe PowerShell `Start-Process -Verb RunAs` escaping.
* **Automatic subfolder detection:** If launched in a wrapper folder (e.g. after extracting an archive), automatically searches 1–2 levels deep for `game/`, `lib/`, or `renpy/` with zero extra process spawns.
* **Automatic legacy handoff:** If `UnRen-current.bat` detects a Ren'Py < 8 game (at startup or when switching directories via option `o`) and `UnRen-legacy.bat` is in the same folder, it automatically launches `UnRen-legacy.bat` in the same terminal window with the detected game path and debug flags preserved.
* **Offline & non-invasive:** Dead auto-updater routines and console font/registry tweaks have been removed so your scripts and console font settings are never modified automatically. Explicit user-triggered mod downloads (`h`–`k`, `p`) enforce TLS 1.2.
* **Complete backup handling:** Option `r` (restore) and option `s` (delete backups) cover `*.*.org` so custom archive backups (`.jas.org`, `.arc.org`, etc.) and `.rpym.org` are handled alongside `.rpa.org`/`.rpy.org`/`.rpyc.org`.

---

## Menu Options

In `UnRen-current.bat` and `UnRen-legacy.bat`, you can chain up to **16 options** at once (e.g. `12acefg`).

### Archive Extraction & Decompilation (`1`–`7`)

| Key | Action |
| :---: | :--- |
| `1` | Unpack RPA archives (fast multi-threaded `rpatool` with `altrpatool` fallback). |
| `2` | Decompile `.rpyc` / `.rpymc` bytecode into `.rpy` scripts (`unrpyc`). |
| `3` | Unpack encrypted or obfuscated RPA archives (`renpy.loader` / `rpatool2`). |
| `4` | Deobfuscate while decompiling RPYC files (`unrpyc --try-harder`). |
| `5` | Unpack RPA archives and decompile RPYC files (`1` + `2`, fast `rpatool` + `unrpyc`). |
| `6` | Deobfuscate, unpack, and decompile both RPA and RPYC files. |
| `7` | Unpack RPA archives using the alternative extractor (`altrpatool`). |

### In-Game Tweaks, Mods & Translation (`a`–`l`, `t`)

| Key | Action |
| :---: | :--- |
| `a` | Enable Console (`Shift+O`) and Developer Menu (`Shift+D`) (`unren-console.rpy`). |
| `b` | Enable Debug mode *(warning: may break game logic)* (`unren-debug.rpy`). |
| `c` | Force Skip for unseen text and after choices (`unren-skip.rpy`). |
| `d` | Force all Skip: unseen text, after choices, and transitions (`unren-skipall.rpy`). |
| `e` | Force enable Rollback via mouse scroll wheel / `PageUp` (`unren-rollback.rpy`). |
| `f` | Enable Quick Save (`Shift+S`, `F5`) and Quick Load (`Shift+L`, `F9`) (`unren-quick.rpy`). |
| `g` | Try forcing the Quick Menu to always display (`unren-qmenu.rpy`). |
| `h` | Download and install Universal Gallery Unlocker (ZLZK). |
| `i` | Download and install Universal Choice Descriptor (ZLZK). |
| `j` | Download and install Universal Transparent Text Box Mod (Penfold Mole; requires 7-Zip). |
| `k` | Download and install `0x52_URM` (Universal Ren'Py Mod by 0x52). |
| `l` | Replace any character name in-game (`unr-<oldname>.rpy`). |
| `t` | Extract game text to `game\tl\<lang>` for translation. |

### Utilities (`n`, `o`, `p`, `r`, `s`, `+`, `-`, `z`, `x`)

| Key | Action |
| :---: | :--- |
| `n` | Disable the Ren'Py AppData sync folder (`unren-nsync.rpy`). |
| `o` | Change the game directory (`WORKDIR`) or extract directory (`EXTRACTDIR`) *(in `UnRen-current.bat` / `UnRen-legacy.bat`)*. |
| `p` | Install a custom add-on from a `.zip` file or folder (local path or URL). |
| `r` | Restore original files from `.org` backups (`*.*.org`). |
| `s` | Delete all `.org` backup files created by UnRen (`*.*.org`). |
| `+` / `-` | Add or remove the Windows Explorer folder right-click context menu entry. |
| `z` | Scrub your Windows username from the UnRen log file. |
| `x` | Exit. |

---

## Configuration (`UnRen-cfg.txt`)

Place [`UnRen-cfg.txt`](UnRen-cfg.txt) in the **same directory as the `.bat` script** to override built-in defaults. Lines starting with `::` are comments—remove `::` to activate a setting (e.g. `set "LNG=en"`).

| Setting | Built-in Default | Bundled `UnRen-cfg.txt` | Description |
| :--- | :---: | :---: | :--- |
| **`LNG`** | *(auto)* | *(commented)* | UI language and translation target (`en`, `fr`, `es`, `it`, `de`, `ru`, `zh`). Auto-detects Windows locale when unset. |
| **`MDEFS`** | `acefg` | `acefg` | Default option chain for option `m` (*Multiple choice*) in `UnRen-forall.bat`. |
| **`MDEFS2`** | `12acefg` | `12` | Default option chain executed on **Enter** in `UnRen-current.bat` and `UnRen-legacy.bat`. |
| **`CTIME`** | `5` | `2` | Countdown timer in seconds (`1`–`99`) before auto-selecting the safe default on interactive prompts. |
| **`_7ZIPLOC`** | `%ProgramFiles%\7-Zip\7z.exe` | *(commented)* | Path to `7z.exe` (only required for mod option `j`). |
| **`PROCESSALL`** | `0` | `1` | `0` prompts to unpack All `[A]` or Select `[S]` archives; `1` unpacks all archives and batch-decompiles automatically. |
| **`NOBACKUP`** | `0` | `1` | `0` keeps `.rpa.org` / `.rpy.org` backups (restorable with `r`); `1` deletes archives after extraction and skips `.rpy.org` backups. |
| **`OVERWRITE`** | `0` | *(commented → `0`)* | `0` prompts before overwriting existing `.rpy` files (defaults to No); `1` overwrites automatically (`--clobber`). |
| **`EXTRACTDIR`** | `<game>\game` | *(commented)* | Custom extraction directory for RPA unpacking and text extraction (can also be changed or created interactively via option `o`). |

> [!WARNING]
> The bundled [`UnRen-cfg.txt`](UnRen-cfg.txt) ships with `PROCESSALL=1` and `NOBACKUP=1` for fast, hands-free unpacking—meaning `.rpa` archives are **deleted after extraction**. Set `NOBACKUP=0` if you want UnRen to keep `.rpa.org` / `.rpy.org` backups instead.

### Example: Fully Hands-Free Unpack, Decompile & Mods

```bat
set "LNG=en"
set "MDEFS2=12acefg"
set "CTIME=2"
set "PROCESSALL=1"
set "NOBACKUP=1"
set "OVERWRITE=1"
```

---

## Building from Source

The distributable `.bat` files are generated from modular templates and raw Python/Ren'Py payloads under [`src/`](src/) using [`build.py`](build.py) (requires Windows with built-in `makecab.exe`/`expand.exe` and Python 3):

```powershell
# Rebuild UnRen-current.bat, UnRen-legacy.bat, and UnRen-forall.bat
python build.py

# Verify committed .bat files match src/ byte-for-byte
python build.py --check
```

See [`AGENTS.md`](AGENTS.md) for the full project layout, template conventions, validation rules, and development guidelines.

---

## License & Credits

Licensed under the **GNU General Public License v3.0** — see [LICENSE](LICENSE) for details.

* **[unrpyc](https://github.com/CensoredUsername/unrpyc)** by CensoredUsername (MIT License)
* **[rpatool](https://github.com/Shizmob/rpatool)** by Shizmob
* Upstream **[UnRen-forall](https://github.com/Lurmel/UnRen-forall)** by **JoeLurmel**, building on community work by **Sam**, **Gideon**, and **VepsrP** on F95zone.
