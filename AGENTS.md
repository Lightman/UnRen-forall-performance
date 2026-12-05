# AGENTS.md

Guide for contributors and AI coding agents working on **UnRen-forall-performance**.

---

## 1. Golden Rule (Source of Truth)

**Never edit `UnRen-current.bat`, `UnRen-legacy.bat`, or `UnRen-forall.bat` directly.**

They are generated artifacts built from `src/` by `build.py`. Both `src/` and the generated root `.bat` files are committed to Git so end users can download and double-click the `.bat` files with zero build dependencies.

Standard workflow for any change:
1. Edit templates under `src/bat/` or raw payloads under `src/payloads/` (or target wiring in `build.py`).
2. Run `python build.py` to regenerate all three `.bat` files.
3. Run `python build.py --check` to confirm generated files match `src/` byte-for-byte.
4. Test the affected behavior in `cmd.exe` (and/or unit-test modified Python payloads).

---

## 2. Repository Structure

```text
.
├── build.py                     # Deterministic builder & static validator
├── UnRen-current.bat            # GENERATED — Ren'Py >= 8 (Python 3, unrpyc v2.0.4)
├── UnRen-legacy.bat             # GENERATED — Ren'Py <= 7 (Python 2, unrpyc v1.3.2)
├── UnRen-forall.bat             # GENERATED — Version-detecting launcher + version-agnostic tweaks
├── UnRen-cfg.txt                # Optional user configuration file loaded at runtime
├── README.md                    # End-user documentation
├── AGENTS.md                    # This file
├── .gitignore                   # Root-anchored (/) runtime ignores so src/payloads/** stays tracked
└── src/
    ├── bat/
    │   ├── shared/              # Shared across all 3 scripts
    │   │   ├── bootstrap.bat    # Header, UTF-8/ANSI init, UnRen-cfg.txt load, :thanks, language setup
    │   │   ├── workdir.bat      # WORKDIR/subfolder detection, HAS_BAD check, Python/Ren'Py checks
    │   │   ├── helpers.bat      # Hot subroutines (:elog, :center, :choiceEx, :CheckPython*, :CheckRenpyVersion, :pwsh_exp, :exitn)
    │   │   ├── tweaks.bat       # Options a-l, n, p, r, s (in-game .rpy drops, mods, rename, backup restore/delete)
    │   │   └── tools_reg.bat    # Option t (:extract_text) and context menu registry options (+, -, :check_admin)
    │   ├── worker/              # Shared by UnRen-current.bat & UnRen-legacy.bat
    │   │   ├── menu.bat         # Main splash, 16-option chain dispatcher, options 1-7 & a-z
    │   │   ├── extract_rpa.bat  # Archive detection, fast rpatool / rpatool2 / altrpatool extraction
    │   │   ├── wos_decrypt.bat  # WOS Shield decryptor (included in UnRen-current.bat only)
    │   │   ├── decompile.bat    # Embedded unrpyc CAB unpacking & decompilation driver
    │   │   └── change_dirs.bat  # Option o (:change_dirs) for switching WORKDIR / EXTRACTDIR
    │   └── forall/              # Specific to UnRen-forall.bat
    │       ├── menu.bat         # Launcher menu + :multiChoice (option m)
    │       └── launcher_tail.bat# :check_all_files + :finish
    └── payloads/
        ├── python/              # Embedded standalone Python scripts
        │   ├── check_rpa_space.py
        │   ├── choiceEx.py
        │   ├── detect_renpy_version.py
        │   ├── detect_rpa_ext.py
        │   ├── detect_rpyc_version.py
        │   ├── rpatool_py3_fast.py
        │   ├── rpatool_py3_loader.py
        │   ├── rpatool_py2_fast.py
        │   ├── rpatool_py2_loader.py
        │   ├── altrpatool.py
        │   └── wos_decrypt_all.py
        ├── renpy/               # Embedded .rpy tweak payloads (options a-g, l)
        │   ├── unren-console.rpy
        │   ├── unren-debug.rpy
        │   ├── unren-skip.rpy
        │   ├── unren-skipall.rpy
        │   ├── unren-rollback.rpy
        │   ├── unren-quick.rpy
        │   ├── unren-qmenu.rpy
        │   └── unr_rename.rpy
        └── unrpyc/              # Raw unrpyc sources packed into LZX decomp.cab on build
            ├── v2.0.4/          # Python 3 / Ren'Py >= 8 (11 files)
            └── v1.3.2/          # Python 2 / Ren'Py <= 7 (13 files)
```

---

## 3. How the Build Works (`build.py`)

### Requirements
* **Windows** (invokes built-in `makecab.exe` and `expand.exe` to build and round-trip verify `.cab` archives).
* **Python 3** (standard library only; no third-party packages required).

### Commands
```powershell
python build.py          # Validate payloads, build CABs, render & validate all 3 .bat files
python build.py --check  # Dry-run verification: exits 0 if all 3 .bat files match src/ byte-for-byte
```

### Template Syntax
1. **Variable substitution:** `{{KEY}}` is replaced from each target's `"vars"` dict in `TARGETS` inside `build.py`.
2. **Base64 payload embedding:** `{{B64:<rel_path>|<indent>}}` resolves `<rel_path>` relative to `src/payloads/`:
   * If `<rel_path>` is a **file**, its raw bytes are Base64-encoded and split into `<indent><nul set /p="...">` lines of `B64_CHUNK_SIZE = 7600` chars (safely below `cmd.exe`'s 8,191-char limit).
   * If `<rel_path>` is a **directory** (e.g., `unrpyc/v2.0.4` or `unrpyc/v1.3.2`), `build.py` stages all files with a fixed mtime (`CAB_FIXED_MTIME = 1700000000`), compresses them deterministically into an LZX `decomp.cab` via `makecab.exe`, round-trip verifies every file byte-for-byte with `expand.exe -F:*`, and Base64-encodes the resulting `.cab`.
   * Variable substitution runs **before** `{{B64:...}}` expansion, so templates may write nested tokens like `{{B64:{{RPATOOL_FAST_FILE}}|        }}` or `{{B64:{{UNRPYC_CAB}}|    }}`.

### Automatic Build Validations
`build.py` fails fast before writing if any check fails:
* **Python payload AST checks:** Parses every `.py` file under `src/payloads/python/` and `src/payloads/unrpyc/v2.0.4/`.
* **Python 2.7 safety check:** Rejects f-strings, type annotations, `async`/`await`, and walrus operators in `src/payloads/unrpyc/v1.3.2/{unrpyc,deobfuscate,sl2decompiler}.py`.
* **CAB round-trip:** Verifies `expand.exe -F:*` reproduces every file in `unrpyc/v2.0.4` and `unrpyc/v1.3.2` byte-for-byte.
* **No unresolved tokens:** Rejects any leftover `{{...}}` placeholder.
* **Batch file invariants:**
  * UTF-8 **without BOM**
  * Pure **CRLF** (`\r\n`) line endings
  * Exact **16 ANSI ESC (`0x1B`)** bytes per script
  * Max line length **≤ 8,191** characters
  * Zero duplicate labels
  * Zero missing `goto`/`call` targets
  * Complete **7-language sets** (`en`, `fr`, `es`, `it`, `de`, `ru`, `zh`) for every `set "<key>.<lang>=..."` entry

---

## 4. Architecture & Target Differences

| Aspect | `UnRen-current.bat` | `UnRen-legacy.bat` | `UnRen-forall.bat` |
| :--- | :--- | :--- | :--- |
| Target Ren'Py / Python | Ren'Py ≥ 8 (Python 3) | Ren'Py ≤ 7 (Python 2.7) | Auto-detects & launches worker |
| `rpatool` payloads | `rpatool_py3_fast.py`, `rpatool_py3_loader.py` | `rpatool_py2_fast.py`, `rpatool_py2_loader.py` | None |
| `unrpyc` CAB | `unrpyc/v2.0.4` | `unrpyc/v1.3.2` (`--init-offset`) | None |
| WOS Shield decryption | Included (`wos_decrypt.bat`) | Omitted | Omitted |
| Option `o` (`:change_dirs`) | Included | Included | Omitted |
| Shared subroutine return (`{{RETURN}}`) | `goto :eof` (`call`ed from menu loop) | `goto :eof` (`call`ed from menu loop) | `goto :finish` (`goto` single / `call` in `m`) |

### How `{{RETURN}}` Works in `UnRen-forall.bat`
In `shared/tweaks.bat` and `shared/tools_reg.bat`, actions end with `{{RETURN}}` (or `{{RETURN_ERR}}` / `{{RETURN_EARLY}}`):
* Worker scripts invoke actions via `call :label`, so `{{RETURN}}` expands to `goto :eof` and `{{RETURN_ERR}}` expands to `exit /b 1`.
* `UnRen-forall.bat` invokes single menu actions via `goto :label` and multi-choice (`m`) actions via `call :!MLABEL!`. Its `{{RETURN}}` / `{{RETURN_ERR}}` / `{{RETURN_EARLY}}` all expand to `goto :finish`, and `:finish` executes `if /i "%OPTION%" == "m" goto :eof` before returning to `:menu`.
* Internal helper subroutines called from inside a shared template (such as `:check_admin` in `tools_reg.bat`) MUST keep literal `goto :eof` so they always return to their caller.

### Option Routing in Workers
* **Option `1` and Option `5` (`1 + 2`):** Use fast multi-threaded `rpatool` (`rpatool_py*_fast.py`) with automatic fallback to `altrpatool.py` on exit code `2` or modified archives.
* **Option `3`:** Dedicated to `renpy.loader` (`rpatool_py*_loader.py`).
* **Option `7`:** Uses `altrpatool.py` directly.
* **Pre-unpack disk space check & ENOSPC recovery (`extract_rpa.bat` + all 5 RPA extractors):** Runs `check_rpa_space.py` before extraction (or per selected file in `S` mode) to estimate unpacked size and warn/offer delete-after-extraction when that fits. During extraction, all 5 extractors catch `ENOSPC` / `winerror` `112`/`39`, pause cleanly for `Y` (resume) or `N` (rollback newly created files/dirs, listing remaining created folders if cleanup is partial), and exit with code `28` so `extract_rpa.bat` preserves original archives and aborts remaining work.
* **Options `2`, `4`, `5`, `6`:** Run embedded `unrpyc` with `--unren` single-invocation batch streaming across `game/` (supports `.rpyc` and `.rpymc`, always-on `auto_discover_sl_displayables()`, exits `1` on any per-file error).

---

## 5. Critical Constraints & Pitfalls

1. **Startup performance layout:** Keep `shared/helpers.bat` **before** large Base64 payload sections (`worker/extract_rpa.bat`, `worker/decompile.bat`). `cmd.exe` scans sequentially from the top of the file for `call :label`; putting hot subroutines below hundreds of kilobytes of Base64 causes multi-second startup regressions.
2. **Paths with `)`, `&`, `!`, spaces, or Unicode:**
   * Never wrap expansions of `%WORKDIR%`, `%EXTRACTDIR%`, `%UNRENLOG%`, or `%PYTHONSYST%` inside `if (...) else (...)` blocks—a `)` in the path terminates the block early. Use flat single-line `if` statements or `goto` guards.
   * When reading or `cd`ing to a path that may contain `!`, toggle `setlocal disabledelayedexpansion` around `for /f` (see `extract_rpa.bat` and `workdir.bat`).
3. **Explicit subroutine exit codes:** In `cmd.exe`, clearing an unset variable (`set "VAR="`) sets `errorlevel=1`. A bare `exit /b` inherits that stale errorlevel. Always use explicit `exit /b 0` on success paths in subroutines whose callers inspect `errorlevel` (e.g., `:CheckPythonGame`, `:CheckRenpyVersion`).
4. **Raw control bytes (`0x1B` and `0x08`):**
   * ANSI color definitions in `shared/bootstrap.bat` rely on literal `0x1B` (ESC) bytes (16 total).
   * Interactive prompts like `pause>nul|set /p=".\x08      !ANYKEY.%LNG%!..."` rely on literal `0x08` (BS) bytes. Never strip control characters or re-save `.bat` templates with LF or UTF-8 BOM.
5. **Python 2.7 compatibility:** Any code executed by `UnRen-legacy.bat` (`rpatool_py2_*.py`, `altrpatool.py`, `check_rpa_space.py`, `choiceEx.py`, `detect_renpy_version.py`, `detect_rpa_ext.py`, `detect_rpyc_version.py`, and all of `src/payloads/unrpyc/v1.3.2/`) MUST run cleanly on Python 2.7 as well as Python 3. Keep `from __future__ import print_function` and avoid Py3-only syntax or stdlib modules (`pathlib`, f-strings, `subprocess.run`, type annotations).
6. **Custom SL displayables (`sl2decompiler.py`):** Both `v2.0.4/sl2decompiler.py` and `v1.3.2/sl2decompiler.py` carry a fix guarding `nameAndChildren is not None` and `getattr(ast.displayable, '__name__', None)` so unregistered displayables do not raise `TypeError` when `sl_custom_names` is populated. Preserve this fix when syncing upstream `unrpyc`.
7. **Archive detection, `0x52_URM.rpa`, and backups:**
   * `detect_rpa_ext.py` unions `renpy.loader.archive_handlers` with a recursive magic-byte scan (`RPA-`, `RWA-`, `SVAC-`, `.jas`) and excludes `0x52_URM.rpa`.
   * `extract_rpa.bat` extracts across all detected extensions and explicitly skips `0x52_URM.rpa` and `saves\persistent`.
   * `:restore_files` and `:delete_backups` in `shared/tweaks.bat` glob `*.*.org` so custom archive backups (`.jas.org`, `.arc.org`, etc.) and `.rpym.org` are handled alongside `.rpa.org`/`.rpy.org`/`.rpyc.org`.
8. **Localization parity:** Every new user-facing string MUST define all 7 languages (`en`, `fr`, `es`, `it`, `de`, `ru`, `zh`), or `build.py` will fail.
9. **Offline-by-default & TLS 1.2:** Do not reintroduce auto-updaters or console registry/font mutations. Every user-triggered download (`WebClient` in `tweaks.bat` / `tools_reg.bat`) MUST enforce TLS 1.2 (`[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072`).
10. **`.gitignore` anchoring:** Patterns for runtime-extracted scripts (`/unrpyc.py`, `/rpatool.py`, `/altrpatool.py`, etc.) in `.gitignore` MUST stay anchored with a leading `/` so Git continues tracking files inside `src/payloads/`.

---

## 6. Testing & Verification

Before committing any change:
1. **Build & determinism check:**
   ```powershell
   python build.py
   python build.py --check
   ```
2. **Payload unit checks:** Directly test any edited Python script under `src/payloads/python/` or `src/payloads/unrpyc/` against fixture files (for `unrpyc`, test `.rpyc`, `.rpymc`, custom `renpy.register_sl_displayable` scripts, and corrupt `.rpyc` exit code `1`).
3. **End-to-end `cmd.exe` smoke tests:**
   * Note that `choiceEx.py` reads interactive keys via `msvcrt.getch()` (console buffer, not stdin pipes). For automated `cmd.exe` runs, place a temporary `UnRen-cfg.txt` next to the script with `PROCESSALL=1`, `NOBACKUP=1`, `OVERWRITE=1`, and `CTIME=1`, and pipe only `set /p` prompts (menu selections, `:change_dirs`, `:replace_anyname`).
   * Verify paths with spaces, parentheses, `&`, and `!`, plus Ren'Py version mismatch guards (`UnRen-current.bat` rejecting Ren'Py 7, `UnRen-legacy.bat` rejecting Ren'Py 8).
4. **Git hygiene:** Confirm `git status` shows no stray `.pyc`, `__pycache__`, `.cab`, or temporary test files, and `git status --ignored -s -uall src/` reports zero ignored files under `src/`.
