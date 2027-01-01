---
trigger: glob
description: "Osprey application code, state, signals and UI"
globs: "src/osprey/**/*.osp, src/osprey/**/*.ospml"
paths:
  - "src/osprey/**/*.osp"
  - "src/osprey/**/*.ospml"
---

# Osprey code ✍️

- 📏 Files < 500 LOC, fns < 20 LOC; pure, immutable, exhaustive `match` (`any`/unions/`Result`), typed errors, effects; drop inferable types (Hindley-Milner)
- ⚡ Discharge all effects (incl. arithmetic); fibers = message passing; consolidate consecutive prints; ❌ placeholders, fake evidence, force-unwrap, hidden failures
- 🛑 Operational failure → typed error (`Result` / handled effect). Existing silent unimplemented path → quarantine w/ explicit panic + comment + failing test + report
- 🔁 State = 1 session store of typed slices → `perform Signal<Slice>.read ()` in `signalRefreshKeyed` regions. ❌ dep arrays, version counters, dirty flags, whole-tree re-renders, local/screen state
- 🧱 Typed constructors + exhaustive match (❌ stringly-typed dispatch); built-ins (`Json`/`jsonEncode`/`jsonDecode`) before custom infra. Upstream bugs → file in the Osprey issue tracker w/ minimal repro, link beside minimal workaround; follow [`docs/ui-framework.md`](../../docs/ui-framework.md)
- 🔒 `@osprey/native`, `graphics`, `json` come from the pinned release (`target/osprey/registry/@osprey/`); ❌ edit or vendor them
