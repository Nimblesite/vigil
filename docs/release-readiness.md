# Production release readiness

[DELIVERY-RELEASE-TOOLCHAIN] Vigil builds only from published **Osprey v0.36.0**
(`osprey-0.36.0-darwin-arm64.tar.gz`, SHA-256 pinned in `scripts/osprey-toolchain.sh`)
and published **`@osprey/native` e1.r2** from `packages-api.ospreylang.dev`
(SHA-256 pinned), with a temporary SHA-256-pinned published-archive fallback for
`@osprey/graphics` and `@osprey/json` until those two packages clear registry
quarantine/passkey approval (combined `target/osprey` tree digest pinned).
On v0.36.0: `make _check` passes warning-free in ~15s (1,798 app / 2,635 test /
1,799 hunt statements + model drift + digest check), `make _toolchain-check`
passes **8/8** (Osprey #378 resolved; `--memory=none` removed in v0.36.0),
`make _python-check` (`ruff` + `basilisk`) passes with **0 issues**,
`make _callback-coverage-check` passes **5/5 (100%)** on GC & ARC (Osprey #296
resolved), `make _analyzer-gate-check`, `make _native-coverage-gate-check` (4/4),
`make _nvd-accuracy-check` (15/15), `make _bounded-read-check`,
`make _http-stream-check` (6/6), `make _website` (12 pages, 0 npm vulns),
`make _build`, `make _ios`, `make _native-dispatch-check` (16/16 C envelopes),
and `make _native-owned-dispatch-check` (16/16 Swift-owned envelopes) all pass.
Osprey tests pass **237/237** in GC coverage and ARC; Swift tests pass **73/73**
on macOS and **71/71** on iOS Simulator. Remaining red release gates: application
coverage **3,056/3,184 (95.98%)**, macOS Swift coverage **1,273/1,788 (71.2%)**,
iOS Swift coverage **1,065/1,573 (67.7%)**, whole-tree `make _dedup-check` (0%
threshold), external macOS UI automation authorization, production signing /
notarization, public docs origin, and independent security audit.

**Decision: not ready for production distribution.**

Historical v0.29.0 verification log (superseded by v0.36.0 above): 234 ARC and 234 instrumented GC cases passed on published v0.29.0.

The whole-tree duplication gate fails with Deslop v0.40.1. Its current
report includes Osprey sources and counts 3,462 of 15,608 scanned lines
(22.18%) against the unchanged zero threshold. Before the latest workflows,
consolidating a shared KEV assertion block lowered the earlier count from
3,394/15,165 to 3,385/15,162 lines.
Earlier reports covered only supported Python and JavaScript.

The historical discovery regression failed eight assertions before independent
GitHub requests were implemented. Frozen diagnostic `758cb181` passes all 206
ordinary cases under GC and all 206 under ARC, with zero skips and unchanged
inputs. Newer frozen `44e9090f` also passes all 206 ordinary GC cases and all
206 ARC cases without skips or changed inputs; its instrumented run also completed.
Actual baseline linker receipts identify the owned matching runtime copies.
The newly completed `758cb181` instrumented run also passes 206/206 without skips,
including the stale-snapshot, warning handoff, persistence
and cancellation controls. The unchanged coverage gate fails at 2,562/2,687
application lines (125 missed). Its final source guards remain unchanged. A
private post-run absolute-prefix audit incorrectly rejected the recorded relative
runtime paths; independent normalized path/SHA and append-only trace validation
confirms owned GC/ARC linking without changing the failed audit or coverage gate.
The combined twenty-case assistant/storage replay
passes under both GC and ARC with identical frozen inputs. Analysis is warning-free
at 1,379 app, 2,127 test and 1,380 hunt statements; model and SDK checks pass.
A separate exact-current test check includes the corrected archive fixture;
src/osprey/hunt inputs remain identical to their accepted analysis snapshots.

Strict analysis [DELIVERY-ANALYSIS-WARNINGS] additionally passes against frozen
candidate compiler `758cb181`, with unchanged src/osprey/test/hunt inputs and matching
SDK/model checks. All seven CLI diagnostic permutations pass after four causal
warning-only false greens; shared-fixture replay retains their original failures
and benign controls. This proves static analysis, not matching runtime/package
acceptance; Osprey #328 tracks
the compiler-native warning error mode. The [mandatory checklist](release-checklist.md)
separates completed implementation steps from final acceptance.

Python tooling [DELIVERY-ANALYSIS-PYTHON] now pins verified offline typeshed commit
`83c2518a` and makes Ruff bug-prone constructs, PEP typing and suppression audits
mandatory errors in CI. Ruff and suppression auditing pass; the four remaining
type-checker diagnostics are reproduced on minimal CPython-successful programs
and tracked in [Basilisk #478](https://github.com/Nimblesite/Basilisk/issues/478)
and [#479](https://github.com/Nimblesite/Basilisk/issues/479). The gate fails
visibly; no detector/tool source was rewritten to evade them. The installed
checker reports a placeholder version, so reproducible checker acceptance remains open.

Candidate runtime acceptance [UI-BOUNDARY]: frozen `758cb181` with Mac ARC runtime
`c1064e0a` passes the unchanged host-input copied/retained/identity preflight,
with source inputs unchanged. Separate immutable full GC/ARC/coverage and fresh
Mac C/Swift ABI runs are active; its fresh diagnostic ARC archive `7cec38de`
has compiled with unchanged inputs. This is not whole-app ownership or
complete-package acceptance. Their results must be accepted separately.

The newer sealed candidate `44e9090f` independently passes all src/osprey/test/hunt
analyzer entries (1,379/2,127/1,380 statements), SDK/model checks and unchanged
input guards in 1,112 seconds. Both ordinary runtime phases now pass; instrumentation
remains active and these 206-case snapshots predate the new GitHub controls. Profiling
confirms the existing annotation-proof cost (Osprey #309)
on this real consumer [DELIVERY-ANALYSIS-COST]. The separate `758cb181` full-suite
compiler is active in code generation. Neither live process is declared failed
or restarted solely because observation takes time; no checks are suppressed.

Tooling consolidation [DELIVERY-TOOLS-SHARED] reduces Deslop's supported-language
count from 34 clone lines to zero, with the same whole-tree zero threshold now
mandatory in CI. Compiler lookup, tool loading, fixture manifests/copies and Xcode
arguments have one implementation. Differential verification preserves original
file bytes, flags, cleanup and timeouts; the actual fifteen-case Osprey NVD gate
passes under GC/ARC on `44e9090f`. Two cleanup assertions remain unchanged.
Five minor two-member loose similarities stay visible; unsupported Osprey/Swift
duplication still requires separate review. No ignore or threshold was weakened.

The latest completed Mac build passes host-input preflight, strict ad-hoc signing
and unchanged-source checks (archive `58bc6f7c`, executable `3201414a`). Its `.build`
output subsequently disappeared for an unconfirmed reason. A controlled rebuild
now passes (archive `0ff2a07f`, same executable `3201414a`) with unchanged inputs
and a separately signature-verified private copy. An actual 12:21 scan retains both
warnings, hidden navigation, working AI preview/client controls and check provenance;
that artifact predates the new HTTP/presenter changes. Fresh artifact/ABI, received-draft
and recipient-identity acceptance remain open.
The final compiler and complete matching Apple runtime package remain unaccepted.
The table below records current gates; subsequent narrative preserves historical
receipts and does not supersede this current assessment.

Current containment [SECURITY-COVERAGE-HONESTY], 2026-11-16: Apps is restored
with approval-controlled authenticated NVD checks; Startup and macOS settings
remain visible. Packages and Advisories stay hidden. The latest completed 234-case ARC and 234-case GC runs,
15 applicability controls, strict analysis and the development Mac build pass
on published v0.29.0. Application coverage is 2,878/3,023 (95.20%); the strict gate fails with 145 lines uncovered.
Live NVD HTTP 503 responses exposed failure-receipt/advice defects; their fixes
and bounded retries pass causal workflow tests. The second live native scan
exposed a classic-Mac-OS/modern-macOS false positive from versionless NVD criteria; six failed assertions now pass, and the rebuilt device reports a failed NVD check instead of confirmed macOS CVEs. Two evaluated-count failures now pass, with full ARC verification and an updated Mac build reopened. Publisher/source-failure inspection controls also pass in focused ARC and full GC, covering four additional application lines. Five native-boundary scenarios passed before these corrections. Production distribution is not accepted.

Current accuracy work [SECURITY-ADVISORIES-KEV-IDENTITY]: authenticated subject/query
proof fixes the two causal identity/clearance regressions on published v0.23.0 GC
and ARC. Coverage-state filtering fixes the stale/failed-source regression on GC.
Elapsed-age and late-failure regressions then exposed six more incorrect-match
assertions [SECURITY-ADVISORIES-KEV-FRESHNESS]. Original version-observation time
is now retained separately from completion time; both unchanged cases pass on GC.
The empty-inventory regression then falsely cleared a warning (three assertions);
positive check evidence is now required; all four freshness/empty-inventory
controls pass on GC and ARC without skips.
Package failure disclosure failed twelve assertions across six operational errors;
the named failure and retry guidance pass unchanged on GC and ARC without skips.
A fresh full CI attempt includes those source changes. A subsequently added VS Code
publisher regression raises the registered suite to 174. It failed causally before
the reviewed binding was added; both publisher controls pass on GC and ARC; stale-source, positive/partial and
error-guidance ARC controls also pass. The current entry includes 176 cases after
adding the observation-time comparison regression; both new cases pass unchanged under GC and ARC.
These remaining controls and package/source acceptance must pass before restoration.

The 31 October frozen published-compiler CI passes 180/180 Osprey cases in both
ordinary and instrumented phases, zero skips, all 52 Mac backend tests and eleven
actual native envelopes across four Osprey assertion groups. It then fails the
unchanged 100% coverage gate at 2,428/2,575 application lines. Its source manifest
remains unchanged. This snapshot predates the conflict and continuation work;
the subsequent 188-case run passes 188/188, then fails strict coverage at
2,467/2,612 lines. The latest frozen 190-case run passes 190/190 with zero skips
and unchanged inputs, then fails the same gate at 2,475/2,612 lines (137 missed). Neither phase
replaces final whole-source acceptance.

CVE Program cross-check [SECURITY-PACKAGES-SOURCES-CVE]: both missing-request and
source-receipt cases failed causally before implementation. The bounded, deduplicated
metadata pipeline and source/error disclosure pass both unchanged cases under
GC and ARC (zero skips). This sends only reported CVE IDs under per-run approval,
records CNA metadata and never claims independent discovery or build applicability.
The 180-case entry adds a separate regression and a snapshot-count control for a newly identified sequencing
defect: confirmed NVD warnings must be committed before waiting for enrichment.
After correcting only its initial JSON-fixture access error, the regression
failed exactly two intended assertions: the rule remained unassessed and no
vulnerability finding appeared before metadata completion. Shared interim
publication now passes all six unchanged source/timing/counter/history cases
under GC and ARC (zero skips). The pre-fix counter control passes. A separate
frozen 180-case canonical CI run preserves all original gates and records its
input/compiler digests, so later work cannot mix its sources. Its first
snapshot omitted `scripts/osprey-version`; the intact toolchain gate rejected it at
9/10. The corrected 31 October snapshot includes the original pin and runs the
same gates. Its separate native run passes eleven actual envelopes and four
Osprey assertion groups, including immediate warning publication and CVE
PUBLISHED, REJECTED and HTTP 429 outcomes. This predates the conflict fix below.
CNA affected-build applicability and final source-boundary acceptance remain open.
No restoration or changed-source acceptance is established by the
older 176-case result.

Identifier conflicts [SECURITY-PACKAGES-SOURCES-CVE-CONFLICT]: the causal
rejected-ID regression failed three current-match assertions; receipt refresh
also lost the visible rejection. Current package correlation now requires a
successful PUBLISHED identity receipt, and the last valid metadata is retained
across failures and receipt refreshes. The entry now expects 190 cases. The CNA format/size workflow passes GC/ARC;
full-rescan transport-failure retention also passes GC/ARC. Frozen 190-case coverage passes all cases and remains below 100%. A frozen
16-case GC/ARC acceptance run passes 15/16 in each mode. Rejection, outage,
receipt refresh and published recovery pass; repeated retry fails six request-start
assertions. The diagnostic found a fixture error: it sent the previous generation's
failure, which Vigil correctly rejected. The fixture now completes the actual
pending ticket, preserving every expected outcome; all nineteen combined GC/ARC
cases now pass without skips, including actual repeated outages.
Osprey app analysis passes warning-free at 1,348 statements; test analysis passes
at 2,003 before the continuation helper. These receipts do not establish full
regression or suite acceptance. Live public format 5.2 and
wrong-ID rejection independently pass the unchanged production metadata parser.
The 65-ID continuation regression failed eight causal assertions. The implemented
continuation retains pending IDs and completed receipts, requires fresh approval,
prioritizes unattempted IDs and bounds each batch to 64 requests. App analysis
passes warning-free at 1,355 statements; generated models and SDK drift checks
pass. Nineteen combined GC/ARC cases, including stale/cancellation controls, are
passing under both GC and ARC without skips, including the primary 65-ID
regression. Thirteen actual native envelopes pass five Osprey assertion cases,
including published/rejected package KEV controls; frozen inputs are unchanged.
Full release acceptance remains open.

Warning AI handoff [AGENT-HANDOFF] has passing Osprey controls for both clients,
minimized preview, specific protection recovery, refused launches and retained
warnings. New cancellation/query-boundary controls pass. All 62 Mac and 60
instrumented simulator backend tests pass; native coverage measures 1,246/1,755
Mac lines and 1,041/1,540 iOS lines. The candidate Mac app rebuilds with ABI v1/result release, and two actual scans retain both warnings. The collapsed AI preview and both client controls work in the relaunched app. Actual client-draft inspection, client identity
acceptance and complete device verification remain open; no real warning was sent.
The invalid in-process SwiftUI accessibility lookup was replaced with the equivalent
external `NativeControlUITests` case. Direct native clicks independently verify
all three exact issued state/revision/ordinal/value/clock receipts, disabled-button
refusal, initial/final no-failure state and visible expanded content. All 62
native unit cases pass after exported-result and imported-scope adapter controls. `make test` now requires the complete
63-case external interaction gate, without skips or extended timeouts. The prior
56-case run fails the unchanged 120-second bound before an execution summary.
The earlier app-hosted baseline passed 52 unit cases before automation failure. No automated interaction pass is claimed.
Synthetic preview input and receipts use temporary storage; its test process and
owned artifacts were cleaned. This is limited control interaction evidence,
not actual AI-client delivery, detector efficacy or automated CI acceptance.

Native integration [UI-EFFECTS-NATIVE-DISPATCH]: the actual Mac archive passes
both protection and package-stage C ABI controls, with unchanged Osprey assertions.
The nominal Section workaround and its causal crash are documented in the
[compiler report](compiler-native-dispatch.md) and
Osprey #320. The earlier 21:38 Mac snapshot exposed 243 timestamp-only changes
[SECURITY-COLLECTORS-OBSERVATION-TIME]; three causal assertions failed.
The metadata-only filter passes both unchanged cases under GC and ARC (zero skips).
The corrected build completes successive 22:49:37 and 22:49:53 scans without that
false counter; the two prior warnings remain. Its collapsed AI preview expands to
the minimized context and both client buttons. Full changed-source acceptance remains pending. Bounded
import-buffer lifetime remains unproven under Osprey #318. No Developer ID
Application identity, notarized release or production distribution is verified.
Earlier measurements in [implementation status](implementation-status.md) are
historical receipts, not acceptance of this changed source tree.

This assessment covers the requested deployment to more than 100,000 users.
The one-hour deadline does not change [the specification](specification.md),
[the plan](plan.md) or their acceptance gates. No production artifact has been
signed, notarized or published. Current implementation details are in
[implementation status](implementation-status.md).

## Osprey v0.23.0 target [DELIVERY-RELEASE-TOOLCHAIN]

The official v0.23.0 release
was published at **2026-10-26 21:19:16 UTC**. Its Darwin compiler reports
`osprey 0.23.0`, commit **b828868a**. This supersedes the failed earlier publication
run and the `6f411f6e` CI candidate. The assets are different; candidate results
cannot stand in for published-binary acceptance.

| Artifact | Verified SHA-256 |
| --- | --- |
| Published Darwin tarball, asset 679507637 | `36d709735b442303a68923a18c4a8df35a06c12ba920f923d65f05d851eb29bb` |
| Historical CI Darwin tarball | `4f489420d7d679be42711ea91d2b45a5766e84b885d2271e62c45cbeebe9ce3d` |

The published tarball was downloaded from the official release, its digest
compared with GitHub's release-asset metadata, and extracted into a separate
installation. Temporary download files were removed. The existing toolchain
original packaging/smoke checks passed **10/10** against this installation: twelve matching archives,
GC/ARC CLI assertions, all Apple targets in unmanaged/ARC modes and both Mac
C consumers. The subsequent permanent export-input regression fails the current gate at **10/11**. The version pin and strict gates are unchanged.

Historical initial published-source canonical analysis passed without warnings;
its ordinary and instrumented runs passed **109/109 workflows**. These totals
predate the current 176-case entry and do not establish its acceptance. The Mac bundle was rebuilt and launched, its
snapshot and check disclosure exercised, and its strict ad-hoc signature/icon
reference verified. The published compiler also builds the iPhone app unsigned.
Final native bindings pass **27/27 Mac tests** and **25/25 simulator tests** after
the file-read identity fix. The two preceding simulator runs also passed the
unchanged layout assertions; the older offscreen failure is not reproduced and
its root cause remains unproven.

Keep the minimal socket-formatting annotation linked to
Osprey #317 until a reproducer
proves it unnecessary. ARC compilation alone does not prove bounded native memory,
import-buffer lifetime, production signing or physical-device acceptance.

## Blocking evidence [DELIVERY-RELEASE-READINESS]

| Gate | Verified evidence | Required before release |
| --- | --- | --- |
| Application workflows | Frozen candidate 639c8945: 206/206 instrumented cases, zero skips, unchanged inputs, including stale evidence, warning handoff, storage/privacy fixes and the corrected archive fixture. Twenty combined assistant/storage workflows pass GC and ARC with identical frozen inputs | Fresh stable-source full CI and final artifact acceptance; focused counts do not prove full acceptance |
| Application coverage | Latest completed 206-case snapshot measures 2,562/2,687 application lines. The unchanged strict gate fails with 125 missed lines | 100%, without exclusions, assertion reductions or fabricated execution |
| Native tests and coverage | Current 73 Mac cases pass without skips and unchanged inputs; strict coverage fails at 1,272/1,784. Canonical header regression: fourteen causal failures, then eight unchanged cases pass on Mac and within the simulator run. Earlier 65/63/67 receipts predate this change | All 71 cases now pass unchanged on an explicit existing healthy runtime, including windowless-picker refusal; strict simulator coverage is 1,061/1,569. The default selector now verifies genuine runtime storage and passes five unchanged controls after three causal failures; the real default run passes 71/71. Two incomplete/missing-counter false passes now fail correctly, with four unchanged gate controls passing. CI now requires strict iOS coverage, which correctly remains failed at 1,061/1,569. Complete the 75-case external gate at the unchanged 120-second bound, strict coverage and final device/security acceptance. Earlier automation authentication failure remains unresolved |
| Analysis and models | Frozen 206-case check passes app 1,379/test 2,127/hunt 1,380 statements without warnings; models and SDK digest match. Separate exact-current test analysis passes at 2,127 statements, including the archive fixture correction and documentation comment | Preserve all checks through final artifact verification |
| Native toolchain | Published v0.23.0 asset digest is verified. The permanent export-input lifetime regression now makes its toolchain gate fail 10/11; the unchanged new regression passes fixed candidate 56a3599e/40bb5313 | Repeat complete application/native and clean-machine acceptance against the published compiler |
| Runtime ownership | Published v0.23.0 independently fails retained/returned export-input lifetime. Fixed candidate `56a3599e` / runtime `40bb5313` passes the original and 20,000-call ARC oracles. Candidate 639c8945 builds a working Mac app; earlier C/Swift bridge fixtures pass 13 envelopes/five cases, while fresh generators time out before assertions | Final complete matching package, fresh C/Swift ABI acceptance and allocation/cancellation soak; Swift must not free Osprey pointers without an API |
| Vulnerability detection | Internal Homebrew/OSV, curl vendor and reviewed zlib NVD discovery exist. Nineteen combined fixture-driven source controls plus the CNA boundary case pass GC/ARC. One live public CVE 5.2 metadata-parser check passes; this is not an affected-build or real installed-inventory check. Other adapters remain unfinished | Trusted discovery, identity/version applicability, provenance, freshness, failure handling and approved real-scan evidence |
| Distribution | Development bundling uses ad-hoc signing; preflight found zero Developer ID Application identities and no release bundle | Authorized production signing, notarization/stapling and clean-machine installation |
| Public documentation | Twelve current local pages pass structural checks; the outdated film, its link and media output are quarantined; a freshly recorded, visually verified current-UI replacement is required; both native guide destinations return public HTTP 404 (30 October) | Publish guides at a public origin and verify native info links/accessibility. Available hosting requires a pushed source commit; Git operations are prohibited, so no publication is performed |
| Operations | Production acceptance remains unchecked in the plan | Verified update/rollback, recovery, support, incident response and performance/soak requirements |

Compilation, synthetic fixtures, source parsing and documentation checks do not
prove detection efficacy, device interaction or release-artifact readiness.

The current measurement includes more instrumented application lines than
v0.22.0; compare exact counts, not the old percentage. The unchanged 100% gate
rejects this result. Full native interaction coverage and memory soak remain
unverified despite the successful manual navigation.

## Security safeguards [SECURITY-COVERAGE-HONESTY]

The completed frozen suite verifies these safeguards:

- Unknown protection output stays unassessed and partial. Only exact recognized
  enabled output may establish `disabled=false`; unknown evidence cannot resolve
  an earlier disabled-protection warning.
- Hidden screens retain historical warnings in Review, Overview, phone imports
  and history, marked stale/unverified and without an unavailable open action.
- Completions require the current outstanding generation/stage ticket and consume
  it before routing. Unrequested results cannot clear warnings or write findings.
- Separate supplemental inspections receive fresh request identities; exhausted
  identifiers require explicit recovery rather than reuse.
- Aggregate absence cannot resolve a saved package vulnerability, replace its
  provenance or discard its CVE evidence.
- Homebrew/OSV no-match results remain incomplete even with eight fresh source
  receipts. Source freshness is not advisory applicability. Exact-version
  reported vulnerabilities remain warnings alongside source gaps.

These fixes retained their failing-before/passing-after regressions. The two new
package workflows pass in the full suite through real approval, capability
request, completion and Review navigation. Their seven boundary controls cover
registry validity, identity, duplication, status, age and receipt/applicability
separation. None of this completes independent advisory matching.

The latest fixture run passes all five package workflows, three advisory/folder
workflows, stale-catalog retention and the production hidden-route guards. It
retains all captured source digests unchanged. The sole failing network fixture
used a completion ticket different from the one requested; rejection is correct.
The fixture now asserts and completes the actual `observe` ticket. No production
screen was restored, no assertion was removed, and incomplete no-match cases
remain reviewable. Published-compiler CI passes analysis, toolchain, bounded-file
growth, ordinary workflows and native tests, then stops at strict application
coverage. The subsequently extended file-replacement regression and final native
checks pass separately. The dedicated callback-counter gate fails independently.

The integrity receipt update adds two passing workflows. Final ordinary and
coverage runs pass 109/109 with src/osprey/test/hunt analysis warning-free. An earlier
full run used a driver which lost an unchanged render patch; its corrected
focused and full reruns pass with all result assertions preserved. The rebuilt
Mac's actual picker/hash/disclosure/cancellation workflow also passes. The
updated iPhone application builds unsigned; current backend code is
unchanged from its 25/25 simulator run.

## Feature restoration [SECURITY-PACKAGES-SOURCES]

Keep every row hidden until its acceptance evidence exists. The earlier partial
Packages/Advisories restoration was superseded by the current delivery quarantine.
Retain saved warnings while making their unverified/stale state explicit.

| Feature | Work required to restore | Required controls |
| --- | --- | --- |
| Packages (hidden) | Source registry, independent discovery and exact identity/version applicability in [the trusted-source gate](plan.md#trusted-package-sources-blocking-release-gate-security-packages-sources) | Vendor-positive/aggregate-empty, patched builds, wrong identity, ambiguous revisions, withdrawals, stale sources, failures, benign cases, explicit disclosure and real native workflow |
| Advisories (hidden; internal KEV correlation [SECURITY-ADVISORIES-KEV]) | Correlate further authoritative records beyond CISA KEV with verified installed versions | Unrelated CVEs cannot flag a package; absent catalog matches cannot clear warnings |
| Processes | Validated executable identity, ancestry, helper grouping and evidence-backed rules | Benign multiprocess apps, spoofed names, identity changes and incomplete observations; counts alone establish neither compromise nor safety |
| Files | Scoped content assessment with trusted detection evidence | Benign hidden files, detection fixtures, unreadable content, cancellation, limits and stale evidence; metadata alone is insufficient |
| Network | Supported attribution and tested threat criteria | Benign connections/listeners, PID reuse, missing identity and collection gaps; connection lists alone are insufficient |
| Permissions | Authorized, platform-supported observation of actual grants/use | Supported OS versions, denied access and unknown schemas; usage-description strings and guidance are not observations |

Every restoration also requires Osprey workflows, analyzer checks, generated model
consistency, strict coverage and native interaction verification. Failed sources
and unsupported mappings cannot count as completed checks.

## Toolchain delivery [DELIVERY-RELEASE-TOOLCHAIN]

Published Osprey v0.29.0
(`19ab5d4f`) passed **8/11** on 2026-11-09. The Darwin ARM64 download matched
GitHub's SHA-256 and contained all twelve expected archives. The ARC macOS C
consumer and exported host-input lifetime regression passed. The unmanaged
macOS C consumer failed to link because `osp_mem_string_length` was undefined.
The original gate reported 10/11 because it only linked the macOS consumer.
The expanded gate confirms the same failure for iOS device and simulator.
All three ARC consumers linked.
The published CLI rejects GC for Apple archives, including macOS. Osprey's
v0.29.0 specification still documents explicit unmanaged mode, and its
removal remains scheduled in plan 0045. Vigil builds in ARC. The acceptance
gate still checks the unmanaged mode exposed by the published toolchain.
Release acceptance remains open until the same gate passes on a published fix.
Osprey #378

The strict app analyzer also passed against the released v0.29.0
`@osprey/native`, `@osprey/graphics` and `@osprey/json` sources in an isolated
checkout (1,691 statements). Native now depends on Graphics and JSON.
The worktree now pins all 31 source, manifest and license files to the release
commit [UI-PACKAGE-PIN]. Four CLI workflows pass after ten installer failures
and generated-consumer root regressions. The actual worktree passes all 226
GC/ARC cases and strict analysis; all 15 NVD consumer cases pass. Ruff and both
Basilisk gates pass after fixing four diagnostics without suppressions. The Mac
bundle builds and its development signature verifies. All 16 actual C dispatch
envelopes pass five Osprey assertion groups, and the Swift boundary passes the
same 16 envelopes and five groups with unchanged src/osprey/SDK/fixture inputs. `make ci` still stops at the unchanged zero-duplication gate.
The old native package fixture omitted the new observation/request clocks and
failed two positive-control assertions. Adding three negative receipt controls
preserved those same two failures; supplying the valid fixture clocks passes
all five cases without weakening the application guards or original assertions.
The rebuilt Mac UI also retains warning provenance and hides unfinished screens.
[Concrete scanner acceptance](cve-tools.md) separately records a real offline
installed-package scan; device findings remain outside the repository.
The earlier instrumented run against the same release sources
passed all **214 workflows**, with zero skips and unchanged inputs. Its report
measured all 59 application source files at **2,731/2,890 lines (94.50%)**.
The 100% coverage requirement remains open. The website gate separately
passed on all 12 generated pages, including documentation links and the CSS budget.
The native bounded-read gate passed both file mutation cases. The loopback TLS
gate initially failed to compile its isolated fixture and passed all six cases
after the shared test helper stopped depending on a mock-only type.
The isolated Swift backend suite passed all 73 tests in both ordinary and
instrumented macOS runs. The unchanged native gate failed at
1,272/1,784 measured lines (71.30%). Analyzer and native coverage gate
regressions also passed. The release SDK
also built Vigil's iOS ARC application archive after the host-input lifetime
preflight passed, then linked and assembled the unsigned iPhone bundle.
The macOS development bundle also built and passed strict verification of
its ad-hoc signature. Device execution and production signing remain open.

The focused Osprey #296 callback
coverage gate passed with the published v0.29.0 binary. The executed record
mapper recorded one hit in GC and one in ARC on the unchanged fixture.
The published CLI also passed a warning-mode probe for
Osprey #328: an undocumented export
exited zero by default and one with `--warnings-as-errors`, preserving the
warning. The documented control exited zero in strict mode.
An isolated v0.29.0 probe for Osprey #329
retained all exports but removed three concrete signatures. Code generation
still failed in `Facts::get` before executing any workflow. Vigil retains the
signatures while the upstream issue remains open.

`make _toolchain-check` is an additional `make ci` gate. It audits twelve core and
Apple runtime archives for archive format and installation provenance, links a C
consumer for each Apple target in unmanaged (`none`) and ARC modes, and runs the
macOS consumer in both modes. Temporary outputs are removed. Installed 0.22.0
failed the previous gate. Published v0.23.0 passed its original ten checks and
failed the added export-input regression (10/11).
Its same-release core-runtime lookup workaround does not supply missing Apple
archives; see Osprey #303,
Osprey #304 and
[the memory boundary](ui-framework.md#memory-boundary-ui-boundary).

The original #296 control and a simple record-filter control passed on the
historical candidate. The published compiler still misses an executed record
mapper in both modes. `make _callback-coverage-check` retains this red regression;
its upstream evidence (Osprey #296)
requested positive GC/ARC counters. The independently frozen unpublished candidate
`96121521` now supplies those counters on the unchanged fixture in both modes
(5/5 lines). The frozen 176-case candidate run passes all cases with zero skips and measures
2,360/2,495 application lines; published
acceptance and genuine uncovered paths remain open. The contextual socket formatter defect is
tracked separately as #317 with a minimal consumer annotation and retained
failing-before/passing-after regression.

## Release execution [DELIVERY-RELEASE-READINESS]

1. Finish independent assessments and their restoration gates; update the plan
   and status from verified behavior before exposing navigation.
2. Preserve every existing `make ci` gate and the additional byte/race and
   callback-counter regressions on final sources and the released compiler. The published-compiler CI run stops at strict application coverage.
   Native coverage also fails; simulator tests and unsigned builds pass separately. All 12 website pages passed checks;
   all three blog headers match the grid images and load at a 375-pixel viewport.
3. Verify actual native interaction, accessibility, supported devices, ownership
   and allocation soak, then produce and verify the authorized signed artifact.
4. Complete distribution and operational gates, including installation, update,
   rollback and recovery on clean machines, before expanding to 100,000 users.
