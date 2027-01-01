#!/usr/bin/env python3
"""[UI-BOUNDARY] Reject unsafe exported-input lifetime before building an app.

This focused check does not replace make _toolchain-check's complete package audit.
"""
from pathlib import Path
import runpy
import shutil
import tempfile

from tool_support import resolve_compiler

ROOT = Path(__file__).resolve().parent


def main():
    compiler = resolve_compiler()
    check = runpy.run_path(str(ROOT / 'toolchain-check.py'))['host_input']
    with tempfile.TemporaryDirectory(prefix='VigilHostInput.') as temporary:
        folder = Path(temporary)
        shutil.copytree(ROOT / 'toolchain-fixture/host-input', folder / 'host-input')
        check(compiler, folder)


if __name__ == '__main__':
    main()
