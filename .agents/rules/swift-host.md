---
trigger: glob
description: "Swift native backend and Apple platform bindings"
globs: "src/swift/Sources/**, src/swift/Package.swift"
paths:
  - "src/swift/Sources/**"
  - "src/swift/Package.swift"
---

# Swift host 🖥️

- 🪟 `src/swift/Sources/OspreyNative/` = generic SwiftUI/AppKit/UIKit host (runtime, decode, region store, render, mechanical capabilities). ❌ Vigil terms, view models, state, workflows, policy, app screens; ❌ Flutter/webview (Android = separate host)
- 📦 `src/swift/Sources/VigilApp/` = entry point + bundled resources only
- 🔌 File/storage/command/network/signing/process access = explicit mechanical capabilities; bound + cancel all I/O; ❌ shell commands
- 🔒 FFI = memory-safety boundary → prove ownership, cancellation, lifetime. ❌ force-unwrap; ❌ Swift workarounds for compiler blockers (pin w/ failing test)
- 📏 Files < 500 LOC, fns < 20 LOC
