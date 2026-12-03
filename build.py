#!/usr/bin/env python3
"""Build UnRen-current.bat, UnRen-legacy.bat, and UnRen-forall.bat from src/.

Usage:
    python build.py          Rebuild all three distributable .bat scripts.
    python build.py --check  Verify committed .bat files match src/ byte-for-byte.
"""

import argparse
import ast
import base64
import os
import re
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.abspath(__file__))
SRC_BAT = os.path.join(ROOT, "src", "bat")
SRC_PAYLOADS = os.path.join(ROOT, "src", "payloads")

B64_CHUNK_SIZE = 7600  # Keeps every `<nul set /p="...">` line well below cmd.exe's 8191-char limit
CAB_FIXED_MTIME = 1700000000  # Fixed timestamp for deterministic makecab.exe output

_B64_TOKEN_RE = re.compile(r"\{\{B64:([^|}]+)\|([^}]*)\}\}")
_UNRESOLVED_RE = re.compile(r"\{\{[A-Z0-9_:|/.-]+\}\}")


def read_utf8(path):
    with open(path, "rb") as f:
        return f.read().decode("utf-8")


def normalize_crlf(text):
    return text.replace("\r\n", "\n").replace("\r", "\n").replace("\n", "\r\n")


def check_py2_safe(path):
    src = read_utf8(path)
    tree = ast.parse(src, filename=path)
    py3_only = (
        ast.JoinedStr,
        ast.FormattedValue,
        ast.AnnAssign,
        ast.AsyncFunctionDef,
        ast.Await,
        ast.NamedExpr,
    )
    for node in ast.walk(tree):
        if isinstance(node, py3_only):
            raise ValueError(f"Python 3-only syntax {type(node).__name__} in {path}:{getattr(node, 'lineno', '?')}")
        if isinstance(node, ast.FunctionDef) and (node.returns or any(a.annotation for a in node.args.args)):
            raise ValueError(f"Type annotation in Python 2 file {path}:{node.lineno}")


def validate_payloads():
    """Syntax-check Python payloads before embedding."""
    py_dir = os.path.join(SRC_PAYLOADS, "python")
    for fn in sorted(os.listdir(py_dir)):
        if fn.endswith(".py"):
            p = os.path.join(py_dir, fn)
            ast.parse(read_utf8(p), filename=p)

    v204 = os.path.join(SRC_PAYLOADS, "unrpyc", "v2.0.4")
    for fn in sorted(os.listdir(v204)):
        if fn.endswith(".py"):
            p = os.path.join(v204, fn)
            ast.parse(read_utf8(p), filename=p)

    v132 = os.path.join(SRC_PAYLOADS, "unrpyc", "v1.3.2")
    for fn in ("unrpyc.py", "deobfuscate.py", "sl2decompiler.py"):
        check_py2_safe(os.path.join(v132, fn))


def build_cab_bytes(src_dir):
    """Deterministically pack a directory of files into a flat LZX Windows .cab archive."""
    files = sorted(f for f in os.listdir(src_dir) if os.path.isfile(os.path.join(src_dir, f)))
    ordered = [f for f in ("deobfuscate.py", "unrpyc.py") if f in files] + [
        f for f in files if f not in ("deobfuscate.py", "unrpyc.py")
    ]
    with tempfile.TemporaryDirectory() as td:
        stage = os.path.join(td, "stage")
        os.makedirs(stage)
        ddf_lines = [
            ".OPTION EXPLICIT",
            '.Set CabinetNameTemplate="decomp.cab"',
            f'.Set DiskDirectoryTemplate="{td}"',
            ".Set Cabinet=on",
            ".Set Compress=on",
            ".Set CompressionType=LZX",
            ".Set CompressionMemory=21",
            ".Set MaxDiskSize=0",
            ".Set InfFileName=NUL",
            ".Set RptFileName=NUL",
        ]
        for fn in ordered:
            dst = os.path.join(stage, fn)
            with open(os.path.join(src_dir, fn), "rb") as sf, open(dst, "wb") as df:
                df.write(sf.read())
            os.utime(dst, (CAB_FIXED_MTIME, CAB_FIXED_MTIME))
            ddf_lines.append(f'"{dst}" "{fn}"')

        ddf = os.path.join(td, "decomp.ddf")
        with open(ddf, "w", encoding="ascii") as f:
            f.write("\r\n".join(ddf_lines) + "\r\n")

        r = subprocess.run(["makecab.exe", "/F", ddf], capture_output=True, text=True, cwd=td)
        if r.returncode != 0:
            raise RuntimeError(f"makecab.exe failed ({r.returncode}):\n{r.stdout}\n{r.stderr}")

        cab_path = os.path.join(td, "decomp.cab")
        # Round-trip verify with expand.exe
        ext_dir = os.path.join(td, "ext")
        os.makedirs(ext_dir)
        r2 = subprocess.run(["expand.exe", "-F:*", cab_path, ext_dir], capture_output=True, text=True)
        if r2.returncode != 0:
            raise RuntimeError(f"expand.exe verification failed ({r2.returncode}):\n{r2.stdout}\n{r2.stderr}")
        for fn in ordered:
            orig = open(os.path.join(src_dir, fn), "rb").read()
            extr = open(os.path.join(ext_dir, fn), "rb").read()
            if orig != extr:
                raise RuntimeError(f"CAB round-trip mismatch for {fn}")

        with open(cab_path, "rb") as f:
            return f.read()


def encode_b64_lines(raw_bytes, indent):
    b64 = base64.b64encode(raw_bytes).decode("ascii")
    return "\r\n".join(
        f'{indent}<nul set /p="{b64[i:i + B64_CHUNK_SIZE]}"'
        for i in range(0, len(b64), B64_CHUNK_SIZE)
    )


def render_template(text, variables, cab_cache):
    for key, val in variables.items():
        text = text.replace("{{" + key + "}}", val)

    def _replace_b64(match):
        rel = match.group(1)
        indent = match.group(2)
        full = os.path.join(SRC_PAYLOADS, *rel.split("/"))
        if os.path.isdir(full):
            if rel not in cab_cache:
                cab_cache[rel] = build_cab_bytes(full)
            raw = cab_cache[rel]
        elif os.path.isfile(full):
            with open(full, "rb") as f:
                raw = f.read()
        else:
            raise FileNotFoundError(f"Payload not found: {full}")
        return encode_b64_lines(raw, indent)

    text = _B64_TOKEN_RE.sub(_replace_b64, text)

    leftover = _UNRESOLVED_RE.findall(text)
    if leftover:
        raise ValueError(f"Unresolved template tokens: {sorted(set(leftover))}")
    return text


def validate_bat(name, text):
    raw = text.encode("utf-8")
    if raw.startswith(b"\xef\xbb\xbf"):
        raise ValueError(f"{name}: UTF-8 BOM detected")
    if b"\n" in raw.replace(b"\r\n", b""):
        raise ValueError(f"{name}: bare LF detected (must be CRLF)")
    esc_cnt = raw.count(b"\x1b")
    if esc_cnt != 16:
        raise ValueError(f"{name}: expected 16 ANSI ESC (0x1B) bytes, found {esc_cnt}")

    lines = text.split("\r\n")
    max_len = max(len(l) for l in lines)
    if max_len > 8191:
        raise ValueError(f"{name}: line length {max_len} exceeds cmd.exe 8191-char limit")

    labels = {}
    dups = []
    refs = set()
    langs = {}
    for idx, line in enumerate(lines, 1):
        s = line.strip()
        m = re.match(r"^:([A-Za-z0-9_]+)\b", s)
        if m and not s.startswith("::"):
            k = m.group(1).lower()
            if k in labels:
                dups.append((k, labels[k], idx))
            labels[k] = idx
        for m2 in re.finditer(r"\b(?:goto|call)\s+:?([A-Za-z0-9_]+)\b", s, re.I):
            t = m2.group(1).lower()
            if t != "eof" and not s.lower().startswith(("rem ", "::", "echo")) and "call :!" not in s.lower():
                refs.add(t)
        m3 = re.match(r'^set\s+"([A-Za-z0-9_+-]+)\.([a-z]{2})=', s)
        if m3:
            langs.setdefault(m3.group(1), set()).add(m3.group(2))

    if dups:
        raise ValueError(f"{name}: duplicate labels: {dups}")
    missing = sorted(r for r in refs if r not in labels and r not in ("set", "start"))
    if missing:
        raise ValueError(f"{name}: missing goto/call targets: {missing}")
    bad_langs = {k: sorted(v) for k, v in langs.items() if v != {"en", "fr", "es", "it", "de", "ru", "zh"}}
    if bad_langs:
        raise ValueError(f"{name}: incomplete language sets: {bad_langs}")
    return raw, len(lines), max_len


def load_parts(rel_paths):
    return "".join(normalize_crlf(read_utf8(os.path.join(SRC_BAT, *p.split("/")))) for p in rel_paths)


def worker_header(script_name, renpy_range):
    return "\r\n".join([
        ":: Original Author:",
        ":: UnRen.bat by Sam - https://f95zone.com/members/sam.7899/ ^& Gideon - https://f95zone.to/members/gideon.21585/",
        ":: https://f95zone.to/threads/unren-bat-v1-0-11d-rpa-extractor-rpyc-decompiler-console-developer-menu-enabler.3083/",
        "",
        ":: Modified by VepsrP - https://f95zone.to/members/vepsrp.329951/",
        ":: https://f95zone.to/threads/unrengui-unren-forall-v9-4-unren-powershell-forall-v9-4-unren-old.92717/",
        "",
        f":: {script_name} - UnRen Script for {renpy_range}",
        ":: heavily modified by (SM) aka JoeLurmel @ f95zone.to, https://f95zone.to/threads/92717/post-17110063/",
        ":: This script is licensed under GNU GPL v3 — see LICENSE for details",
        "",
        ":: Purpose:",
        ":: This script is designed to automate the process of extracting and decompiling Ren'Py games.",
        "",
        ":: Using:",
        ":: rpatool - https://github.com/Shizmob/rpatool",
        ":: rpatool2 - extract RPA via renpy.loader, Version 0.1 by JoeLurmel",
        ":: unrpyc - https://github.com/CensoredUsername/unrpyc",
        ":: altrpatool - Modified version of rpatool by JoeLurmel based on the version found in UnRen script by VepsrP.",
    ])


FORALL_HEADER = "\r\n".join([
    ":: UnRen-forall.bat - UnRen Launcher Script named UnRen-forall.bat for compatibility",
    ":: Made by (SM) aka JoeLurmel @ f95zone.to, https://f95zone.to/threads/92717/post-17110063/",
    ":: This script is licensed under GNU GPL v3 — see LICENSE for details",
])

FORALL_POST_INIT = (
    ":: Set the colors and default choice\r\n"
    "if %RENPYVERSION% GEQ 8 (\r\n"
    '    set "ESC1=%RED%"\r\n'
    '    set "ESC2=%GRE%"\r\n'
    '    set "def=2"\r\n'
    ") else if %RENPYVERSION% LEQ 7 (\r\n"
    '    set "ESC1=%GRE%"\r\n'
    '    set "ESC2=%RED%"\r\n'
    '    set "def=1"\r\n'
    ") else (\r\n"
    '    set "ESC1=%YEL%"\r\n'
    '    set "ESC2=%YEL%"\r\n'
    '    set "def=x"\r\n'
    ")\r\n"
    "\r\n"
    ":: Auto-launch if it's started with a WORKDIR argument\r\n"
    'if "%LAUNCHED_WDIR%" == "1" (\r\n'
    "    :: Handle single choices\r\n"
    '    if "!def!" == "1" (\r\n'
    '        call "%SCRIPTDIR%UnRen-legacy.bat" "!WORKDIR!"\r\n'
    "        goto exitn\r\n"
    '    ) else if "!def!" == "2" (\r\n'
    '        call "%SCRIPTDIR%UnRen-current.bat" "!WORKDIR!"\r\n'
    "        goto exitn\r\n"
    "    )\r\n"
    ")\r\n"
    "\r\n"
    "\r\n"
)

CURRENT_RENPY_GUARD = (
    ":: Check to ensure you are using the correct UnRen version\r\n"
    "if !renpyversion! GEQ 8 goto :_renpy_guard_ok\r\n"
    'if not exist "!SCRIPTDIR!UnRen-legacy.bat" goto :_renpy_guard_missing\r\n'
    'set "renpyvers7.en=Ren\'Py !renpyversion! detected. Launching UnRen-legacy.bat automatically..."\r\n'
    'set "renpyvers7.fr=Ren\'Py !renpyversion! détecté. Lancement automatique de UnRen-legacy.bat..."\r\n'
    'set "renpyvers7.es=Ren\'Py !renpyversion! detectado. Iniciando UnRen-legacy.bat automáticamente..."\r\n'
    'set "renpyvers7.it=Ren\'Py !renpyversion! rilevato. Avvio automatico di UnRen-legacy.bat..."\r\n'
    'set "renpyvers7.de=Ren\'Py !renpyversion! erkannt. UnRen-legacy.bat wird automatisch gestartet..."\r\n'
    'set "renpyvers7.ru=Обнаружен Ren\'Py !renpyversion!. Автоматический запуск UnRen-legacy.bat..."\r\n'
    'set "renpyvers7.zh=检测到 Ren\'Py !renpyversion!。正在自动启动 UnRen-legacy.bat..."\r\n'
    "call :elog .\r\n"
    'call :elog "%INFO% !renpyvers7.%LNG%!"\r\n'
    'set "_legacy_dbg="\r\n'
    'if %DEBUGLEVEL% EQU 1 set "_legacy_dbg=-d"\r\n'
    'if %DEBUGLEVEL% EQU 2 set "_legacy_dbg=-dd"\r\n'
    'if defined OLD_CP "%SystemRoot%\\System32\\chcp.com" %OLD_CP% >nul\r\n'
    'endlocal & set "EXTRACTDIR=" & set "OLDREG=" & set "ALREADYCREATED=" & set "MTITLE1.en=" & set "_legacy_dbg=%_legacy_dbg%"\r\n'
    'call "!SCRIPTDIR!UnRen-legacy.bat" --norelaunch "!WORKDIR!" !_legacy_dbg!\r\n'
    "goto :exitn\r\n"
    ":_renpy_guard_missing\r\n"
    "call :elog .\r\n"
    "call :elog .\r\n"
    'call :elog "!renpyvers5.%LNG%!"\r\n'
    "call :elog .\r\n"
    'if /i "!_noexit!" == "--noexit" endlocal & exit /b 1\r\n'
    'pause>nul|set /p=".\x08      !ANYKEY.%LNG%!..."\r\n'
    "\r\n"
    "call :exitn 3\r\n"
    ":_renpy_guard_ok\r\n"
)

LEGACY_RENPY_GUARD = (
    ":: Check to ensure you are using the correct UnRen version\r\n"
    "if !renpyversion! GEQ 8 (\r\n"
    "    call :elog .\r\n"
    "    call :elog .\r\n"
    '    call :elog "!renpyvers6.%LNG%!"\r\n'
    "    call :elog .\r\n"
    '    if /i "!_noexit!" == "--noexit" endlocal & exit /b 1\r\n'
    '    pause>nul|set /p=".\x08      !ANYKEY.%LNG%!..."\r\n'
    "\r\n"
    "    call :exitn 3\r\n"
    ")\r\n"
)

WOS_DECM12 = (
    '\r\nset "decm12.en=WOS SHIELD DETECTED, decrypting before decompilation."\r\n'
    'set "decm12.fr=BOUCLIER WOS DÉTECTÉ, décryptage avant la décompilation."\r\n'
    'set "decm12.es=ESCUDO WOS DETECTADO, desencriptando antes de la decompilación."\r\n'
    'set "decm12.it=SCUDO WOS RILEVATO, decriptazione prima della decompilazione."\r\n'
    'set "decm12.de=WOS-SCHILD ERKANNT, Entschlüsselung vor der Dekompilierung."\r\n'
    'set "decm12.ru=ОБНАРУЖЕН ЩИТ WOS, расшифровка перед декомпиляцией."\r\n'
    'set "decm12.zh=检测到 WOS 盾牌，正在解密后 进行反编译。"\r\n'
)

WOS_CALL = (
    ":: Check if game use WOS shield, if so use wos_decrypt_all before decompilation.\r\n"
    'if exist ".\\renpy\\wos_rpyc_loader.py" (\r\n'
    "    call :elog .\r\n"
    '    call :elog "%YEL%!decm12.%LNG%!%RES%"\r\n'
    "    call :wos_decrypt_all\r\n"
    ")\r\n"
    "\r\n"
)

TARGETS = {
    "UnRen-current.bat": {
        "parts": [
            "shared/bootstrap.bat",
            "shared/workdir.bat",
            "worker/menu.bat",
            "shared/helpers.bat",
            "worker/extract_rpa.bat",
            "worker/wos_decrypt.bat",
            "worker/decompile.bat",
            "shared/tweaks.bat",
            "shared/tools_reg.bat",
            "worker/change_dirs.bat",
        ],
        "vars": {
            "HEADER_COMMENTS": worker_header("UnRen-current.bat", "Ren'Py >= 8"),
            "NAME": "current",
            "VERSION": "v9.8.26 - 11/28/26",
            "PRE_WORKDIR_HOOK": "",
            "POST_INIT_HOOK": "",
            "REMOVE_USER_RET": "exit /b",
            "PYSYST_NEED_PY": "if not defined pythonv3 ",
            "PYSYST_NEED_WHERE": "if not defined pythonv3 ",
            "RENPY_VER_GUARD": CURRENT_RENPY_GUARD,
            "RETURN": "goto :eof",
            "RETURN_ERR": "exit /b 1",
            "RETURN_EARLY": "exit /b",
            "RPATOOL_COMMENT": ":: rpatool (fast multi-threaded) & rpatool2 (renpy.loader) for Ren'Py >= 8",
            "RPATOOL_FAST_FILE": "python/rpatool_py3_fast.py",
            "RPATOOL_LOADER_FILE": "python/rpatool_py3_loader.py",
            "WOS_DECM12": WOS_DECM12,
            "WOS_CALL": WOS_CALL,
            "UNRPYC_HEADER": (
                "REM unrpyc by CensoredUsername\r\n"
                "REM https://github.com/CensoredUsername/unrpyc\r\n"
                'REM __title__ = "Unrpyc for Ren\'Py v8 and higher"\r\n'
                "REM __version__ = 'v2.0.4'\r\n"
            ),
            "UNRPYC_CAB": "unrpyc/v2.0.4",
            "UNRPYC_OFFSET": "",
        },
    },
    "UnRen-legacy.bat": {
        "parts": [
            "shared/bootstrap.bat",
            "shared/workdir.bat",
            "worker/menu.bat",
            "shared/helpers.bat",
            "worker/extract_rpa.bat",
            "worker/decompile.bat",
            "shared/tweaks.bat",
            "shared/tools_reg.bat",
            "worker/change_dirs.bat",
        ],
        "vars": {
            "HEADER_COMMENTS": worker_header("UnRen-legacy.bat", "Ren'Py <= 7"),
            "NAME": "legacy",
            "VERSION": "v9.8.26 - 11/28/26",
            "PRE_WORKDIR_HOOK": "",
            "POST_INIT_HOOK": "",
            "REMOVE_USER_RET": "exit /b",
            "PYSYST_NEED_PY": "if not defined pythonv2 ",
            "PYSYST_NEED_WHERE": "if not defined pythonv2 ",
            "RENPY_VER_GUARD": LEGACY_RENPY_GUARD,
            "RETURN": "goto :eof",
            "RETURN_ERR": "exit /b 1",
            "RETURN_EARLY": "exit /b",
            "RPATOOL_COMMENT": ":: rpatool (fast multi-threaded) & rpatool2 (renpy.loader) for Ren'Py <= 7",
            "RPATOOL_FAST_FILE": "python/rpatool_py2_fast.py",
            "RPATOOL_LOADER_FILE": "python/rpatool_py2_loader.py",
            "WOS_DECM12": "",
            "WOS_CALL": "",
            "UNRPYC_HEADER": (
                "REM unrpyc by CensoredUsername\r\n"
                "REM https://github.com/CensoredUsername/unrpyc\r\n"
                'REM __title__ = "Unrpyc Legacy for Ren\'Py v7 and lower"\r\n'
                "REM __version__ = 'v1.3.2'\r\n"
            ),
            "UNRPYC_CAB": "unrpyc/v1.3.2",
            "UNRPYC_OFFSET": "--init-offset",
        },
    },
    "UnRen-forall.bat": {
        "parts": [
            "shared/bootstrap.bat",
            "shared/workdir.bat",
            "forall/menu.bat",
            "shared/helpers.bat",
            "shared/tweaks.bat",
            "shared/tools_reg.bat",
            "forall/launcher_tail.bat",
        ],
        "vars": {
            "HEADER_COMMENTS": FORALL_HEADER,
            "NAME": "forall",
            "VERSION": "v0.92 - 11/24/26",
            "PRE_WORKDIR_HOOK": ":: Check for required files\r\ncall :check_all_files\r\n\r\n\r\n",
            "POST_INIT_HOOK": FORALL_POST_INIT,
            "REMOVE_USER_RET": "goto :finish",
            "PYSYST_NEED_PY": 'set "_py_miss="\r\nif not defined pythonv2 set "_py_miss=1"\r\nif not defined pythonv3 set "_py_miss=1"\r\nif defined _py_miss ',
            "PYSYST_NEED_WHERE": 'set "_py_miss="\r\nif not defined pythonv2 set "_py_miss=1"\r\nif not defined pythonv3 set "_py_miss=1"\r\nif defined _py_miss ',
            "RENPY_VER_GUARD": "",
            "RETURN": "goto :finish",
            "RETURN_ERR": "goto :finish",
            "RETURN_EARLY": "goto :finish",
        },
    },
}


def main():
    ap = argparse.ArgumentParser(description="Build UnRen batch scripts from src/.")
    ap.add_argument("--check", action="store_true", help="Verify generated scripts match disk without writing.")
    args = ap.parse_args()

    validate_payloads()
    cab_cache = {}
    out_of_sync = []

    for out_name, spec in TARGETS.items():
        template = load_parts(spec["parts"])
        rendered = render_template(template, spec["vars"], cab_cache)
        raw, line_count, max_len = validate_bat(out_name, rendered)
        out_path = os.path.join(ROOT, out_name)

        if args.check:
            existing = open(out_path, "rb").read() if os.path.exists(out_path) else b""
            if existing != raw:
                out_of_sync.append(out_name)
                print(f"OUT OF SYNC: {out_name}")
            else:
                print(f"UP TO DATE:  {out_name} ({line_count} lines, {len(raw)} bytes, max_line={max_len})")
        else:
            with open(out_path, "wb") as f:
                f.write(raw)
            print(f"BUILT:       {out_name} ({line_count} lines, {len(raw)} bytes, max_line={max_len})")

    if args.check and out_of_sync:
        print("Run `python build.py` to regenerate out-of-sync scripts.", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
