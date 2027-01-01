#!/usr/bin/env python3
"""[UI-HOST] Shared complete-test receipts and disposable native-host cleanup."""
import json
import os
from pathlib import Path
import signal
import subprocess


def accepted(result, expected):
    data = subprocess.check_output(['xcrun', 'xcresulttool', 'get', 'test-results', 'summary', '--path', str(result)], text=True)
    summary = json.loads(data)
    counts = {key: summary.get(key) for key in ['totalTestCount', 'passedTests', 'failedTests', 'skippedTests']}
    print('NATIVE_APP_HOST_RECEIPT', json.dumps(counts), flush=True)
    return counts == dict(totalTestCount=expected, passedTests=expected, failedTests=0, skippedTests=0)



def stop_host(executable):
    names = {str(executable), str(Path(executable).resolve())}
    rows = subprocess.check_output(['ps', '-axo', 'pid=,command='], text=True).splitlines()
    for row in rows:
        fields = row.strip().split(None, 1)
        if len(fields) == 2 and any(fields[1] == name or fields[1].startswith(name + ' ') for name in names):
            try:
                os.kill(int(fields[0]), signal.SIGTERM)
            except ProcessLookupError:
                pass

