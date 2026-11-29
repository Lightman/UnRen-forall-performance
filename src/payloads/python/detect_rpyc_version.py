from __future__ import print_function
import os
import pickletools
import struct
import sys
import zlib

GAME_DIR = "game"
CANDIDATES = ["script.rpyc", "screens.rpyc", "options.rpyc", "gui.rpyc"]


def find_rpyc():
    fallback = None
    found = {}
    for root, dirs, files in os.walk(GAME_DIR):
        for fn in files:
            low = fn.lower()
            if low in CANDIDATES and low not in found:
                found[low] = os.path.join(root, fn)
            elif fallback is None and (low.endswith(".rpyc") or low.endswith(".rpymc")):
                fallback = os.path.join(root, fn)
    for name in CANDIDATES:
        if name in found:
            return found[name]
    return fallback


def _extract_slot1(raw):
    if not raw.startswith(b"RENPY RPC2"):
        return raw, True
    pos = 10
    while pos + 12 <= len(raw):
        slot, start, length = struct.unpack("<III", raw[pos:pos + 12])
        if slot == 0:
            break
        if slot == 1:
            return raw[start:start + length], False
        pos += 12
    return None, False


def _pickle_is_py2(buf):
    if len(buf) >= 2:
        b0 = ord(buf[0]) if isinstance(buf[0], str) else buf[0]
        b1 = ord(buf[1]) if isinstance(buf[1], str) else buf[1]
        if b0 == 0x80:
            if b1 < 2:
                return 0
            if b1 > 2:
                return 1
    saw_ops = 0
    try:
        for opcode, arg, pos in pickletools.genops(buf):
            saw_ops += 1
            if opcode.code == "\x80":
                if arg < 2:
                    return 0
                if arg > 2:
                    return 1
            if opcode.code in ("T", "U", "S"):
                return 0
            if pos is not None and pos > 4096:
                break
    except Exception:
        if saw_ops == 0:
            return 2
    return 1 if saw_ops > 0 else 2


def check_rpyc_version(path):
    with open(path, "rb") as f:
        raw = f.read()
    chunk, is_v1 = _extract_slot1(raw)
    if is_v1:
        return 0
    if chunk is None:
        return 0
    try:
        data = zlib.decompress(chunk)
    except Exception:
        return 2
    return _pickle_is_py2(data)


path = find_rpyc()
if path is None:
    print("No rpyc file found in '{0}'".format(GAME_DIR), file=sys.stderr)
    sys.exit(2)

version_code = check_rpyc_version(path)
label = "Py2/Ren'Py <=7" if version_code == 0 else ("Py3/Ren'Py 8+" if version_code == 1 else "unknown/obfuscated")
print("Detected: {0} ({1})".format(label, os.path.basename(path)), file=sys.stderr)
sys.exit(version_code)
