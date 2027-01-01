#!/usr/bin/env python3
"""[UI-EFFECTS-BOUNDED-READ] Deterministic real-file growth at the native I/O boundary."""
import os
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
FIXTURE = ROOT / "scripts/bounded-read-fixture"


def run(arguments, **options):
    subprocess.run([str(arg) for arg in arguments], check=True, timeout=120, **options)


def verify(folder):
    folder = folder.resolve()
    library, probe = folder / "Grow.dylib", folder / "Probe"
    run(["/usr/bin/clang", "-dynamiclib", "-Wall", "-Werror", FIXTURE / "Grow.c", "-o", library])
    sources = sorted((ROOT / "src/swift/Sources/OspreyNative").glob("*.swift"))
    run(["swiftc", "-parse-as-library", *sources, FIXTURE / "Probe.swift", "-o", probe])
    for mode in ("grow", "replace"):
        path = folder / f"{mode}.txt"
        path.write_text("abc")
        environment = dict(os.environ, DYLD_INSERT_LIBRARIES=str(library),
                           VIGIL_BOUNDED_FIXTURE=str(path), VIGIL_BOUNDED_MODE=mode)
        run([probe, path], env=environment)


def main():
    with tempfile.TemporaryDirectory(prefix="VigilBoundedRead.") as temporary:
        verify(Path(temporary))


if __name__ == "__main__":
    main()
