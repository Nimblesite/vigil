# Mandatory release checklist [DELIVERY-RELEASE-CHECKLIST]

Track the complete [plan](plan.md), [specification](specification.md) and
[readiness evidence](release-readiness.md). A checked implementation step proves
the scope stated beside it; final release acceptance remains a separate gate.

## Analyzer and repository gates [DELIVERY-RELEASE-CHECKLIST-ANALYSIS]

- [x] Reject analyzer warnings while retaining diagnostics, all three analysis
  entries, compiler-error failures and subsequent model/SDK drift checks
  [DELIVERY-ANALYSIS-WARNINGS]. Seven diagnostic permutations pass after four
  causal failures; shared-fixture replay preserves the original failures and
  benign controls. Upstream support is requested in Osprey #328.
- [x] Select an explicit simulator with genuine runtime storage, preserve an
  explicit healthy request, refuse broken shared runtimes and retain boot/wait
  behavior [UI-HOST-SIMULATOR-MEMORY]. Five permutations and the real default
  71-case native run pass; no shared simulator was repaired or restarted.
- [x] Reject missing/incomplete iOS coverage reports and require the unchanged
  100% checker in CI [UI-TESTING-NATIVE-COVERAGE]. Four controls pass after two
  false-green failures; the real gate now correctly fails at 1,061/1,569 lines.
- [x] Verify frozen candidates `758cb181` and `44e9090f` with strict warning-free src/osprey/test/hunt
  analysis (1,379/2,127/1,380 statements), matching model/SDK checks and unchanged
  inputs. Runtime and package acceptance remain in the gates below.
- [x] Verify diagram-to-Osprey generation and the reverse drift check on a frozen
  copy: both commands pass with no changed inputs [SECURITY-EVIDENCE]. Correct
  the obsolete specification claim that the local emitter is still missing.
- [x] Migrate the installer/manifests to the three release SDK packages
- [x] Build from published **Osprey v0.36.0** + published **`@osprey/native` e1.r2** ([DELIVERY-RELEASE-TOOLCHAIN])
  [UI-PACKAGE-PIN]. Archive, package, and combined tree digests verified;
  `make _toolchain-check` 8/8, `make _check` 0 warnings in ~15s (1,798/2,635/1,799 stmts),
  `make _callback-coverage-check` 5/5 GC+ARC, 15 NVD cases, 16 C + 16 Swift envelopes,
  and 237/237 GC/ARC tests pass. Temporary SHA-256 fallback for `@osprey/graphics` &
  `@osprey/json` remains until registry promotion.
- [x] Reverify real-application analysis/compilation cost on Osprey v0.36.0
  [DELIVERY-ANALYSIS-COST]: full `make _check` runs in ~15s (down from 1,112s on v0.29.0)
  with `--warnings-as-errors` enabled and zero warnings across app, tests, and hunt.
- [x] Pin offline Python typeshed provenance and enforce Ruff + Basilisk diagnostics
  as errors in `make _python-check` and CI [DELIVERY-ANALYSIS-PYTHON]. Ruff,
  `basilisk check`, and `basilisk analyze` all pass with zero issues.
- [x] Consolidate the confirmed tooling copies and require whole-tree
  `make _dedup-check` at the unchanged zero threshold [DELIVERY-TOOLS-SHARED].
  Deslop's supported Python/JavaScript scan falls from 34 counted clone lines to
  zero without exclusions. Differential checks preserve thirty compiler-selection
  permutations, four prepared file sets, ten native fixture sets, the Xcode
  specification, arguments, cleanup and original timeouts; both cleanup controls
  and fifteen real Osprey accuracy cases pass under GC/ARC.
- [ ] Complete Osprey and Swift duplicate review. Deslop v0.40.1 now
  scans Osprey and counts 3,462 duplicate lines in the latest 226-case source.
  The whole-tree gate still requires zero counted lines.
- [x] Reconcile the obsolete refresh-helper stash [UI-REGIONS]. Its only intent,
  shared region construction, is implemented by installed `Keyed::region` and
  compiler `signalRefreshKeyed`; the removed in-repository framework and failing
  `Frames::refresh` alternative are not restored. Current region/test/SDK hashes
  match the passing 206-case snapshot; navigation, unknown-control and splitter
  workflows retain dependency assertions. The obsolete stash is removed after review.

## Behavior and coverage [DELIVERY-RELEASE-CHECKLIST-VERIFICATION]

- [x] Preserve the six-assertion stale/failed snapshot regression and refuse
  current installed KEV matches from those snapshots
  [SECURITY-ADVISORIES-KEV-IDENTITY]. Original controls pass GC/ARC and the
  frozen 206-case run; authenticated current/partial positive controls remain.
- [x] Implement warning-panel **Expand or Fix With AI**, exact minimized preview,
  Codex/Claude Code draft requests, missing-handler recovery and unchanged-warning
  controls [AGENT-HANDOFF]. Both Osprey workflows pass in the 206-case run;
  six native URL/cancellation controls pass again on 31 October. Actual client
  authenticity and draft delivery remain separate unchecked acceptance below.
- [ ] Run complete GC/ARC workflows against the accepted compiler/runtime pair,
  retaining every assertion, benign control, stale/error permutation and timeout.
- [x] Run all 206 ordinary cases under diagnostics `758cb181` and `44e9090f`, GC and ARC: all four runs
  pass without skips and frozen inputs remain unchanged. Actual linker receipts
  resolve to the owned GC/ARC archives and match their frozen SHA-256 values;
  final package acceptance and the expanded 214-case source
  entry remain separate gates.
- [x] Complete both candidate instrumented 206-case runs with unchanged inputs:
  all cases pass without skips; both strict coverage gates correctly fail at
  2,562/2,687 application lines. This predates the GitHub adapter.
- [x] Verify the 215-case release-SDK snapshot against published v0.29.0.
  All cases pass without skips. The strict gate fails at 2,734/2,890
  application lines. This predates the KEV refactor and two transport tests.
- [x] Verify the six affected KEV cases and both new GitHub transport cases
  on published v0.29.0 in ARC.
- [x] Verify the 217-case release-SDK snapshot on published v0.29.0.
  All cases pass without skips. The strict gate fails at 2,744/2,890
  application lines. This predates the pagination replay case.
- [x] Verify the 218-case release-SDK snapshot including pagination replay.
  All cases pass without skips. The strict gate fails at 2,746/2,890 lines.
  The same snapshot also passes in ARC with zero skips and unchanged inputs.
- [x] Verify the 99/100-record GitHub page boundary in ARC. A full page
  without continuation preserves leads and leaves the source check incomplete.
- [x] Recover the completed 219-case release-SDK coverage run. All cases pass
  without skips or changed inputs; the strict gate fails at 2,747/2,890 lines.
- [x] Verify four GitHub accuracy workflows in ARC, including inclusive and
  exclusive ranges, eight/nine-clause budgets and uncertain repository identity.
- [x] Implement OpenSSL independent discovery with affected/fixed-version and
  ambiguous-revision controls [SECURITY-PACKAGES-SOURCES-NVD-OPENSSL]. The
  workflow fails 18 assertions before the mapping and passes unchanged in ARC.
  Installed-build verification and final artifact acceptance remain open.
- [x] Run the expanded 226-case suite on published v0.29.0 in GC coverage and
  ordinary ARC. Every case passes without skips or changed inputs. The valid
  relative-root strict gate fails at 2,773/2,909 lines. Mixed-root measurements
  are rejected under Osprey #381.
- [x] Pass strict src/osprey/test/hunt analysis at 1,697/2,507/1,698 statements after
  correcting the KEV helper's documentation placement. Models match the diagram.
- [x] Verify the five-assertion CVE warning-row and advisory-link regression
  after its production fix [SECURITY-CHECK-PROVENANCE]. It passes unchanged
  in ARC; all 223 full-suite cases now pass in both GC coverage and ordinary ARC.
- [x] Run the unchanged NVD accuracy gate on published v0.29.0. All 15
  cases pass in GC, including unknown applicability and navigation guards.
- [x] Run the five native dispatch scenarios against the published v0.29.0
  ARC archive built with its release SDK. All 13 C envelopes and all 13
  Swift-owned envelopes pass their Osprey assertions.
- [x] Reproduce stale/changed package receipts accepting NVD matches: all three
  workflows fail 43 assertions with storage acknowledgments, then pass unchanged
  in ARC [SECURITY-PACKAGES-SOURCES-NVD-FRESHNESS]. All 226 GC/ARC cases pass.
- [x] Recheck the actual-worktree v0.29.0 archive through 16 C and 16 Swift
  envelopes, five unchanged Osprey assertion groups each. The valid package
  fixture now supplies request/observation clocks; three additional cases prove
  missing requests, changed observations and expired receipts stay rejected.
- [ ] Reach 100% application and native coverage without exclusions or fabricated
  hits; passing test counts do not satisfy this gate.
- [ ] Pass complete `make ci`, including ordinary/instrumented native runs,
  `_toolchain-check` (C links on all Apple targets), `_callback-coverage-check`,
  `_nvd-accuracy-check`, `_http-stream-check`, `_bounded-read-check`,
  `_native-dispatch-check`, `_native-owned-dispatch-check`, website,
  iOS build and simulator gates.
- [ ] Pass all 75 external native interaction cases at the existing timeout and
  complete actual device, cancellation, memory/allocation and performance soak.
- [ ] Verify warning AI recipient authenticity and received draft contents in
  installed clients without bypassing the existing automatic-review refusal.

## Product restoration [DELIVERY-RELEASE-CHECKLIST-FEATURES]

- [ ] Complete trusted independent discovery, authenticated identities, exact
  version/build applicability, provenance, freshness and failure recovery before
  restoring Apps, Packages or Advisories [SECURITY-PACKAGES-SOURCES].
- [x] [SECURITY-PACKAGES-SOURCES-GITHUB] Add real-control Yarn regression,
  approval and unmapped-formula controls. The unchanged primary case fails eight
  causal assertions and approval protection passes; no production fix preceded
  that failure. Static public GitHub/Homebrew source-profile probes pass.
- [x] Verify the corrected pre-fix run: eight primary missing-request failures,
  both approval/unmapped controls passing, no skips or changed primary assertions.
- [ ] Accept the draft independent GitHub adapter: bounded requests, provenance,
  pagination, matching, failure recovery and withdrawals. Development type checks
  pass; six GC workflows now pass with three nominal caller signatures after
  the original code-generation failure. Strict analysis, adversarial controls and full
  214-case acceptance remain required; Packages stays hidden.
- [x] Verify the three-signature workaround for Osprey #329:
  six identical GC workflows pass with no skips; no function body/assertion changes.
- [x] Add actual-workflow malformed/future withdrawal and unsupported-range
  regression inputs before fixing those review defects. Development type checking
  passes at 2,222 statements; execution and strict warning analysis remain open.
- [x] Reject malformed withdrawal dates and unsupported clauses throughout a
  numeric range expression. Two isolated production-parser controls fail six
  assertions before the fix and pass unchanged afterward. This necessary compiler
  isolation does not replace the pending full workflow/future-date acceptance.
- [x] Confirm the actual eight-case ARC regression: six controls pass, two
  accuracy cases fail 24 assertions, including future withdrawals. Reject source
  publication/revision/review/withdrawal times after completion before applying
  a page; four isolated controls pass GC and ARC without skips. The unchanged
  eight-case workflow rerun and final-source strict analysis remain required.
- [ ] Complete the specified warning checks, process identity/ancestry/helper
  context and benign/error controls before restoring Processes, Files, Network
  or Permissions. Inventory alone never satisfies restoration.
- [ ] Reverify retained warnings, unknown/partial/stale states, actionable recovery
  and checks-performed disclosure through the final native artifact.
- [ ] Complete the approved optional assistant's tenant, model, catalog trust,
  sign-in and data-lifecycle acceptance without real unapproved disclosures.

## Distribution and public delivery [DELIVERY-RELEASE-CHECKLIST-DISTRIBUTION]

- [x] Pass the unchanged exported-input lifetime preflight with frozen compiler
  `758cb181` and Mac ARC runtime `c1064e0a`: copied, retained and identity controls
  report safe and source inputs remain unchanged [UI-BOUNDARY]. This focused
  result does not accept the complete runtime package or whole-app ownership.
- [x] Pass 13 actual Mac C ABI envelopes through five Osprey assertion groups
  on frozen `758cb181`/`c1064e0a` and fresh archive `7cec38de`, with unchanged
  inputs [UI-EFFECTS-NATIVE-DISPATCH]. A later v0.29.0 run also passes 13 Swift-owned envelopes;
  this does not accept the complete runtime bundle or final changed-source app.
- [ ] Accept the final Osprey compiler and full registry package set (`@osprey/native`,
  `@osprey/graphics`, `@osprey/json`). Published v0.36.0 passes 8/8 `_toolchain-check`
  (CLI GC/ARC and macOS/iOS/iOS-sim ARC links + `_gc`/`_arc`/`_ownership` archive audit;
  `--memory=none` removed in v0.36.0). Switch `@osprey/graphics` & `@osprey/json` from
  the pinned archive fallback once promoted on `packages-api.ospreylang.dev`.
- [ ] Build and verify final Mac/iOS artifacts, entitlements and ownership/ABI
  behavior with unchanged source inputs.
- [ ] Complete authorized production signing, notarization/stapling,
  clean-machine install/update/rollback and recovery verification.
- [ ] Publish the field guides at a working public origin and verify every native
  documentation link, keyboard path and VoiceOver flow.
- [ ] Replace the quarantined film with verified current-UI footage and captions;
  preserve blog header/grid image consistency and responsive shared prose.
- [ ] Complete independent security assessment, support/incident operations and
  the performance and reliability acceptance needed for 100,000 users.
