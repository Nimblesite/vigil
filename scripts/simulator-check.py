#!/usr/bin/env python3
"""[UI-HOST-SIMULATOR-MEMORY] Exercise the real shell runner with isolated CLI fixtures.

Isolation is necessary to test broken shared runtimes without modifying a real
simulator, compiling fake native evidence, or interrupting another process.
"""
import json
import os
from pathlib import Path
import shutil
import tempfile
import unittest

from check_fixture import copy_available, invoke

ROOT = Path(__file__).resolve().parent.parent
XCRUN = '''#!/usr/bin/env python3
import json, os, sys
from pathlib import Path
root = Path(os.environ['SIMULATOR_FIXTURE'])
args = sys.argv[1:]
with (root / 'calls').open('a') as log: log.write(json.dumps(args) + '\\n')
state = json.loads((root / 'state').read_text())
if '--show-sdk-platform-path' in args:
    print(root / 'Platform')
elif 'swiftc' in args:
    pass
elif args[:3] == ['simctl', 'list', 'devices']:
    devices = state['devices']
    if 'booted' in args: devices = [x for x in devices if x['state'] == 'Booted']
    print(json.dumps({'devices': {'runtime': devices}}, indent=2).replace('": ', '" : '))
elif args[:2] == ['simctl', 'getenv']:
    print(root / ('marker' if args[2] == 'healthy' else 'missing/marker'))
elif args[:2] == ['simctl', 'boot']:
    for item in state['devices']:
        if item['udid'] == args[2]: item['state'] = 'Booted'
    (root / 'state').write_text(json.dumps(state))
    (root / 'marker').touch()
elif args[:2] == ['simctl', 'bootstatus']:
    pass
elif args[:2] == ['simctl', 'spawn']:
    if args[2] != 'healthy':
        print('Synthetic runtime marker missing', file=sys.stderr)
        sys.exit(133)
else:
    print('Unexpected isolated CLI operation', file=sys.stderr)
    sys.exit(91)
'''


def device(identity, booted=True):
    return {'name': 'iPhone Fixture', 'udid': identity, 'isAvailable': True,
            'state': 'Booted' if booted else 'Shutdown'}


def project(root, devices):
    (root / 'bin').mkdir()
    (root / 'scripts').mkdir()
    shutil.copy2(ROOT / 'scripts/ios-tests.sh', root / 'scripts/ios-tests.sh')
    copy_available(ROOT / 'scripts/simulator.py', root / 'scripts/simulator.py')
    (root / 'bin/xcrun').write_text(XCRUN)
    (root / 'bin/xcrun').chmod(0o700)
    (root / 'state').write_text(json.dumps({'devices': devices}))
    if any(item['udid'] == 'healthy' and item['state'] == 'Booted' for item in devices):
        (root / 'marker').touch()


def execute(root, choice):
    environment = {'SIMULATOR_FIXTURE': str(root),
                   'PATH': str(root / 'bin') + os.pathsep + os.environ['PATH'],
                   'VIGIL_SIMULATOR': choice, 'VIGIL_COVERAGE': '0'}
    return invoke(root, ['bash', 'scripts/ios-tests.sh'], environment)


def scenarios():
    mixed = [device('broken'), device('healthy')]
    return [
        ('ambiguous_booted_alias', mixed, '', True, False),
        ('explicit_healthy', mixed, 'healthy', True, False),
        ('explicit_broken', mixed, 'broken', False, False),
        ('no_healthy_booted', [device('broken')], '', False, False),
        ('boot_and_wait', [device('healthy', False)], '', True, True),
    ]


class SimulatorSelection(unittest.TestCase):
    def workflow(self, devices, choice, accepted, booted=False):
        with tempfile.TemporaryDirectory(prefix='VigilSimulatorSelection.') as temporary:
            root = Path(temporary)
            project(root, devices)
            result, calls = execute(root, choice)
            spawned = [call[2] for call in calls if call[:2] == ['simctl', 'spawn']]
            compiled = [call for call in calls if 'swiftc' in call]
            self.assertEqual(result.returncode == 0, accepted, result.stderr)
            self.assertEqual(spawned, ['healthy'] if accepted else [])
            self.assertEqual(len(compiled), 2 if accepted else 0)
            self.assertFalse(any(call[:2] in (['simctl', 'shutdown'], ['simctl', 'delete']) for call in calls))
            self.assertEqual([call[2] for call in calls if call[:2] == ['simctl', 'boot']], ['healthy'] if booted else [])
            if not accepted:
                self.assertIn('runtime', result.stderr.lower())
                self.assertIn('restart', result.stderr.lower())

    def test_selector_input_permutations(self):
        for name, devices, choice, accepted, booted in scenarios():
            with self.subTest(scenario=name):
                self.workflow(devices, choice, accepted, booted)


if __name__ == '__main__':
    unittest.main()
