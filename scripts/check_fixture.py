"""[DELIVERY-TOOLS-ISOLATION] Shared process and file mechanics for CLI gate fixtures."""
import json
import os
import shutil
import subprocess


def copy_available(source, destination):
    if source.exists():
        shutil.copy2(source, destination)


def lines(path, optional=False):
    return [] if optional and not path.exists() else path.read_text().splitlines()


def command(root, arguments, environment):
    return subprocess.run(arguments, cwd=root, env={**os.environ, **environment},
                          capture_output=True, text=True, timeout=20)


def invoke(root, arguments, environment):
    result = command(root, arguments, environment)
    return result, [json.loads(line) for line in lines(root / 'calls')]
