#!/usr/bin/env python
from __future__ import print_function
import sys
import os

import renpy
try:
    import renpy.error
except Exception as e:
    if os.environ.get('RPATOOL_DEBUG'):
        print('DEBUG: import renpy.error failed: {0!r}'.format(e))
import renpy.object
import renpy.config
import renpy.loader
try:
    import renpy.util
except:
    pass


class RenPyArchive:
    file = None
    handle = None

    files = {}
    indexes = {}

    def __init__(self, file):
        self.load(file)

    # Converts a filename to archive format.
    def convert_filename(self, filename):
        (drive, filename) = os.path.splitdrive(os.path.normpath(filename).replace(os.sep, '/'))
        return filename

    # List files in archive and current internal storage.
    def list(self):
        return list(self.indexes)

    # Read file from archive or internal storage.
    def read(self, filename):
        filename = self.convert_filename(filename)
        if filename != '.' and isinstance(self.indexes[filename], list):
            if hasattr(renpy.loader, "load_from_archive"):
                subfile = renpy.loader.load_from_archive(filename)
            else:
                subfile = renpy.loader.load_core(filename)
            return subfile.read()
        else:
            return None

    # Load archive.
    def load(self, filename):
        self.file = filename
        self.files = {}
        self.indexes = {}

        abs_path = os.path.realpath(filename)
        archive_dir = os.path.dirname(abs_path)
        archive_basename = os.path.basename(abs_path)
        base, ext = archive_basename.rsplit(".", 1)

        # config.archives lists archive basenames (without extension) that
        # Ren'Py is allowed to use; config.searchpath is where it looks for
        # archive files and other assets.
        renpy.config.archives.append(base)
        renpy.config.searchpath = [archive_dir]
        renpy.config.basedir = os.path.dirname(archive_dir)

        # Newer Ren'Py builds (8.5+) no longer have index_archives() scan
        # the searchpath itself: it now only processes the global arc_files
        # list, which must first be populated by scandirfiles() walking the
        # filesystem via the scandirfiles_from_filesystem callback. Older
        # builds don't have this two-step split, so we call it only if
        # available.
        if hasattr(renpy.loader, "scandirfiles"):
            renpy.loader.scandirfiles()

        renpy.loader.index_archives()

        # Look up the matching archive among the ones indexed by Ren'Py,
        # instead of assuming a fixed index (the original script picked
        # the archive based on its position in a list of scanned files).
        # Note: on newer Ren'Py builds, renpy.loader.archives entries are
        # (full_file_path, index) tuples, so we compare against the full
        # basename (including extension) rather than the extension-less base.
        archive_index = None
        for i, (archive_base, _) in enumerate(renpy.loader.archives):
            if os.path.basename(archive_base) in (archive_basename, base):
                archive_index = i
                break
        if archive_index is None:
            # Fallback: if only one archive was indexed, use that one.
            if len(renpy.loader.archives) == 1:
                archive_index = 0
            else:
                indexed = [a[0] for a in renpy.loader.archives]
                raise ValueError(
                    'could not find archive "{0}" among the archives indexed by '
                    'Ren\'Py. Looked for basename "{1}" in searchpath "{2}". '
                    'Archives Ren\'Py actually indexed: {3}'.format(
                        filename, base, archive_dir, indexed))

        items = renpy.loader.archives[archive_index][1].items()
        for file, index in items:
            self.indexes[file] = index


if __name__ == "__main__":
    import argparse

    parser = argparse.ArgumentParser(
        description='A tool for working with Ren\'Py archive files (uses Ren\'Py\'s internal loader, supports encrypted/custom archives).',
        epilog='The FILE argument can optionally be in ARCHIVE=REAL format, mapping a file in the archive file system to a file on your real file system. An example of this: rpatool_renpy.py -x test.rpa script.rpyc=/home/foo/test.rpyc',
        add_help=False)

    parser.add_argument('archive', metavar='ARCHIVE', help='The Ren\'py archive file to operate on.')
    parser.add_argument('files', metavar='FILE', nargs='*', action='append', help='Zero or more files to operate on.')

    parser.add_argument('-l', '--list', action='store_true', help='List FILE(S) in archive ARCHIVE.')
    parser.add_argument('-x', '--extract', action='store_true', help='Extract FILE(S) from ARCHIVE.')

    parser.add_argument('-o', '--outfile', help='An alternative output directory when extracting.')

    parser.add_argument('-h', '--help', action='help', help='Print this help and exit.')
    parser.add_argument('-v', '--verbose', action='store_true', help='Be a bit more verbose while performing operations.')
    parser.add_argument('-V', '--version', action='version', version='rpatoolv3.py v0.1 (renpy.loader backend)', help='Show version information.')

    arguments = parser.parse_args()

    archive_path = arguments.archive

    if 'outfile' in arguments and arguments.outfile is not None:
        output = arguments.outfile
    else:
        output = '.'

    # Normalize files.
    if len(arguments.files) > 0 and isinstance(arguments.files[0], list):
        arguments.files = arguments.files[0]

    try:
        archive = RenPyArchive(archive_path)
    except ValueError as e:
        print('Could not open archive file {0} for reading: {1}'.format(archive_path, e), file=sys.stderr)
        sys.exit(2)
    except IOError as e:
        print('Could not open archive file {0} for reading: {1}'.format(archive_path, e), file=sys.stderr)
        sys.exit(1)

    if arguments.extract:
        # Either extract the given files, or all files if no files are given.
        if len(arguments.files) > 0:
            files = arguments.files
        else:
            files = archive.list()

        # Create output directory if not present.
        if not os.path.exists(output):
            os.makedirs(output)
        created_dirs = {output}

        # Iterate over files to extract.
        for filename in files:
            if filename.find('=') != -1:
                (outfile, filename) = filename.split('=', 2)
            else:
                outfile = filename

            try:
                if arguments.verbose:
                    print('Extracting {0}...'.format(filename))

                contents = archive.read(filename)
                if contents is None:
                    raise IOError('the requested file {0} does not exist in the given Ren\'Py archive'.format(filename))

                # Create output directory for file if not present.
                dest_dir = os.path.dirname(os.path.join(output, outfile))
                if dest_dir and dest_dir not in created_dirs:
                    if not os.path.exists(dest_dir):
                        os.makedirs(dest_dir)
                    created_dirs.add(dest_dir)

                with open(os.path.join(output, outfile), 'wb') as file:
                    file.write(contents)
            except Exception as e:
                print('Could not extract file {0} from archive: {1}'.format(filename, e), file=sys.stderr)
    elif arguments.list:
        # Print the sorted file list.
        file_list = archive.list()
        file_list.sort()
        for file in file_list:
            print(file)
    else:
        print('No operation given :(')
        print('Use {0} --help for usage details.'.format(sys.argv[0]))
