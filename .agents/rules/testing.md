---
trigger: glob
description: "Osprey and Swift test suites and coverage"
globs: "src/osprey/tests/**, src/swift/Tests/**, src/osprey/hunt/**, scripts/*check*.py, scripts/coverage*.py"
paths:
  - "src/osprey/tests/**"
  - "src/swift/Tests/**"
  - "src/osprey/hunt/**"
  - "scripts/*check*.py"
  - "scripts/coverage*.py"
---

# Tests 🧪

- 💯 Target 100% coverage. App behavior tests = **Osprey** (`src/osprey/tests/`); Swift (`src/swift/Tests/`) = protocol, renderer, region store, adapters, signing, launch only. 1 impl per behavior
- 🎯 Long E2E use-case tests: many user interactions, each caked in spec-derived assertions; keep benign controls. Unit tests = isolation only
- 🔴 Failing regression test before fix; pin compiler defects w/ failing tests. ❌ weaken, skip, narrow or delete tests, assertions, coverage or timeouts
- 📊 Coverage = `osprey test src/osprey/tests --coverage` (Osprey #291; fn-value calls miss line 1 until #296)
- 🧾 Report actual verification only: compile + offscreen render ≠ device interaction or detection efficacy
