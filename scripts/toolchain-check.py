"""[DELIVERY-RELEASE-TOOLCHAIN] Test installed release packaging, not a checkout."""

import os
from pathlib import Path
import shutil
import subprocess
import tempfile

from tool_support import resolve_compiler


def run(*args, cwd):
    print("+", " ".join(map(str, args)), flush=True)
    result = subprocess.run(list(map(str, args)), cwd=cwd, check=False)
    if result.returncode:
        raise RuntimeError(f"command exited {result.returncode}")


def consumer_linker(target):
    if target == "macos":
        return [os.environ.get("OSPREY_CC", "clang")]
    sdk, triple = {
        "ios": ("iphoneos", "arm64-apple-ios17.0"),
        "ios-sim": ("iphonesimulator", "arm64-apple-ios17.0-simulator"),
    }[target]
    sdk_root = subprocess.run(["xcrun", "--sdk", sdk, "--show-sdk-path"],
                              capture_output=True, text=True)
    if sdk_root.returncode:
        raise RuntimeError(f"{sdk}: {sdk_root.stderr.strip()}")
    return ["xcrun", "--sdk", sdk, "clang", "-target", triple, "-isysroot",
            sdk_root.stdout.strip()]


def host_smoke(root, archive, target):
    source = root / "consumer.c"
    source.write_text('''#include "libSmoke.h"
#include <string.h>
int main(void) {
    if (osprey_main() != 0) return 1;
    if (strcmp(osprey_app_start("Vigil"), "Vigil") != 0) return 2;
    if (strcmp(osprey_app_dispatch("first", "second"), "firstsecond") != 0) return 3;
    return 0;
}
''')
    executable = root / "consumer"
    run(*consumer_linker(target), source, archive, "-o", executable, cwd=root)
    if target == "macos":
        run(executable, cwd=root)


def archives():
    core = [f"lib{name}_{mode}.a" for name in ("fiber_runtime", "http_runtime")
            for mode in ("gc", "arc", "ownership")]
    return core + [f"libosprey_runtime_{target}_{mode}.a"
                   for target in ("macos", "ios", "ios_sim") for mode in ("arc", "ownership")]


def installed_archive(compiler, name):
    prefix = compiler.parent.parent if compiler.parent.name == "bin" else compiler.parent
    for candidate in (compiler.parent / name, prefix / "lib" / name):
        if not candidate.is_file():
            continue
        if not candidate.resolve().is_relative_to(prefix):
            raise RuntimeError(f"{name}: points outside this compiler installation")
        with candidate.open("rb") as stream:
            if stream.read(8) != b"!<arch>\n":
                raise RuntimeError(f"{name}: not a self-contained runtime archive")
        return candidate
    raise RuntimeError(f"{name}: missing from this compiler installation")


def audit(compiler):
    required = (Path(__file__).resolve().parent.parent / "scripts/osprey-version").read_text().strip()
    version = subprocess.run([str(compiler), "--version"], capture_output=True, text=True)
    if version.returncode or version.stdout.splitlines()[:1] != [f"osprey {required}"]:
        raise RuntimeError(f"Vigil requires Osprey {required}; select it with OSPREY_COMPILER")
    problems = []
    for name in archives():
        try:
            installed_archive(compiler, name)
        except (OSError, RuntimeError) as error:
            problems.append(str(error))
    if problems:
        raise RuntimeError("; ".join(problems))


def apple(compiler, root, target, mode):
    output = root / f"{target}-{mode}"
    output.mkdir()
    archive = output / "libSmoke.a"
    run(compiler, root / "native", "--compile", f"--target={target}",
        f"--memory={mode}", "-o", archive, cwd=root)
    if not archive.is_file() or not archive.with_suffix(".h").is_file():
        raise RuntimeError("compiler did not produce an archive and ABI header")
    host_smoke(output, archive, target)


def host_input(compiler, root):
    folder = root / 'host-input'
    archive = folder / 'host-input.a'
    run(compiler, folder / 'exports.osp', '--compile', '--target=macos',
        '--memory=arc', '-o', archive, cwd=root)
    release = 'void osprey_release_string(' in archive.with_suffix('.h').read_text()
    print('Exported string release API:', release, flush=True)
    executable = folder / 'consumer'
    run(os.environ.get('OSPREY_CC', 'clang'), '-std=c11', '-Wall', '-Wextra', '-Werror',
        f'-DVIGIL_HAS_STRING_RELEASE={int(release)}', folder / 'consumer.c', archive,
        '-o', executable, cwd=root)
    run(executable, cwd=root)


def verify(compiler, root):
    failures = []
    checks = [("installed archives", lambda: audit(compiler)),
              ("analyzer", lambda: run(compiler, root / "cli", "--check", cwd=root))]
    checks += [(f"cli-{mode}", lambda mode=mode: run(
        compiler, "test", root / "cli", f"--memory={mode}", cwd=root)) for mode in ("gc", "arc")]
    checks += [(f"{target}-{mode}", lambda target=target, mode=mode: apple(compiler, root, target, mode))
               for target in ("macos", "ios", "ios-sim") for mode in ("arc",)]
    checks += [('exported host input lifetime', lambda: host_input(compiler, root))]
    for name, check in checks:
        try:
            check()
        except (OSError, RuntimeError) as error:
            failures.append(name)
            print(f"FAIL {name}: {error}", flush=True)
    print(f"Toolchain checks: {len(checks) - len(failures)}/{len(checks)} passed", flush=True)
    return bool(failures)


def main():
    compiler = resolve_compiler()
    run(compiler, "--version", cwd=Path.cwd())
    with tempfile.TemporaryDirectory(prefix="VigilToolchain.") as temporary:
        root = Path(temporary)
        shutil.copytree(Path(__file__).parent / "toolchain-fixture", root, dirs_exist_ok=True)
        shutil.copyfile(root / "native/exports.ospml", root / "cli/exports.ospml")
        return verify(compiler, root)


if __name__ == "__main__":
    raise SystemExit(main())
