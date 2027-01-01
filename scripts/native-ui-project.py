#!/usr/bin/env python3
"""[UI-HOST] Build a disposable app-hosted project using every native source and test."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile

from tool_support import ROOT, load_tool

HOST = load_tool('native-ui-host.py')


def target(kind, sources, settings, dependencies=None):
    paths = sources if isinstance(sources, list) else [sources]
    value = {'type': kind, 'platform': 'macOS', 'sources': [{'path': str(path)} for path in paths],
             'settings': {'base': settings}}
    if dependencies:
        value['dependencies'] = [{'target': name} for name in dependencies]
    return value


def specification():
    settings = {'SWIFT_VERSION': '5.0', 'MACOSX_DEPLOYMENT_TARGET': '14.0',
                'CODE_SIGN_IDENTITY': '-', 'CODE_SIGN_STYLE': 'Manual',
                'GENERATE_INFOPLIST_FILE': 'YES', 'ENABLE_TESTABILITY': 'YES'}
    host = target('application', [ROOT / 'scripts/native-ui-test-host.swift', ROOT / 'src/swift/Tests/NativeFixtures/ScriptedLibrary.swift'],
                  {'PRODUCT_BUNDLE_IDENTIFIER': 'org.vigil.NativeUITestHost', 'INFOPLIST_KEY_LSUIElement': 'NO'}, ['OspreyNative'])
    backend = target('framework', ROOT / 'src/swift/Sources/OspreyNative', {'PRODUCT_BUNDLE_IDENTIFIER': 'org.vigil.NativeTestBackend'})
    tests = target('bundle.unit-test', [ROOT / 'src/swift/Tests/OspreyNativeTests', ROOT / 'src/swift/Tests/NativeFixtures'],
                   {'PRODUCT_BUNDLE_IDENTIFIER': 'org.vigil.NativeTests',
                    'TEST_HOST': '$(BUILT_PRODUCTS_DIR)/NativeUITestHost.app/Contents/MacOS/NativeUITestHost',
                    'BUNDLE_LOADER': '$(TEST_HOST)'}, ['OspreyNative', 'NativeUITestHost'])
    ui = target('bundle.ui-testing', [ROOT / 'src/swift/Tests/OspreyNativeUITests', ROOT / 'src/swift/Tests/NativeFixtures/ControlFixture.swift'],
                {'PRODUCT_BUNDLE_IDENTIFIER': 'org.vigil.NativeUITests', 'TEST_TARGET_NAME': 'NativeUITestHost'}, ['NativeUITestHost'])
    scheme = {'build': {'targets': {'NativeUITestHost': 'all', 'OspreyNativeTests': ['test'], 'OspreyNativeUITests': ['test']}},
              'test': {'targets': ['OspreyNativeTests', 'OspreyNativeUITests']}}
    return {'name': 'NativeBackend', 'settings': {'base': settings},
            'targets': {'NativeUITestHost': host, 'OspreyNative': backend, 'OspreyNativeTests': tests, 'OspreyNativeUITests': ui},
            'schemes': {'NativeBackend': scheme}}


def inputs():
    files = list((ROOT / 'src/swift/Sources/OspreyNative').glob('*.swift')) + list((ROOT / 'src/swift/Tests').rglob('*.swift'))
    files += [ROOT / 'scripts/native-ui-test-host.swift']
    return {str(path): hashlib.sha256(path.read_bytes()).hexdigest() for path in sorted(files)}


def generate(folder):
    spec = folder / 'project.json'
    spec.write_text(json.dumps(specification()))
    subprocess.run(['xcodegen', 'generate', '--spec', str(spec), '--project', str(folder)], check=True)


def xcode_command(action, folder):
    return ['xcodebuild', action, '-project', str(folder / 'NativeBackend.xcodeproj'),
            '-scheme', 'NativeBackend', '-destination', 'platform=macOS,arch=arm64']


def run(folder, expected):
    generate(folder)
    data = folder / 'DerivedData'
    result = folder / 'NativeTests.xcresult'
    executable = data / 'Build/Products/Debug/NativeUITestHost.app/Contents/MacOS/NativeUITestHost'
    command = xcode_command('test', folder) + ['-parallel-testing-enabled', 'NO',
               '-derivedDataPath', str(data), '-resultBundlePath', str(result)]
    try:
        outcome = subprocess.run(command, timeout=120)
        complete = HOST['accepted'](result, expected) if result.exists() else False
        return outcome.returncode or (0 if complete else 1)
    except subprocess.TimeoutExpired:
        print('NATIVE_APP_HOST_TIMEOUT', json.dumps({'expected': expected, 'seconds': 120}), flush=True)
        return 1
    finally:
        HOST['stop_host'](executable)
        HOST['stop_host'](data / 'Build/Products/Debug/OspreyNativeUITests-Runner.app/Contents/MacOS/OspreyNativeUITests-Runner')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--expect', type=int, required=True)
    args = parser.parse_args()
    if args.expect < 1:
        raise ValueError('A positive complete native test count is required')
    before = inputs()
    print('NATIVE_PROJECT_INPUTS_SHA256', hashlib.sha256(json.dumps(before, sort_keys=True).encode()).hexdigest(), flush=True)
    outcome = 1
    with tempfile.TemporaryDirectory(prefix='VigilNativeProject.') as temporary:
        outcome = run(Path(temporary), args.expect)
    if inputs() != before:
        raise RuntimeError('Native source/test inputs changed during app-hosted verification')
    return outcome


if __name__ == '__main__':
    raise SystemExit(main())
