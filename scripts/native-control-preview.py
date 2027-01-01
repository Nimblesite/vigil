#!/usr/bin/env python3
"""[UI-HOST] Build a synthetic control host for direct native UI inspection, not CI acceptance."""
import json
from pathlib import Path
import plistlib
import shutil
import subprocess
import tempfile

from tool_support import ROOT, load_tool

PROJECT = load_tool('native-ui-project.py')
OUTPUT = ROOT / '.build/native-control-preview'


def fixture(folder, context):
    source = folder / 'main.swift'
    source.write_text('import Foundation\nprint(String(decoding: try JSONEncoder().encode((1...4).map(ControlFixture.envelope)), as: UTF8.self))\n')
    executable = folder / 'fixture'
    subprocess.run(['xcrun', 'swiftc', str(ROOT / 'src/swift/Tests/NativeFixtures/ControlFixture.swift'), str(source), '-o', str(executable)], check=True)
    text = subprocess.check_output([str(executable)], text=True)
    if len(json.loads(text)) != 4:
        raise RuntimeError('Expected all four unchanged shared control envelopes')
    (context / 'script.json').write_text(text)


def configure(app, context):
    path = app / 'Contents/Info.plist'
    with path.open('rb') as stream:
        data = plistlib.load(stream)
    data.update(NativeTestScriptPath=str(context / 'script.json'), NativeTestReceiptPath=str(context / 'receipts.json'))
    with path.open('wb') as stream:
        plistlib.dump(data, stream)
    subprocess.run(['codesign', '--force', '--deep', '--sign', '-', str(app)], check=True)


def build(folder, context):
    PROJECT['generate'](folder)
    data = folder / 'DerivedData'
    subprocess.run(PROJECT['xcode_command']('build', folder) + ['-derivedDataPath', str(data)], check=True, timeout=120)
    fixture(folder, context)
    app = OUTPUT / 'NativeUITestHost.app'
    shutil.copytree(data / 'Build/Products/Debug/NativeUITestHost.app', app, symlinks=True)
    configure(app, context)
    print('SYNTHETIC_CONTROL_PREVIEW', app, flush=True)


def main():
    OUTPUT.mkdir()
    context = Path(tempfile.mkdtemp(prefix='VigilNativeControlContext.'))
    (OUTPUT / 'context-path.txt').write_text(str(context))
    before = PROJECT['inputs']()
    try:
        with tempfile.TemporaryDirectory(prefix='VigilNativePreview.') as temporary:
            build(Path(temporary), context)
        if PROJECT['inputs']() != before:
            raise RuntimeError('Native inputs changed during the preview build')
    except BaseException:
        shutil.rmtree(OUTPUT)
        shutil.rmtree(context)
        raise


if __name__ == '__main__':
    main()
