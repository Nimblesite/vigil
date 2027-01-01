#!/usr/bin/env python3
"""[SECURITY-APPS-VULNERABILITIES-NVD-ACCURACY] Isolate real NVD parser regressions.

Copies production modules/helpers unchanged, without unfinished app wiring.
No network, installed inventory, fabricated parser or substituted predicate.
This scoped gate does not replace application compilation or workflow tests.
"""
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

from tool_support import copy_sources, load_tool, resolve_compiler, sdk_roots, write_project

ROOT = Path(__file__).resolve().parent.parent


def definition(source, name):
    lines = source.splitlines()
    start = next(i for i, line in enumerate(lines)
                 if re.match(rf"^    (?:export )?{name} .* =", line))
    end = start + 1
    while end < len(lines):
        line = lines[end]
        if line.strip() and line.startswith("    ") and not line.startswith("        "):
            break
        end += 1
    if start and lines[start - 1].lstrip().startswith("(**"):
        start -= 1
    return "\n".join(lines[start:end])


def availability(path):
    generator = load_tool('model-generate.py')['declaration']
    diagram = (ROOT / "docs/models.td").read_text()
    model = re.search(r"^(type|union) Area \{\n(.*?)^\}", diagram, re.M | re.S)
    area = generator(model[1], "Area", model[2])
    source = (ROOT / "src/osprey/src/availability.ospml").read_text()
    visible = definition(source, "visible")
    scope = definition(source, "scope")
    (path / "availability.ospml").write_text(f"namespace vigil\n{area}\n(** Production delivery boundary copied unchanged. *)\nmodule Availability\n{visible}\n{scope}\n")


def prepare(path):
    roots = sdk_roots() + ['.']
    write_project(path, 'nvd-accuracy-proof', 'nvdproof', roots)
    copy_sources([ROOT / 'src/osprey/src' / name for name in ('nvd.ospml', 'nvd-logic.ospml', 'nvd-schema.ospml')], path)
    codec = (ROOT / "src/osprey/src/codec.ospml").read_text()
    (path / "shapes.ospml").write_text(codec.split("(** Stored forms of records")[0])
    vendor = (ROOT / "src/osprey/src/vendor-curl.ospml").read_text()
    helpers = "\n\n".join(definition(vendor, name) for name in ("numeric", "digits", "cve"))
    (path / "identifiers.ospml").write_text('namespace vigil\nimport ui::Lists\n(** Production identifier helpers copied unchanged. *)\nmodule VendorCurl\n' + helpers + "\n")
    shutil.copyfile(ROOT / "scripts/nvd-accuracy-fixture/main.ospml", path / "main.ospml")
    copy_sources([ROOT / 'src/osprey/tests' / name for name in ('nvd-candidate-query.ospml', 'kev-source-wording.ospml')], path)
    with (path / "main.ospml").open("a") as entry:
        entry.write("\nvigiltests::nvdCandidateLookupSuite ()\n")
        entry.write("vigiltests::kevSourceWordingSuite ()\n")
    availability(path)


def main():
    compiler = resolve_compiler()
    memory = os.environ.get("OSPREY_TEST_MEMORY", "gc")
    if memory not in ("gc", "arc"):
        raise ValueError("OSPREY_TEST_MEMORY must be gc or arc")
    with tempfile.TemporaryDirectory(prefix="VigilNvdAccuracy.") as temporary:
        root = Path(temporary)
        prepare(root)
        return subprocess.run([str(compiler), "test", str(root), f"--memory={memory}"],
                              check=False, timeout=600).returncode


if __name__ == "__main__":
    raise SystemExit(main())
