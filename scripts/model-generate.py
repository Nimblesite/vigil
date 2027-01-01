#!/usr/bin/env python3
"""Generate existing Osprey declarations from the checked-in typeDiagram model."""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SCALARS = {"String": "string", "Int": "int", "Bool": "bool", "Float": "float"}


def osprey_type(value):
    """Convert typeDiagram scalar and collection spelling without guessing types."""
    generic = re.fullmatch(r"(\w+)<(.+)>", value)
    if generic:
        return f"{generic[1]}<{osprey_type(generic[2])}>"
    return SCALARS.get(value, value)


def variant(line):
    """Emit an algebraic variant, including its named payload fields."""
    match = re.fullmatch(r"(\w+)(?: \{ (.+) \})?", line)
    if not match:
        raise ValueError(f"Unsupported typeDiagram variant: {line}")
    fields = [] if not match[2] else match[2].split(", ")
    return [f"    {match[1]}"] + [f"        {name} : {osprey_type(kind)}" for name, kind in (field.split(": ") for field in fields)]


def declaration(kind, name, body):
    """Emit one model; unsupported syntax fails instead of fabricating a model."""
    lines = [line.strip() for line in body.splitlines() if line.strip()]
    if kind == "union" and all("{" not in line for line in lines):
        return f"type {name} = " + " | ".join(lines)
    if kind == "union":
        fields = [part for line in lines for part in variant(line)]
    else:
        fields = [f"    {field} : {osprey_type(value)}" for field, value in (line.split(": ") for line in lines)]
    return f"type {name} =\n" + "\n".join(fields)


def generate():
    """Replace declarations only; preserve application functions and comments."""
    diagram = (ROOT / "docs/models.td").read_text()
    models = {name: declaration(kind, name, body) for kind, name, body in re.findall(r"^(type|union) (\w+) \{\n(.*?)^\}", diagram, re.M | re.S)}
    used = set()
    for path in sorted((ROOT / "src/osprey/src").glob("*.ospml")):
        text = path.read_text()
        def replace(match):
            name = match[1]
            used.add(name)
            return models[name]
        generated = re.sub(r"^type (\w+) =[^\n]*(?:\n    [^\n]*)*", replace, text, flags=re.M)
        if generated != text:
            path.write_text(generated)
    if used != models.keys():
        raise ValueError(f"Model placement missing: {models.keys() - used}")


if __name__ == "__main__":
    generate()
