#!/usr/bin/env python3
"""[DELIVERY-ANALYSIS-WARNINGS] Fail closed on visible analyzer warnings.

Temporary adapter for Osprey #328.
Keep every diagnostic and compiler failure; never pass suppression flags.
"""
import re
import subprocess
import sys

ANSI = re.compile(r'\x1b\[[0-?]*[ -/]*[@-~]')
WARNING = re.compile(r'^\s*(?:(?:\d+:\d+|-)\s+)?warning(?:\[[^\]\r\n]+\])?:|^\s*[1-9]\d*\s+warnings?\b', re.IGNORECASE)


def forward(process):
    if process.stdout is None:
        raise RuntimeError('Analyzer diagnostic stream is unavailable')
    warned = False
    for line in process.stdout:
        sys.stdout.write(line)
        sys.stdout.flush()
        warned = warned or bool(WARNING.search(ANSI.sub('', line)))
    return warned


def check(compiler, target):
    with subprocess.Popen([compiler, target, '--check'], stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT, text=True) as process:
        try:
            warned = forward(process)
            status = process.wait()
        except BaseException:
            process.kill()
            process.wait()
            raise
    if status:
        return status if status > 0 else 128 - status
    if warned:
        print(f'Analyzer warnings are errors: {target}. Fix every reported warning.', file=sys.stderr)
    return int(warned)


def main():
    if len(sys.argv) < 3:
        raise RuntimeError('Usage: osprey-check.py COMPILER TARGET [TARGET ...]')
    for target in sys.argv[2:]:
        status = check(sys.argv[1], target)
        if status:
            return status
    return 0


if __name__ == '__main__':
    try:
        raise SystemExit(main())
    except (OSError, ValueError, RuntimeError) as problem:
        raise SystemExit(f'Analyzer gate failed: {problem}') from None
