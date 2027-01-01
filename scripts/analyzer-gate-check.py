#!/usr/bin/env python3
"""[DELIVERY-ANALYSIS-WARNINGS] Exercise the real Make analyzer gate end to end.

CLI isolation is necessary to cover diagnostic channels, colors and process
failures without recompiling the application for each infrastructure permutation.
The fixture never supplies application or detection acceptance evidence.
"""
import json
from pathlib import Path
import shutil
import tempfile
import unittest

from check_fixture import copy_available, invoke, lines

ROOT = Path(__file__).resolve().parent.parent
COMPILER = '''#!/usr/bin/env python3
import json, os, sys
from pathlib import Path
root = Path(os.environ['ANALYZER_FIXTURE_ROOT'])
with (root / 'calls').open('a') as log: log.write(json.dumps(sys.argv[1:]) + '\\n')
case = json.loads((root / 'case').read_text())
print('0 warnings')
if sys.argv[1] == case['target']:
    stream = sys.stderr if case['stream'] == 'stderr' else sys.stdout
    if case['mode'] == 'warning': print('  5:4  warning: DOC_WARNING', file=stream)
    if case['mode'] == 'color': print('\\x1b[33m  5:4  warning: DOC_WARNING\\x1b[0m', file=stream)
    if case['mode'] == 'summary': print('2 warnings (undocumented-export)', file=stream)
    if case['mode'] == 'error': print('error: SOURCE_FAILURE', file=stream)
    sys.exit(case['exit'])
'''


def scenarios():
    return [
        ('clean', '', 'stdout', '', 0, True, 3),
        ('stderr_warning', 'src/osprey', 'stderr', 'warning', 0, False, 1),
        ('stdout_warning', 'src/osprey/tests', 'stdout', 'warning', 0, False, 2),
        ('colored_warning', 'src/osprey/hunt', 'stderr', 'color', 0, False, 3),
        ('summary_warning', 'src/osprey', 'stderr', 'summary', 0, False, 1),
        ('compiler_error', 'src/osprey/tests', 'stderr', 'error', 7, False, 2),
        ('zero_warning_summary', 'src/osprey', 'stdout', '', 0, True, 3),
    ]


def project(root, case):
    (root / 'scripts').mkdir()
    (root / 'bin').mkdir()
    shutil.copy2(ROOT / 'Makefile', root / 'Makefile')
    (root / 'bin/osprey compiler').write_text(COMPILER)
    (root / 'bin/osprey compiler').chmod(0o700)
    (root / 'case').write_text(json.dumps(case))
    (root / 'scripts/osprey-toolchain.sh').write_text('#!/bin/sh\nprintf "toolchain\\n" >> "$ANALYZER_FIXTURE_ROOT/drift"\n')
    (root / 'scripts/osprey-toolchain.sh').chmod(0o700)
    (root / 'scripts/models.py').write_text('import os\nfrom pathlib import Path\nwith (Path(os.environ["ANALYZER_FIXTURE_ROOT"]) / "drift").open("a") as log: log.write("models\\n")\n')
    copy_available(ROOT / 'scripts/osprey-check.py', root / 'scripts/osprey-check.py')


def execute(root):
    environment = {'ANALYZER_FIXTURE_ROOT': str(root),
                   'OSPREY_COMPILER': str(root / 'bin/osprey compiler')}
    result, calls = invoke(root, ['make', '_check'], environment)
    return result, calls, lines(root / 'drift', optional=True)


class AnalyzerGate(unittest.TestCase):
    def workflow(self, scenario):
        name, target, stream, mode, status, accepted, count = scenario
        with tempfile.TemporaryDirectory(prefix='VigilAnalyzerGate.') as temporary:
            root = Path(temporary)
            project(root, {'target': target, 'stream': stream, 'mode': mode, 'exit': status})
            result, calls, drift = execute(root)
            self.assertEqual(result.returncode == 0, accepted, result.stdout + result.stderr)
            self.assertEqual(calls, [[target, '--check'] for target in ['src/osprey', 'src/osprey/tests', 'src/osprey/hunt'][:count]])
            self.assertEqual(drift, ['toolchain', 'models'] if accepted else [])
            if mode in ('warning', 'color'):
                self.assertIn('DOC_WARNING', result.stdout + result.stderr)
            if mode == 'error':
                self.assertIn('SOURCE_FAILURE', result.stdout + result.stderr)

    def test_analyzer_diagnostic_permutations(self):
        for scenario in scenarios():
            with self.subTest(scenario=scenario[0]):
                self.workflow(scenario)


if __name__ == '__main__':
    unittest.main()
