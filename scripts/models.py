#!/usr/bin/env python3
"""Keeps docs/models.td, Vigil's typeDiagram model, equal to the Osprey types.

The source of truth is docs/models.td; scripts/model-generate.py emits the
Osprey declarations from it. This read-only check renders their equivalent
DSL and refuses drift. Run make _models after editing the diagram.
"""
import glob
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCES = sorted(glob.glob(str(ROOT / "src/osprey/src" / "*.ospml")))
DIAGRAM = ROOT / "docs" / "models.td"
SCALARS = {"string": "String", "int": "Int", "bool": "Bool", "float": "Float", "Json": "Json"}


def convert(osprey_type):
    """An Osprey type expression as typeDiagram spells it."""
    osprey_type = osprey_type.strip()
    generic = re.fullmatch(r"(\w+)<(.+)>", osprey_type)
    if generic:
        return f"{generic.group(1)}<{convert(generic.group(2))}>"
    return SCALARS.get(osprey_type, osprey_type)


def declarations(text):
    """Every `type` declaration: (name, kind, members), where kind is record or union."""
    lines = text.split("\n")
    found = []
    index = 0
    while index < len(lines):
        head = re.match(r"^type (\w+) =(.*)$", lines[index])
        if not head:
            index += 1
            continue
        name, inline = head.group(1), head.group(2).strip()
        if inline:
            found.append((name, "union", [(variant.strip(), []) for variant in inline.split("|")]))
            index += 1
            continue
        index, members = body(lines, index + 1)
        kind = "union" if members and members[0][0][0].isupper() else "record"
        found.append((name, kind, members))
    return found


def body(lines, index):
    """The indented members after a type head: fields of a record, or variants with their fields."""
    members = []
    while index < len(lines) and lines[index].startswith("    "):
        line = lines[index]
        field = re.match(r"^        (\w+) : (.+)$", line)
        if field:
            members[-1][1].append((field.group(1), convert(field.group(2))))
        else:
            member = re.match(r"^    (\w+)(?: : (.+))?$", line)
            members.append((member.group(1), [("", convert(member.group(2)))] if member.group(2) else []))
        index += 1
    return index, members


def render(name, kind, members):
    """One typeDiagram declaration."""
    if kind == "record":
        fields = "\n".join(f"  {field}: {kind_}" for field, (_, kind_) in ((m[0], m[1][0]) for m in members))
        return f"type {name} {{\n{fields}\n}}"
    variants = []
    for variant, fields in members:
        inner = ", ".join(f"{field}: {kind_}" for field, kind_ in fields)
        variants.append(f"  {variant}" + (f" {{ {inner} }}" if inner else ""))
    return f"union {name} {{\n" + "\n".join(variants) + "\n}"


def diagram():
    """The whole model, one declaration per Osprey type, in source order; the DSL has no comments."""
    blocks = ["typeDiagram"]
    for source in SOURCES:
        for name, kind, members in declarations(Path(source).read_text()):
            blocks.append("")
            blocks.append(render(name, kind, members))
    return "\n".join(blocks) + "\n"


def main(command):
    text = diagram()
    if command == "check":
        if DIAGRAM.exists() and DIAGRAM.read_text() == text:
            print("docs/models.td matches the Osprey types")
            return 0
        print("docs/models.td is stale: run `make _models`", file=sys.stderr)
        return 1
    print(__doc__, file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else ""))
