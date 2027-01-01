# AGENTS.md 🛡️

**Vigil** = native macOS/iOS security app in **Osprey** + `@osprey/native` + thin mechanical Swift host. Osprey + packages = external deps only.

## 🐦 Osprey
- 🛠️ Toolchain: the published Osprey release pinned in `scripts/osprey-toolchain.sh`, auto-installed to `target/osprey` (compiler, runtimes, `@osprey` packages) + LLVM/clang (+ full Xcode for iOS). ❌ Osprey checkouts; `OSPREY_CC=/usr/bin/clang` if Homebrew LLVM fails
- 📖 [docs](https://www.ospreylang.dev/docs/) · [install](https://www.ospreylang.dev/docs/installation/) · [spec](https://www.ospreylang.dev/spec/) · [functions](https://www.ospreylang.dev/docs/functions/) · [effects](https://www.ospreylang.dev/docs/effects/) · [mobile](https://www.ospreylang.dev/docs/mobile-apps/) · [status](https://www.ospreylang.dev/status/) · [releases](https://www.ospreylang.dev/docs/releases/) · ❌ invent syntax

## 🏗️ Architecture & Build
- 🧠 `src/osprey/src/` = ALL logic, models, state, workflows, parsing, policy, networking, UI; `src/osprey/tests/` = domain/workflow tests. ❌ app logic in Swift
- 🪟 `@osprey/native` = from the pinned release (`make _check` verifies digests); ❌ edit or vendor it. `src/swift/Sources/OspreyNative/` = generic SwiftUI/AppKit/UIKit host only; `src/swift/Sources/VigilApp/` = entry + resources only
- ⚡ State = 1 Osprey store (`Signal<Slice>.read ()` + `signalRefreshKeyed`), mutated via `update` only. ❌ Swift or component-local app state
- 🗺️ Models = [typeDiagram](https://typediagram.dev/docs/) (`docs/models.td` → `make _models`). ❌ hand-written models
- 🎯 `Makefile` first: `make run`, `make test`, `make ci`. Zero analyzer warnings; ❌ weaken/skip gates, assertions, coverage or timeouts

## 🔒 Security & AI
- 1️⃣ Memory safety + security first; Osprey never panics/aborts/exits (`Result` or handled effects). FFI, imports, AI output = hostile
- 🔎 Surface unknown/partial/failed/stale evidence; hidden files/bg procs/no sandbox ≠ spyware. Verify signing before metadata; revalidate before actions; bound/cancel all I/O; ❌ shell commands
- 🔐 Offline + private by default; exports/outbound require explicit approval; ❌ publish creds, local reports, device IDs or artifacts
- 🤖 `NIMBLESITE.ai` = optional, off by default, user-selected models, ephemeral creds ([contract](docs/ai-agent.md)); app works without AI

## 📐 Scoped rules
- `.agents/rules/*.md` (`osprey-code`, `swift-host`, `testing`, `models`, `ci`, `docs-website`) — read matching `paths` before editing. `.claude/rules` → `.agents/rules` (`-c core.symlinks=true` on 🪟)
- 🏷️ Cross-ref hierarchical non-numeric spec IDs across specs/plans/code/tests ([spec](docs/specification.md), [plan](docs/plan.md), [UI](docs/ui-framework.md))

## 🤝 Workflow
- 🐛 Duplication + dead code = bug → [deslop](https://deslop.live/docs/for-ai/) (`find-similar` before, `top-offenders` after). 📏 Files < 500 LOC, fns < 20 LOC; grep + check size before reading
- 🧹 Delete temp files + clean disk routinely; minimize deps; ❌ build artifacts in git
- 🚫 ❌ subagents; ❌ ask questions (decide, act, log assumptions); reply ≤ 2 sentences + 1 key emoji
- 🙅 1 branch, 1 worktree; no git ops unless requested; ❌ linked worktrees, git hooks, co-author. 🤖 Legwork → pi (`zai/glm-5.4` or `kimi-coding/k3.1-pro` ONLY)
