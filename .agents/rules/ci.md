---
trigger: glob
description: "Build scripts, Makefile, dependencies and CI gates"
globs: "Makefile, scripts/**"
paths:
  - "Makefile"
  - "scripts/**"
---

# CI and build 🚦

- 🏗️ `scripts/build.sh`: `src/osprey/main.ospml` (`osprey_app_start`/`osprey_app_dispatch`, `--target=macos`) → `.build/osprey/macos/libOspreyApp.a` + header in `src/swift/Sources/OspreyApp/include/` → Swift link → `.build/Vigil.app` (Swift alone cannot build; ad-hoc signing = dev only)
- 🎯 Targets: `make run` (Mac), `make test` (Osprey + native), `make _ios` (unsigned iOS, full Xcode), `make _test-ios` (iOS sim), `make _hunt` (`osprey hunt src/osprey/hunt`), `make _check` (analyzer, release toolchain digests, model drift), `make ci` (all)
- 🛠️ Compiler = published release pinned in `scripts/osprey-toolchain.sh` (+ `scripts/osprey-version`) → `target/osprey`; `OSPREY_COMPILER` overrides; ❌ Osprey checkouts or Homebrew builds. `OSPREY_CC=/usr/bin/clang` if Homebrew LLVM `libz3` breaks
- 🧹 Gates: Osprey analyzer 0 warnings (`scripts/osprey-check.py`), `ruff` + `basilisk` on `scripts/`, `deslop --fail-over 0` (unsupported scan proves nothing)
- ❌ weaken/bypass/narrow gates, assertions, coverage or timeouts; ❌ merge known failure
