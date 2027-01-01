# Vigil

A standalone native macOS/iOS security investigation application written in **Osprey**. The application core, every screen, the state store, workflows, parsing, assessment rules and persistence policy are Osprey ([`src/osprey/`](src/osprey)), composed with the reusable **Osprey Native** UI framework, the `@osprey/native` package shipped in the pinned Osprey release. Swift supplies a thin generic backend ([`src/swift/Sources/OspreyNative`](src/swift/Sources/OspreyNative)) that renders the framework's typed node tree with SwiftUI and performs mechanical platform capabilities, plus an entry point ([`src/swift/Sources/VigilApp`](src/swift/Sources/VigilApp)). Contributor and AI instructions are in [AGENTS.md](AGENTS.md).

This is an unfinished investigation build. See [release readiness](docs/release-readiness.md)
for current verification, production blockers and the requirements for restoring hidden features.

```mermaid
flowchart LR
    A["src/osprey/ (Osprey): store, update, screens"] --> F["@osprey/native (Osprey Native package): signals, regions, nodes, capabilities"]
    F -->|"libOspreyApp.a: osprey_app_start / osprey_app_dispatch"| S["src/swift/Sources/OspreyNative (Swift): decode, render, adapters"]
    S -->|"events, completions, vigil_slice"| F
    V["src/swift/Sources/VigilApp: entry point"] --> S
```

## Build and run

Install Xcode and XcodeGen (`brew install xcodegen`). The first build downloads the
published Osprey release pinned in [`scripts/osprey-toolchain.sh`](scripts/osprey-toolchain.sh)
(compiler, runtimes and `@osprey` packages) into `target/osprey` and verifies its digests.

```sh
make run                        # build .build/Vigil.app and open it
make test                       # app, ABI, Swift and external native interaction tests
make ci                         # every release gate, including the iPhone build and simulator tests
```

Layout: [`src/osprey`](src/osprey) (Osprey app, tests, hunt entry), [`src/swift`](src/swift) (Swift package: generic backend, entry point, backend tests), [`scripts`](scripts) (build, iOS, OTA and CI tooling), [`docs`](docs) and [`website`](website).

`swift build` alone cannot build the application: `scripts/build.sh` compiles `src/osprey/` to `.build/osprey/macos/libOspreyApp.a` first and verifies its exports.

## Documents

[Research](docs/research.md), [specification](docs/specification.md), [plan](docs/plan.md), [UI framework contract](docs/ui-framework.md), [design system](docs/design-system.md), [agent contract](docs/ai-agent.md) and [implementation status](docs/implementation-status.md).

User-facing instructions live in the [website field guide](website/src/docs/index.md):
[warning meanings](website/src/docs/warnings.md), [complete missing checks](website/src/docs/coverage.md),
and [every workflow](website/src/docs/workflows.md). The app links to these repository
sources until a public documentation origin is configured and published.

`make _coverage` requires an Osprey compiler with project-suite coverage and
`--coverage-json` support. It fails unless every measured line in every `src/osprey/src`
file is covered; missing files also fail. `make _website` builds and checks all local
website links, fragments, headings and the CSS budget. `make _native-coverage` separately measures and requires full generic Swift backend
coverage. These are required by `make ci`; the native gate currently exposes real
coverage gaps, including paths that need iOS instrumentation.
The release target is **Osprey v0.36.0**, pinned in `scripts/osprey-version` with published `@osprey/native` (e1.r2); `OSPREY_COMPILER`
overrides the installed release. Run `make _toolchain-check` before `make ci`. [Release readiness](docs/release-readiness.md) records the verified
published compiler's artifact identity and open production blockers. See [SECURITY.md](SECURITY.md) for vulnerability reporting and [CONTRIBUTING.md](CONTRIBUTING.md) for contributor setup.

CI also requires `deslop`, `ruff` and `basilisk` on `PATH`.
`make _dedup-check` uses Deslop's [documented CLI workflow](https://deslop.live/docs/for-ai/)
with a whole-tree zero threshold across Python, JavaScript, and Osprey sources.
`make _python-check` uses pinned offline typeshed (`ruff` + `basilisk`, zero issues).
