# Contributing to Vigil

Thanks for contributing to Vigil. Read [`AGENTS.md`](AGENTS.md) and the scoped rules under [`.agents/rules/`](.agents/rules/) before making changes.

## Prerequisites

- macOS on Apple Silicon with Xcode and XcodeGen (`brew install xcodegen`)
- Node.js (for `website/`), Python 3, `ruff`, `basilisk`, `deslop`, and `typediagram`
- No Osprey compiler checkout is required — `make _toolchain` installs and verifies the published Osprey release pinned in [`scripts/osprey-version`](scripts/osprey-version) and [`scripts/osprey-toolchain.sh`](scripts/osprey-toolchain.sh).

## Architecture Rules

- **All application logic, models, state, workflows, parsing, policy, networking, and UI** live in [`src/osprey/src/`](src/osprey/src/) with workflow tests in [`src/osprey/tests/`](src/osprey/tests/).
- **Thin mechanical Swift host only** in [`src/swift/Sources/OspreyNative/`](src/swift/Sources/OspreyNative/) and entry point in [`src/swift/Sources/VigilApp/`](src/swift/Sources/VigilApp/). Do not place app logic or app state in Swift.
- **Never edit or vendor `@osprey/native`** — it comes from the SHA-256-verified published release.
- **Models** are declared in [`docs/models.td`](docs/models.td) and verified by `make _check` (regenerate with `make _models`).
- **Keep files < 500 LOC and functions < 20 LOC**, zero analyzer warnings, zero weakening of tests, assertions, or coverage gates.

## Verification

```sh
make _toolchain   # install/verify pinned Osprey compiler + packages
make _check       # Osprey strict analyzer + toolchain digests + model drift
make _python-check
make test         # build Mac app, ABI/dispatch checks, Osprey + Swift tests
make _ios         # build unsigned iOS app
make _test-ios    # run Swift backend tests on iOS Simulator
make _website     # build and validate documentation website
make ci           # full release gate suite
```
