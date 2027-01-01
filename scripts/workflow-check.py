#!/usr/bin/env python3
"""Run an unchanged Osprey workflow suite from a disposable source snapshot.

The release entry and CI gates remain unchanged. This isolates selected existing
suite calls so a focused regression need not compile unrelated top-level tests.
"""
import argparse
import hashlib
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent


def entry(root, suite):
    inputs = sorted(path for path in root.rglob("*") if path.is_file())
    rows = [f"{hashlib.sha256(path.read_bytes()).hexdigest()}  {path.relative_to(root)}\n" for path in inputs]
    print(f"Workflow input snapshot SHA256 {hashlib.sha256(''.join(rows).encode()).hexdigest()}", flush=True)
    entry = root / "src/osprey/tests/main.ospml"
    entry.write_text(f"namespace vigiltests\n{suite} ()\n")
    return entry.parent


def project(root, suite):
    shutil.copytree(ROOT / "src/osprey", root / "src/osprey")
    packages = "target/osprey/packages/@osprey"
    shutil.copytree(ROOT / packages, root / packages)
    return entry(root, suite)


def execute(compiler, folder, memory, expected):
    environment = {key: value for key, value in os.environ.items() if key != "OSPREY_TEST_FILTER"}
    result = subprocess.run([str(compiler), "test", str(folder), f"--memory={memory}"], env=environment, capture_output=True, text=True)
    print(result.stdout, end="", flush=True)
    print(result.stderr, end="", flush=True)
    summaries = re.findall(r"# tests=(\d+) passed=(\d+) failed=(\d+) skipped=(\d+)", result.stdout)
    if not summaries:
        print("Workflow gate failed: no test-count receipt", flush=True)
        return result.returncode or 1
    total, passed, failed, skipped = map(int, summaries[-1])
    if total != expected or passed + failed != expected or skipped:
        print(f"Workflow gate failed: required exactly {expected} executed cases without skips", flush=True)
        return 1
    return result.returncode or (1 if failed else 0)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("suite")
    parser.add_argument("--memory", choices=["gc", "arc"], default="gc")
    parser.add_argument("--expect", required=True, type=int, help="Exact required executed-case count")
    args = parser.parse_args()
    if args.expect < 1 or not re.fullmatch(r"[A-Za-z][A-Za-z0-9_]*", args.suite):
        raise ValueError("Expected an existing Osprey suite name")
    compiler = Path(os.environ["OSPREY_COMPILER"]).resolve(strict=True)
    with tempfile.TemporaryDirectory(prefix="VigilWorkflow.") as temporary:
        folder = project(Path(temporary), args.suite)
        return execute(compiler, folder, args.memory, args.expect)


if __name__ == "__main__":
    raise SystemExit(main())
