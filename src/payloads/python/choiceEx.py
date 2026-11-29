#!/usr/bin/env python
# -*- coding: utf-8 -*-

import sys
import time
import msvcrt
import codecs

if sys.version_info[0] < 3:
    import ctypes
    # Force la console Windows en UTF-8
    ctypes.windll.kernel32.SetConsoleCP(65001)
    ctypes.windll.kernel32.SetConsoleOutputCP(65001)

    # CRUCIAL: Enveloppe stdout avec un writer UTF-8
    sys.stdout = codecs.getwriter('utf-8')(sys.stdout)
    sys.stderr = codecs.getwriter('utf-8')(sys.stderr)

# Gère les deux Python 2 et 3
if sys.version_info[0] < 3:
    raw_msg = sys.argv[1]
    if isinstance(raw_msg, str):
        for _enc in ('utf-8', 'mbcs', 'latin-1'):
            try:
                msg = raw_msg.decode(_enc)
                break
            except UnicodeDecodeError:
                pass
    else:
        msg = raw_msg
else:
    msg = sys.argv[1]

choices     = sys.argv[2].upper()
default     = sys.argv[3].upper()
timeout     = int(sys.argv[4])
raw         = (len(sys.argv) > 5 and sys.argv[5] == "-rawMsg")

if raw:
    display = msg
else:
    disp = ["[%s]" % c if c == default else c for c in choices]
    display = "%s (%s, timeout %ss) : " % (msg, '/'.join(disp), timeout)

sys.stdout.write(display)
sys.stdout.flush()

end = time.time() + timeout
result = default

while time.time() < end:
    if msvcrt.kbhit():
        key = msvcrt.getwch()
        if key in (u'\x00', u'\xe0'):
            if msvcrt.kbhit():
                msvcrt.getwch()
            continue
        if key == u"\r":  # Enter
            break
        key = key.upper()
        if key in choices:
            result = key
            break
    time.sleep(0.05)

sys.stdout.write(result)
sys.stdout.write("\n")
sys.exit(choices.index(result) + 1)
