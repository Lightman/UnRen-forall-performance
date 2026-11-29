#!/usr/bin/env python3

# Copyright (c) 2012-2024 Yuri K. Schlesner, CensoredUsername, Jackmcbarn
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in
# all copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.


__title__ = "Unrpyc"
__version__ = 'v2.0.4'
__url__ = "https://github.com/CensoredUsername/unrpyc"


import argparse
import glob
import os
import re
import shutil
import struct
import sys
import traceback
import zlib
from pathlib import Path

try:
    # this script is often used in environments where multiprocessing is not available
    # or broken. Test that the C backend and pool/synchronize submodules are present
    # without allocating an OS Lock semaphore on every import.
    from multiprocessing import Lock, Pool, cpu_count, current_process, freeze_support
    import _multiprocessing
    import multiprocessing.pool
    import multiprocessing.synchronize

except ImportError:
    traceback.print_exc(file=sys.stdout)
    print("The multiprocessing module is not available or broken! Proceeding with single threaded "
          "decompilation. This will be slow.\n")

    # Mock the parts of multiprocessing that we need
    def cpu_count():
        return 1

    # needed in case people use py2exe on the tool
    def freeze_support():
        pass

    class Pool:
        """
        A minimal single-threaded mock of the multiprocessing.Pool class.
        """

        def __init__(self, processes=None, initializer=None, initargs=None):
            pass

        def imap(self, func, iterable, chunksize=1):
            # In Python 3, the built-in map() returns a lazy iterator,
            # which is exactly what is needed to mimic pool.imap.
            return map(func, iterable)

        def close(self):
            pass

        def join(self):
            pass

        def __enter__(self):
            return self

        def __exit__(self, exc_type, exc_val, exc_tb):
            pass

import decompiler
import deobfuscate
from decompiler import astdump, translate
from decompiler.renpycompat import (pickle_safe_loads, pickle_safe_dumps, pickle_loads,
                                    pickle_detect_python2)


class Context:
    def __init__(self):
        # list of log lines to print
        self.log_contents = []

        # any exception that occurred
        self.error = None

        # state of what case was encountered
        # options:
        #     error:      (default) an unexpected exception was raised
        #     ok:         the process concluded successfully
        #     bad_header: the given file cannot be parsed as a normal rpyc file
        #     skip:       the given file was skipped due to a preexisting output file
        self.state = "error"

        # return value from the worker, if any
        self.value = None

    def log(self, message):
        self.log_contents.append(message)

    def set_error(self, error):
        self.error = error

    def set_result(self, value):
        self.value = value

    def set_state(self, state):
        self.state = state


class BadRpycException(Exception):
    """Exception raised when we couldn't parse the rpyc archive format"""
    pass


# API

def read_ast_from_file(in_file, context):
    # Reads rpyc v1 or v2 file
    # v1 files are just a zlib compressed pickle blob containing some data and the ast
    # v2 files contain a basic archive structure that can be parsed to find the same blob
    raw_contents = in_file.read()
    file_start = raw_contents[:50]
    is_rpyc_v1 = False

    if not raw_contents.startswith(b"RENPY RPC2"):
        # if the header isn't present, it should be a RPYC V1 file, which is just the blob
        contents = raw_contents
        is_rpyc_v1 = True

    else:
        # parse the archive structure
        position = 10
        chunks = {}
        have_errored = False

        for expected_slot in range(1, 0xFFFFFFFF):
            slot, start, length = struct.unpack("III", raw_contents[position: position + 12])

            if slot == 0:
                break

            if slot != expected_slot and not have_errored:
                have_errored = True

                context.log(
                    "Warning: Encountered an unexpected slot structure. It is possible the \n"
                    "    file header structure has been changed.")

            position += 12

            chunks[slot] = raw_contents[start: start + length]

        if 1 not in chunks:
            context.set_state('bad_header')
            raise BadRpycException(
                "Unable to find the right slot to load from the rpyc file. The file header "
                f"structure has been changed. File header: {file_start}")

        contents = chunks[1]

    try:
        contents = zlib.decompress(contents)
    except Exception:
        context.set_state('bad_header')
        raise BadRpycException(
            "Did not find a zlib compressed blob where it was expected. Either the header has been "
            f"modified or the file structure has been changed. File header: {file_start}") from None

    # add some detection of ren'py 7 files
    if is_rpyc_v1 or pickle_detect_python2(contents):
        version = "6" if is_rpyc_v1 else "7"

        context.log(
            "Warning: analysis found signs that this .rpyc file was generated by ren'py \n"
           f'    version {version} or below, while this unrpyc version targets ren\'py \n'
            "    version 8. Decompilation will still be attempted, but errors or incorrect \n"
            "    decompilation might occur. ")

    _, stmts = pickle_safe_loads(contents)
    return stmts


def get_ast(in_file, try_harder, context):
    """
    Opens the rpyc file at path in_file to load the contained AST.
    If try_harder is True, an attempt will be made to work around obfuscation techniques.
    Else, it is loaded as a normal rpyc file.
    """
    with in_file.open('rb') as in_file:
        if try_harder:
            ast = deobfuscate.read_ast(in_file, context)
        else:
            ast = read_ast_from_file(in_file, context)
    return ast


def decompile_rpyc(input_filename, context, overwrite=False, try_harder=False, dump=False,
                   comparable=False, no_pyexpr=False, translator=None, init_offset=False,
                   sl_custom_names=None):

    # Output filename is input filename but with .rpy extension
    if dump:
        ext = '.txt'
    elif input_filename.suffix.lower() == '.rpymc':
        ext = '.rpym'
    else:
        ext = '.rpy'
    out_filename = input_filename.with_suffix(ext)


    if not overwrite and out_filename.exists():
        context.log(f'Skipping {input_filename}. {out_filename.name} already exists.')
        context.set_state('skip')
        return

    context.log(f'Decompiling {input_filename} to {out_filename.name} ...')
    ast = get_ast(input_filename, try_harder, context)

    with out_filename.open('w', encoding='utf-8') as out_file:
        if dump:
            astdump.pprint(out_file, ast, comparable=comparable, no_pyexpr=no_pyexpr)
        else:
            options = decompiler.Options(log=context.log_contents, translator=translator,
                                         init_offset=init_offset, sl_custom_names=sl_custom_names)

            decompiler.pprint(out_file, ast, options)

    context.set_state('ok')


def worker_tl(arg_tup):
    """
    This file implements the first pass of the translation feature. It gathers TL-data from the
    given rpyc files, to be used by the common worker to translate while decompiling.
    arg_tup is (args, filename). Returns the gathered TL data in the context.
    """
    args, filename = arg_tup
    context = Context()

    try:
        context.log(f'Extracting translations from {filename}...')
        ast = get_ast(filename, args.try_harder, context)

        tl_inst = translate.Translator(args.translate, True)
        tl_inst.translate_dialogue(ast)

        # this object has to be sent back to the main process, for which it needs to be pickled.
        # the default pickler cannot pickle fake classes correctly, so manually handle that here.
        context.set_result(pickle_safe_dumps((tl_inst.dialogue, tl_inst.strings)))
        context.set_state("ok")

    except Exception as e:
        context.set_error(e)
        context.log(f'Error while extracting translations from {filename}:')
        context.log(traceback.format_exc())

    return context


def worker_common(arg_tup):
    """
    The core of unrpyc. arg_tup is (args, filename). This worker will unpack the file at filename,
    decompile it, and write the output to it's corresponding rpy file.
    """

    args, filename = arg_tup
    context = Context()

    if args.translator:
        args.translator = pickle_loads(args.translator)

    try:
        decompile_rpyc(
            filename, context, overwrite=args.clobber, try_harder=args.try_harder,
            dump=args.dump, no_pyexpr=args.no_pyexpr, comparable=args.comparable,
            init_offset=args.init_offset, sl_custom_names=args.sl_custom_names,
            translator=args.translator)

    except Exception as e:
        context.set_error(e)
        context.log(f'Error while decompiling {filename}:')
        context.log(traceback.format_exc())

    return context


def worker_unren(arg_tup):
    args, filename, do_backup = arg_tup
    backup_err = None
    if do_backup:
        out_ext = '.rpym' if filename.suffix.lower() == '.rpymc' else '.rpy'
        rpy_path = filename.with_suffix(out_ext)
        org_path = Path(str(rpy_path) + ".org")
        try:
            shutil.copy2(rpy_path, org_path)
        except Exception as e:
            backup_err = str(e)
    context = worker_common((args, filename))
    return context, backup_err


def run_workers(worker, common_args, private_args, parallelism):
    """
    Runs worker in parallel using multiprocessing, with a max of `parallelism` processes.
    Workers are called as worker((common_args, private_args[i])).
    Workers should return an instance of `Context` as return value.
    """

    worker_args = ((common_args, x) for x in private_args)

    results = []
    if parallelism > 1:
        with Pool(parallelism) as pool:
            for result in pool.imap(worker, worker_args, 1):
                results.append(result)

                for line in result.log_contents:
                    print(line)

                print("")
    else:
        for result in map(worker, worker_args):
            results.append(result)

            for line in result.log_contents:
                print(line)

            print("")

    return results


def parse_sl_custom_names(unparsed_arguments):
    # parse a list of strings in the format
    # classname=name-nchildren into {classname: (name, nchildren)}
    parsed_arguments = {}
    for argument in unparsed_arguments:
        content = argument.split("=")
        if len(content) != 2:
            raise Exception(f'Bad format in custom sl displayable registration: "{argument}"')

        classname, name = content
        split = name.split("-")
        if len(split) == 1:
            amount = "many"

        elif len(split) == 2:
            name, amount = split
            if amount == "0":
                amount = 0
            elif amount == "1":
                amount = 1
            elif amount == "many":
                pass
            else:
                raise Exception(
                    f'Bad child node count in custom sl displayable registration: "{argument}"')

        else:
            raise Exception(
                f'Bad format in custom sl displayable registration: "{argument}"')

        parsed_arguments[classname] = (name, amount)

    return parsed_arguments


def plural_s(n, unit):
    """Correctly uses the plural form of 'unit' when 'n' is not one"""
    return f"1 {unit}" if n == 1 else f"{n} {unit}s"


_SL_REG_RE = re.compile(
    rb'register_sl_displayable\(\s*["\'](\w+)["\']\s*,\s*([\w.]+)\s*,\s*[^,)]+\s*(?:,\s*(?:nchildren\s*=\s*)?(\d+|["\']many["\']))?',
    re.DOTALL,
)


def auto_discover_sl_displayables(entries):
    """Scan game scripts for renpy.register_sl_displayable calls."""
    scan_dirs = []
    seen_dirs = set()
    for entry in entries:
        base = os.path.abspath(entry)
        dpath = base if os.path.isdir(base) else os.path.dirname(base)
        if dpath and os.path.isdir(dpath) and dpath not in seen_dirs:
            seen_dirs.add(dpath)
            scan_dirs.append(dpath)
    found = {}
    for base_dir in scan_dirs:
        for root, _dirs, files in os.walk(base_dir):
            for fn in files:
                low = fn.lower()
                if not low.endswith(('.rpyc', '.rpymc', '.rpy', '.rpym')):
                    continue
                fpath = os.path.join(root, fn)
                try:
                    with open(fpath, 'rb') as fp:
                        raw = fp.read()
                    data = b''
                    if low.endswith(('.rpy', '.rpym')):
                        data = raw
                    elif raw.startswith(b'RENPY RPC2'):
                        pos = 10
                        while pos + 12 <= len(raw):
                            slot, start, length = struct.unpack('<III', raw[pos:pos + 12])
                            if slot == 0:
                                break
                            if slot == 1:
                                data = zlib.decompress(raw[start:start + length])
                                break
                            pos += 12
                    else:
                        data = zlib.decompress(raw)
                    for m in _SL_REG_RE.finditer(data):
                        name = m.group(1).decode('utf-8', 'replace')
                        cls = m.group(2).decode('utf-8', 'replace').split('.')[-1]
                        nchild_str = m.group(3).decode('utf-8', 'replace').strip('"' + "'") if m.group(3) else 'many'
                        if nchild_str == '0':
                            nchild = 0
                        elif nchild_str == '1':
                            nchild = 1
                        else:
                            nchild = 'many'
                        found[cls] = (name, nchild)
                except Exception:
                    pass
    return found


_ANSI_RE = re.compile(r"\x1b\[[0-9;]*[a-zA-Z]")


def run_unren_mode(args):
    if hasattr(sys.stdout, "reconfigure"):
        try:
            sys.stdout.reconfigure(errors="replace")
        except Exception:
            pass

    lng = os.environ.get("LNG", "en")
    mtitle = os.environ.get(f"MTITLE.{lng}", "Working directory: ")
    decm9 = os.environ.get(f"decm9.{lng}", "Decompiling file:")
    decm10 = os.environ.get(f"decm10.{lng}", "Copy from")
    decm10a = os.environ.get(f"decm10a.{lng}", "to")
    decm11 = os.environ.get(f"decm11.{lng}", "Overwriting existing RPY file:")
    unit = os.environ.get(f"UNIT.{lng}", "bytes")
    logchk = os.environ.get(f"LOGCHK.{lng}", "")
    yel = os.environ.get("YEL", "\x1b[93m")
    res = os.environ.get("RES", "\x1b[0m")
    empty_tag = os.environ.get("EMPTY", "[      ]")
    ok_tag = os.environ.get("OK", "[  \x1b[92mOK\x1b[0m  ]")
    nok_tag = os.environ.get("NOK", "[  \x1b[91mNOK\x1b[0m ]")
    skip_tag = os.environ.get("SKIP", "[ \x1b[96mSKIP\x1b[0m ]")
    unrenlog = os.environ.get("UNRENLOG", "")
    owrpy = os.environ.get("owrpy", "y" if args.clobber else "n").lower() == "y"
    nobackup = os.environ.get("NOBACKUP", "0") == "1"

    args.clobber = True
    args.translator = None

    items = []
    tasks = []
    for entry in args.file:
        base = os.path.abspath(entry)
        if os.path.isfile(base) and base.lower().endswith((".rpyc", ".rpymc")):
            rpyc_paths = [Path(base)]
        elif os.path.isdir(base):
            rpyc_paths = []
            for root, _dirs, files in os.walk(base):
                for fn in files:
                    if fn.lower().endswith((".rpyc", ".rpymc")):
                        rpyc_paths.append(Path(os.path.join(root, fn)))
        else:
            rpyc_paths = []

        for rpyc_path in rpyc_paths:
            try:
                size = rpyc_path.stat().st_size
            except OSError:
                size = 0
            out_ext = ".rpym" if rpyc_path.suffix.lower() == ".rpymc" else ".rpy"
            rpy_path = rpyc_path.with_suffix(out_ext)
            rpy_exists = rpy_path.exists()
            if rpy_exists and not owrpy:
                items.append((rpyc_path, rpy_path, size, "skip", False))
            else:
                org_path = Path(str(rpy_path) + ".org")
                do_backup = bool(rpy_exists and owrpy and not nobackup and not org_path.exists())
                mode = "overwrite" if rpy_exists else "new"
                items.append((rpyc_path, rpy_path, size, mode, do_backup))
                tasks.append((args, rpyc_path, do_backup))

    log_fp = None
    if unrenlog:
        try:
            log_fp = open(unrenlog, "a", encoding="utf-8", errors="replace")
        except OSError:
            log_fp = None

    def write_log(text):
        if log_fp is not None:
            log_fp.write(_ANSI_RE.sub("", text) + "\n")

    def emit_blank():
        sys.stdout.write("\n")
        sys.stdout.flush()
        write_log("")

    def emit_line(msg):
        sys.stdout.write(f"{msg}\n")
        sys.stdout.flush()
        write_log(msg)

    had_error = [False]
    if getattr(args, '_auto_sl_found', None):
        write_log(f"Auto-registered custom SL displayables: {args._auto_sl_found!r}")

    def process_stream(task_iter):
        prev_dir = None
        for rpyc_path, rpy_path, size, mode, do_backup in items:
            curr_dir = os.path.dirname(str(rpyc_path)) + os.sep
            rpyc_file_name = rpyc_path.name
            rpy_file_name = rpy_path.name
            if prev_dir != curr_dir:
                emit_blank()
                emit_line(f"{mtitle} {yel}{curr_dir}{res}")
                prev_dir = curr_dir

            if mode == "skip":
                emit_line(f"{skip_tag} {decm9} {yel}{rpyc_file_name}{res} - {yel}{size}{res} {unit}")
                continue

            if do_backup:
                bmsg = f"{decm10} {yel}{rpy_file_name}{res} {decm10a} {yel}{rpy_file_name}.org{res}"
                sys.stdout.write(f"\x1b[2K\x1b[1000D{empty_tag} {bmsg}")
                sys.stdout.flush()

            if mode == "new":
                dmsg = f"{decm9} {yel}{rpyc_file_name}{res} - {yel}{size}{res} {unit}"
            else:
                dmsg = f"{decm11} {yel}{rpy_file_name}{res}"

            if not do_backup:
                sys.stdout.write(f"\x1b[2K\x1b[1000D{empty_tag} {dmsg}")
                sys.stdout.flush()

            ctx, backup_err = next(task_iter)

            if do_backup:
                if backup_err:
                    had_error[0] = True
                    write_log(backup_err)
                    bfinal = f"{nok_tag} {bmsg} {logchk}"
                else:
                    bfinal = f"{ok_tag} {bmsg}"
                sys.stdout.write(f"\x1b[2K\x1b[1000D{bfinal}\n")
                sys.stdout.write(f"\x1b[2K\x1b[1000D{empty_tag} {dmsg}")
                sys.stdout.flush()
                write_log(bfinal)

            for line in ctx.log_contents:
                write_log(line)

            if ctx.state == "ok":
                dfinal = f"{ok_tag} {dmsg}"
            else:
                had_error[0] = True
                dfinal = f"{nok_tag} {dmsg} {logchk}"
            sys.stdout.write(f"\x1b[2K\x1b[1000D{dfinal}\n")
            sys.stdout.flush()
            write_log(dfinal)

    try:
        total_size = sum(size for _p, _rp, size, mode, _b in items if mode != "skip")
        workers = min(args.processes, len(tasks)) if tasks else 1
        if workers > 1 and (len(tasks) >= 24 or total_size >= 262144):
            try:
                mp_pool = Pool(workers)
            except Exception:
                mp_pool = None
            if mp_pool is not None:
                with mp_pool as pool:
                    process_stream(pool.imap(worker_unren, tasks, 1))
            else:
                process_stream(map(worker_unren, tasks))
        else:
            process_stream(map(worker_unren, tasks))
    finally:
        if log_fp is not None:
            log_fp.close()
    return 1 if had_error[0] else 0


def main():
    if not sys.version_info[:2] >= (3, 9):
        raise Exception(
            f"'{__title__} {__version__}' must be executed with Python 3.9 or later.\n"
            f"You are running {sys.version}")

    # argparse usage: python3 unrpyc.py [-c] [--try-harder] [-d] [-p] file [file ...]
    cc_num = cpu_count()
    ap = argparse.ArgumentParser(description="Decompile .rpyc/.rpymc files")

    ap.add_argument(
        'file',
        type=str,
        nargs='+',
        help="The filenames to decompile. "
        "All .rpyc files in any sub-/directories passed will also be decompiled.")

    ap.add_argument(
        '-c',
        '--clobber',
        dest='clobber',
        action='store_true',
        help="Overwrites output files if they already exist.")

    ap.add_argument(
        '--try-harder',
        dest="try_harder",
        action="store_true",
        help="Tries some workarounds against common obfuscation methods. This is a lot slower.")

    ap.add_argument(
        '-p',
        '--processes',
        dest='processes',
        action='store',
        type=int,
        choices=list(range(1, max(2, cc_num + 1))),
        default=cc_num - 1 if cc_num > 2 else 1,
        help="Use the specified number or processes to decompile. "
        "Defaults to the amount of hw threads available minus one, disabled when multiprocessing is "
        "unavailable.")

    ap.add_argument(
        '--unren',
        dest='unren',
        action='store_true',
        help=argparse.SUPPRESS)

    astdump = ap.add_argument_group('astdump options', 'All unrpyc options related to ast-dumping.')
    astdump.add_argument(
        '-d',
        '--dump',
        dest='dump',
        action='store_true',
        help="Instead of decompiling, pretty print the ast to a file")

    astdump.add_argument(
        '--comparable',
        dest='comparable',
        action='store_true',
        help="Only for dumping, remove several false differences when comparing dumps. "
        "This suppresses attributes that are different even when the code is identical, such as "
        "file modification times. ")

    astdump.add_argument(
        '--no-pyexpr',
        dest='no_pyexpr',
        action='store_true',
        help="Only for dumping, disable special handling of PyExpr objects, instead printing them "
        "as strings. This is useful when comparing dumps from different versions of Ren'Py. It "
        "should only be used if necessary, since it will cause loss of information such as line "
        "numbers.")

    ap.add_argument(
        '--no-init-offset',
        dest='init_offset',
        action='store_false',
        help="By default, unrpyc attempts to guess when init offset statements were used and insert "
        "them. This is always safe to do for ren'py 8, but as it is based on a heuristic it can be "
        "disabled. The generated code is exactly equivalent, only slightly more cluttered.")

    ap.add_argument(
        '--register-sl-displayable',
        dest="sl_custom_names",
        type=str,
        nargs='+',
        help="Accepts mapping separated by '=', "
        "where the first argument is the name of the user-defined displayable object, "
        "and the second argument is a string containing the name of the displayable, "
        "potentially followed by a '-', and the amount of children the displayable takes"
        "(valid options are '0', '1' or 'many', with 'many' being the default)")

    ap.add_argument(
        '-t',
        '--translate',
        dest='translate',
        type=str,
        action='store',
        help="Changes the dialogue language in the decompiled script files, using a translation "
        "already present in the tl dir.")

    ap.add_argument(
        '--version',
        action='version',
        version=f"{__title__} {__version__}")

    args = ap.parse_args()

    # Catch impossible arg combinations so they don't produce strange errors or fail silently
    if (args.no_pyexpr or args.comparable) and not args.dump:
        ap.error("Options '--comparable' and '--no_pyexpr' require '--dump'.")

    if args.dump and args.translate:
        ap.error("Options '--translate' and '--dump' cannot be used together.")

    if args.sl_custom_names is not None:
        try:
            args.sl_custom_names = parse_sl_custom_names(args.sl_custom_names)
        except Exception as e:
            print("\n".join(e.args))
            sys.exit(1)

    auto_sl = auto_discover_sl_displayables(args.file)
    args._auto_sl_found = auto_sl
    if auto_sl:
        if args.sl_custom_names:
            merged_sl = dict(auto_sl)
            merged_sl.update(args.sl_custom_names)
            args.sl_custom_names = merged_sl
        else:
            args.sl_custom_names = auto_sl
        if not args.unren:
            print(f"Auto-registered custom SL displayables: {auto_sl!r}")

    if args.unren:
        sys.exit(run_unren_mode(args))

    def _resolve_path(elem):
        p = Path(elem)
        try:
            return p.resolve(strict=True)
        except PermissionError:
            return Path(os.path.abspath(elem))

    def glob_or_complain(inpath):
        """Expands wildcards and casts output to pathlike state."""
        retval = [_resolve_path(elem) for elem in glob.glob(inpath, recursive=True)]
        if not retval:
            print(f'Input path not found: {inpath}')
        return retval

    def traverse(inpath):
        """
        Filters from input path for rpyc/rpymc files and returns them. Recurses into all given
        directories by calling itself.
        """
        if inpath.is_file() and inpath.suffix.lower() in ('.rpyc', '.rpymc'):
            yield inpath
        elif inpath.is_dir():
            for item in inpath.iterdir():
                yield from traverse(item)

    # Check paths from argparse through globing and pathlib. Constructs a tasklist with all
    # `Ren'Py compiled files` the app was assigned to process.
    worklist = []
    for entry in args.file:
        for globitem in glob_or_complain(entry):
            for elem in traverse(globitem):
                worklist.append(elem)

    # Check if we actually have files. Don't worry about no parameters passed,
    # since ArgumentParser catches that
    if not worklist:
        print("Found no script files to decompile.")
        return

    if args.processes > len(worklist):
        args.processes = len(worklist)

    print(f"Found {plural_s(len(worklist), 'file')} to process. "
          f"Performing decompilation using {plural_s(args.processes, 'worker')}.")

    # If a big file starts near the end, there could be a long time with only one thread running,
    # which is inefficient. Avoid this by starting big files first.
    worklist.sort(key=lambda x: x.stat().st_size, reverse=True)

    translation_errors = 0
    args.translator = None
    if args.translate:
        # For translation, we first need to analyse all files for translation data.
        # We then collect all of these back into the main process, and build a
        # datastructure of all of them. This datastructure is then passed to
        # all decompiling processes.
        # Note: because this data contains some FakeClasses, Multiprocessing cannot
        # pass it between processes (it pickles them, and pickle will complain about
        # these). Therefore, we need to manually pickle and unpickle it.

        print("Step 1: analysing files for translations.")
        results = run_workers(worker_tl, args, worklist, args.processes)

        print('Compiling extracted translations.')
        tl_dialogue = {}
        tl_strings = {}
        for entry in results:
            if entry.state != "ok":
                translation_errors += 1

            if entry.value:
                new_dialogue, new_strings = pickle_loads(entry.value)
                tl_dialogue.update(new_dialogue)
                tl_strings.update(new_strings)

        translator = translate.Translator(None)
        translator.dialogue = tl_dialogue
        translator.strings = tl_strings
        args.translator = pickle_safe_dumps(translator)

        print("Step 2: decompiling.")

    results = run_workers(worker_common, args, worklist, args.processes)

    success = sum(result.state == "ok" for result in results)
    skipped = sum(result.state == "skip" for result in results)
    failed = sum(result.state == "error" for result in results)
    broken = sum(result.state == "bad_header" for result in results)

    print("")
    print(f"{55 * '-'}")
    print(f"{__title__} {__version__} results summary:")
    print(f"{55 * '-'}")
    print(f"Processed {plural_s(len(results), 'file')}.")

    print(f"> {plural_s(success, 'file')} were successfully decompiled.")

    if broken:
        print(f"> {plural_s(broken, 'file')} did not have the correct header, "
              "these were ignored.")

    if failed:
        print(f"> {plural_s(failed, 'file')} failed to decompile due to errors.")

    if skipped:
        print(f"> {plural_s(skipped, 'file')} were skipped as the output file already existed.")

    if translation_errors:
        print(f"> {plural_s(translation_errors, 'file')} failed translation extraction.")


    if skipped:
        print("")
        print("To overwrite existing files instead of skipping them, use the --clobber flag.")

    if broken:
        print("")
        print("To attempt to bypass modifications to the file header, use the --try-harder flag.")

    if failed:
        print("")
        print("Errors were encountered during decompilation. Check the log for more information.")
        print("When making a bug report, please include this entire log.")

    if failed or broken or translation_errors:
        sys.exit(1)

if __name__ == '__main__':
    if sys.platform == "win32":
        freeze_support()

    main()
