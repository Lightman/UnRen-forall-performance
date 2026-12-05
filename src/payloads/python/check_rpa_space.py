#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""Pre-flight disk space estimator for UnRen RPA extraction (Python 2.7 & 3.x)."""

from __future__ import print_function

import os
import sys
import zlib
import json

if sys.version_info[0] >= 3 and sys.version_info < (3, 8):
    try:
        import pickle5 as pickle
    except Exception:
        import pickle
else:
    import pickle


def _unpickle(data):
    if sys.version_info[0] >= 3:
        return pickle.loads(data, encoding='latin1')
    return pickle.loads(data)


def _to_unicode_path(p):
    if sys.version_info[0] < 3 and not isinstance(p, unicode):
        for enc in ('utf-8', sys.getfilesystemencoding() or 'mbcs', 'latin-1'):
            try:
                return p.decode(enc)
            except UnicodeDecodeError:
                pass
    return p


def _get_free_space(path):
    try:
        target = os.path.abspath(path)
        while target and not os.path.exists(target):
            parent = os.path.dirname(target)
            if parent == target:
                break
            target = parent
        if os.name == 'nt':
            import ctypes
            free_bytes = ctypes.c_ulonglong(0)
            utarget = _to_unicode_path(target)
            res = ctypes.windll.kernel32.GetDiskFreeSpaceExW(
                ctypes.c_wchar_p(utarget), ctypes.byref(free_bytes), None, None
            )
            if res:
                return int(free_bytes.value)
        elif hasattr(os, 'statvfs'):
            st = os.statvfs(target)
            return int(st.f_bavail * st.f_frsize)
    except Exception:
        pass
    return None


def _get_volume_id(path):
    target = os.path.abspath(path)
    while target and not os.path.exists(target):
        parent = os.path.dirname(target)
        if parent == target:
            break
        target = parent
    if os.name == 'nt':
        try:
            import ctypes
            utarget = _to_unicode_path(target)
            buf = ctypes.create_unicode_buffer(1024)
            if ctypes.windll.kernel32.GetVolumePathNameW(ctypes.c_wchar_p(utarget), buf, 1024):
                return buf.value.rstrip('\\/').upper()
        except Exception:
            pass
    drive = os.path.splitdrive(target)[0]
    return drive.upper() if drive else target


def _fmt_bytes(n):
    if n is None:
        return '?'
    val = float(n)
    for unit in ('B', 'KB', 'MB', 'GB', 'TB'):
        if val < 1024.0 or unit == 'TB':
            if unit == 'B':
                return '%d B' % int(val)
            return '%.2f %s' % (val, unit) if unit in ('GB', 'TB') else '%.1f %s' % (val, unit)
        val /= 1024.0
    return '%d B' % int(val)


def _cluster_align(length):
    if length <= 0:
        return 0
    if length <= 700:
        return length
    return ((length + 4095) // 4096) * 4096


def _decode_svac1_ogg(data):
    marker = b'\x03vorbis'
    pos = data.find(marker)
    if pos == -1:
        return None
    import struct
    vendor_len = struct.unpack('<I', data[pos + 7:pos + 11])[0]
    comment_start = pos + 11 + vendor_len
    comment_count = struct.unpack('<I', data[comment_start:comment_start + 4])[0]
    p = comment_start + 4
    for _ in range(comment_count):
        length = struct.unpack('<I', data[p:p + 4])[0]
        p += 4
        comment = data[p:p + length]
        p += length
        if comment.startswith(b'JSON='):
            return comment[5:].decode('utf-8')
    return None


def _estimate_unpacked_size(path, raw_size):
    """Estimate unpacked on-disk size by reading only the archive's index footer.
    Falls back to raw_size for encrypted/custom/unrecognized archive formats.
    """
    try:
        with open(path, 'rb') as f:
            header = f.readline(256)
            if not header:
                return raw_size
            magic = header.decode('utf-8', 'replace')
            parts = magic.split()
            if not parts:
                return raw_size

            # True SVAC-1.0 (4 header tokens)
            if magic.startswith('SVAC-1.0 ') and len(parts) == 4:
                offset = int(parts[1], 16)
                f.seek(offset)
                compressed = f.read()
                try:
                    jtxt = zlib.decompress(compressed).decode('utf-8')
                except Exception:
                    jtxt = _decode_svac1_ogg(compressed)
                if jtxt:
                    raw = json.loads(jtxt)
                    total = 0
                    for info in raw.get('files', {}).values():
                        total += _cluster_align(int(info[1]))
                    if total > 0:
                        return total
                return raw_size

            # Standard RPA-2.0 / RPA-3.0 / RWA-3.0 / RPA-3.2 / false SVAC
            key = 0
            if magic.startswith('RPA-3.2 '):
                offset = int(parts[1], 16)
                for subkey in parts[3:]:
                    key ^= int(subkey, 16)
            elif magic.startswith('RPA-3.0 ') or magic.startswith('RWA-3.0 ') or magic.startswith('SVAC-1.0 '):
                offset = int(parts[1], 16)
                for subkey in parts[2:]:
                    key ^= int(subkey, 16)
            elif magic.startswith('RPA-2.0 '):
                offset = int(parts[1], 16)
            else:
                return raw_size

            f.seek(offset)
            indexes = _unpickle(zlib.decompress(f.read()))
            if not isinstance(indexes, dict) or not indexes:
                return raw_size

            total = 0
            for entries in indexes.values():
                if not entries:
                    continue
                for entry in entries:
                    length = int(entry[1]) ^ key
                    if length < 0:
                        return raw_size
                    total += _cluster_align(length)
            return total if total > 0 else raw_size
    except Exception:
        return raw_size


def _collect_archives(game_dir, exts):
    ext_set = set(e.lower().lstrip('.') for e in exts if e.strip())
    archives = []
    if not os.path.isdir(game_dir) or not ext_set:
        return archives
    for root, dirs, files in os.walk(game_dir):
        dirs.sort()
        for fn in sorted(files):
            if fn.lower() == '0x52_urm.rpa':
                continue
            ext = os.path.splitext(fn)[1].lower().lstrip('.')
            if ext in ext_set:
                full = os.path.join(root, fn)
                rel = os.path.relpath(full, game_dir)
                if rel.lower() == os.path.join('saves', 'persistent'):
                    continue
                archives.append((full, rel))
    return archives


def _emit(key, val):
    text = '%s=%s' % (key, val)
    if sys.version_info[0] < 3:
        if isinstance(text, unicode):
            text = text.encode('utf-8', 'replace')
    print(text)


def main():
    if len(sys.argv) < 4:
        sys.exit(0)

    workdir = sys.argv[1]
    extractdir = sys.argv[2]
    game_dir = os.path.join(workdir, 'game')

    free_bytes = _get_free_space(extractdir)
    if free_bytes is None:
        _emit('SP_STATUS', 'OK')
        return

    abs_extract = os.path.abspath(extractdir)
    drive = os.path.splitdrive(abs_extract)[0] or abs_extract
    same_drive = (_get_volume_id(game_dir) == _get_volume_id(extractdir))

    # Single-file mode (used when user selects individual archives)
    if sys.argv[3] == '--file' and len(sys.argv) >= 5:
        arch_path = sys.argv[4]
        try:
            raw_size = int(os.path.getsize(arch_path))
        except OSError:
            _emit('SP_STATUS', 'OK')
            return
        unpacked = _estimate_unpacked_size(arch_path, raw_size)
        try:
            rel = os.path.relpath(arch_path, game_dir)
        except Exception:
            rel = os.path.basename(arch_path)
        _emit('SP_DRIVE', drive)
        _emit('SP_FREE', _fmt_bytes(free_bytes))
        _emit('SP_NEED', _fmt_bytes(unpacked))
        _emit('SP_MAXNAME', rel)
        _emit('SP_STATUS', 'LOW_SPACE' if unpacked > free_bytes else 'OK')
        return

    # Full-scan mode (all archives matching detected extensions)
    exts = sys.argv[3].split()
    archives = _collect_archives(game_dir, exts)
    if not archives:
        _emit('SP_STATUS', 'OK')
        return

    total_need = 0
    max_need = 0
    max_name = ''
    slack_sum = 0
    sizes = []
    for full, rel in archives:
        try:
            raw_size = int(os.path.getsize(full))
        except OSError:
            continue
        unpacked = _estimate_unpacked_size(full, raw_size)
        sizes.append((raw_size, unpacked))
        total_need += unpacked
        if unpacked >= max_need:
            max_need = unpacked
            max_name = rel
        if unpacked > raw_size:
            slack_sum += (unpacked - raw_size)

    if same_drive:
        del_need = 0
        for raw_size, unpacked in sizes:
            own_slack = max(0, unpacked - raw_size)
            peak = unpacked + (slack_sum - own_slack)
            if peak > del_need:
                del_need = peak
    else:
        del_need = total_need

    _emit('SP_DRIVE', drive)
    _emit('SP_FREE', _fmt_bytes(free_bytes))
    _emit('SP_TOTAL', _fmt_bytes(total_need))
    _emit('SP_DEL', _fmt_bytes(del_need))
    _emit('SP_MAX', _fmt_bytes(max_need))
    _emit('SP_MAXNAME', max_name)
    _emit('SP_COUNT', str(len(archives)))
    _emit('SP_SAMEDRIVE', '1' if same_drive else '0')
    _emit('SP_FITS_KEEP', '1' if total_need <= free_bytes else '0')
    _emit('SP_FITS_DEL', '1' if del_need <= free_bytes else '0')

    if total_need <= free_bytes:
        _emit('SP_STATUS', 'OK')
    elif same_drive and del_need <= free_bytes:
        _emit('SP_STATUS', 'FIT_IF_DEL')
    else:
        _emit('SP_STATUS', 'LOW_SPACE')


if __name__ == '__main__':
    main()
