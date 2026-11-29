#!/usr/bin/env python2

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
__version__ = 'v1.3.2'
__url__ = "https://github.com/CensoredUsername/unrpyc"


import argparse
import codecs
import glob
import itertools
from operator import itemgetter
import os
from os import path, walk
import re
import shutil
import struct
import sys
import traceback
import zlib

try:
    from multiprocessing import Pool, cpu_count, freeze_support
except ImportError:
    # Mock required support when multiprocessing is unavailable
    def cpu_count():
        return 1
    def freeze_support():
        pass
    Pool = None

import decompiler
import deobfuscate
from decompiler import astdump, translate
from decompiler.renpycompat import (pickle_safe_loads, pickle_safe_dumps, pickle_loads)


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

    def set_state(self, state):
        self.state = state

    def set_result(self, value):
        self.value = value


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

    if not raw_contents.startswith("RENPY RPC2"):
        # if the header isn't present, it should be a RPYC V1 file, which is just the blob
        contents = raw_contents

    else:
        # parse the archive structure
        position = 10
        chunks = {}
        have_errored = False

        for expected_slot in xrange(1, 0x7FFFFFFF):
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

        if not 1 in chunks:
            context.set_state('bad_header')
            raise BadRpycException(
                "Unable to find the right slot to load from the rpyc file. The file header "
                "structure has been changed. File header: %s" % file_start)

        contents = chunks[1]

    try:
        contents = zlib.decompress(contents)
    except Exception:
        context.set_state('bad_header')
        raise BadRpycException(
            "Did not find a zlib compressed blob where it was expected. Either the header has been "
            "modified or the file structure has been changed. File header: %s" % file_start)

    _, stmts = pickle_safe_loads(contents)
    return stmts


def get_ast(in_file, try_harder, context):
    """
    Opens the rpyc file at path in_file to load the contained AST.
    If try_harder is True, an attempt will be made to work around obfuscation techniques.
    Else, it is loaded as a normal rpyc file.
    """
    with open(in_file, 'rb') as in_file:
        if try_harder:
            ast = deobfuscate.read_ast(in_file, context)
        else:
            ast = read_ast_from_file(in_file, context)
    return ast


def decompile_rpyc(input_filename, context, overwrite=False, try_harder=False, dump=False,
                   decompile_python=False, comparable=False, no_pyexpr=False, translator=None,
                   tag_outside_block=False, init_offset=False, sl_custom_names=None):

    # Output filename is input filename but with .rpy extension
    filepath, ext = path.splitext(input_filename)
    if dump:
        out_filename = filepath + ".txt"
    elif ext.lower() == ".rpymc":
        out_filename = filepath + ".rpym"
    else:
        out_filename = filepath + ".rpy"

    if not overwrite and path.exists(out_filename):
        context.log('Skipping %s. %s already exists.' % (input_filename, out_filename))
        context.set_state('skip')
        return

    context.log('Decompiling %s to %s ...' % (input_filename, out_filename))
    ast = get_ast(input_filename, try_harder, context)

    with codecs.open(out_filename, 'w', encoding='utf-8') as out_file:
        if dump:
            astdump.pprint(out_file, ast, decompile_python=decompile_python, comparable=comparable,
                                          no_pyexpr=no_pyexpr)
        else:
            options = decompiler.Options(log=context.log_contents, decompile_python=decompile_python, translator=translator,
                                         tag_outside_block=tag_outside_block, init_offset=init_offset, sl_custom_names=sl_custom_names)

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
        context.log('Extracting translations from %s...' % filename)
        ast = get_ast(filename, args.try_harder, context)

        tl_inst = translate.Translator(args.translate, True)
        tl_inst.translate_dialogue(ast)

        # this object has to be sent back to the main process, for which it needs to be pickled.
        # the default pickler cannot pickle fake classes correctly, so manually handle that here.
        context.set_result(pickle_safe_dumps((tl_inst.dialogue, tl_inst.strings)))
        context.set_state("ok")

    except Exception as e:
        context.set_error(e)
        context.log('Error while extracting translations from %s' % filename)
        context.log(traceback.format_exc())

    return context


def worker_common(arg_tup):
    """
    The core of unrpyc. arg_tup is (args, filename). This worker will unpack the file at filename,
    decompile it, and write the output to it's corresponding rpy file.
    """

    (args, filename) = arg_tup
    context = Context()

    if args.translator:
        args.translator = pickle_loads(args.translator)

    try:
        decompile_rpyc(
            filename, context, args.clobber, try_harder=args.try_harder, dump=args.dump,
            decompile_python=args.decompile_python, no_pyexpr=args.no_pyexpr,
            comparable=args.comparable, translator=args.translator,
            tag_outside_block=args.tag_outside_block, init_offset=args.init_offset,
            sl_custom_names=args.sl_custom_names
        )

    except Exception as e:
        context.set_error(e)
        context.log("Error while decompiling %s:" % filename)
        context.log(traceback.format_exc())

    return context


def run_workers(worker, common_args, private_args, parallelism):
    """
    Runs worker in parallel using multiprocessing, with a max of `parallelism` processes.
    Workers are called as worker((common_args, private_args[i])).
    Workers should return an instance of `Context` as return value.
    """

    worker_args = ((common_args, x) for x in private_args)

    results = []
    if Pool is not None and parallelism > 1:
        pool = Pool(parallelism)
        try:
            for result in pool.imap(worker, worker_args, 1):
                results.append(result)

                for line in result.log_contents:
                    print(line)

                print("")

        finally:
            pool.close()
            pool.join()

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
            raise Exception("Bad format in custom sl displayable registration: '{}'".format(argument))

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
                raise Exception("Bad child node count in custom sl displayable registration: '{}'".format(argument))

        else:
            raise Exception("Bad format in custom sl displayable registration: '{}'".format(argument))

        parsed_arguments[classname] = (name, amount)

    return parsed_arguments

def plural_s(n, unit):
    """Correctly uses the plural form of 'unit' when 'n' is not one"""
    return ("1 %s" % unit) if n == 1 else "%s %ss" % (n, unit)

_SL_REG_RE = re.compile(
    r'register_sl_displayable\(\s*["\'](\w+)["\']\s*,\s*([\w.]+)\s*,\s*[^,)]+\s*(?:,\s*(?:nchildren\s*=\s*)?(\d+|["\']many["\']))?',
    re.DOTALL,
)

_ANSI_RE = re.compile(r'\x1b\[[0-9;]*[a-zA-Z]')


def _to_bytes(val):
    if isinstance(val, str):
        return val
    return val.encode('utf-8', 'replace')


def auto_discover_sl_displayables(entries):
    scan_dirs = []
    seen_dirs = set()
    for entry in entries:
        base = path.abspath(entry)
        dpath = base if path.isdir(base) else path.dirname(base)
        if dpath and path.isdir(dpath) and dpath not in seen_dirs:
            seen_dirs.add(dpath)
            scan_dirs.append(dpath)
    found = {}
    for base_dir in scan_dirs:
        for root, _dirs, files in walk(base_dir):
            for fn in files:
                low = fn.lower()
                if not low.endswith(('.rpyc', '.rpymc', '.rpy', '.rpym')):
                    continue
                fpath = path.join(root, fn)
                try:
                    with open(fpath, 'rb') as fp:
                        raw = fp.read()
                    data = ''
                    if low.endswith(('.rpy', '.rpym')):
                        data = raw
                    elif raw.startswith('RENPY RPC2'):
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
                        name = m.group(1)
                        cls = m.group(2).split('.')[-1]
                        nchild_str = m.group(3).strip('"' + "'") if m.group(3) else 'many'
                        if nchild_str == '0':
                            nchild = 0
                        elif nchild_str == '1':
                            nchild = 1
                        else:
                            nchild = 'many'
                        found[str(cls)] = (str(name), nchild)
                except Exception:
                    pass
    return found


def worker_unren(arg_tup):
    args, filename, do_backup = arg_tup
    backup_err = None
    if do_backup:
        base, ext = path.splitext(filename)
        rpy_path = base + ('.rpym' if ext.lower() == '.rpymc' else '.rpy')
        org_path = rpy_path + '.org'
        try:
            shutil.copy2(rpy_path, org_path)
        except Exception as e:
            backup_err = str(e)
    context = worker_common((args, filename))
    return context, backup_err


def run_unren_mode(args):
    lng = os.environ.get('LNG', 'en')
    mtitle = os.environ.get('MTITLE.%s' % lng, 'Working directory: ')
    decm9 = os.environ.get('decm9.%s' % lng, 'Decompiling file:')
    decm10 = os.environ.get('decm10.%s' % lng, 'Copy from')
    decm10a = os.environ.get('decm10a.%s' % lng, 'to')
    decm11 = os.environ.get('decm11.%s' % lng, 'Overwriting existing RPY file:')
    unit = os.environ.get('UNIT.%s' % lng, 'bytes')
    logchk = os.environ.get('LOGCHK.%s' % lng, '')
    yel = os.environ.get('YEL', '\x1b[93m')
    res = os.environ.get('RES', '\x1b[0m')
    empty_tag = os.environ.get('EMPTY', '[      ]')
    ok_tag = os.environ.get('OK', '[  \x1b[92mOK\x1b[0m  ]')
    nok_tag = os.environ.get('NOK', '[  \x1b[91mNOK\x1b[0m ]')
    skip_tag = os.environ.get('SKIP', '[ \x1b[96mSKIP\x1b[0m ]')
    unrenlog = os.environ.get('UNRENLOG', '')
    owrpy = os.environ.get('owrpy', 'y' if args.clobber else 'n').lower() == 'y'
    nobackup = os.environ.get('NOBACKUP', '0') == '1'

    args.clobber = True
    args.translator = None

    items = []
    tasks = []
    for entry in args.file:
        base = path.abspath(entry)
        if path.isfile(base) and base.lower().endswith(('.rpyc', '.rpymc')):
            rpyc_paths = [base]
        elif path.isdir(base):
            rpyc_paths = []
            for root, _dirs, files in walk(base):
                for fn in files:
                    if fn.lower().endswith(('.rpyc', '.rpymc')):
                        rpyc_paths.append(path.join(root, fn))
        else:
            rpyc_paths = []

        for rpyc_path in rpyc_paths:
            try:
                size = path.getsize(rpyc_path)
            except OSError:
                size = 0
            stem_path, ext = path.splitext(rpyc_path)
            rpy_path = stem_path + ('.rpym' if ext.lower() == '.rpymc' else '.rpy')
            rpy_exists = path.exists(rpy_path)
            if rpy_exists and not owrpy:
                items.append((rpyc_path, rpy_path, size, 'skip', False))
            else:
                org_path = rpy_path + '.org'
                do_backup = bool(rpy_exists and owrpy and not nobackup and not path.exists(org_path))
                mode = 'overwrite' if rpy_exists else 'new'
                items.append((rpyc_path, rpy_path, size, mode, do_backup))
                tasks.append((args, rpyc_path, do_backup))

    log_fp = None
    if unrenlog:
        try:
            log_fp = open(unrenlog, 'ab')
        except OSError:
            log_fp = None

    def write_log(text):
        if log_fp is not None:
            log_fp.write(_ANSI_RE.sub('', _to_bytes(text)) + '\n')

    def emit_blank():
        sys.stdout.write('\n')
        sys.stdout.flush()
        write_log('')

    def emit_line(msg):
        sys.stdout.write('%s\n' % _to_bytes(msg))
        sys.stdout.flush()
        write_log(msg)

    had_error = [False]
    if getattr(args, '_auto_sl_found', None):
        write_log('Auto-registered custom SL displayables: %r' % (args._auto_sl_found,))

    def process_stream(task_iter):
        prev_dir = None
        for rpyc_path, rpy_path, size, mode, do_backup in items:
            curr_dir = path.dirname(rpyc_path) + os.sep
            rpyc_file_name = path.basename(rpyc_path)
            rpy_file_name = path.basename(rpy_path)
            if prev_dir != curr_dir:
                emit_blank()
                emit_line('%s %s%s%s' % (mtitle, yel, curr_dir, res))
                prev_dir = curr_dir

            if mode == 'skip':
                emit_line('%s %s %s%s%s - %s%s%s %s' % (skip_tag, decm9, yel, rpyc_file_name, res, yel, size, res, unit))
                continue

            if do_backup:
                bmsg = '%s %s%s%s %s %s%s.org%s' % (decm10, yel, rpy_file_name, res, decm10a, yel, rpy_file_name, res)
                sys.stdout.write('\x1b[2K\x1b[1000D%s %s' % (empty_tag, bmsg))
                sys.stdout.flush()

            if mode == 'new':
                dmsg = '%s %s%s%s - %s%s%s %s' % (decm9, yel, rpyc_file_name, res, yel, size, res, unit)
            else:
                dmsg = '%s %s%s%s' % (decm11, yel, rpy_file_name, res)

            if not do_backup:
                sys.stdout.write('\x1b[2K\x1b[1000D%s %s' % (empty_tag, dmsg))
                sys.stdout.flush()

            ctx, backup_err = next(task_iter)

            if do_backup:
                if backup_err:
                    had_error[0] = True
                    write_log(backup_err)
                    bfinal = '%s %s %s' % (nok_tag, bmsg, logchk)
                else:
                    bfinal = '%s %s' % (ok_tag, bmsg)
                sys.stdout.write('\x1b[2K\x1b[1000D%s\n' % bfinal)
                sys.stdout.write('\x1b[2K\x1b[1000D%s %s' % (empty_tag, dmsg))
                sys.stdout.flush()
                write_log(bfinal)

            for line in ctx.log_contents:
                write_log(line)

            if ctx.state == 'ok':
                dfinal = '%s %s' % (ok_tag, dmsg)
            else:
                had_error[0] = True
                dfinal = '%s %s %s' % (nok_tag, dmsg, logchk)
            sys.stdout.write('\x1b[2K\x1b[1000D%s\n' % dfinal)
            sys.stdout.flush()
            write_log(dfinal)

    try:
        total_size = sum(size for _p, _rp, size, mode, _b in items if mode != 'skip')
        workers = min(args.processes, len(tasks)) if tasks else 1
        if Pool is not None and workers > 1 and (len(tasks) >= 24 or total_size >= 262144):
            mp_pool = None
            try:
                mp_pool = Pool(workers)
            except Exception:
                mp_pool = None
            if mp_pool is not None:
                try:
                    process_stream(mp_pool.imap(worker_unren, tasks, 1))
                finally:
                    mp_pool.close()
                    mp_pool.join()
            else:
                process_stream(itertools.imap(worker_unren, tasks))
        else:
            process_stream(itertools.imap(worker_unren, tasks))
    finally:
        if log_fp is not None:
            log_fp.close()
    return 1 if had_error[0] else 0

def main():
    if not sys.version_info[:2] == (2, 7):
        raise Exception(
            "'%s %s' must be executed with Python 2.7.\n" % (__title__, __version__) +
            "You are running %s" % sys.version)

    # python27 unrpyc.py [-c] [-d] [--python-screens|--ast-screens|--no-screens] file [file ...]
    cc_num = cpu_count()
    parser = argparse.ArgumentParser(description="Decompile .rpyc/.rpymc files")

    parser.add_argument('-c', '--clobber', dest='clobber', action='store_true',
                        help="overwrites existing output files")

    parser.add_argument('-p', '--processes', dest='processes', action='store', type=int,
                        choices=range(1, max(2, cc_num + 1)), default=cc_num - 1 if cc_num > 2 else 1,
                        help="use the specified number or processes to decompile."
                        "Defaults to the amount of hw threads available minus one, disabled when muliprocessing is unavailable.")

    astdump = parser.add_argument_group('astdump options', 'All unrpyc options related to ast-dumping.')
    astdump.add_argument(
        '-d',
        '--dump',
        dest='dump',
        action='store_true',
        help="Instead of decompiling, pretty print the ast to a file")

    astdump.add_argument(
        '--sl1-as-python',
        dest='decompile_python',
        action='store_true',
        help="Only dumping and for decompiling screen language 1 screens. "
        "Convert SL1 Python AST to Python code instead of dumping it or converting it to screenlang.")

    astdump.add_argument(
        '--comparable',
        dest='comparable',
        action='store_true',
        help="Only for dumping, remove several false differences when comparing dumps. "
        "This suppresses attributes that are different even when the code is identical, such as file modification times. ")

    astdump.add_argument(
        '--no-pyexpr',
        dest='no_pyexpr',
        action='store_true',
        help="Only for dumping, disable special handling of PyExpr objects, instead printing them as strings. "
        "This is useful when comparing dumps from different versions of Ren'Py. "
                        "It should only be used if necessary, since it will cause loss of information such as line numbers.")

    parser.add_argument(
        '-t',
        '--translate',
        dest='translate',
        type=str,
        action='store',
        help="Changes the dialogue language in the decompiled script files, using a translation "
        "already present in the tl dir.")

    parser.add_argument('--tag-outside-block', dest='tag_outside_block', action='store_true',
                        help="Always put SL2 'tag's on the same line as 'screen' rather than inside the block. "
                        "This will break compiling with Ren'Py 7.3 and above, but is needed to get correct line numbers "
                        "from some files compiled with older Ren'Py versions.")

    parser.add_argument('--init-offset', dest='init_offset', action='store_true',
                        help="Attempt to guess when init offset statements were used and insert them. "
                        "This is always safe to enable if the game's Ren'Py version supports init offset statements, "
                        "and the generated code is exactly equivalent, only less cluttered.")

    parser.add_argument('file', type=str, nargs='+',
                        help="The filenames to decompile. "
                        "All .rpyc files in any directories passed or their subdirectories will also be decompiled.")

    parser.add_argument('--try-harder', dest="try_harder", action="store_true",
                        help="Tries some workarounds against common obfuscation methods. This is a lot slower.")

    parser.add_argument('--register-sl-displayable', dest="sl_custom_names", type=str, nargs='+',
                        help="Accepts mapping separated by '=', "
                        "where the first argument is the name of the user-defined displayable object, "
                        "and the second argument is a string containing the name of the displayable,"
                        "potentially followed by a '-', and the amount of children the displayable takes"
                        "(valid options are '0', '1' or 'many', with 'many' being the default)")

    parser.add_argument(
        '--unren',
        dest='unren',
        action='store_true',
        help=argparse.SUPPRESS)

    parser.add_argument(
        '--version',
        action='version',
        version="%s %s" % (__title__, __version__))

    args = parser.parse_args()

    # Catch impossible arg combinations so they don't produce strange errors or fail silently
    if (args.no_pyexpr or args.comparable) and not args.dump:
        parser.error("Options '--comparable' and '--no_pyexpr' require '--dump'.")

    if args.dump and args.translate:
        parser.error("Options '--translate' and '--dump' cannot be used together.")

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
            print("Auto-registered custom SL displayables: %r" % (auto_sl,))

    if args.unren:
        sys.exit(run_unren_mode(args))

    # Expand wildcards
    def glob_or_complain(s):
        retval = glob.glob(s)
        if not retval:
            print("File not found: " + s)
        return retval
    filesAndDirs = map(glob_or_complain, args.file)
    # Concatenate lists
    filesAndDirs = list(itertools.chain(*filesAndDirs))

    # Recursively add .rpyc files from any directories passed
    worklist = []
    for i in filesAndDirs:
        if path.isdir(i):
            for dirpath, dirnames, filenames in walk(i):
                worklist.extend(path.join(dirpath, j) for j in filenames if len(j) >= 5 and j.lower().endswith(('.rpyc', '.rpymc')))
        else:
            worklist.append(i)

    # Check if we actually have files. Don't worry about
    # no parameters passed, since ArgumentParser catches that
    if len(worklist) == 0:
        print("No script files to decompile.")
        return

    if args.processes > len(worklist):
        args.processes = len(worklist)

    print("Found %s to process. Performing decompilation using %s." %
          (plural_s(len(worklist), 'file'), plural_s(args.processes, 'worker')))

    # If a big file starts near the end, there could be a long time with only one thread running,
    # which is inefficient. Avoid this by starting big files first.
    worklist.sort(key=lambda x: path.getsize(x), reverse=True)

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
    print(55 * '-')
    print("%s %s results summary:" % (__title__, __version__))
    print(55 * '-')
    print("Processed %s" % plural_s(len(results), 'file'))

    print("> %s were successfully decompiled." % plural_s(success, 'file'))

    if broken:
        print("> %s did not have the correct header, "
              "these were ignored." % plural_s(broken, 'file'))

    if failed:
        print("> %s failed to decompile due to errors." % plural_s(failed, 'file'))

    if skipped:
        print("> %s were skipped as the output file already existed." % plural_s(skipped, 'file'))

    if translation_errors:
        print("> %s failed translation extraction." % plural_s(translation_errors, 'file'))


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
