#!/usr/bin/env python3
# -*- coding: utf-8 -*-

from __future__ import print_function

import sys
import os
import codecs
import zlib
import errno
import threading
from collections import deque

if sys.version_info < (3, 8):
    try:
        import pickle5 as pickle
    except:
        import pickle
        print('warning: pickle5 module could not be loaded and Python version is < 3.8,', file=sys.stderr)
        print('         newer Ren\'Py games may fail to unpack!', file=sys.stderr)
        if sys.version_info >= (3, 5):
            print('         if this occurs, fix it by installing pickle5:', file=sys.stderr)
            print('             {} -m pip install pickle5'.format(sys.executable), file=sys.stderr)
        else:
            print('         if this occurs, please upgrade to a newer Python (>= 3.5).', file=sys.stderr)
        print(file=sys.stderr)
else:
    import pickle


if sys.version_info[0] >= 3:
    def _unicode(text):
        return text

    def _printable(text):
        return text

    def _unmangle(data):
        if type(data) == bytes:
            return data
        else:
            return data.encode('latin1')

    def _unpickle(data):
        # Specify latin1 encoding to prevent raw byte values from causing an ASCII decode error.
        return pickle.loads(data, encoding='latin1')
elif sys.version_info[0] == 2:
    def _unicode(text):
        if isinstance(text, unicode):
            return text
        return text.decode('utf-8')

    def _printable(text):
        return text.encode('utf-8')

    def _unmangle(data):
        return data

    def _unpickle(data):
        return pickle.loads(data)


EXIT_ENOSPC = 28

_ANSI_WARN = u'[ \x1b[38;5;208mWARN\x1b[0m ]'
_ANSI_INFO = u'[ \x1b[96mINFO\x1b[0m ]'
_ANSI_YEL = u'\x1b[93m'
_ANSI_RES = u'\x1b[0m'

_ENOSPC_MSGS = {
    'en': {
        'hdr': u'No space left on drive {drive} ({free} free) while unpacking: {name}',
        'ask': u'Free up disk space and press [Y] to continue, or [N] to cancel and remove extracted files: ',
        'cleaned': u'Removed {files} extracted file(s) ({freed} freed) and {dirs} folder(s).',
        'cleaned_none': u'No newly extracted files could be removed automatically.',
        'partial_warn': u'Could not remove all extracted files automatically.',
        'manual_dirs': u'Created folders (you can delete them manually to free space):',
        'manual_files': u'Files that could not be removed:',
        'more': u'... and {n} more',
    },
    'fr': {
        'hdr': u'Espace disque insuffisant sur le lecteur {drive} ({free} libre) lors de la d\u00e9compression de : {name}',
        'ask': u'Lib\u00e9rez de l\'espace disque et appuyez sur [O] pour continuer, ou [N] pour annuler et supprimer les fichiers extraits : ',
        'cleaned': u'{files} fichier(s) extrait(s) ({freed} lib\u00e9r\u00e9s) et {dirs} dossier(s) supprim\u00e9(s).',
        'cleaned_none': u'Aucun fichier nouvellement extrait n\'a pu \u00eatre supprim\u00e9 automatiquement.',
        'partial_warn': u'Impossible de supprimer automatiquement tous les fichiers extraits.',
        'manual_dirs': u'Dossiers cr\u00e9\u00e9s (vous pouvez les supprimer manuellement pour lib\u00e9rer de l\'espace) :',
        'manual_files': u'Fichiers qui n\'ont pas pu \u00eatre supprim\u00e9s :',
        'more': u'... et {n} de plus',
    },
    'es': {
        'hdr': u'No queda espacio en la unidad {drive} ({free} libres) al descomprimir: {name}',
        'ask': u'Libere espacio en disco y presione [S] para continuar, o [N] para cancelar y eliminar los archivos extra\u00eddos: ',
        'cleaned': u'Se eliminaron {files} archivo(s) extra\u00eddo(s) ({freed} liberados) y {dirs} carpeta(s).',
        'cleaned_none': u'No se pudieron eliminar autom\u00e1ticamente archivos reci\u00e9n extra\u00eddos.',
        'partial_warn': u'No se pudieron eliminar autom\u00e1ticamente todos los archivos extra\u00eddos.',
        'manual_dirs': u'Carpetas creadas (puede eliminarlas manualmente para liberar espacio):',
        'manual_files': u'Archivos que no se pudieron eliminar:',
        'more': u'... y {n} m\u00e1s',
    },
    'it': {
        'hdr': u'Spazio insufficiente sull\'unit\u00e0 {drive} ({free} liberi) durante l\'estrazione di: {name}',
        'ask': u'Libera spazio su disco e premi [S] per continuare, oppure [N] per annullare e rimuovere i file estratti: ',
        'cleaned': u'Rimossi {files} file estratti ({freed} liberati) e {dirs} cartella/e.',
        'cleaned_none': u'Impossibile rimuovere automaticamente i file appena estratti.',
        'partial_warn': u'Impossibile rimuovere automaticamente tutti i file estratti.',
        'manual_dirs': u'Cartelle create (puoi eliminarle manualmente per liberare spazio):',
        'manual_files': u'File che non \u00e8 stato possibile rimuovere:',
        'more': u'... e altri {n}',
    },
    'de': {
        'hdr': u'Kein Speicherplatz mehr auf Laufwerk {drive} ({free} frei) beim Entpacken von: {name}',
        'ask': u'Geben Sie Speicherplatz frei und dr\u00fccken Sie [J] zum Fortfahren oder [N] zum Abbrechen und L\u00f6schen der entpackten Dateien: ',
        'cleaned': u'{files} entpackte Datei(en) ({freed} freigegeben) und {dirs} Ordner entfernt.',
        'cleaned_none': u'Es konnten keine neu entpackten Dateien automatisch entfernt werden.',
        'partial_warn': u'Es konnten nicht alle entpackten Dateien automatisch entfernt werden.',
        'manual_dirs': u'Erstellte Ordner (Sie k\u00f6nnen sie manuell l\u00f6schen, um Speicherplatz freizugeben):',
        'manual_files': u'Dateien, die nicht entfernt werden konnten:',
        'more': u'... und {n} weitere',
    },
    'ru': {
        'hdr': u'\u041d\u0435\u0434\u043e\u0441\u0442\u0430\u0442\u043e\u0447\u043d\u043e \u043c\u0435\u0441\u0442\u0430 \u043d\u0430 \u0434\u0438\u0441\u043a\u0435 {drive} (\u0441\u0432\u043e\u0431\u043e\u0434\u043d\u043e {free}) \u043f\u0440\u0438 \u0440\u0430\u0441\u043f\u0430\u043a\u043e\u0432\u043a\u0435: {name}',
        'ask': u'\u041e\u0441\u0432\u043e\u0431\u043e\u0434\u0438\u0442\u0435 \u043c\u0435\u0441\u0442\u043e \u043d\u0430 \u0434\u0438\u0441\u043a\u0435 \u0438 \u043d\u0430\u0436\u043c\u0438\u0442\u0435 [Y] \u0434\u043b\u044f \u043f\u0440\u043e\u0434\u043e\u043b\u0436\u0435\u043d\u0438\u044f \u0438\u043b\u0438 [N] \u0434\u043b\u044f \u043e\u0442\u043c\u0435\u043d\u044b \u0438 \u0443\u0434\u0430\u043b\u0435\u043d\u0438\u044f \u0438\u0437\u0432\u043b\u0435\u0447\u0451\u043d\u043d\u044b\u0445 \u0444\u0430\u0439\u043b\u043e\u0432: ',
        'cleaned': u'\u0423\u0434\u0430\u043b\u0435\u043d\u043e \u0438\u0437\u0432\u043b\u0435\u0447\u0451\u043d\u043d\u044b\u0445 \u0444\u0430\u0439\u043b\u043e\u0432: {files} (\u043e\u0441\u0432\u043e\u0431\u043e\u0436\u0434\u0435\u043d\u043e {freed}) \u0438 \u043f\u0430\u043f\u043e\u043a: {dirs}.',
        'cleaned_none': u'\u041d\u0435 \u0443\u0434\u0430\u043b\u043e\u0441\u044c \u0430\u0432\u0442\u043e\u043c\u0430\u0442\u0438\u0447\u0435\u0441\u043a\u0438 \u0443\u0434\u0430\u043b\u0438\u0442\u044c \u0432\u043d\u043e\u0432\u044c \u0438\u0437\u0432\u043b\u0435\u0447\u0451\u043d\u043d\u044b\u0435 \u0444\u0430\u0439\u043b\u044b.',
        'partial_warn': u'\u041d\u0435 \u0443\u0434\u0430\u043b\u043e\u0441\u044c \u0430\u0432\u0442\u043e\u043c\u0430\u0442\u0438\u0447\u0435\u0441\u043a\u0438 \u0443\u0434\u0430\u043b\u0438\u0442\u044c \u0432\u0441\u0435 \u0438\u0437\u0432\u043b\u0435\u0447\u0451\u043d\u043d\u044b\u0435 \u0444\u0430\u0439\u043b\u044b.',
        'manual_dirs': u'\u0421\u043e\u0437\u0434\u0430\u043d\u043d\u044b\u0435 \u043f\u0430\u043f\u043a\u0438 (\u0432\u044b \u043c\u043e\u0436\u0435\u0442\u0435 \u0443\u0434\u0430\u043b\u0438\u0442\u044c \u0438\u0445 \u0432\u0440\u0443\u0447\u043d\u0443\u044e, \u0447\u0442\u043e\u0431\u044b \u043e\u0441\u0432\u043e\u0431\u043e\u0434\u0438\u0442\u044c \u043c\u0435\u0441\u0442\u043e):',
        'manual_files': u'\u0424\u0430\u0439\u043b\u044b, \u043a\u043e\u0442\u043e\u0440\u044b\u0435 \u043d\u0435 \u0443\u0434\u0430\u043b\u043e\u0441\u044c \u0443\u0434\u0430\u043b\u0438\u0442\u044c:',
        'more': u'... \u0438 \u0435\u0449\u0451 {n}',
    },
    'zh': {
        'hdr': u'\u89e3\u5305 {name} \u65f6\u9a71\u52a8\u5668 {drive} \u7a7a\u95f4\u4e0d\u8db3\uff08\u5269\u4f59 {free}\uff09',
        'ask': u'\u8bf7\u91ca\u653e\u78c1\u76d8\u7a7a\u95f4\u540e\u6309 [Y] \u7ee7\u7eed\uff0c\u6216\u6309 [N] \u53d6\u6d88\u5e76\u5220\u9664\u5df2\u63d0\u53d6\u7684\u6587\u4ef6\uff1a',
        'cleaned': u'\u5df2\u5220\u9664 {files} \u4e2a\u5df2\u63d0\u53d6\u7684\u6587\u4ef6\uff08\u91ca\u653e {freed}\uff09\u548c {dirs} \u4e2a\u6587\u4ef6\u5939\u3002',
        'cleaned_none': u'\u65e0\u6cd5\u81ea\u52a8\u5220\u9664\u65b0\u63d0\u53d6\u7684\u6587\u4ef6\u3002',
        'partial_warn': u'\u65e0\u6cd5\u81ea\u52a8\u5220\u9664\u6240\u6709\u5df2\u63d0\u53d6\u7684\u6587\u4ef6\u3002',
        'manual_dirs': u'\u5df2\u521b\u5efa\u7684\u6587\u4ef6\u5939\uff08\u60a8\u53ef\u4ee5\u624b\u52a8\u5220\u9664\u4ee5\u91ca\u653e\u7a7a\u95f4\uff09\uff1a',
        'manual_files': u'\u65e0\u6cd5\u5220\u9664\u7684\u6587\u4ef6\uff1a',
        'more': u'... \u4ee5\u53ca\u53e6\u5916 {n} \u9879',
    },
}


def _to_text(s):
    if sys.version_info[0] >= 3:
        if isinstance(s, bytes):
            return s.decode('utf-8', 'replace')
        return s
    if isinstance(s, unicode):
        return s
    return s.decode('utf-8', 'replace')


def _get_lang():
    lng = (os.environ.get('LNG') or 'en').strip().lower()[:2]
    return lng if lng in _ENOSPC_MSGS else 'en'


def _is_enospc(exc):
    if getattr(exc, 'errno', None) == errno.ENOSPC:
        return True
    if getattr(exc, 'winerror', None) in (39, 112):
        return True
    return False


def _safe_stderr(msg):
    try:
        print(msg, file=sys.stderr)
    except (IOError, OSError):
        pass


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
            if sys.version_info[0] < 3 and not isinstance(target, unicode):
                target = target.decode(sys.getfilesystemencoding() or 'mbcs', 'replace')
            res = ctypes.windll.kernel32.GetDiskFreeSpaceExW(
                ctypes.c_wchar_p(target), ctypes.byref(free_bytes), None, None
            )
            if res:
                return free_bytes.value
        elif hasattr(os, 'statvfs'):
            st = os.statvfs(target)
            return st.f_bavail * st.f_frsize
    except Exception:
        pass
    return None


def _fmt_bytes(n):
    if n is None:
        return '?'
    n = float(n)
    for unit in ('B', 'KB', 'MB', 'GB', 'TB'):
        if n < 1024.0 or unit == 'TB':
            if unit == 'B':
                return '%d B' % int(n)
            return '%.1f %s' % (n, unit)
        n /= 1024.0
    return '%d B' % int(n)


def _console_write(text):
    text = _to_text(text)
    interactive = (os.name == 'nt' and sys.stdin is not None and sys.stdin.isatty())
    if interactive:
        try:
            import ctypes
            import msvcrt
            with open('CONOUT$', 'wb', 0) as con:
                handle = msvcrt.get_osfhandle(con.fileno())
                kernel32 = ctypes.windll.kernel32
                write_console = kernel32.WriteConsoleW
                write_console.argtypes = [
                    ctypes.c_void_p, ctypes.c_wchar_p, ctypes.c_ulong,
                    ctypes.POINTER(ctypes.c_ulong), ctypes.c_void_p
                ]
                write_console.restype = ctypes.c_int
                written = ctypes.c_ulong(0)
                if write_console(ctypes.c_void_p(handle), text, len(text), ctypes.byref(written), None):
                    return
                cp = kernel32.GetConsoleOutputCP() or 65001
                enc = 'utf-8' if cp == 65001 else ('cp%d' % cp)
                con.write(text.encode(enc, 'replace'))
                return
        except Exception:
            pass
    try:
        if sys.version_info[0] < 3:
            sys.stderr.write(text.encode('utf-8', 'replace'))
        else:
            sys.stderr.write(text)
        sys.stderr.flush()
    except (IOError, OSError):
        pass


def _console_read_yn():
    yes_chars = u'YOSJ'
    if os.name == 'nt' and sys.stdin is not None and sys.stdin.isatty():
        try:
            import msvcrt
            while msvcrt.kbhit():
                ch = msvcrt.getwch()
                if ch in (u'\x00', u'\xe0') and msvcrt.kbhit():
                    msvcrt.getwch()
            while True:
                ch = msvcrt.getwch()
                if ch in (u'\x00', u'\xe0'):
                    msvcrt.getwch()
                    continue
                if ch == u'\x03':
                    _console_write(u'N\r\n')
                    return False
                up = ch.upper()
                if up in yes_chars:
                    _console_write(up + u'\r\n')
                    return True
                if up == u'N':
                    _console_write(u'N\r\n')
                    return False
        except Exception:
            pass
    try:
        line = sys.stdin.readline() if sys.stdin is not None else ''
    except Exception:
        line = ''
    if not line:
        _console_write(u'N\r\n')
        return False
    ans = _to_text(line).strip().upper()
    if ans and ans[0] in yes_chars:
        _console_write(ans[0] + u'\r\n')
        return True
    _console_write(u'N\r\n')
    return False


def _prompt_enospc(archive_path, output):
    msgs = _ENOSPC_MSGS[_get_lang()]
    abs_out = os.path.abspath(output)
    drive = os.path.splitdrive(abs_out)[0] or abs_out
    free_str = _fmt_bytes(_get_free_space(abs_out))
    arch_name = os.path.basename(_to_text(archive_path)) if archive_path else u''
    _console_write(u'\r\n')
    _console_write(u'%s %s\r\n' % (
        _ANSI_WARN,
        msgs['hdr'].format(
            drive=_ANSI_YEL + _to_text(drive) + _ANSI_RES,
            free=_ANSI_YEL + _to_text(free_str) + _ANSI_RES,
            name=_ANSI_YEL + arch_name + _ANSI_RES,
        ),
    ))
    _console_write(u'         %s' % msgs['ask'])
    return _console_read_yn()


def _makedirs_tracked(path, created_dirs, created_dirs_set):
    if not path:
        return
    norm = os.path.normpath(os.path.abspath(path))
    if norm in created_dirs_set or os.path.isdir(norm):
        return
    missing = []
    cur = norm
    while cur and not os.path.isdir(cur):
        missing.append(cur)
        parent = os.path.dirname(cur)
        if parent == cur:
            break
        cur = parent
    for d in reversed(missing):
        try:
            os.mkdir(d)
            if d not in created_dirs_set:
                created_dirs_set.add(d)
                created_dirs.append(d)
        except OSError:
            if os.path.isdir(d):
                continue
            raise


def _rollback_extraction(output, created_files, created_dirs, created_dirs_set):
    msgs = _ENOSPC_MSGS[_get_lang()]
    removed_files = 0
    freed_bytes = 0
    failed_files = []
    seen_files = set()
    for path, size in created_files:
        norm = os.path.normpath(os.path.abspath(path))
        if norm in seen_files:
            continue
        seen_files.add(norm)
        if not os.path.exists(norm):
            continue
        try:
            try:
                actual_size = os.path.getsize(norm)
            except OSError:
                actual_size = size
            os.remove(norm)
            removed_files += 1
            freed_bytes += actual_size
        except OSError:
            failed_files.append(norm)

    removed_dirs = 0
    remaining_dirs = []
    for d in reversed(created_dirs):
        if not os.path.isdir(d):
            continue
        try:
            os.rmdir(d)
            removed_dirs += 1
        except OSError:
            remaining_dirs.append(d)

    if removed_files > 0 or removed_dirs > 0:
        _console_write(u'%s %s\r\n' % (
            _ANSI_INFO,
            msgs['cleaned'].format(
                files=removed_files,
                freed=_ANSI_YEL + _to_text(_fmt_bytes(freed_bytes)) + _ANSI_RES,
                dirs=removed_dirs,
            ),
        ))
    elif not failed_files and not remaining_dirs:
        _console_write(u'%s %s\r\n' % (_ANSI_INFO, msgs['cleaned_none']))

    if failed_files or remaining_dirs:
        _console_write(u'%s %s\r\n' % (_ANSI_WARN, msgs['partial_warn']))
        rem_set = set(remaining_dirs)
        top_remaining = [
            d for d in created_dirs
            if d in rem_set and os.path.dirname(d) not in rem_set
        ]
        if top_remaining:
            _console_write(u'         %s\r\n' % msgs['manual_dirs'])
            limit = 30
            for d in top_remaining[:limit]:
                _console_write(u'           - %s%s%s\r\n' % (_ANSI_YEL, _to_text(d), _ANSI_RES))
            if len(top_remaining) > limit:
                _console_write(u'           %s\r\n' % msgs['more'].format(n=len(top_remaining) - limit))

        top_prefixes = tuple(os.path.normcase(_to_text(d)) + os.sep for d in top_remaining)
        orphan_files = [
            fp for fp in failed_files
            if not os.path.normcase(_to_text(fp)).startswith(top_prefixes)
        ]
        if orphan_files:
            _console_write(u'         %s\r\n' % msgs['manual_files'])
            limit = 15
            for fp in orphan_files[:limit]:
                _console_write(u'           - %s%s%s\r\n' % (_ANSI_YEL, _to_text(fp), _ANSI_RES))
            if len(orphan_files) > limit:
                _console_write(u'           %s\r\n' % msgs['more'].format(n=len(orphan_files) - limit))


def _makedirs_with_enospc(path, archive_path, output, created_files, created_dirs, created_dirs_set):
    while True:
        try:
            _makedirs_tracked(path, created_dirs, created_dirs_set)
            return True
        except (IOError, OSError) as e:
            if not _is_enospc(e):
                raise
            if _prompt_enospc(archive_path, output):
                continue
            _rollback_extraction(output, created_files, created_dirs, created_dirs_set)
            return False


def _write_file_with_enospc(out_path, data, archive_path, output, created_files, created_dirs, created_dirs_set):
    existed = os.path.exists(out_path)
    while True:
        try:
            with open(out_path, 'wb') as wf:
                wf.write(data)
            if not existed:
                created_files.append((out_path, len(data)))
            return True
        except (IOError, OSError) as e:
            if not _is_enospc(e):
                raise
            if not existed and os.path.exists(out_path):
                try:
                    os.remove(out_path)
                except OSError:
                    created_files.append((out_path, 0))
            if _prompt_enospc(archive_path, output):
                continue
            _rollback_extraction(output, created_files, created_dirs, created_dirs_set)
            return False

class RenPyArchive:
    file = None
    handle = None

    files = {}
    indexes = {}

    version = None
    padlength = 0
    key = None
    verbose = False

    RPA2_MAGIC = 'RPA-2.0 '
    RPA3_MAGIC = 'RPA-3.0 '
    RWA3_MAGIC = 'RWA-3.0 '
    RPA3_2_MAGIC = 'RPA-3.2 '
    SVAC1_MAGIC = 'SVAC-1.0 '

    # For backward compatibility, otherwise Python3-packed archives won't be read by Python2
    PICKLE_PROTOCOL = 2

    def __init__(self, file = None, version = 3, padlength = 0, key = 0xDEADBEEF, verbose = False):
        self.padlength = padlength
        self.key = key
        self.verbose = verbose

        if file is not None:
            self.load(file)
        else:
            self.version = version

    def __del__(self):
        if self.handle is not None:
            self.handle.close()

    # Determine archive version.
    def get_version(self):
        self.handle.seek(0)
        magic = self.handle.readline(256).decode('utf-8', 'replace')

        if magic.startswith(self.SVAC1_MAGIC):
            parts = magic.split()
            if len(parts) == 4:
                return 4      # true SVAC-1.0 archive
            else:
                return 3    # false SVAC, actually RPA-3.0 with a custom header
        elif magic.startswith(self.RPA3_2_MAGIC):
            return 3.2
        elif magic.startswith(self.RPA3_MAGIC):
            return 3
        elif magic.startswith(self.RWA3_MAGIC):
            return 3
        elif magic.startswith(self.RPA2_MAGIC):
            return 2
        elif self.file.endswith('.rpi'):
            return 1

        raise ValueError('the given file is not a valid Ren\'Py archive, or an unsupported version')

    # Extract file indexes from opened archive.
    def extract_indexes(self):
        self.handle.seek(0)
        indexes = None

        if self.version in [2, 3, 3.2]:
            # Fetch metadata.
            metadata = self.handle.readline()
            vals = metadata.split()
            offset = int(vals[1], 16)
            if self.version == 3:
                self.key = 0
                for subkey in vals[2:]:
                    self.key ^= int(subkey, 16)
            elif self.version == 3.2:
                self.key = 0
                for subkey in vals[3:]:
                    self.key ^= int(subkey, 16)

            # Load in indexes.
            self.handle.seek(offset)
            contents = zlib.decompress(self.handle.read())
            indexes = _unpickle(contents)

            # Deobfuscate indexes.
            if self.version in [3, 3.2]:
                obfuscated_indexes = indexes
                indexes = {}
                for i in obfuscated_indexes.keys():
                    if len(obfuscated_indexes[i][0]) == 2:
                        indexes[i] = [ (offset ^ self.key, length ^ self.key) for offset, length in obfuscated_indexes[i] ]
                    else:
                        indexes[i] = [ (offset ^ self.key, length ^ self.key, prefix) for offset, length, prefix in obfuscated_indexes[i] ]
        else:
            indexes = pickle.loads(zlib.decompress(self.handle.read()))

        return indexes

    # Generate pseudorandom padding (for whatever reason).
    def generate_padding(self):
        import random
        length = random.randint(1, self.padlength)

        padding = ''
        while length > 0:
            padding += chr(random.randint(1, 255))
            length -= 1

        return bytes(padding, 'utf-8')

    # Converts a filename to archive format.
    def convert_filename(self, filename):
        (drive, filename) = os.path.splitdrive(os.path.normpath(filename).replace(os.sep, '/'))
        return filename

    # Debug (verbose) messages.
    def verbose_print(self, message):
        if self.verbose:
            print(message)


    # List files in archive and current internal storage.
    def list(self):
        return list(self.indexes.keys()) + list(self.files.keys())

    # Check if a file exists in the archive.
    def has_file(self, filename):
        filename = _unicode(filename)
        return filename in self.indexes.keys() or filename in self.files.keys()

    # Read file from archive or internal storage.
    def read(self, filename):
        filename = self.convert_filename(_unicode(filename))

        # Check if the file exists in our indexes.
        if filename not in self.files and filename not in self.indexes:
            raise IOError(errno.ENOENT, 'the requested file {0} does not exist in the given Ren\'Py archive'.format(
                _printable(filename)))

        # If it's in our opened archive index, and our archive handle isn't valid, something is obviously wrong.
        if filename not in self.files and filename in self.indexes and self.handle is None:
            raise IOError(errno.ENOENT, 'the requested file {0} does not exist in the given Ren\'Py archive'.format(
                _printable(filename)))

        # Check our simplified internal indexes first, in case someone wants to read a file they added before without saving, for some unholy reason.
        if filename in self.files:
            self.verbose_print('Reading file {0} from internal storage...'.format(_printable(filename)))
            return self.files[filename]
        # We need to read the file from our open archive.
        else:
            # Read offset and length, seek to the offset and read the file contents.
            if len(self.indexes[filename][0]) == 3:
                (offset, length, prefix) = self.indexes[filename][0]
            else:
                (offset, length) = self.indexes[filename][0]
                prefix = ''

            self.verbose_print('Reading file {0} from data file {1}... (offset = {2}, length = {3} bytes)'.format(
                _printable(filename), self.file, offset, length))
            self.handle.seek(offset)
            return _unmangle(prefix) + self.handle.read(length - len(prefix))

    # Modify a file in archive or internal storage.
    def change(self, filename, contents):
        filename = _unicode(filename)

        # Our 'change' is basically removing the file from our indexes first, and then re-adding it.
        self.remove(filename)
        self.add(filename, contents)

    # Add a file to the internal storage.
    def add(self, filename, contents):
        filename = self.convert_filename(_unicode(filename))
        if filename in self.files or filename in self.indexes:
            raise ValueError('file {0} already exists in archive'.format(_printable(filename)))

        self.verbose_print('Adding file {0} to archive... (length = {1} bytes)'.format(
            _printable(filename), len(contents)))
        self.files[filename] = contents

    # Remove a file from archive or internal storage.
    def remove(self, filename):
        filename = _unicode(filename)
        if filename in self.files:
            self.verbose_print('Removing file {0} from internal storage...'.format(_printable(filename)))
            del self.files[filename]
        elif filename in self.indexes:
            self.verbose_print('Removing file {0} from archive indexes...'.format(_printable(filename)))
            del self.indexes[filename]
        else:
            raise IOError(errno.ENOENT, 'the requested file {0} does not exist in this archive'.format(_printable(filename)))

    # Load archive.
    def load(self, filename):
        filename = _unicode(filename)

        if self.handle is not None:
            self.handle.close()
        self.file = filename
        self.files = {}
        self.handle = open(self.file, 'rb')
        self.version = self.get_version()
        if self.version in [1, 2, 3, 3.2]:
            self.indexes = self.extract_indexes()
        elif self.version == 4:
            self.indexes = self.extract_svac1_indexes()
        else:
            raise ValueError('unsupported Ren\'Py archive version')

    # Extract file indexes from opened SVAC-1.0 archive.
    def extract_svac1_indexes(self):
        import json, zlib

        self.handle.seek(0)
        header = self.handle.readline().decode('utf-8')
        parts = header.split()

        # parts[1] = offset hex
        index_offset = int(parts[1], 16)

        # Go to the OggS block containing the compressed JSON data,
        # read it and try to decode it as zlib first, if that fails,
        # decode it as Ogg encapsulated Vorbis comments.
        self.handle.seek(index_offset)
        compressed = self.handle.read()

        try:
            # Variant B: Direct zlib stream, no Ogg encapsulation
            json_data = zlib.decompress(compressed).decode("utf-8")
        except:
            # Variant A: Encapsulated Ogg stream, decode it to extract the JSON from Vorbis comments
            json_data = self.decode_svac1_ogg(compressed)

        # Load JSON data into a Python dict
        raw = json.loads(json_data)

        # Convert to internal index format
        indexes = {}
        for name, info in raw["files"].items():
            offset, length = info
            indexes[name] = [(offset, length)]

        return indexes

    def decode_svac1_ogg(self, data):
        # Search for packet type 3 “vorbis”, which contains the comments with the JSON data.
        marker = b"\x03vorbis"
        pos = data.find(marker)
        if pos == -1:
            raise ValueError("SVAC-1.0: Vorbis package (type 3) not found in Ogg stream")

        # After the marker, there is a “vendor_length” field (4 little-endian bytes).
        vendor_len = int.from_bytes(data[pos+7:pos+11], "little")

        # Skip the vendor string (vendor_length bytes) to get to the comment list.
        comment_start = pos + 11 + vendor_len

        # Read the number of comments (4 bytes LE)
        comment_count = int.from_bytes(data[comment_start:comment_start+4], "little")
        p = comment_start + 4

        # Browse Vorbis comments to find the one starting with "JSON=", which contains the JSON data.
        for _ in range(comment_count):
            length = int.from_bytes(data[p:p+4], "little")
            p += 4
            comment = data[p:p+length]
            p += length

            # The JSON is in a comment.
            if comment.startswith(b"JSON="):
                return comment[5:].decode("utf-8")

        raise ValueError("SVAC-1.0: JSON not found in Vorbis comments.")

    # Save current state into a new file, merging archive and internal storage, rebuilding indexes, and optionally saving in another format version.
    def save(self, filename = None):
        filename = _unicode(filename)

        if filename is None:
            filename = self.file
        if filename is None:
            raise ValueError('no target file found for saving archive')
        if self.version != 2 and self.version != 3:
            raise ValueError('saving is only supported for version 2 and 3 archives')

        self.verbose_print('Rebuilding archive index...')
        # Fill our own files structure with the files added or changed in this session.
        files = self.files
        # First, read files from the current archive into our files structure.
        for file in list(self.indexes.keys()):
            content = self.read(file)
            # Remove from indexes array once read, add to our own array.
            del self.indexes[file]
            files[file] = content

        # Predict header length, we'll write that one last.
        offset = 0
        if self.version == 3:
            offset = 34
        elif self.version == 2:
            offset = 25
        archive = open(filename, 'wb')
        archive.seek(offset)

        # Build our own indexes while writing files to the archive.
        indexes = {}
        self.verbose_print('Writing files to archive file...')
        for file, content in files.items():
            # Generate random padding, for whatever reason.
            if self.padlength > 0:
                padding = self.generate_padding()
                archive.write(padding)
                offset += len(padding)

            archive.write(content)
            # Update index.
            if self.version == 3:
                indexes[file] = [ (offset ^ self.key, len(content) ^ self.key) ]
            elif self.version == 2:
                indexes[file] = [ (offset, len(content)) ]
            offset += len(content)

        # Write the indexes.
        self.verbose_print('Writing archive index to archive file...')
        archive.write(codecs.encode(pickle.dumps(indexes, self.PICKLE_PROTOCOL), 'zlib'))
        # Now write the header.
        self.verbose_print('Writing header to archive file... (version = RPAv{0})'.format(self.version))
        archive.seek(0)
        if self.version == 3:
            archive.write(codecs.encode('{}{:016x} {:08x}\n'.format(self.RPA3_MAGIC, offset, self.key)))
        else:
            archive.write(codecs.encode('{}{:016x}\n'.format(self.RPA2_MAGIC, offset)))
        # We're done, close it.
        archive.close()

        # Reload the file in our inner database.
        self.load(filename)

    def extract_fast(self, output, files=None):
        created_dirs = []
        created_dirs_set = set()
        created_files = []

        if not _makedirs_with_enospc(output, self.file, output, created_files, created_dirs, created_dirs_set):
            return EXIT_ENOSPC

        if files:
            for filename in files:
                if filename.find('=') != -1:
                    (outfile, filename) = filename.split('=', 2)
                else:
                    outfile = filename
                try:
                    contents = self.read(filename)
                    out_path = os.path.join(output, outfile)
                    out_dir = os.path.dirname(out_path)
                    if out_dir:
                        if not _makedirs_with_enospc(out_dir, self.file, output, created_files, created_dirs, created_dirs_set):
                            return EXIT_ENOSPC
                    if not _write_file_with_enospc(out_path, contents, self.file, output, created_files, created_dirs, created_dirs_set):
                        return EXIT_ENOSPC
                except Exception as e:
                    _safe_stderr('Could not extract file {0} from archive: {1}'.format(filename, e))
            return 0

        items = []
        dirs = set()
        for filename, entries in self.indexes.items():
            out_path = os.path.join(output, filename)
            dirs.add(os.path.dirname(out_path))
            entry = entries[0]
            if len(entry) == 3:
                offset, length, prefix = entry
            else:
                offset, length = entry
                prefix = b''
            items.append((offset, length, prefix, out_path, filename))

        for d in sorted(dirs):
            if d:
                if not _makedirs_with_enospc(d, self.file, output, created_files, created_dirs, created_dirs_set):
                    return EXIT_ENOSPC

        items.sort(key=lambda x: x[0])
        h = self.handle

        if len(items) <= 4:
            for offset, length, prefix, out_path, filename in items:
                try:
                    h.seek(offset)
                    pfx = _unmangle(prefix) if prefix else b''
                    data = pfx + h.read(length - len(pfx))
                except Exception as e:
                    _safe_stderr('Could not extract file {0} from archive: {1}'.format(filename, e))
                    continue
                try:
                    if not _write_file_with_enospc(out_path, data, self.file, output, created_files, created_dirs, created_dirs_set):
                        return EXIT_ENOSPC
                except Exception as e:
                    _safe_stderr('Could not extract file {0} from archive: {1}'.format(filename, e))
            return 0

        q = deque()
        cond = threading.Condition()
        num_threads = 6
        done = [False]
        paused = [False]
        aborted = [False]
        q_bytes = [0]
        active_writers = [0]
        alive_writers = [num_threads]
        retry_items = []
        MAX_ITEMS = 32
        MAX_BYTES = 67108864

        def writer():
            try:
                while True:
                    with cond:
                        while not aborted[0] and (paused[0] or (not q and not done[0])):
                            cond.wait()
                        if aborted[0]:
                            return
                        if not q and done[0]:
                            return
                        out_path, data, filename, existed_orig = q.popleft()
                        q_bytes[0] -= len(data)
                        active_writers[0] += 1
                        cond.notify_all()
                    try:
                        existed = os.path.exists(out_path) if existed_orig is None else existed_orig
                        try:
                            with open(out_path, 'wb') as wf:
                                wf.write(data)
                        except (IOError, OSError) as e:
                            if _is_enospc(e):
                                partial_left = False
                                if not existed and os.path.exists(out_path):
                                    try:
                                        os.remove(out_path)
                                    except OSError:
                                        partial_left = True
                                with cond:
                                    if partial_left:
                                        created_files.append((out_path, 0))
                                    retry_items.append((out_path, data, filename, existed))
                                    paused[0] = True
                                    cond.notify_all()
                                continue
                            _safe_stderr('Could not extract file {0} from archive: {1}'.format(filename, e))
                            continue
                        except Exception as e:
                            _safe_stderr('Could not extract file {0} from archive: {1}'.format(filename, e))
                            continue
                        if not existed:
                            with cond:
                                created_files.append((out_path, len(data)))
                    finally:
                        with cond:
                            active_writers[0] -= 1
                            cond.notify_all()
            finally:
                with cond:
                    alive_writers[0] -= 1
                    cond.notify_all()

        def handle_pause_if_needed():
            with cond:
                if not paused[0]:
                    return True
                while active_writers[0] > 0 and alive_writers[0] > 0:
                    cond.wait()
            if _prompt_enospc(self.file, output):
                with cond:
                    while retry_items:
                        item = retry_items.pop()
                        q.appendleft(item)
                        q_bytes[0] += len(item[1])
                    paused[0] = False
                    cond.notify_all()
                return True
            with cond:
                aborted[0] = True
                paused[0] = False
                q.clear()
                q_bytes[0] = 0
                retry_items[:] = []
                cond.notify_all()
            return False

        threads = [threading.Thread(target=writer) for _ in range(num_threads)]
        for t in threads:
            t.daemon = True
            t.start()

        try:
            for offset, length, prefix, out_path, filename in items:
                if not handle_pause_if_needed():
                    break
                try:
                    if self.verbose:
                        self.verbose_print('Reading file {0} from data file {1}... (offset = {2}, length = {3} bytes)'.format(
                            _printable(filename), self.file, offset, length))
                    h.seek(offset)
                    pfx = _unmangle(prefix) if prefix else b''
                    data = pfx + h.read(length - len(pfx))
                except Exception as e:
                    _safe_stderr('Could not extract file {0} from archive: {1}'.format(filename, e))
                    continue
                dlen = len(data)
                while True:
                    with cond:
                        while (not paused[0] and not aborted[0] and alive_writers[0] > 0 and
                               (len(q) >= MAX_ITEMS or (q and q_bytes[0] >= MAX_BYTES))):
                            cond.wait()
                        if aborted[0] or alive_writers[0] == 0:
                            break
                        if not paused[0]:
                            q.append((out_path, data, filename, None))
                            q_bytes[0] += dlen
                            cond.notify_all()
                            break
                    if not handle_pause_if_needed():
                        break
                if aborted[0] or alive_writers[0] == 0:
                    break

            if not aborted[0]:
                while True:
                    with cond:
                        while (not paused[0] and not aborted[0] and alive_writers[0] > 0 and
                               (q or active_writers[0] > 0)):
                            cond.wait()
                        if aborted[0] or alive_writers[0] == 0:
                            break
                        if not paused[0] and not q and active_writers[0] == 0:
                            done[0] = True
                            cond.notify_all()
                            break
                    if not handle_pause_if_needed():
                        break
        except BaseException:
            with cond:
                aborted[0] = True
                paused[0] = False
                q.clear()
                q_bytes[0] = 0
                cond.notify_all()
            for t in threads:
                t.join()
            raise

        for t in threads:
            t.join()

        if aborted[0]:
            _rollback_extraction(output, created_files, created_dirs, created_dirs_set)
            return EXIT_ENOSPC
        return 0

if __name__ == "__main__":
    if len(sys.argv) == 5 and sys.argv[1] == '-o' and sys.argv[3] == '-x':
        output = _unicode(sys.argv[2])
        archive_path = _unicode(sys.argv[4])
        try:
            archive = RenPyArchive(archive_path)
        except (ValueError, zlib.error, IndexError, EOFError, pickle.UnpicklingError) as e:
            print('Could not open archive file {0} for reading: {1}'.format(archive_path, e), file=sys.stderr)
            sys.exit(2)
        except IOError as e:
            print('Could not open archive file {0} for reading: {1}'.format(archive_path, e), file=sys.stderr)
            sys.exit(1)
        rc = archive.extract_fast(output)
        if archive.handle is not None:
            archive.handle.close()
            archive.handle = None
        sys.exit(rc or 0)

    import argparse

    parser = argparse.ArgumentParser(
        description='A tool for working with Ren\'Py archive files.',
        epilog='The FILE argument can optionally be in ARCHIVE=REAL format, mapping a file in the archive file system to a file on your real file system. An example of this: rpatool -x test.rpa script.rpyc=/home/foo/test.rpyc',
        add_help=False)

    parser.add_argument('archive', metavar='ARCHIVE', help='The Ren\'py archive file to operate on.')
    parser.add_argument('files', metavar='FILE', nargs='*', action='append', help='Zero or more files to operate on.')

    parser.add_argument('-l', '--list', action='store_true', help='List files in archive ARCHIVE.')
    parser.add_argument('-x', '--extract', action='store_true', help='Extract FILEs from ARCHIVE.')
    parser.add_argument('-c', '--create', action='store_true', help='Creative ARCHIVE from FILEs.')
    parser.add_argument('-d', '--delete', action='store_true', help='Delete FILEs from ARCHIVE.')
    parser.add_argument('-a', '--append', action='store_true', help='Append FILEs to ARCHIVE.')

    parser.add_argument('-2', '--two', action='store_true', help='Use the RPAv2 format for creating/appending to archives.')
    parser.add_argument('-3', '--three', action='store_true', help='Use the RPAv3 format for creating/appending to archives (default).')

    parser.add_argument('-k', '--key', metavar='KEY', help='The obfuscation key used for creating RPAv3 archives, in hexadecimal (default: 0xDEADBEEF).')
    parser.add_argument('-p', '--padding', metavar='COUNT', help='The maximum number of bytes of padding to add between files (default: 0).')
    parser.add_argument('-o', '--outfile', help='An alternative output archive file when appending to or deleting from archives, or output directory when extracting.')

    parser.add_argument('-h', '--help', action='help', help='Print this help and exit.')
    parser.add_argument('-v', '--verbose', action='store_true', help='Be a bit more verbose while performing operations.')
    parser.add_argument('-V', '--version', action='version', version='rpatool v0.8', help='Show version information.')
    arguments = parser.parse_args()

    # Determine RPA version.
    if arguments.two:
        version = 2
    else:
        version = 3

    # Determine RPAv3 key.
    if 'key' in arguments and arguments.key is not None:
        key = int(arguments.key, 16)
    else:
        key = 0xDEADBEEF

    # Determine padding bytes.
    if 'padding' in arguments and arguments.padding is not None:
        padding = int(arguments.padding)
    else:
        padding = 0

    # Determine output file/directory and input archive
    if arguments.create:
        archive = None
        output = _unicode(arguments.archive)
    else:
        archive = _unicode(arguments.archive)
        if 'outfile' in arguments and arguments.outfile is not None:
            output = _unicode(arguments.outfile)
        else:
            # Default output directory for extraction is the current directory.
            if arguments.extract:
                output = '.'
            else:
                output = _unicode(arguments.archive)

    # Normalize files.
    if len(arguments.files) > 0 and isinstance(arguments.files[0], list):
        arguments.files = arguments.files[0]

    try:
        archive = RenPyArchive(archive, padlength=padding, key=key, version=version, verbose=arguments.verbose)
    except (ValueError, zlib.error, IndexError, EOFError, pickle.UnpicklingError) as e:
        print('Could not open archive file {0} for reading: {1}'.format(archive, e), file=sys.stderr)
        sys.exit(2)
    except IOError as e:
        print('Could not open archive file {0} for reading: {1}'.format(archive, e), file=sys.stderr)
        sys.exit(1)

    if arguments.create or arguments.append:
        # We need this seperate function to recursively process directories.
        def add_file(filename):
            # If the archive path differs from the actual file path, as given in the argument,
            # extract the archive path and actual file path.
            if filename.find('=') != -1:
                (outfile, filename) = filename.split('=', 2)
            else:
                outfile = filename

            if os.path.isdir(filename):
                for file in os.listdir(filename):
                    # We need to do this in order to maintain a possible ARCHIVE=REAL mapping between directories.
                    add_file(outfile + os.sep + file + '=' + filename + os.sep + file)
            else:
                try:
                    with open(filename, 'rb') as file:
                        archive.add(outfile, file.read())
                except Exception as e:
                    print('Could not add file {0} to archive: {1}'.format(filename, e), file=sys.stderr)

        # Iterate over the given files to add to archive.
        for filename in arguments.files:
            add_file(_unicode(filename))

        # Set version for saving, and save.
        archive.version = version
        try:
            archive.save(output)
        except Exception as e:
            print('Could not save archive file: {0}'.format(e), file=sys.stderr)
    elif arguments.delete:
        # Iterate over the given files to delete from the archive.
        for filename in arguments.files:
            try:
                archive.remove(filename)
            except Exception as e:
                print('Could not delete file {0} from archive: {1}'.format(filename, e), file=sys.stderr)

        # Set version for saving, and save.
        archive.version = version
        try:
            archive.save(output)
        except Exception as e:
            print('Could not save archive file: {0}'.format(e), file=sys.stderr)
    elif arguments.extract:
        rc = archive.extract_fast(output, arguments.files if len(arguments.files) > 0 else None)
        if rc:
            sys.exit(rc)
    elif arguments.list:
        # Print the sorted file list.
        list = archive.list()
        list.sort()
        for file in list:
            print(file)
    else:
        print('No operation given :(')
        print('Use {0} --help for usage details.'.format(sys.argv[0]))

