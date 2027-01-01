#!/usr/bin/env python3
"""[UI-TESTING] Require measured coverage for every Osprey application source."""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def finish(label, covered, total, missed):
    print(f'{label} coverage: {covered}/{total} measured lines')
    if missed:
        raise SystemExit('Coverage must be 100%:\n' + '\n'.join(missed))


def main():
    report = json.loads(Path(sys.argv[1]).read_text())['files']
    measured = {Path(path).resolve(): value['lines'] for path, value in report.items()}
    missed, covered, total = [], 0, 0
    for source in sorted((ROOT / 'src/osprey/src').glob('*.ospml')):
        lines = measured.get(source.resolve(), {})
        if not lines:
            missed.append(f'{source.name}: no coverage recorded')
        missed.extend(f'{source.name}:{line}' for line, hits in lines.items() if hits <= 0)
        covered += sum(hits > 0 for hits in lines.values())
        total += len(lines)
    finish('Application', covered, total, missed)


def native(path):
    files = json.loads(Path(path).read_text())['data'][0]['files']
    measured = {Path(item['filename']).resolve(): item['summary']['lines'] for item in files}
    missed, covered, total = [], 0, 0
    for source in sorted((ROOT / 'src/swift/Sources/OspreyNative').glob('*.swift')):
        lines = measured.get(source.resolve(), {'covered': 0, 'count': 0})
        if not lines['count'] or lines['covered'] != lines['count']:
            missed.append(f"{source.name}: {lines['covered']}/{lines['count']}")
        covered += lines['covered']
        total += lines['count']
    finish('Native backend', covered, total, missed)


if __name__ == '__main__':
    native(sys.argv[2]) if sys.argv[1] == '--native' else main()
