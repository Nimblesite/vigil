#!/usr/bin/env python3
"""[UI-TESTING-NATIVE-COVERAGE] Exercise the actual Make gate with isolated counters.

Compiler/simulator isolation is necessary to test incomplete and missing coverage
without constructing false device evidence or repeatedly building native binaries.
These fixtures verify gate behavior, never native execution or detection efficacy.
"""
import json
from pathlib import Path
import shutil
import tempfile
import unittest

from check_fixture import command

ROOT = Path(__file__).resolve().parent.parent


def project(root, covered):
    (root / 'scripts').mkdir()
    (root / 'src/swift/Sources/OspreyNative').mkdir(parents=True)
    source = root / 'src/swift/Sources/OspreyNative/Probe.swift'
    source.write_text('// Synthetic coverage subject; never compiled.\n')
    shutil.copy2(ROOT / 'Makefile', root / 'Makefile')
    shutil.copy2(ROOT / 'scripts/coverage-check.py', root / 'scripts/coverage-check.py')
    (root / 'scripts/simulator-check.py').write_text('# Isolated unrelated prerequisite.\n')
    if covered is not None:
        report = {'data': [{'files': [{'filename': str(source), 'summary': {
            'lines': {'covered': covered, 'count': 2}}}]}]}
        (root / 'counter.json').write_text(json.dumps(report))
    script = '#!/bin/sh\necho SYNTHETIC_NATIVE_TEST_COMMAND\n[ "$FIXTURE_TEST_EXIT" = 0 ] || exit "$FIXTURE_TEST_EXIT"\nmkdir -p .build/ios-tests-coverage\nif [ -f counter.json ]; then cp counter.json .build/ios-tests-coverage/coverage.json; fi\n'
    (root / 'scripts/ios-tests.sh').write_text(script)
    (root / 'scripts/ios-tests.sh').chmod(0o700)


class NativeCoverageGate(unittest.TestCase):
    def workflow(self, covered, test_exit, accepted):
        with tempfile.TemporaryDirectory(prefix='VigilNativeCoverageGate.') as temporary:
            root = Path(temporary)
            project(root, covered)
            result = command(root, ['make', '_native-coverage-ios'], {'FIXTURE_TEST_EXIT': str(test_exit)})
            output = result.stdout + result.stderr
            self.assertIn('SYNTHETIC_NATIVE_TEST_COMMAND', output)
            self.assertEqual(result.returncode == 0, accepted, output)
            if test_exit:
                self.assertNotIn('Native backend coverage:', output)
            elif not accepted and covered is not None:
                self.assertIn('Coverage must be 100%', output)

    def test_incomplete_counters_fail_even_when_the_native_tests_pass(self):
        self.workflow(1, 0, False)

    def test_missing_counters_cannot_be_an_implicit_coverage_pass(self):
        self.workflow(None, 0, False)

    def test_complete_counters_keep_the_successful_gate_control(self):
        self.workflow(2, 0, True)

    def test_native_failure_stops_before_coverage_verification(self):
        self.workflow(2, 9, False)


if __name__ == '__main__':
    unittest.main()
