#!/usr/bin/env python3
"""[UI-EFFECTS-NATIVE-DISPATCH] Drive the actual app ABI with Osprey-owned fixtures."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

from tool_support import application_project, resolve_compiler

ROOT = Path(__file__).resolve().parent.parent
FIXTURE = ROOT / "scripts/native-dispatch-fixture"


def project(root, name, source_root=ROOT):
    folder = root / name
    folder.mkdir()
    shutil.copyfile(FIXTURE / f"{name}.ospml.in", folder / "main.ospml")
    if name in ("package-generate", "cve-generate", "cve-kev-generate"):
        shutil.copyfile(FIXTURE / "package-fixtures.ospml.in", folder / "package-fixtures.ospml")
    if name in ("cve-generate", "cve-kev-generate"):
        shutil.copyfile(FIXTURE / "cve-fixtures.ospml.in", folder / "cve-fixtures.ospml")
    application_project(folder, 'native-dispatch-proof', 'nativeproof', source_root)
    return folder


def ctext(value):
    return '"' + ''.join(f"\\x{byte:02x}" for byte in value.encode("utf-8")) + '"'


def bridge(root, fixture):
    rows = ',\n'.join('{' + ctext(item['key']) + ',' + ctext(item['text']) + '}' for item in fixture['slices'])
    source = root / "consumer.c"
    template = (FIXTURE / "consumer.c.in").read_text()
    source.write_text(template.replace("__HELD__", rows).replace("__STATE__", ctext(fixture['state'])).replace("__EVENT__", ctext(fixture['event'])))
    return source


def native(root, fixture, archive=None):
    archive = archive or ROOT / ".build/osprey/macos/libOspreyApp.a"
    if not archive.is_file():
        raise RuntimeError("Build the current Mac application archive before native dispatch verification")
    source = bridge(root, fixture)
    executable = root / "consumer"
    subprocess.run([os.environ.get("OSPREY_CC", "/usr/bin/clang"), str(source), str(archive),
        "-I", str(archive.parent), "-o", str(executable)], check=True)
    result = subprocess.run([str(executable)], capture_output=True, text=True, check=False, timeout=60)
    if result.returncode:
        raise RuntimeError(f"Native dispatch terminated with exit {result.returncode}; no successful check established")
    return result.stdout


def exercise(root, fixtures, archive=None):
    actual = []
    for index, fixture in enumerate(fixtures):
        folder = root / f"case-{index}"
        folder.mkdir()
        envelope = json.loads(native(folder, fixture, archive))
        actual.append({"expected": fixture["expected"], "envelope": envelope})
        print(f"Native dispatch case {index + 1} returned an envelope", flush=True)
    return actual


def scenario(root, compiler, prefix, archive=None, source_root=ROOT):
    generated = subprocess.run([str(compiler), str(project(root, f"{prefix}generate", source_root)), "--run", "--quiet"],
        capture_output=True, text=True, check=False, timeout=600)
    print(generated.stderr, end="")
    if generated.returncode:
        print(generated.stdout, end="")
        return generated.returncode
    actual = exercise(root, json.loads(generated.stdout.strip()), archive)
    checked = subprocess.run([str(compiler), str(project(root, f"{prefix}verify", source_root)), "--run", "--quiet"],
        input=json.dumps(actual), text=True, check=False, timeout=600)
    return checked.returncode


def main():
    compiler = resolve_compiler()
    with tempfile.TemporaryDirectory(prefix="VigilNativeDispatch.") as temporary:
        root = Path(temporary)
        for name, prefix in (("protection", ""), ("packages", "package-"), ("catalog", "kev-"), ("cve", "cve-"), ("cve-catalog", "cve-kev-")):
            folder = root / name
            folder.mkdir()
            outcome = scenario(folder, compiler, prefix)
            if outcome:
                return outcome
        return 0


if __name__ == "__main__":
    raise SystemExit(main())
