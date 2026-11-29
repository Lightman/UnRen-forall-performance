#!/usr/bin/env python
# -*- coding: utf-8 -*-

# Written by SM aka JoeLurmel @ f95zone.to
# Version 0.5 - supports mixed archive extensions & Python 2/3

from __future__ import print_function
import os
import sys


_SKIP_EXTS = set([
    ".png", ".jpg", ".jpeg", ".webp", ".gif", ".bmp", ".ico", ".cur", ".svg",
    ".ogg", ".oga", ".ogv", ".opus", ".mp3", ".wav", ".flac", ".webm", ".mp4",
    ".mkv", ".avi", ".rpyc", ".rpy", ".rpym", ".rpymc", ".ttf", ".otf",
    ".woff", ".woff2", ".txt", ".json", ".xml", ".ini", ".cfg", ".log",
    ".org", ".py", ".pyc", ".pyo", ".dll", ".pyd", ".so", ".exe", ".bat",
    ".sh", ".md", ".html", ".css", ".js", ".zip", ".7z", ".rar", ".bak",
    ".tmp", ".save", ".persistent",
])

_SKIP_DIRS = set(["saves", "cache"])
_MAGIC_PREFIXES = (b"RPA-", b"RWA-", b"SVAC-")


def normalize_path(arg):
    return arg.strip().strip("\'\"")


def _clean_ext(ext):
    if isinstance(ext, bytes):
        try:
            ext = ext.decode("ascii", "ignore")
        except Exception:
            return ""
    ext = str(ext).strip().lower().lstrip(".")
    if not ext or any(c in ext for c in " \t\r\n/\\:*?\"<>|[]',"):
        return ""
    return ext


def try_renpy_handlers():
    try:
        try:
            import renpy.error  # noqa
        except Exception:
            pass
        import renpy.object  # noqa
        try:
            import renpy.config  # noqa
        except Exception:
            pass
        import renpy.loader

        ah = getattr(renpy.loader, "archive_handlers", None)
        if not ah:
            return []
        handlers = getattr(ah, "handlers", ah)
        exts = set()
        for h in handlers:
            if hasattr(h, "get_supported_extensions"):
                raw_exts = h.get_supported_extensions()
            elif hasattr(h, "get_supported_ext"):
                raw_exts = h.get_supported_ext()
            else:
                continue
            for e in raw_exts:
                ce = _clean_ext(e)
                if ce:
                    exts.add(ce)
        return sorted(exts)
    except Exception:
        return []


def is_rpa_file(path):
    try:
        with open(path, "rb") as f:
            sig = f.read(8)
        for prefix in _MAGIC_PREFIXES:
            if sig.startswith(prefix):
                return True
        return False
    except Exception:
        return False


def scan_present_archives(base_dir):
    exts = set()

    def check_file(full, name):
        if name.lower() == "0x52_urm.rpa":
            return
        _, ext = os.path.splitext(name)
        ext_low = ext.lower()
        if not ext_low or ext_low in _SKIP_EXTS:
            return
        if ext_low == ".jas" or is_rpa_file(full):
            ce = _clean_ext(ext_low)
            if ce:
                exts.add(ce)

    try:
        for name in os.listdir(base_dir):
            full = os.path.join(base_dir, name)
            if os.path.isfile(full):
                check_file(full, name)
    except Exception:
        pass

    game_sub = os.path.join(base_dir, "game")
    if os.path.isdir(game_sub):
        for root, dirs, files in os.walk(game_sub):
            dirs[:] = [d for d in dirs if d.lower() not in _SKIP_DIRS]
            for name in files:
                check_file(os.path.join(root, name), name)

    return sorted(exts)


def detect_archive_extensions(base_dir):
    exts = set(try_renpy_handlers())
    exts.update(scan_present_archives(base_dir))
    exts.add("rpa")
    return sorted(exts)


def main():
    if len(sys.argv) > 1:
        game_dir = normalize_path(sys.argv[1])
    else:
        game_dir = os.getcwd()

    game_dir = os.path.abspath(game_dir)
    if os.path.isdir(game_dir):
        os.chdir(game_dir)

    exts = detect_archive_extensions(game_dir)
    line = " ".join(exts)
    try:
        out = sys.stdout
        if hasattr(out, "buffer"):
            out.buffer.write((line + "\n").encode("utf-8", "replace"))
        else:
            print(line)
    except Exception:
        print(line)

    sys.exit(0 if exts else 1)


if __name__ == "__main__":
    main()
