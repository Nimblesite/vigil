#!/usr/bin/env python3
"""[SECURITY-PACKAGES-SOURCES-VENDOR] Exercise Osprey against curl's current public feed.

Downloads a static public document; never sends installed identities or device data.
Application assertions live in Osprey. Temporary project/input files are removed.
"""
import json
from pathlib import Path
import shutil
import subprocess
import tempfile
from urllib.request import urlopen

from tool_support import application_project, resolve_compiler

ROOT = Path(__file__).resolve().parent.parent
FEED = "https://curl.se/docs/vuln.json"
LIMIT = 8000000


def download(address=FEED):
    with urlopen(address, timeout=30) as response:
        if response.url != address or response.status != 200:
            raise ValueError("Unexpected vendor feed redirect/status")
        data = response.read(LIMIT + 1)
    if len(data) > LIMIT:
        raise ValueError("Public vendor feed exceeds 8 MB")
    return json.dumps(json.loads(data), separators=(",", ":")) + "\n"


def prepare(path):
    application_project(path, 'vendor-source-proof', 'vendorproof', ROOT)
    shutil.copyfile(ROOT / "scripts/vendor-source-fixture/main.ospml", path / "main.ospml")


def main():
    compiler = resolve_compiler()
    data = download()
    with tempfile.TemporaryDirectory(prefix="VigilVendorSource.") as temporary:
        root = Path(temporary)
        prepare(root)
        return subprocess.run([str(compiler), str(root), "--run"], input=data,
                              text=True, check=False, timeout=600).returncode


if __name__ == "__main__":
    raise SystemExit(main())
