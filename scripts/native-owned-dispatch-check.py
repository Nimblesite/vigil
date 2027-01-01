#!/usr/bin/env python3
"""[UI-BOUNDARY] Additional real Swift Library/app ABI integration proof.

Reuses every existing Osprey native-dispatch oracle; never replaces the C gate.
Requires a generated owned-string/ABI-v1 header and its matching app archive.
"""
from importlib.util import module_from_spec, spec_from_file_location
import json
from pathlib import Path
import subprocess
import tempfile

from tool_support import resolve_compiler

ROOT = Path(__file__).resolve().parent.parent


def harness():
    spec = spec_from_file_location('native_dispatch', ROOT / 'scripts/native-dispatch-check.py')
    module = module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def compile_host(folder, archive):
    executable = folder / 'owned-consumer'
    subprocess.run(['swiftc', '-parse-as-library', '-import-objc-header', str(archive.with_suffix('.h')),
        str(ROOT / 'src/swift/Sources/OspreyNative/Library.swift'),
        str(ROOT / 'scripts/native-dispatch-fixture/owned-consumer.swift'), str(archive),
        '-o', str(executable)], check=True, timeout=120)
    return executable


def consumer(executable):
    def invoke(folder, fixture, archive=None):
        result = subprocess.run([str(executable)], input=json.dumps(fixture), capture_output=True,
                                text=True, check=True, timeout=60)
        return result.stdout
    return invoke


def run(folder, compiler, archive):
    module = harness()
    module.native = consumer(compile_host(folder, archive))
    for name, prefix in (('protection', ''), ('packages', 'package-'), ('catalog', 'kev-'),
                         ('cve', 'cve-'), ('cve-catalog', 'cve-kev-')):
        project = folder / name
        project.mkdir()
        outcome = module.scenario(project, compiler, prefix, archive)
        if outcome:
            return outcome
    return 0


def main():
    compiler = resolve_compiler()
    archive = ROOT / '.build/osprey/macos/libOspreyApp.a'
    with tempfile.TemporaryDirectory(prefix='VigilOwnedDispatch.') as temporary:
        return run(Path(temporary), compiler, archive)


if __name__ == '__main__':
    raise SystemExit(main())
