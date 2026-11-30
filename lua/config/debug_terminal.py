#!/usr/bin/env python3
"""Connect a cppdbg inferior to its inherited Neovim PTY, including job control."""
import os
import signal
import sys


def main():
    if len(sys.argv) < 2:
        raise RuntimeError('missing program to debug')
    terminal = os.open('/dev/tty', os.O_RDWR | os.O_NOCTTY)
    previous = signal.signal(signal.SIGTTOU, signal.SIG_IGN)
    try:
        # This process stays in GDB's existing terminal session. Merely moving
        # its streams leaves it in a background group and stdin causes SIGTTIN.
        os.tcsetpgrp(terminal, os.getpgrp())
    finally:
        signal.signal(signal.SIGTTOU, previous)
    for stream in (0, 1, 2):
        os.dup2(terminal, stream)
    if terminal > 2:
        os.close(terminal)
    # execv retains ignored signals. Restore the defaults Python changes on
    # startup, as subprocess(..., restore_signals=True) does for native children.
    for name in ('SIGPIPE', 'SIGXFZ', 'SIGXFSZ'):
        number = getattr(signal, name, None)
        if number is not None:
            signal.signal(number, signal.SIG_DFL)
    os.execv(sys.argv[1], sys.argv[1:])


if __name__ == '__main__':
    try:
        main()
    except (OSError, RuntimeError) as exc:
        print(f'Vimphony: GDB program terminal could not be connected: {exc}', file=sys.stderr)
        raise SystemExit(125)
