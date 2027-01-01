#!/usr/bin/env python3
"""[UI-TESTING-CALLBACK-COVERAGE] Pin Osprey #296 without rewriting application calls."""
import json
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

from tool_support import load_tool, resolve_compiler

ROOT = Path(__file__).resolve().parent.parent
FIXTURE = ROOT / "scripts/callback-coverage-fixture"


def prepare(root):
    declaration = load_tool('model-generate.py')['declaration']
    diagram = (FIXTURE / "models.td").read_text()
    models = "\n\n".join(declaration(kind, name, body) for kind, name, body in
                         re.findall(r"^(type|union) (\w+) \{\n(.*?)^\}", diagram, re.M | re.S))
    source = (FIXTURE / "steps.ospml.in").read_text().replace("__MODELS__", models)
    (root / "steps.ospml").write_text(source)
    shutil.copyfile(FIXTURE / "main.ospml", root / "main.ospml")
    (root / "osprey.toml").write_text('[project]\nname="callback-coverage-proof"\nsource_roots=["."]\ndefault_namespace="proof"\nentry="main.ospml"\n')
    return next(index for index, line in enumerate(source.splitlines(), 1) if line.strip().startswith("entries section ="))


def verify(compiler, root, line, mode):
    report = root / f"{mode}.json"
    result = subprocess.run([str(compiler), "test", str(root), "--coverage", f"--memory={mode}",
                             "--coverage-json", str(report)], check=False, timeout=120)
    if result.returncode:
        return False
    files = json.loads(report.read_text())["files"]
    measured = next((item["lines"] for path, item in files.items()
                     if Path(path).resolve() == (root / "steps.ospml").resolve()), {})
    hits = measured.get(str(line), 0)
    print(f"{mode}: executed record mapper steps.ospml:{line} has {hits} reported hits", flush=True)
    return hits > 0


def main():
    compiler = resolve_compiler()
    load_tool('toolchain-check.py')['audit'](compiler)
    with tempfile.TemporaryDirectory(prefix="VigilCallbackCoverage.") as temporary:
        root = Path(temporary)
        line = prepare(root)
        results = [verify(compiler, root, line, mode) for mode in ("gc", "arc")]
        return 0 if all(results) else 1


if __name__ == "__main__":
    raise SystemExit(main())
