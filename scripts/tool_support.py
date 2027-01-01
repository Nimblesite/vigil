"""[DELIVERY-TOOLS-SHARED] Common mechanics for standalone verification tools."""
import os
import json
from pathlib import Path
import runpy
import shutil

ROOT = Path(__file__).resolve().parent.parent


TOOLCHAIN = ROOT / 'target/osprey'
PACKAGES = ('graphics', 'json', 'native')


# [DELIVERY-RELEASE-TOOLCHAIN] The pinned release from scripts/osprey-toolchain.sh unless OSPREY_COMPILER overrides it.
def resolve_compiler():
    return Path(os.environ.get('OSPREY_COMPILER') or TOOLCHAIN / 'osprey').resolve(strict=True)


def load_tool(name):
    return runpy.run_path(str(ROOT / 'scripts' / name))


def write_project(folder, name, namespace, roots):
    roots = [os.path.relpath(Path(path).resolve(), folder.resolve()) if Path(path).is_absolute() else path for path in roots]
    (folder / 'osprey.toml').write_text(f'[project]\nname="{name}"\n'
        f'source_roots={json.dumps(roots)}\ndefault_namespace="{namespace}"\nentry="main.ospml"\n')


# The @osprey packages installed beside the pinned compiler release.
def sdk_roots():
    return [str(TOOLCHAIN / 'packages/@osprey' / name / 'src') for name in PACKAGES]


def application_project(folder, name, namespace, source_root):
    roots = sdk_roots() + [str(source_root / 'src/osprey/src'), '.']
    write_project(folder, name, namespace, roots)


def copy_sources(paths, destination):
    for source in paths:
        shutil.copyfile(source, destination / source.name)
