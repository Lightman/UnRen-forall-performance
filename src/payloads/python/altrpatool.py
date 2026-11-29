#!/usr/bin/env python
# -*- coding: utf-8 -*-

# Made by (SM) aka JoeLurmel @ f95zone.to
# This script is licensed under GNU GPL v3 - see LICENSE for details
#
# Compatible with Python 2.7 and Python 3.x.
#
# Default behavior: extract regular Ren'Py archives (.rpa).
# Optional features, only used when the corresponding data is encountered:
#   - .jas archives            -> JASArchiveHandlerLocal
#   - "IL"-encrypted files     -> detected through their magic header and
#                                 decrypted like the game's loader hook does

from __future__ import print_function
import sys
import os
import argparse
import hashlib
import pickle
import zlib
import struct
import binascii
import unicodedata

sys.path.append('..')
try:
    import main  # noqa: F401
except:
    pass

import renpy.object  # noqa: F401
# Recent Ren'Py (8.4+): renpy/config.py references renpy.error in a type
# annotation, so it must be imported before renpy.config. Missing on older versions.
try:
    import renpy.error  # noqa: F401
except ImportError:
    pass
import renpy.config
import renpy.loader
try:
    import renpy.util  # noqa: F401
except:
    pass


# ---------------------------------------------------------------------------
# Python 2 / 3 helpers
# ---------------------------------------------------------------------------

_TEXT = type(u'')


def _to_bytes(s):
    if isinstance(s, bytes):
        return s
    return s.encode('utf-8', 'replace')


_CREATED_DIRS = set()


def _makedirs(path):
    if not path or path in _CREATED_DIRS:
        return
    if not os.path.isdir(path):
        try:
            os.makedirs(path)
        except OSError:
            if not os.path.isdir(path):
                raise
    _CREATED_DIRS.add(path)


def _safe_join(base, name):
    """Join paths, refusing names that would escape the output directory."""
    name = name.replace('\\', '/')
    parts = [p for p in name.split('/') if p not in ('', '.')]
    if not parts or '..' in parts:
        return None
    return os.path.join(base, *parts)


# ---------------------------------------------------------------------------
# SHAKE-256: hashlib when available (Python 3.6+), otherwise a pure Python
# implementation (needed for Python 2.7). Slower, but gives identical output.
# ---------------------------------------------------------------------------

_M64 = 0xFFFFFFFFFFFFFFFF

_KECCAK_RC = [
    0x0000000000000001, 0x0000000000008082, 0x800000000000808A,
    0x8000000080008000, 0x000000000000808B, 0x0000000080000001,
    0x8000000080008081, 0x8000000000008009, 0x000000000000008A,
    0x0000000000000088, 0x0000000080008009, 0x000000008000000A,
    0x000000008000808B, 0x800000000000008B, 0x8000000000008089,
    0x8000000000008003, 0x8000000000008002, 0x8000000000000080,
    0x000000000000800A, 0x800000008000000A, 0x8000000080008081,
    0x8000000000008080, 0x0000000080000001, 0x8000000080008008,
]

_KECCAK_ROT = [
    [0, 36, 3, 41, 18],
    [1, 44, 10, 45, 2],
    [62, 6, 43, 15, 61],
    [28, 55, 25, 21, 56],
    [27, 20, 39, 8, 14],
]


def _rol64(a, n):
    n %= 64
    if n == 0:
        return a
    return ((a << n) | (a >> (64 - n))) & _M64


def _keccak_f(lanes):
    for rnd in range(24):
        # theta
        c = [lanes[x] ^ lanes[x + 5] ^ lanes[x + 10] ^ lanes[x + 15] ^ lanes[x + 20]
             for x in range(5)]
        d = [c[(x - 1) % 5] ^ _rol64(c[(x + 1) % 5], 1) for x in range(5)]
        lanes = [lanes[i] ^ d[i % 5] for i in range(25)]
        # rho + pi
        b = [0] * 25
        for x in range(5):
            for y in range(5):
                b[y + 5 * ((2 * x + 3 * y) % 5)] = _rol64(lanes[x + 5 * y],
                                                          _KECCAK_ROT[x][y])
        # chi
        lanes = [b[x + 5 * y] ^ ((~b[(x + 1) % 5 + 5 * y]) & b[(x + 2) % 5 + 5 * y])
                 for y in range(5) for x in range(5)]
        # iota
        lanes[0] ^= _KECCAK_RC[rnd]
    return lanes


def _shake256_pure(data, n):
    rate = 136
    buf = bytearray(data)
    buf.append(0x1F)
    while len(buf) % rate:
        buf.append(0)
    buf[-1] |= 0x80

    lanes = [0] * 25
    for off in range(0, len(buf), rate):
        block = struct.unpack('<17Q', bytes(buf[off:off + rate]))
        for i in range(17):
            lanes[i] ^= block[i]
        lanes = _keccak_f(lanes)

    out = bytearray()
    while True:
        out += struct.pack('<17Q', *lanes[:17])
        if len(out) >= n:
            break
        lanes = _keccak_f(lanes)
    return bytes(out[:n])


def _shake256(data, n):
    if hasattr(hashlib, 'shake_256'):
        return hashlib.shake_256(data).digest(n)
    return _shake256_pure(data, n)


# ---------------------------------------------------------------------------
# "IL" encryption (optional: only applied when the magic header is present)
# ---------------------------------------------------------------------------

_KD = [0x13, 0x16, 0x05, 0x0A, 0x08, 0x15, 0x0E, 0x1F,
       0x19, 0x0E, 0x05, 0x68, 0x6A, 0x68, 0x6F, 0x05, 0x2C, 0x68]
_SK = bytes(bytearray(b ^ 0x5A for b in _KD))

_MH = b'\x00\x49\x4C\x01'
_MHL = len(_MH)


def _ks(filename, n):
    """Keystream for a file: SHAKE-256(secret + file name)."""
    return _shake256(_SK + _to_bytes(filename), n)


def _xor(a, b):
    """XOR two byte strings of equal length (fast, works on Python 2 and 3)."""
    n = len(a)
    if n == 0:
        return b''
    val = int(binascii.hexlify(a), 16) ^ int(binascii.hexlify(b), 16)
    return binascii.unhexlify('%0*x' % (2 * n, val))


def is_il_encrypted(data):
    return bool(data) and len(data) > _MHL and data[:_MHL] == _MH


def _sig_check(ext, head):
    """Check the file signature for an extension.

    Returns True/False when the signature for `ext` is known, None otherwise.
    """
    if ext == '.png':
        return head.startswith(b'\x89PNG')
    if ext in ('.jpg', '.jpeg', '.jpe'):
        return head.startswith(b'\xff\xd8\xff')
    if ext == '.gif':
        return head.startswith(b'GIF8')
    if ext == '.bmp':
        return head.startswith(b'BM')
    if ext == '.webp':
        return head[:4] == b'RIFF' and head[8:12] == b'WEBP'
    if ext == '.wav':
        return head[:4] == b'RIFF' and head[8:12] == b'WAVE'
    if ext in ('.ogg', '.oga', '.ogv', '.opus'):
        return head.startswith(b'OggS')
    if ext == '.flac':
        return head.startswith(b'fLaC')
    if ext == '.mp3':
        return head.startswith(b'ID3') or (
            len(head) > 1 and bytearray(head[:2])[0] == 0xFF
            and (bytearray(head[:2])[1] & 0xE0) == 0xE0)
    if ext in ('.webm', '.mkv'):
        return head.startswith(b'\x1a\x45\xdf\xa3')
    if ext in ('.mp4', '.m4a', '.m4v', '.avif'):
        return head[4:8] == b'ftyp'
    if ext == '.ttf':
        return head[:4] in (b'\x00\x01\x00\x00', b'true', b'ttcf')
    if ext == '.otf':
        return head.startswith(b'OTTO')
    return None


_SNIFF_EXTS = ('.png', '.jpg', '.gif', '.webp', '.wav', '.ogg', '.flac',
               '.mp3', '.webm', '.mp4', '.ttf', '.otf', '.bmp')


def _sniff_any(head):
    """True if the data looks like any known format, whatever the extension."""
    for ext in _SNIFF_EXTS:
        if _sig_check(ext, head):
            return True
    return False


def _name_variants(filename):
    """Candidate key names: the game may request a name that differs from the index."""
    out = []

    def add(n):
        if n not in out:
            out.append(n)

    add(filename)
    n = filename.replace('\\', '/')
    add(n)
    if n.startswith('game/'):
        add(n[5:])
    else:
        add('game/' + n)
    add(n.lower())
    add(n.split('/')[-1])
    if isinstance(n, _TEXT):
        add(unicodedata.normalize('NFC', n))
        add(unicodedata.normalize('NFD', n))
    return out


def decrypt_il_checked(filename, data):
    """Decrypt IL data (magic header included) and verify the result.

    Returns (content, status) where status is:
      'ok'           the decrypted data has a valid file signature
      'unverified'   no known signature for this extension (file name used as key)
      'unrecognized' no key name produced a recognizable file
    """
    payload = data[_MHL:]
    ext = os.path.splitext(filename)[1].lower()
    head_len = min(16, len(payload))

    if _sig_check(ext, b'') is None:
        # No known signature for this extension: nothing to verify against.
        return _xor(payload, _ks(filename, len(payload))), 'unverified'

    head = payload[:head_len]
    for cand in _name_variants(filename):
        # SHAKE is a stream: digest(16) is the beginning of digest(n).
        if _sig_check(ext, _xor(head, _ks(cand, head_len))):
            return _xor(payload, _ks(cand, len(payload))), 'ok'

    # No name matches the extension: the content may simply be another format
    # than its extension says (e.g. an MP3 named .ogg). Accept any known format.
    if _sniff_any(_xor(head, _ks(filename, head_len))):
        return _xor(payload, _ks(filename, len(payload))), 'ok'

    return _xor(payload, _ks(filename, len(payload))), 'unrecognized'


class ILStats(object):
    """Collects the results of IL decryption and prints a short report."""

    def __init__(self, unrecognized_written=True):
        self.unrecognized_written = unrecognized_written
        self.ok = 0
        self.unverified = 0
        self.unrecognized = []

    def add(self, filename, status):
        if status == 'ok':
            self.ok += 1
        elif status == 'unverified':
            self.unverified += 1
        else:
            self.unrecognized.append(filename)

    def total(self):
        return self.ok + self.unverified + len(self.unrecognized)

    def report(self):
        if not self.total():
            return
        print('  IL: %d file(s) decrypted (%d verified, %d unverified, %d unrecognized)'
              % (self.total(), self.ok, self.unverified, len(self.unrecognized)))
        note = 'written' if self.unrecognized_written else 'left untouched'
        for name in self.unrecognized[:10]:
            print('  [!] Unrecognized signature (%s): %s' % (note, name))
        if len(self.unrecognized) > 10:
            print('  [!] ... and %d more' % (len(self.unrecognized) - 10))
        if not hasattr(hashlib, 'shake_256'):
            print('  (pure Python SHAKE-256 in use: slower than hashlib)')


# ---------------------------------------------------------------------------
# Archive handlers
# ---------------------------------------------------------------------------

class JASArchiveHandlerLocal(object):
    """
    Standalone JAS Handler (without Ren'Py)
    """

    def __init__(self, file_path):
        self.file = str(file_path)
        self.index = {}
        self._load_index()

    def _decode_header(self, header):
        # The dev always returns this string, so we can use it to find the offsets and key
        return "danstoncullabalayette"

    @staticmethod
    def _loads(raw):
        if sys.version_info[0] >= 3:
            try:
                return pickle.loads(raw, encoding="utf-8")
            except UnicodeDecodeError:
                return pickle.loads(raw, encoding="latin1")
        return pickle.loads(raw)

    def _load_index(self):
        with open(self.file, "rb") as f:
            header = f.read(40)

            # 1) decode() -> returns a fixed string
            decoded = self._decode_header(header)

            # 2) MD5
            md5hex = hashlib.md5(decoded.encode()).hexdigest()
            x50 = int(md5hex[0], 16) % 8
            x4B = int(md5hex[1], 16) % 4

            # 3) extraction of hex fields
            x22 = header[8 + x50: 24 + x50].decode().replace("X", "0")
            x23 = header[25 + x4B: 33 + x4B].decode().replace("X", "0")

            x4F = int(x22, 16)  # offset index
            x6B = int(x23, 16)  # XOR key

            # 4) reading the index
            f.seek(x4F)
            raw = f.read()
            try:
                index = self._loads(zlib.decompress(raw))
            except Exception:
                raise RuntimeError("Unable to decompress the JAS index")

            # 5) decoding the offsets
            fixed = {}
            for name, entries in index.items():
                new_entries = []
                for e in entries:
                    if len(e) == 2:
                        off, size = e
                        new_entries.append((off ^ x6B, size ^ x6B))
                    else:
                        off, size, extra = e
                        new_entries.append((off ^ x6B, size ^ x6B, extra))
                fixed[name] = new_entries

            self.index = fixed

    def list(self):
        return list(self.index.keys())

    def __del__(self):
        if getattr(self, "handle", None) is not None:
            self.handle.close()

    def read(self, filename):
        entries = self.index.get(filename)
        if not entries:
            return None

        off, size = entries[0][:2]
        if getattr(self, "handle", None) is None:
            self.handle = open(self.file, "rb")
        self.handle.seek(off)
        return self.handle.read(size)


class RenPyArchive(object):
    """Archive reader based on Ren'Py's own loader."""

    def __init__(self, file_path, index=0):
        self.file = str(file_path)
        self.indexes = {}
        self.load(self.file, index)

    def convert_filename(self, filename):
        drive, filename = os.path.splitdrive(
            os.path.normpath(filename).replace(os.sep, '/')
        )
        return filename

    def list(self):
        return list(self.indexes)

    def read(self, filename):
        filename = self.convert_filename(filename)
        idx = self.indexes.get(filename)
        if filename != '.' and isinstance(idx, list):
            if hasattr(renpy.loader, "load_from_archive"):
                subfile = renpy.loader.load_from_archive(filename)
            else:
                subfile = renpy.loader.load_core(filename)
            return subfile.read()
        return None

    def load(self, filename, index):
        base = os.path.splitext(os.path.basename(filename))[0]

        if base not in renpy.config.archives:
            renpy.config.archives.append(base)

        archive_dir = os.path.dirname(os.path.realpath(filename))
        renpy.config.searchpath = [archive_dir]
        renpy.config.basedir = os.path.dirname(renpy.config.searchpath[0])
        renpy.loader.index_archives()

        archives_obj = renpy.loader.archives

        # Auto-detection: dict (older Ren'Py 8) or list of (prefix, index) tuples
        entry = None
        if isinstance(archives_obj, dict):
            entry = archives_obj.get(base)
        else:
            for e in archives_obj:
                if e[0] == base:
                    entry = e
                    break
            if entry is None and 0 <= index < len(archives_obj):
                entry = archives_obj[index]

        if entry is None:
            raise RuntimeError("Ren'Py did not index the archive '%s'" % base)

        for f, idx in entry[1].items():
            self.indexes[f] = idx


def _pickle_loads_bytes(raw):
    if sys.version_info[0] >= 3:
        return pickle.loads(raw, encoding="bytes")
    return pickle.loads(raw)


def _norm_name(name):
    if sys.version_info[0] >= 3 and isinstance(name, bytes):
        try:
            return name.decode("utf-8")
        except UnicodeDecodeError:
            return name.decode("latin-1")
    return name


def _norm_prefix(prefix):
    if prefix is None:
        return b''
    if isinstance(prefix, bytes):
        return prefix
    return prefix.encode("latin-1")


class RPALocalHandler(object):
    """
    Standalone RPA-2.0 / 3.0 / 3.2 reader (without Ren'Py).
    Used as a fallback when Ren'Py's loader cannot index the archive.
    """

    def __init__(self, file_path):
        self.file = str(file_path)
        self.index = {}
        self._load_index()

    def _load_index(self):
        with open(self.file, "rb") as f:
            parts = f.readline(200).split()
            if not parts or not parts[0].startswith(b"RPA-"):
                raise RuntimeError("Unrecognized RPA header")

            version = parts[0]
            offset = int(parts[1], 16)
            if version.startswith(b"RPA-3.2"):
                keys = parts[3:]
            elif version.startswith(b"RPA-3"):
                keys = parts[2:]
            else:  # RPA-2.0: no key
                keys = []

            key = 0
            for k in keys:
                key ^= int(k, 16)

            f.seek(offset)
            raw = zlib.decompress(f.read())

        data = _pickle_loads_bytes(raw)
        for name, entries in data.items():
            fixed = []
            for e in entries:
                off, size = e[0] ^ key, e[1] ^ key
                prefix = _norm_prefix(e[2]) if len(e) > 2 else b''
                fixed.append((off, size, prefix))
            self.index[_norm_name(name)] = fixed

    def list(self):
        return list(self.index.keys())

    def __del__(self):
        if getattr(self, "handle", None) is not None:
            self.handle.close()

    def read(self, filename):
        entries = self.index.get(filename)
        if not entries:
            return None
        off, size, prefix = entries[0]
        if getattr(self, "handle", None) is None:
            self.handle = open(self.file, "rb")
        self.handle.seek(off)
        return prefix + self.handle.read(size - len(prefix))


def pick_handler(path):
    """RenPyArchive by default; JAS only for .jas files."""
    if os.path.splitext(str(path))[1].lower() == ".jas":
        return JASArchiveHandlerLocal
    return RenPyArchive


def _read_header(path, n=48):
    try:
        with open(path, "rb") as f:
            return f.read(n)
    except (IOError, OSError):
        return b''


def open_archive(path, archive_class=None):
    """Open an archive with the chosen handler.

    If Ren'Py's loader fails, fall back to the built-in RPA reader, then to JAS.
    """
    if archive_class is None:
        archive_class = pick_handler(path)
    try:
        return archive_class(path)
    except Exception:
        if archive_class is not RenPyArchive:
            raise

    if _read_header(path).startswith(b'RPA-'):
        print("  Ren'Py loader unavailable, using the built-in RPA reader")
        return RPALocalHandler(path)

    try:
        archive = JASArchiveHandlerLocal(path)
        if archive.index:
            print('  JAS archive detected')
            return archive
    except Exception:
        pass

    raise RuntimeError("Unrecognized archive format: %s" % path)


# ---------------------------------------------------------------------------
# Main logic
# ---------------------------------------------------------------------------

def list_archive(arch_path, archive_class=None):
    print('Contents of "%s":' % arch_path)
    archive = open_archive(arch_path, archive_class)
    for filename in archive.list():
        print("  ", filename)


def _collect_exts(obj):
    """Extensions declared by a handler (or by an object holding handlers)."""
    exts = []
    for attr in ("get_supported_extensions", "get_supported_ext"):
        fn = getattr(obj, attr, None)
        if callable(fn):
            try:
                exts.extend(fn())
            except Exception:
                pass
    return exts


def discover_extensions():
    exts = []
    handlers = getattr(renpy.loader, "archive_handlers", None)

    if handlers is not None:
        # Recent Ren'Py: an ArchiveHandlers object exposing the extensions directly
        exts.extend(_collect_exts(handlers))

        # Older Ren'Py: a plain list of handlers
        try:
            for handler in handlers:
                exts.extend(_collect_exts(handler))
        except TypeError:
            # Not iterable: try its internal containers
            for attr in ("handlers", "_handlers"):
                sub = getattr(handlers, attr, None)
                if sub is None:
                    continue
                try:
                    for handler in sub:
                        exts.extend(_collect_exts(handler))
                except TypeError:
                    pass

    # Normalize to ".ext"
    exts = [e if e.startswith('.') else '.' + e for e in exts if e]

    if not exts:
        exts.append('.rpa')

    # Add manually if the handler is not detected
    if '.jas' not in exts:
        exts.append('.jas')

    if '.rpc' not in exts:
        exts.append('.rpc')

    return sorted(set(e.lower() for e in exts))


def discover_archives(search_dir, extensions):
    archives = []
    for root, dirs, files in os.walk(str(search_dir)):
        for file in files:
            ext = os.path.splitext(file)[1].lower()
            if ext and ext in extensions and '%' not in file:
                archives.append(os.path.join(root, file))
    return archives


def extract_archive(arch_path, output, archive_class=None):
    if archive_class is None:
        archive_class = pick_handler(arch_path)

    print('  Unpacking "%s" ...' % arch_path)
    archive = open_archive(arch_path, archive_class)
    files = archive.list()
    if hasattr(archive, 'index') and isinstance(archive.index, dict):
        files.sort(key=lambda fn: archive.index[fn][0][0] if archive.index.get(fn) else 0)

    _makedirs(output)

    il = ILStats()
    written = 0
    skipped = 0
    for filename in files:
        contents = archive.read(filename)
        if contents is None:
            skipped += 1
            continue

        # Optional: only when the IL magic header is detected
        if is_il_encrypted(contents):
            contents, status = decrypt_il_checked(filename, contents)
            il.add(filename, status)

        outfile = _safe_join(output, filename)
        if outfile is None:
            print('  [!] Skipped invalid path: %s' % filename)
            skipped += 1
            continue

        _makedirs(os.path.dirname(outfile))
        with open(outfile, 'wb') as f:
            f.write(contents)
        written += 1

    il.report()
    print('  %d file(s) extracted' % written)
    if skipped:
        print('  [!] %d entry(ies) skipped' % skipped)


def decrypt_tree(root, quiet=False):
    """Decrypt IL-encrypted loose files (outside archives) in place.

    The key name is the path relative to `root` (i.e. relative to the game folder,
    which is what the game requests). Files whose signature is not recognized
    after decryption are left untouched.
    """
    root = os.path.abspath(root)
    strip_game = os.path.basename(root).lower() != 'game'
    il = ILStats(unrecognized_written=False)
    for dirpath, dirs, files in os.walk(root):
        for fn in files:
            full = os.path.join(dirpath, fn)
            try:
                with open(full, 'rb') as f:
                    head = f.read(_MHL + 1)
                    if not is_il_encrypted(head):
                        continue
                    data = head + f.read()
            except (IOError, OSError):
                continue
            rel = os.path.relpath(full, root).replace(os.sep, '/')
            if strip_game and rel.startswith('game/'):
                rel = rel[5:]
            contents, status = decrypt_il_checked(rel, data)
            il.add(rel, status)
            if status != 'unrecognized':
                with open(full, 'wb') as f:
                    f.write(contents)
    if not il.total():
        if not quiet:
            print('No IL-encrypted files found in "%s".' % root)
        return
    print('  IL-encrypted files outside archives in "%s":' % root)
    il.report()


def main():
    parser = argparse.ArgumentParser(
        description="Tool for working with Ren'Py archive files.",
        add_help=True
    )
    parser.add_argument('-l', '--list', action="store_true", dest='list_only',
                        help="List the contents of the archive without extracting them")
    parser.add_argument('-r', action="store_true", dest='remove',
                        help='Remove archives after extraction.')
    parser.add_argument('-x', dest='archive', type=str,
                        help='Specific archive file to extract (full path).')
    parser.add_argument('-d', dest='decrypt_dir', type=str,
                        help='Decrypt IL-encrypted loose files in place in this folder '
                             '(paths relative to it, e.g. the game folder).')
    parser.add_argument('-o', dest='output', type=str, default='.',
                        help='Output directory for extracted files.')
    args = parser.parse_args()

    if args.decrypt_dir:
        decrypt_tree(args.decrypt_dir)
        return

    output = os.path.abspath(args.output)
    archive_filter = args.archive
    remove = args.remove

    extensions = discover_extensions()

    # -x mode: extract only the specified archive (exact path)
    if archive_filter:
        target = os.path.abspath(archive_filter)

        if not os.path.exists(target):
            basename = os.path.basename(archive_filter)
            found = None
            for root, dirs, files in os.walk('.'):
                if basename in files:
                    found = os.path.join(root, basename)
                    break
            if found is None:
                print('Archive "%s" not found.' % archive_filter)
                sys.exit(1)
            target = os.path.abspath(found)

        handler = pick_handler(target)

        if args.list_only:
            list_archive(target, handler)
            return

        extract_archive(target, output, handler)
        decrypt_tree(output, quiet=True)  # IL-encrypted files outside archives, if any

        if remove:
            os.remove(target)
        return

    # Default mode
    archives = discover_archives('.', extensions)

    if not archives:
        print("No archives found.")
        return

    for arch in archives:
        handler = pick_handler(arch)

        if args.list_only:
            list_archive(arch, handler)
        else:
            extract_archive(arch, output, handler)

    if not args.list_only:
        decrypt_tree(output, quiet=True)  # IL-encrypted files outside archives, if any

    if remove:
        for arch in archives:
            os.remove(arch)


if __name__ == "__main__":
    main()