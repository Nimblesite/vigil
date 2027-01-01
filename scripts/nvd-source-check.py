#!/usr/bin/env python3
"""[SECURITY-PACKAGES-SOURCES-NVD] Actual public candidates, production Osprey parser.

Only a static public product identity is requested. No installed data is read.
The existing offline accuracy controls also run; temporary inputs are removed.
"""
from pathlib import Path
import shutil
import subprocess
import tempfile

from tool_support import load_tool, resolve_compiler

ROOT = Path(__file__).resolve().parent.parent
FEED = "https://services.nvd.nist.gov/rest/json/cves/2.0?virtualMatchString=cpe:2.3:a:zlib:zlib&noRejected&resultsPerPage=200&startIndex=0"


def main():
    compiler = resolve_compiler()
    download = load_tool('vendor-source-check.py')['download']
    prepare = load_tool('nvd-accuracy-check.py')['prepare']
    data = download(FEED)
    with tempfile.TemporaryDirectory(prefix="VigilNvdSource.") as temporary:
        root = Path(temporary)
        prepare(root)
        shutil.copyfile(ROOT / "scripts/nvd-source-fixture/main.ospml", root / "public-source.ospml")
        with (root / "main.ospml").open("a") as entry:
            entry.write("\nnvdsource::verify ()\n")
        return subprocess.run([str(compiler), str(root), "--run"], input=data,
                              text=True, check=False, timeout=600).returncode


if __name__ == "__main__":
    raise SystemExit(main())
