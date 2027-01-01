#!/usr/bin/env python3
"""[UI-HOST] Cleanup must recognize the owned executable through path aliases only."""
from contextlib import contextmanager
from pathlib import Path
import runpy
import signal
import tempfile
import unittest
from unittest.mock import patch

HOST = runpy.run_path(str(Path(__file__).with_name('native-ui-host.py')))


@contextmanager
def stopped(reported):
    with patch.object(HOST['subprocess'], 'check_output', return_value=reported), patch.object(HOST['os'], 'kill') as killed:
        yield killed


class NativeHostCleanup(unittest.TestCase):
    def test_path_alias_stops_the_owned_runner(self):
        with tempfile.TemporaryDirectory(prefix='VigilCleanup.') as temporary:
            root = Path(temporary)
            actual = root / 'actual'
            actual.mkdir()
            alias = root / 'alias'
            alias.symlink_to(actual, target_is_directory=True)
            reported = f'1234 {actual.resolve()}/runner --fixture\n'
            with stopped(reported) as killed:
                HOST['stop_host'](alias / 'runner')
                killed.assert_called_once_with(1234, signal.SIGTERM)

    def test_an_unrelated_executable_is_never_stopped(self):
        with tempfile.TemporaryDirectory(prefix='VigilCleanup.') as temporary:
            executable = Path(temporary) / 'runner'
            reported = f'1234 {executable}-other --fixture\n'
            with stopped(reported) as killed:
                HOST['stop_host'](executable)
                killed.assert_not_called()


if __name__ == '__main__':
    unittest.main()
