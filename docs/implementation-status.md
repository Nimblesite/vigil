# Implementation status — 5 December 2026

Latest completed verification [SECURITY-APPS-VULNERABILITIES-DELIVERY] [DELIVERY-RELEASE-TOOLCHAIN]:
upgraded to published **Osprey v0.36.0** + published **`@osprey/native` e1.r2** (`packages-api.ospreylang.dev`),
with SHA-256-pinned archive fallback for `@osprey/graphics` and `@osprey/json` until registry promotion.
**237/237** workflows pass in both GC coverage and ARC; strict `make _check` passes warning-free in ~15s
(1,798 app / 2,635 test / 1,799 hunt statements + toolchain digest + model drift).
All 15 NVD accuracy controls, `make _toolchain-check` (8/8), `make _python-check` (`ruff` + `basilisk`, 0 issues),
`make _callback-coverage-check` (5/5 GC+ARC, Osprey #296 fixed), `make _analyzer-gate-check`,
`make _native-coverage-gate-check` (4/4), `make _bounded-read-check`, `make _http-stream-check` (6/6),
12 website pages (0 npm vulnerabilities), macOS build + 16/16 C & 16/16 Swift-owned dispatch envelopes,
iOS build, 73/73 macOS Swift tests, and 71/71 iOS Simulator tests pass.
Application coverage is **3,056/3,184 (95.98%)**, macOS Swift coverage is **1,273/1,788 (71.2%)**,
and iOS Swift coverage is **1,065/1,573 (67.7%)**, so the unchanged 100% coverage gates and whole-tree
`make _dedup-check` remain red. **No production release has been accepted.**

## Current acceptance [DELIVERY-RELEASE-READINESS]

[SECURITY-COVERAGE-HONESTY]: the unlisted-app badge incorrectly used caution styling. Four causal presentation assertions failed; neutral information styling and an explicit Vigil coverage-limitation explanation now pass the unchanged workflow, preserving signature checks and genuine CVE warnings for built-in and third-party apps. The unchanged regression and all 235 ARC workflows pass; strict analysis, SDK/model checks, twelve website pages and the development Mac rebuild pass. Native visual verification remains open; the duplication gate still fails.

**Not accepted for production distribution.** The retry-guidance regression failed three assertions and now passes in isolation, the direct 234-case ARC run and the standard 234-case rerun. The earlier runner failure without test results remains unexplained. Strict src/osprey/test/hunt analysis, SDK/model checks, all 12 website pages and the rebuilt Mac pass; live verification of the new guidance is running. The current 234-case instrumented run measured 95.20% application coverage; the unchanged 100% gate fails. Packages remains hidden pending multi-source, installed-build and UI acceptance. [Release readiness](release-readiness.md) records verification and remaining gates.

| Area | Verified | Still required |
| --- | --- | --- |
| Delivered checks [SECURITY-COVERAGE-HONESTY] | Apps exposes approval-controlled authenticated NVD checks, alongside Startup, macOS settings and selected-file hash comparisons. Production navigation, retained-warning guards and publisher/source-failure inspection have passing workflows. | Packages, Advisories, Processes, Files, Network and Permissions remain hidden. Live retry-guidance verification, live-source and release acceptance remain open. |
| Application tests and coverage [UI-TESTING] | Published v0.36.0 + `@osprey/native` e1.r2 passed **237/237** GC coverage and **237/237** ARC workflows (`make _callback-coverage-check` 5/5 GC+ARC). Application coverage is **3,056/3,184 (95.98%)**. | Cover the 128 remaining measured lines under the unchanged 100% gate. |
| Stored findings [SECURITY-EVIDENCE-STORED-FINDINGS-RECOVERY] | Earlier corruption/limit/read-recovery cases pass GC/ARC and isolated Mac controls. Six completed-scan overwrite assertions failed causally; the shared typed write guard passes both unchanged cases under GC/ARC. | Full 206-case and combined twenty-case GC/ARC replays pass; final artifact interaction/ABI acceptance remains. |
| File presence and baselines [SECURITY-EVIDENCE-STORED-RECOVERY] [SECURITY-EVIDENCE-STORED-BASELINES] | Corrupt baselines failed eleven assertions; whole-array validation passes GC/ARC. Malformed presence replies failed 27 assertions; all three unchanged strict-presence workflows pass GC/ARC, with genuine boolean controls retained. | Final artifact interaction/ABI acceptance; the full 206-case run already includes final plain-language error wording. |
| Optional AI privacy [AGENT-PRIVACY-QUESTION-CONTEXT] [AGENT-PRIVACY-CATALOG-FAILURE] | Question changes failed eight assertions; cancellation and old-answer clearing pass both GC/ARC cases. Failed catalog replacements failed eight assertions; preserving the active request and Cancel control passes both unchanged GC/ARC cases. | Combined 20-case storage/assistant acceptance passes under both GC and ARC with identical frozen inputs; final artifact acceptance remains open. No real model requests or credentials were used. |
| Analysis/models [DELIVERY-ANALYSIS-WARNINGS] | Published v0.36.0 strict analysis (`--warnings-as-errors`) passes `src/osprey`, `src/osprey/tests`, `src/osprey/hunt` (1,798/2,635/1,799 statements) in ~15s with zero warnings; models and toolchain digests verify. | Keep zero-warning analysis green across future changes. |
| Python analysis [DELIVERY-ANALYSIS-PYTHON] | Final Ruff, Basilisk check and Basilisk analyze pass after an explicit fail-closed default and direct imports resolved four diagnostics. No suppression or gate reduction was used. | Preserve these checks on final tooling inputs; historical diagnostic reports are not current failures. |
| Tooling duplication [DELIVERY-TOOLS-SHARED] | The current whole-tree Deslop v0.40.1 scan includes Osprey and reports 3,462/15,608 duplicate lines (22.18%). The unchanged zero threshold fails and stops `make ci`. | Remove duplication without weakening the threshold or assertions. Historical zero-clone reports covered only Python/JavaScript and do not establish current whole-tree acceptance. |
| Mac artifact | The actual-worktree v0.29.0 Mac bundle builds, passes the host-input lifetime preflight and verifies its development signature. The relaunched UI completes local checks, retains warnings, exposes check/source/time evidence and hides unfinished screens. All 16 C and all 16 Swift dispatch envelopes pass five Osprey assertion groups each with unchanged src/osprey/SDK/fixture inputs. | Production signing/notarization, final interaction, recipient draft receipt and soak acceptance remain open. Development signing is not production distribution approval. |
| Concrete scanner proof [SECURITY-MACHINE-CVE-TOOLS] | Published OSV-Scanner executed against installed npm metadata with local database matching; reported names/versions were reread and a current primary advisory checked. Private device reports stay outside this repository. | [Osprey integration and native warning acceptance](cve-tools.md) remain open; this external scan does not restore a screen. |
| SDK installation [UI-PACKAGE-PIN] | Native, Graphics and JSON are pinned to the v0.29.0 commit; all 31 source/manifest/license files were verified against its Git blobs. Four CLI workflows, 15 NVD consumers, strict analysis, actual-worktree 226 GC/ARC cases and the Mac development build pass. Ruff/Basilisk gates pass. | All 16 actual C and all 16 Swift dispatch envelopes pass five Osprey assertion groups each, including three new invalid-receipt controls. Final device/signing/soak gates remain open. |
| Toolchain [DELIVERY-RELEASE-TOOLCHAIN] | Published v0.36.0 Darwin archive + published `@osprey/native` e1.r2 verified by SHA-256 and combined tree digest; `make _toolchain-check` passes **8/8** (Osprey #378 resolved; `--memory=none` removed in v0.36.0). Mac and unsigned iOS bundles build cleanly. | Switch `@osprey/graphics` & `@osprey/json` from pinned archive fallback once promoted on `packages-api.ospreylang.dev`; complete device, signing, and soak gates. |
| Native tests [UI-HOST-FOREGROUND] [UI-HOST-AUTHORIZATION] | Current 73/73 Mac cases pass, zero skips, unchanged inputs; strict coverage fails at 1,272/1,784. Eight canonical header tests failed fourteen causal assertions, then pass unchanged on Mac and within the simulator run. Earlier 65 Mac/63 simulator/67 external passes predate the transport change. | The explicit healthy simulator passes all 71 cases, zero skips, unchanged inputs; strict coverage is 1,061/1,569. The ambiguous default previously selected missing runtime storage. Explicit verified selection now passes five unchanged controls and the real default 71-case run. Two false-green coverage failures now pass four unchanged gate controls; strict iOS coverage is mandatory in CI and correctly fails at 1,061/1,569. The 75-case external UI gate and refreshed artifact remain required. No timeout, assertion or authorization was bypassed. |
| Local AI handoff [AGENT-HANDOFF] | Warning preview, minimized context, both client requests, failure guidance and unchanged-warning workflows pass. Actual Mac preview/buttons were inspected. | Client authenticity and received-draft contents remain unverified; automatic review denied Codex/Terminal access. No real device context was sent. |
| Website [WEBSITE-DELIVERY] | Twelve pages pass structural checks. Obsolete film, navigation and media output are quarantined. Actual desktop and 375-pixel mobile navigation are verified; owned preview/output were cleaned. | Current-UI replacement film, keyboard/VoiceOver acceptance, public documentation origin and working native info links. The existing destinations return public HTTP 404; local edits do not publish them. |
| Distribution/operations [DELIVERY-OWNERSHIP] | Development packaging and scoped test receipts only. | Production signing, notarization, installation/update/rollback, independent security assessment, performance/device/soak and complete CI at 100% coverage remain open. |

Publisher authentication [SECURITY-APPS-VULNERABILITIES-IDENTITY] binds verified signer, signing/bundle IDs and version before NVD. Three approval/authentication workflows, four browser pins, Apple products and artifact-reviewed Tailscale/VS Code controls pass focused GC/ARC checks; `/System/` alone never establishes identity. Unreviewed bindings remain unverified outcomes in the restored Apps route; final source/build acceptance remains open.

KEV correlation [SECURITY-ADVISORIES-KEV-IDENTITY] retains authenticated positive discoveries through partial results while refusing stale/failed sources as current matches. Identity/clearance and the six-assertion stale-snapshot regression pass GC/ARC. Windows-only applicability and source/identity controls have frozen-suite proof; independent trusted discovery and exact downstream-build acceptance remain unfinished.

Native migration [UI-EVENTS-NATIVE-MIGRATION] supplies eleven handlers; unsupported board/lasso/frame/scene inputs refuse visibly and preserve state/warnings. Both focused cases pass GC/ARC. [The migration report](compiler-native-api.md) records the causal route failure and compiler #326 workaround. Command-field validation [UI-EFFECTS-REQUEST-VALIDATION] pins six causal pre-execution failures and retains valid-execution controls in the native suites; neither proof establishes whole-product acceptance.

## Delivered checks [SECURITY-COVERAGE-HONESTY]

Navigation delivers **Apps, Startup and macOS settings**. Apps requires per-run
approval, checks signatures locally and matches authenticated reviewed products
against NVD; each result exposes its check evidence and incomplete outcomes.
Startup checks guarded launch-definition receipts; settings check reported SIP,
sealed-volume and Gatekeeper states. Packages, Advisories, Processes, Files,
Network and Permissions remain hidden pending their implementation and acceptance.

Four NVD identities were added after checking the
[CPE dictionary](https://nvd.nist.gov/products/cpe) on 28 October 2026: Zed,
iTerm2, Thunderbird and Telegram Desktop. Slack, OBS, Android Studio, DB
Browser for SQLite, TestFlight and ChatGPT have no NVD product entry and stay
"no reviewed NVD identity". `brew vulns --json` on Homebrew 7.0.11 returned
real OSV findings on the development Mac.

Historical verification before the publisher/KEV corrections (`b828868a`) had
warning-free analysis and 146 passes plus three publisher-stage failures out of
149 workflows. It predates the authentication repairs above and does not certify
the current source. Coverage, native tests and full CI were not run for that change.
The Osprey #323 interpolation
workaround in `src/osprey/src/exploited.ospml` binds lambda-bearing values first.

## Delivery boundary [SECURITY-COVERAGE-HONESTY]

Native launch regression [UI-EFFECTS-NATIVE-DISPATCH]: the rebuilt Mac app and
synthetic partial-result ABI case crashed in collection comparison. The complete
control passed. Adding only the nominal Section signature now passes both native
controls and their unchanged Osprey assertions. The rebuilt Mac completes a real
scan; settings check/output/source/time/database disclosure is verified. Its
warnings remain visible and unfinished screens remain hidden. The whole-workflow
run before this annotation passed 118/142; failures remain unskipped, and fresh
whole-suite acceptance is pending. See [the compiler report](compiler-native-dispatch.md)
for the integration repro and smaller passing reduction. Osprey #320
was filed through the authorized CLI after the connector rejected creation with
HTTP 403; OspreyClaude1 was also contacted through TMC.

Legacy receipt-fixture follow-up [SECURITY-COLLECTORS-RECEIPTS]: three broad-run
failures supplied omitted or unrequested directory rows. Correlation fixtures now
provide an explicit absence receipt for every captured root. Denial fixtures
account for all requested roots/kegs and assert the actual denied formula path;
ordering, cancellation, failed state and exact-cause assertions remain. All four
focused correlation/operational-failure workflows pass, including the current
226-case GC/ARC suite. Full CI and final native acceptance remain incomplete.

Result ownership [UI-EFFECTS-RECEIPT-OWNERSHIP]: a controlled cancelled native
operation overwrote fresh evidence and returned success; both assertions failed.
Capabilities now receive stable input snapshots and stage output until their
live successful completion. Cancelled, superseded and failed writes are discarded.
All 40 Mac backend tests pass, including reused-ticket and successful-input
controls. All 38 simulator backend tests also pass; fresh integrated acceptance is pending. This does not
resolve the separate upstream retained-string ownership/soak gate.

Startup follow-up [SECURITY-COLLECTORS-RECEIPTS]: two failing workflow regressions
confirmed malformed/omitted directory and plist replies became `available:0`.
Startup is quarantined. Generated scan metadata now captures the actual typed
request and guards its exact response paths and shapes. The quarantined Mac
bundle builds; full restoration remains unverified. Native access-denial/absence
classification also failed before its fix and now passes all 36 Mac and 34
simulator backend tests. A separate historical-warning regression confirms failed refresh loses Overview
warnings and invents removals. Its fix retains unresolved findings as explicitly
historical and counts removals only from complete scopes. All four focused
refresh/clipping/delivery workflows now pass, including the previously failing
warning-preservation and removal-count assertions. Full-suite acceptance remains
pending.
Directory clipping now has explicit native metadata and an Osprey partial-result
path: its originally failing workflow now passes while preserving the observed
warning; all 37 backend and 35 simulator tests passed before the ownership change. Shared successful-read fixtures now include the native adapter's
actual empty `error` field; operational-error rows remain failures, not data.

The latest native coverage run passes all 40 tests but fails the unchanged 100%
gate at 1,149/1,654 measured lines. macOS-only coverage also has no executable
rows for the iOS-only document adapter; device/simulator coverage still requires
proof. Do not interpret passing case counts as complete coverage.

Vigil is an unfinished read-only investigation build. It cannot establish that
a device or package is safe. **Processes, Files, Network and
Permissions, Packages and Advisories remain hidden.** Apps, Startup and macOS
settings are exposed with recorded scope and operational failures; Apps requires approval before vulnerability queries.
Restoring navigation does not finish a detector.
[The plan](plan.md) and [release readiness](release-readiness.md) define the
remaining implementation and acceptance gates.

| Area | Implemented | Missing / delivery policy |
| --- | --- | --- |
| Overview | Aggregates findings; describes delivered macOS setting checks | No safety verdict or assurance from zero findings |
| Apps | Signature inspection, reviewed publisher authentication and typed NVD applicability with source receipts | Route restored; unverified identities and failed checks stay explicit. Full CPE/source/device acceptance remains open |
| Startup | Launch plists and hidden-path rule; typed bulk-request capture/validation | Delivered. Malformed or missing receipts stay partial, never empty |
| macOS settings | SIP, sealed-volume and Gatekeeper observations; disabled-state rule | Unknown output stays unknown; no active Vigil protection or forensic OS verification |
| Packages | Receipt parsing, approved Homebrew/OSV adapter, curl vendor-feed discovery and source-receipt guard | Hidden. Independent trusted sources and downstream build applicability unfinished |
| Processes | PID/start-time observations and running-app metadata | No validated malicious-behavior detector; hidden |
| Files | Immediate hidden-entry metadata for a selected folder | No content/malware assessment; hidden |
| Network | One-time numeric socket observations | No traffic threat detector or blocking; hidden |
| Permissions | Internal manual guidance | Other-app grants/use unobserved; hidden |
| Advisories | Bounded KEV download/import/parsing, matched with authenticated app and reviewed package NVD configuration checks [SECURITY-ADVISORIES-KEV] | Hidden pending authenticated correlation, package applicability and workflow acceptance |
| Review / history | Persistent finding decisions and bounded saved observations | Decisions do not remediate threats; historical evidence is stale/unverified |
| Integrity | Selected-file SHA-256 comparisons and captured comparison evidence | Untrusted baseline origin; equal hashes do not establish safety |
| iPhone | Imported Mac observation review | No iPhone device scan; unavailable inventories hidden, historical warnings retained |
| Optional assistant | Off by default; approved typed questions and ephemeral credentials | Live authenticated deployment unverified; explanations are unverified, with no device tools |
| Design library | Explicit studio-only synthetic examples | No detection-efficacy evidence |

## Osprey v0.29.0 [DELIVERY-RELEASE-TOOLCHAIN]

`scripts/osprey-toolchain.sh` installs the published v0.29.0 Darwin archive
(SHA-256 `0d2a58c0…aff1`) into `target/osprey` and verifies its extracted tree,
including the Native, Graphics and JSON packages it ships. The v0.28.0 tag never
published an asset, so the local build of it is retired. On the release binary,
app (1,739), tests (2,574) and hunt (1,740 statements) check clean.

## Completed vendor-adapter snapshot [SECURITY-VERIFICATION]

This table predates the concurrent NVD additions. Current acceptance is blocked
by the accuracy gate below; these results must not be called current CI success.

| Check | Latest completed evidence | Remaining work |
| --- | --- | --- |
| Osprey workflows | **113/113 pass**, zero failures/skips, in ordinary and coverage runs | Reverify the changed NVD worktree; production acceptance remains open |
| Application coverage | **1,721/1,830 lines (94.04%)** | Strict 100% gate fails; no exclusions or assertion reductions |
| Canonical analysis | App 926, tests 1,297, hunt 927 statements; no warnings; package/model drift match | Verified before the concurrent NVD additions |
| Mac backend | 27 tests pass; 1,048/1,583 measured lines (66.20%) | Strict 100% gate fails; complete native coverage and interaction acceptance |
| Simulator backend | Final source: 25/25 pass; two preceding fresh runs also passed | Earlier offscreen-layout failure is not reproduced; its root cause is unproven. Physical-device and interactive acceptance remain open |
| Website | All 12 pages pass links, fragments, headings, guides and existing CSS budget | Public guide publication, keyboard/VoiceOver, reduced-motion and complete video/device acceptance remain open |

The v0.23.0 instrumentation measures more application lines than v0.22.0.
Historical percentages have a different denominator and are not current results.
A build, offscreen render, subset or successful local navigation does not prove
all workflows, detection efficacy, bounded memory or production readiness.

The implemented-scope overview regression failed six assertions before the fix.
The first full 105-case run caught a removed zero-match safety qualifier; that
qualifier was restored with its original assertion unchanged. The expanded 109 workflows
now pass in ordinary and coverage runs. Coverage remains a release blocker. The rebuilt app
was restarted and its overview/check disclosure inspected through native
interaction: implemented checks are described, hidden areas remain absent and
recorded warnings remain visible. Public guides follow the same presentation rule.

## Verified security guards [SECURITY-COLLECTORS-COMPLETIONS]

Running-receipt follow-up [SECURITY-COLLECTORS-IDENTITY-RUNNING]: failing workflow
tests confirmed lost transport errors and invented background/frontmost state
from malformed or duplicate records. A typed decoder and partial-state recovery
are implemented. All three new cases and the complete pipeline pass together
(11/11). One legacy expectation of available coverage after an NSWorkspace error
now requires partial coverage and exact cause/retry text; other assertions remain.
The latest integrated run passed 136/138 workflows; its two failing bulk-receipt
regressions prompted Startup quarantine. Typed receipt validation is implemented;
the four focused refresh/clipping/delivery cases now pass; bulk fault and full
restoration acceptance remain pending.
App/test/hunt analysis and model/package checks pass. Processes remains hidden;
the 132-case baseline above predates this correction.

Failing-before/passing-after Osprey regressions are retained for these behaviors:

- Only exact recognized enabled output may establish `disabled=false`.
  Unknown protection output stays unassessed/partial and cannot resolve warnings.
  A later periodless authenticated-root regression confirmed missed disabled
  warnings and unresolved enabled results. Two exact forms are now supported;
  all nine focused protection/drill-down workflows pass. Full CI remains unaccepted.
- Hidden areas retain saved warnings in Overview, Review, history and imports,
  marked historical/unverified and without unavailable open actions.
- A completion must match the current outstanding generation/stage ticket;
  unsolicited/stale results cannot clear findings or write their cleared state.
- Separate supplemental inspections receive fresh request identities. Exhaustion
  requires visible recovery, never identifier reuse.
- Aggregate absence cannot resolve a saved package vulnerability or discard its
  source/CVE evidence. Ambiguous and unmatched installed versions stay unchecked.
- Homebrew/OSV no-match remains incomplete and reviewable even with eight fresh
  source receipts. Metadata freshness does not establish advisory applicability.

Nine formerly failing route fixtures now pass in the full suite through a
shared internal component host and real framework IDs. All five package cases
also pass in isolation. Production visibility guards remain asserted. No
unfinished screen was restored to make tests pass.

## Unfinished package assessment [SECURITY-PACKAGES-SOURCES]

Generated source-kind, outcome, definition and receipt models and freshness/
identity controls are integrated. Source receipt metadata does not fetch,
authenticate or interpret advisories. Remaining vendor, GHSA, CVE/CNA, NVD, KEV
and CERT adapters, trusted build mappings and cross-source conflict handling
remain unfinished. The exact roles and acceptance checklist are in
[the trusted-source plan](plan.md#trusted-package-sources-blocking-release-gate-security-packages-sources).
No live installed inventory was uploaded during this work.

### Independent curl discovery [SECURITY-PACKAGES-SOURCES-VENDOR]

An approved internal package run now downloads curl's full public vendor feed
after Homebrew/OSV. A missing-request workflow failed before implementation and
passed afterward. The separate Osprey live-source probe first rejected genuine
historical two-component versions, then passed after exact-spelling support was
added. It now reads the whole current feed and discovers advisory evidence for
the synthetic upstream 8.4.0 identity without sending installed metadata.

Matched CVEs, vendor references, advisory modification timestamps and retrieval
time are retained. Matches remain review leads: downstream patches and build
conditions are unresolved, and package coverage remains partial. New regressions
pin empty metadata rejection, previous evidence retention after withdrawal and
the actual source disclosure. The Mac build, 27 backend tests and source probe
pass. Full ordinary and coverage runs passed 113/113 after strengthening the
finding-status assertions. Strict application coverage remained 94.04%.
Subsequent concurrent changes require fresh verification. No screen has been
restored on the basis of these results.

The earlier buffered HTTP adapter is superseded by the verified streaming
implementation described under [HTTP transfer bounds](#http-transfer-bounds-ui-effects-http-bounds).
Sustained process-memory and cancellation acceptance remain separate gates.

### NVD accuracy quarantine [SECURITY-APPS-VULNERABILITIES-NVD-ACCURACY]

The new NVD module was reviewed while its app wiring was being added. An
isolated Osprey probe executes the actual production parser and unchanged
identifier/shape helpers, with no network or installed inventory. Three
regressions originally failed: an unobserved prerequisite app was assumed
present; a macOS prerequisite's version was ignored; a numeric affected-version
bound was accepted and ignored. All three now pass. NVD requires prerequisites
from both nodes to be present before a Running On/With configuration applies.

Apps was hidden through the central availability boundary at this historical checkpoint; the overview then
described delivered macOS setting checks only. Its quarantine regression and
the unconditional match/unrelated-product control pass. The required
`make _nvd-accuracy-check` gate now passes **13/13**, under GC and ARC. Two
additionally verified version failures are fixed. The evaluator uses generated
`CpeTruth`, `CpeProof`, `CpeContext` and `NvdAssessment` models. It preserves
unknown conditions and confirms relevant satisfied target branches. Range
ordering rejects unsupported schemes; literal CPE versions are not numerically
padded into equality.

Two focused workflows pass through real approval, OS observation, signature
inspection, paced HTTP requests, persistence, selection and check disclosure.
Known CVEs survive beside unknown candidates; an all-unknown page cannot be
marked clear. The completed baseline passes all 132 ordinary and instrumented
workflows and 35 native tests, with no skips. CI stops at app coverage:
2,049/2,182 (93.90%). App sources were unchanged during that run;
the native slice-buffer fix and three tests were added afterward and pass both
separate native tests and CI's native stage. Native coverage remains below 100%
at 1,111/1,615 lines. Mac and unsigned iPhone bundles are rebuilt; all 33 simulator
backend tests pass. The rebuilt Mac was relaunched; its periodless SSV result
and check/source/time/database disclosure are verified. Complete artifact and strict coverage verification
remained open at that checkpoint. Apps was hidden pending publisher identity/build
mapping, full CPE profile/corpus, source provenance and resource bounds; the current restored route and remaining acceptance gates are recorded above.

Consolidated standalone app analysis passes with 1,060 statements and no warnings.
The new ProductIdentity model's definitions were unchanged when reordered to
the canonical file order; generation/rendering and the model drift gate pass.
Neither analyzer nor model success completes the remaining release gates.

## File comparison receipts [SECURITY-INTEGRITY-CHECK]

Completed comparisons retain the exact prior baseline alongside the observed
hash in generated, centralized Osprey state. **Checks performed** shows the
method, subject, bytes, time, both hashes when available and the comparison
outcome. Recording a new baseline does not create a past comparison. A new
check clears the old matching message, observation and receipt; cancellation
cannot revive them. Two regressions failed before the fix and pass afterward.

The first receipt driver sent a no-op expansion to an already-open disclosure
and lost the displayed node because no patch was needed. Its corrected driver
retains that node; all result assertions remain and an expanded-state assertion
was added. Final ordinary/coverage runs pass 109/109 and backend tests 27/27.

The rebuilt app was exercised through its native file picker with a disposable
39-byte file. Its hash matched an independent calculation, the disclosure showed
its completion time and no recorded comparison baseline, and cancellation
removed the old observation/disclosure. No baseline was persisted; the input was
deleted. All twelve website pages pass with the matching guidance.

## Command receipt validation [UI-EFFECTS-COMMAND-RECEIPTS]

Missing or wrongly typed exit metadata reproduced implicit command success.
The production result decoder
now rejects it before any output interpretation. Both focused Osprey receipt
cases pass, with valid-success/nonzero-exit controls preserved. The full-rescan
warning-preservation regression also passes in the 125-case broad run.
Application and test analyzers pass without warnings (1,060 and 1,499 statements).
All 27 Mac backend tests pass; this does not replace full workflow or coverage
acceptance.

## HTTP transfer bounds [UI-EFFECTS-HTTP-BOUNDS]

Two real loopback regressions failed before their fixes: an oversized open
response waited for completion before enforcing its limit, and trickling data
bypassed the requested whole-resource deadline and replaced prior output.
The adapter now streams within its byte budget, enforces the separate resource
timeout, cancels owned tasks and publishes only complete responses. A timed-out
attempt retains prior output. A further regression confirmed malformed UTF-8
was silently replaced before publication. The adapter now reuses the strict
text decoder: invalid bytes return a typed error and retain prior evidence;
valid multibyte text is preserved. Explicit task-delegate forwarding preserves the
redirect policy. No application matching or security policy moved into Swift.

The required `make _http-stream-check` copies native production sources unchanged
and passes **6/6** real TLS cases: size, exact-limit, total deadline, redirect,
malformed UTF-8 and valid multibyte text.
It generates and pins a disposable certificate without changing any keychain,
and deletes its keys/server/build on exit. Shared assertions avoid a second
test implementation. After the slice-buffer regression, all **35/35** Mac
backend tests pass without warnings. Strict native coverage measures only
**1,111/1,615** lines; its unchanged 100% gate fails.
Sustained memory/cancellation, iPhone/device and final integrated CI acceptance
remain open. These results do not complete trusted-source vulnerability checking.

## Native file-read accuracy [UI-EFFECTS-BOUNDED-READ]

New failing-before/passing-after regressions establish:

- A FIFO is refused immediately, without waiting for its writer (about 2 ms
  after the fix; the original test failed at 2.05 seconds).
- Invalid byte limits and already cancelled reads return errors.
- A real file grown immediately after stat cannot exceed the requested bound:
  the original reader returned 12 bytes for a 4-byte limit; capped reads reject it.
- Replacing a pathname with a same-size file cannot return the original file's
  hash as success for the replacement. This false negative reproduced through
  the real fingerprint adapter and is fixed by descriptor-backed identity and
  metadata/pathname revalidation. All original hash/symlink/size controls remain.

`make _bounded-read-check` is an additional CI gate. Production has no test hook;
a test-only C interposer mutates disposable files at the exact race point. Final
Mac backend tests pass 27/27 and simulator tests 25/25 after the identity fix.
The strict native coverage gate still fails at 66.20%.

## Architecture and distribution [DELIVERY-OWNERSHIP]

Application logic, models, state, views and workflow tests are Osprey. Swift
provides generic rendering and mechanical capabilities. The external
`@osprey/native` package is digest-pinned and unchanged. Models are generated
from typeDiagram and checked for drift. State uses centralized typed slices,
built-in signals and keyed regions. Deslop scans are unavailable; no zero-
duplication result is claimed. Temporary probes and generated site output were
removed; evidence stays in private local development logs.

Apple ARC support supersedes the old missing-runtime blocker. Host import
buffer lifetimes and allocation soak remain unverified; Swift must never free
Osprey pointers. Developer ID signing, notarization, clean-machine installation,
secure update/rollback, recovery, support/incident operations, ES/NE entitlements,
a labeled benign/attack corpus and independent security assessment are open.

## Website [WEBSITE-DELIVERY] [WEBSITE-GUIDANCE]

The local Eleventy site includes the homepage, tutorial video, journal, three
articles and coverage/warnings/workflows guides. Article headers reuse grid
images; docs/blogs share prose styles. Prior desktop/mobile blog inspection and
the latest twelve-page static check pass. Asset provenance is recorded in
`website/README.md`. Native info links still target private repository Markdown;
a public documentation origin and guide publication are required for release.

### Warning handoff verification [AGENT-HANDOFF]

Osprey warning panels now compose a collapsed context preview and explicit Claude
Code/Codex client choices. Generic native URL dispatch encodes one bounded query
value, checks for a registered handler and reports failure. No model invocation,
repair, raw evidence transfer or finding resolution is performed. The current
app analyzer passes with 1,269 statements and no warnings. Test analysis passes
with 1,790 statements and no warnings. The first workflow run exposed a test
selector parsing the disclosure event as text; the corrected selector reads its
JSON event field without changing assertions or application behavior. The corrected
workflow passes on GC and in the full 199-case instrumented run, zero skips, both clients, exact preview
matching, missing-handler recovery and unchanged saved warning on success/error.
Specific protection-recovery context failed six causal assertions. The one-line
static-advice selection fix passes the unchanged workflow under GC and ARC. Installed-client draft and full acceptance remain unverified.
Both official link handlers accepted synthetic launch requests; the installed
Claude handler bundle identifier matches the expected identifier. Desktop
automation refuses access to Codex and Terminal, so draft contents could not be
inspected. No device warning context was transmitted during this check.

The retained-control regression [UI-EVENTS-ISSUED-REVISION] failed causally when
an old Drawing sent revision 2 instead of its issued revision 1. Immutable issued
region/revision capture fixes it; the unchanged regression passes. All 46 native
backend tests pass, including URL query adversarial/bounds and host-operation
refusal cases. A strengthened test then caught
literal-plus loss in form-style URL decoding (two causal assertion failures);
encoding plus as `%2B` makes both unchanged URL cases pass. The full native run passes after that correction and bounded handler dispatch.
The original AI workflow passes on GC;
full-suite and installed-client draft acceptance remain pending. The rebuilt
Mac bundle builds and is ad-hoc signed for development. The October 31 00:47
snapshot verifies the preview and both client buttons in Overview; prior checks cover Startup, Review and history,
with the original history observation time retained. An informational entry has
no warning AI action. The collapsed control, minimized preview and both client
buttons work; inspector scrolling keeps both actions reachable. No device
warning was transmitted to either client during this check. These tests
do not establish native AI draft delivery or application detection efficacy.

An earlier CI run caught the warning view subscribing to the whole Route slice
merely to inspect its constant platform, refreshing four unrelated regions.
Mac-only parent composition supplies that boundary; dispatch retains its guard.
The unchanged navigation case and Mac rebuild pass. Two inspection workflows,
two NVD failure controls and eight internal/quarantine workflows pass on GC.

### Independent NVD discovery [SECURITY-PACKAGES-SOURCES-NVD]

An aggregate no-match skipped independent package discovery (six causal failed
assertions). The approved internal pipeline now observes macOS, issues paced
bounded NVD requests for the reviewed zlib identity and evaluates configurations
locally. Other identities remain unmapped. The unchanged aggregate-empty case
and four discovery/platform/retention/detail workflows pass on GC without skips;
all four also pass under ARC without skips. Failed/partial checks preserve discoveries
and cannot establish full-source clearance. Current app analysis passes (1,307
statements); model and installed framework drift checks pass. Full CI remains red.

A separate candidate-query false negative returned zero concrete zlib/macOS
results versus 15 product candidates, including CVE-2022-37434. Two causal URL
assertions failed; product retrieval with local version/platform evaluation fixes
them. The hidden catalog's OSV source description then failed two assertions;
it now names its executed NVD applicability source. The unchanged isolated
wording case passes. All 15 offline precision/source-description controls pass
under GC and ARC; the current public source plus both version controls pass in
16 cases without skips or warnings. The rendered catalog disclosure workflow passes on GC.
The two package Mac ABI cases also pass actual dispatch assertions. Downstream
build, complete trusted-source and final artifact acceptance remain open.

Native coverage measures 1,196/1,707 Mac lines and 991/1,492 iOS lines; both fail 100%.
The no-window staging regression and new handoff cancellation/query controls pass.
All 49 Mac and 47 instrumented simulator cases pass; coverage/document lifecycle remain open.

Development compiler `62ceab5e` runs all 168 instrumented app cases without skips.
Source/compiler hashes remained stable; coverage is 2,354/2,491 and fails 100%.
This diagnostic does not replace published compiler or Apple runtime acceptance.

Owned results [UI-BOUNDARY-EXPORTED-RESULTS]: six causal assertions failed; the minimal deferred release makes all three unchanged cases pass. Full suites pass 55 Mac/53 simulator cases.
Imported slices [UI-BOUNDARY-IMPORTED-SLICES]: 23 causal assertions failed; seven unchanged cases now pass, including 128 dispatches, all call phases, errors, legacy pointers and contract/reentry guards. Full suites pass 62 Mac/60 simulator cases. Native coverage is 1,246/1,755 Mac and 1,041/1,540 iOS; both strict gates fail. Actual owned-ABI entry bindings build with the frozen Mac candidate; the relaunched app completes two scans, retains both warnings and renders the minimized AI preview/client choices. Actual client draft receipt and final-artifact acceptance remain unfinished.
