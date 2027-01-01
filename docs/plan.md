# Implementation, extraction and release plan
Track the [mandatory release checklist](release-checklist.md) and [implementation status](implementation-status.md) for delivered behavior, verification and outstanding work. **Status: implementation started; production gates remain open.** The complete contract below remains the acceptance target. This plan builds a professional native anti-spyware product in a separate repository. The application must not ship as an Osprey demonstration. Contracts are in the [product specification](specification.md), [native framework](ui-framework.md) and [optional agent](ai-agent.md); [research](research.md) owns primary-source evidence. No implementation milestone below is complete merely because its document exists.

The requested 100,000-user production deployment is **not ready**. See
[release readiness](release-readiness.md) for measured blockers and the feature
restoration acceptance matrix [DELIVERY-RELEASE-READINESS].

Immediate deliverable [SECURITY-APPS-VULNERABILITIES-DELIVERY]: a production screen that detects possibly insecure installed app versions and shows CVEs and source receipts.
- [x] Upgraded to published **Osprey v0.36.0** + published **`@osprey/native` e1.r2** on 2026-12-05 (`make _check` 0 warnings in ~15s, `make _toolchain-check` 8/8, `make _python-check` 0 issues, 237/237 GC+ARC, 73/73 macOS Swift, 71/71 iOS Simulator, 16/16 C & Swift dispatch envelopes, 12/12 website pages with 0 npm vulns; added 3-phase `.github/workflows/ci.yml`, `SECURITY.md`, `CONTRIBUTING.md`).
- [x] Pass `appDeliverySuite` through production navigation without internal rendering overrides; verify publisher timeout, absent binding and malformed-source drill-down in `publisherFailureCoverageSuite` (verified on v0.29.0 and v0.36.0 ARC).
- [ ] Verify authenticated affected/fixed versions, failure recovery and drill-down on the native app. [SECURITY-APPS-VULNERABILITIES-NVD-ACCURACY]: six classic-Mac-OS regression failures now pass; rebuilt-device reporting is failed/unknown after NVD 503, not confirmed CVEs. Two evaluated-count failures also pass after correction, as do 232 ARC workflows and the reopened Mac build. Complete live-source acceptance remains open.
- [x] Restore the development Apps route with approval-controlled checks and explicit per-app outcomes; this does not certify live detection or production distribution.
- [ ] Complete native accuracy acceptance and release gates in [implementation status](implementation-status.md).
- [ ] Finish artifact/CI acceptance for the implemented storage and AI privacy fixes. [SECURITY-EVIDENCE-STORED-FINDINGS] Six causal completed-scan overwrite failures now pass both unchanged GC/ARC cases; accepted loads gate all findings writes and durable recovery survives dialog dismissal. Earlier validation pins fourteen failures. [SECURITY-EVIDENCE-STORED-FINDINGS-RECOVERY] [SECURITY-EVIDENCE-STORED-RECOVERY] Corruption, limits, failed reads and target/reopen guidance pass unchanged GC/ARC workflows. [SECURITY-EVIDENCE-STORED-BASELINES] Whole-array validation fixes eleven causal baseline assertions. Strict presence parsing fixes twenty-seven causal assertions, preserving genuine boolean controls. [AGENT-PRIVACY-QUESTION-CONTEXT] Question changes cancel prior requests and clear answers after eight causal failures. [AGENT-PRIVACY-CATALOG-FAILURE] Failed imports preserve the active request and Cancel control after eight causal failures. The combined twenty-case storage/assistant replay passes GC and ARC with identical inputs. Full 206-case instrumented acceptance passes all cases; strict coverage remains 2,562/2,687. [UI-EFFECTS-STORAGE-ACCURACY] Three causal native denied-storage controls pass, as do canonical 65 Mac/63 simulator tests. Final artifact/UI/ABI and complete CI acceptance remain open.
## Receipt ownership follow-up [UI-EFFECTS-RECEIPT-OWNERSHIP]

- [x] Pin native controls to their issued revision; causal retained-Drawing regression and 46 Mac and 43 simulator backend tests pass [UI-EVENTS-ISSUED-REVISION]. Reject malformed command options before launch; six causal side-effect assertions and a valid execution control pass [UI-EFFECTS-REQUEST-VALIDATION].
- [x] Reproduce cancelled late work replacing fresh evidence and claiming success.
- [x] Stage native results; publish only live successful completions. All 40 Mac
  tests pass, including ticket replacement, failed writes and input controls.
- [x] Pin the native partial-result crash; a nominal Section signature passes
  both ABI controls and a real Mac scan. See [compiler report](compiler-native-dispatch.md).
- [ ] Complete whole-suite/coverage acceptance. The current 206/206 instrumented cases pass without skips; 125 application lines remain unexecuted under the unchanged 100% gate. Warning-free src/osprey/test/hunt analysis passes at 1,379/2,127/1,380 statements; exact-current test analysis now passes warning-free. [SECURITY-COLLECTORS-OBSERVATION-TIME] GC/ARC regressions and earlier actual successive scans verify stable receipt counts and retained warnings. Nineteen source controls pass GC/ARC; canonical 65 Mac/63 simulator tests and an earlier 67-case external gate pass. A newer isolated header probe fails before UI initialization because macOS requires automation authentication; no timeout or authorization bypass is accepted. Stored-data and AI privacy fixes pass the full 206 cases and combined twenty-case GC/ARC replay. The controlled rebuild passes with unchanged inputs and a separately signature-verified private copy; the actual 12:21 scan retains warnings, hidden navigation and working AI preview/provenance controls. Final ABI, client and release acceptance remain open. Earlier smaller-suite totals are historical. Startup remains delivered; unfinished evidence screens remain hidden.
- [x] Verify retained warnings and evidence-based change counts: all four focused
  refresh/clipping/delivery workflows pass. These guards do not complete the
  retained-buffer ownership or detector restoration gates; coverage is still red.

## Published compiler acceptance [DELIVERY-RELEASE-TOOLCHAIN]

The official v0.23.0 Darwin compiler is now published (`b828868a`), downloaded and
SHA-256 verified against GitHub's asset metadata. Its ten existing toolchain
packaging/smoke checks pass, but independent export-input lifetime fails. The earlier publication blocker is superseded; historical candidate
results do not prove published-binary acceptance. The published compiler's
109-workflow ordinary/coverage runs and canonical analysis pass. Mac/native and
simulator controls are verified below; strict coverage still fails. See
[release readiness](release-readiness.md) for exact artifact identity.

## Repeated import buffers [UI-BOUNDARY]

A causal regression confirmed duplicate retention for identical borrowed slices.
The byte-exact reuse guard passes stable-pointer, retained-changed-pointer and
Unicode controls. [UI-BOUNDARY-EXPORTED-RESULTS] Owned-result copying/release passes three causal/control tests and full 62 Mac/60 simulator suites; actual entry bindings build with the frozen Mac candidate and the real Swift bridge passes 13 envelopes/five Osprey cases before the stored-findings change; fresh final-source acceptance remains open. [UI-BOUNDARY-IMPORTED-SLICES] Generic ABI v1 scope cleanup and guards pass seven causal/control cases plus 62 Mac/60 simulator tests; actual entry bindings build with the frozen Mac candidate and the real Swift bridge passes 13 envelopes/five Osprey cases before the stored-findings change; fresh final-source acceptance remains open. Legacy entries retain process-lifetime buffers. Final runtime delivery is tracked in
Osprey #318; historical Mac/simulator passes do not prove bounded allocation.

## Bounded file-access regression [UI-EFFECTS-BOUNDED-READ]

- [x] Confirm the real fingerprint adapter waits for a FIFO writer before
  rejecting a non-regular file: the new native regression failed at 2.05 seconds.
- [x] Verify the minimal nonblocking-open fix: the same regression now takes
  about 2 ms; invalid-limit and pre-read cancellation controls also pass.
- [x] Force growth immediately after stat. The regression first returned 12 bytes
  for a 4-byte limit; capped chunk reads now reject growth and poll cancellation.
- [x] Force same-size pathname replacement after stat. The actual fingerprint
  adapter first returned the old file’s hash as success for the replacement. It
  now rejects replacement and returns identity from the validated descriptor.
- [x] Final bindings pass 27/27 Mac and 25/25 simulator tests. The Mac app is
  rebuilt and running; the iPhone app builds unsigned on the published compiler.

## File comparison evidence [SECURITY-INTEGRITY-CHECK]

- [x] Verify failing regressions for the missing comparison disclosure and a
  previous matching message surviving a new check/cancellation.
- [x] Capture the actual comparison baseline when hashing completes; never
  derive a past comparison from the currently editable baseline collection.
- [x] Expose the recorded inputs/result and clear old results while a new check
  is pending or cancelled. Preserve warning and benign controls.
- [x] Both regressions pass, as do all 109 ordinary/instrumented workflows,
  27 native backend tests, generated-model/package checks and warning-free
  analysis (app 898, tests 1,254, hunt 899 statements).
- [x] Verify a real native-picker hash, independent expected bytes/digest,
  disclosure, cancellation and cleanup without persisting a test baseline.
- [x] Update public guides; all twelve pages pass checks.
- [x] Build the updated iPhone application, unsigned, with the published compiler.

## Compiler ownership and counter blockers [UI-BOUNDARY] [UI-TESTING-CALLBACK-COVERAGE]

- [x] Retain a small higher-order mapper regression: both value assertions pass,
  but published v0.23.0 reports zero mapper hits under GC and ARC. Add the failing
  `make _callback-coverage-check` gate without changing application call shapes.
- [x] Post the exact published-version repro and request execution evidence on
  Osprey #296.
- [x] Request a bounded native import-string lifetime in
  Osprey #318. Keep current
  process-lifetime buffers; freeing them would violate the documented contract.
- [ ] Accept upstream fixes only with real GC/ARC counters, [API migration evidence](compiler-native-api.md), ownership tests and
  native allocation soak. Frozen candidate `96121521` independently passes ARC Apple 20k-import plateau and GC/ARC mapper counters; actual Vigil ownership, full coverage and published acceptance remain open.
- [ ] Cover remaining genuine application/backend paths; the compiler counter
  defect does not explain every missing line.

## Immediate safety audit [SECURITY-COVERAGE-HONESTY]

Describe implemented checks in the product UI; omit announcements and catalogs of
unfinished capabilities. Hidden screens remain hidden. Incomplete executions,
unknown results and historical warnings stay visible with their evidence and next
steps. Implementation gaps remain tracked here and in developer status documents.
Native inspection on October 27 confirms the running Overview is titled
“Security checks” and describes only macOS settings, with no missing-feature
announcement. Apps, Processes, Startup, Files, Network, Packages, Permissions and
Advisories are absent from navigation. Two existing warnings remain inspectable.
This verifies the delivery boundary, not security or release acceptance.
The overview, shared intros, imported-report intro and public guides follow this
presentation contract. Original banner regressions failed before the correction;
additional route/copy regressions cover the current Startup quarantine.
Current collector fixes and unfinished restoration gates are tracked below and
in implementation status. Older workflow/coverage totals are historical; they do
not certify the changed sources. Coverage and production gates remain open.

### Inspectable checks [SECURITY-CHECK-PROVENANCE]

- [x] Keep inventory-only and unverified detection areas hidden; delivered
  macOS setting checks have real positive-warning workflows.
- [ ] Make every selected observation/finding expose its actual check outcome,
  source/database, version when recorded, exact subject, time, supporting evidence
  and execution gaps. Four focused src/osprey/package/history/import drill-down
  regressions pass; full/native verification remains open.
- [x] Keep history/imports explicitly unverified and bind selections to both
  area and record identity. The failing identity-collision regression now passes.
- [ ] Verify that disclosure alone issues no scan/network requests. Never turn
  metadata collection, developer tests, HTTP success or zero matches into a pass.

Missing database revisions must say **Not recorded**. Local signature and setting
checks must explicitly say when they use no vulnerability database.

This table is the current delivery boundary. A rendered screen or passing fixture is not a completed security feature. [Implementation status](implementation-status.md) records the code audit and actual verification.

| Feature | Working now | Unfinished / UI policy |
| --- | --- | --- |
| Overview | Aggregates implemented observations and review rules | Describe implemented checks; no safety verdict, green zero-warning result or catalog of absent features |
| Apps | Signature inspection and typed NVD applicability workflow; 14 focused NVD controls pass on GC/ARC | Hidden pending publisher identity, CPE profile/corpus and complete repository acceptance |
| Processes | PID/start-time snapshot and matched running-app metadata | No malicious behavior detector or warning rule; hide entire screen |
| Startup | Launch plist collection and hidden-path review rule | No comprehensive persistence detector or proof of execution |
| Files | Chosen folder's immediate hidden entries | No malware/content scanning or warning rule; hide entire screen |
| macOS settings | SIP/SSV/Gatekeeper command observations | No Vigil active protection; settings cannot establish device safety |
| Packages | Receipt parsing, internal Homebrew/OSV, curl vendor and initial reviewed NVD discovery | Trusted multi-source assessment and downstream build applicability remain incomplete; keep screen hidden |
| Network | One-time local socket snapshot | No traffic threat detection or warning rule; hide entire screen |
| Permissions | Static manual guidance internally | Actual grants/use unobserved; hide screen until implemented |
| Advisories | Catalog parsing/import, authenticated NVD correlation and provenance controls pass internally | Full freshness/package/device acceptance remains open; keep hidden |
| Review/history/integrity | Finding decisions, snapshots, selected-file hash comparisons | No malware verdict, trusted clean baseline or current-state guarantee |
| iPhone | Imports Mac observations | No iPhone scan; hide unavailable inventories and retain explicitly unverified historical warnings |
| Optional AI | Approved text-only requests; previewed local client handoff [AGENT-HANDOFF] | GC/ARC recovery workflow and native panels verified; client authenticity/draft acceptance pending; answers cannot establish safety |

- [x] Verify hidden routes and imported/history filtering with Osprey workflow regressions: the focused protection/safety run passed all nine tests, including warning preservation. Full-suite/CI gates remain open.
- [ ] Verify all retained screens expose limits even with available collection and empty filters.
- [ ] Build and inspect the corrected native bundle; an older running app is not evidence of this change.
- [ ] Implement and independently verify package identity/version advisory matching for every trusted source. Packages and Advisories remain hidden until trusted-source and applicability acceptance [SECURITY-ADVISORIES-KEV-IDENTITY]. Retain the passing causal curl discovery regression and its aggregate-empty control; they do not complete the remaining source adapters.
- [ ] Implement actual permission observations with explicit platform coverage before restoring Permissions.
- [ ] Meet strict application/native coverage and CI gates; neither is currently fully passing. [UI-HOST-SIMULATOR-MEMORY] Verified explicit runtime selection passes five unchanged controls and the actual default 71-case run. [UI-TESTING-NATIVE-COVERAGE] Four unchanged controls pin the two false-green counter failures; strict iOS coverage is now required in CI and correctly fails at 1,061/1,569.

## Process assessment gate [SECURITY-PROCESSES-CONTEXT]

Startup quarantine [SECURITY-COLLECTORS-RECEIPTS]: both missing/bad bulk-reply
regressions failed; the genuine empty control passed. Startup was hidden while
the guard was built and is delivered again now that malformed replies stay partial. The generated request-contract guard
is implemented and its quarantined Mac bundle builds; restoration awaits full
bulk/history/bounds verification. Native false-absence after access denial is
fixed and passes 36 Mac / 34 simulator tests. No missing-feature banner is added.

Running receipts [SECURITY-COLLECTORS-IDENTITY-RUNNING]: the full-snapshot
regressions confirmed failed/malformed enrichment became available and invented
background/frontmost state. Both negative cases failed; empty/integer-time
controls passed. The decoder now validates identity, flags, policy and unique
PIDs; failure retains raw processes as partial with a retry reason. All three new
cases and the complete pipeline pass together (11/11). The older expectation of
available coverage after an NSWorkspace error now requires partial coverage and
the exact error/retry reason; all other assertions remain. Full CI is unaccepted.
Startup bulk-receipt controls are included in the passing 226-case GC/ARC suite.
App/test/hunt analysis
and package/model checks pass without warnings. Restoration remains open.

Keep Processes hidden until it provides validated executable identity, helper-tree
context and tested review rules. Spotify documents CEF in its desktop client;
multiple helpers/renderers alone are not evidence of malicious behavior. Group
by verified paths/signatures and observed ancestry, not display names alone.
A parent PID or process count cannot establish safety or compromise. Require
benign multi-process controls and spoofed-name/unverified-identity regressions
before restoration; no arbitrary helper-count threshold or name whitelist.

## Trusted package sources: blocking release gate [SECURITY-PACKAGES-SOURCES]

**Packages remains hidden.** [Concrete installed-scanner acceptance](cve-tools.md) records the verified offline tool and unshipped integration [SECURITY-MACHINE-CVE-TOOLS]. The internal user-approved Homebrew/OSV adapter is
implemented and its affected-version regression passed, but it does not meet the
required trusted multi-source coverage. Do not re-enable the screen on that basis.
A provider list, an aggregate database, successful JSON parsing, or a lookup of
already-known CVE IDs is not evidence of independent package advisory discovery.

The independent curl vendor adapter passed its missing-request, metadata,
withdrawal and disclosure workflows. Before concurrent src/osprey/NVD edits, ordinary
and instrumented runs passed 113/113; application coverage was 1,721/1,830
(94.04%), not 100%. The current NVD worktree is not covered by that evidence.

### App/NVD accuracy stop [SECURITY-APPS-VULNERABILITIES-NVD-ACCURACY]

This original containment preceded the restored Apps route described above. `make _nvd-accuracy-check` remains a required CI prerequisite. The
original three accuracy regressions and two subsequently failing version tests
now pass. The expanded 13-case probe runs the production evaluator under GC
and ARC: prerequisites require positive observations, literal versions remain
literal, unsupported ordering stays unknown, CPE qualifiers constrain matches,
and AND/OR/negation retain target evidence. New typeDiagram-generated truth,
proof, context and page-assessment models provide one implementation.

Two full approval/signing/HTTP/disclosure workflows verify that confirmed CVEs
survive beside uncertain candidates, and all-uncertain pages cannot conclude
clear. Internal component composition retains those workflows while production
navigation was closed during these original regressions. Current production-navigation acceptance is tracked above.

The new interrupted-pagination workflow reproduced a separate false negative:
after one confirmed CVE, a second-page timeout changed the result to failed,
replaced its vulnerability rule and omitted the finding. All three assertions
failed; the no-confirmed-match control passed. The fix preserves confirmed CVEs
and counts the request problem as incomplete coverage. Both focused workflow
regressions now pass. The broad pre-fix run passed 128/129; its native build
predates this fix. Fresh final-source CI and build acceptance remain pending.

- [ ] Verify the consolidated full suite, analyzer, builds and strict coverage.
- [ ] Independently validate the full CPE applicability profile, escaped and
  wildcard attributes, per-product version policies and real advisory corpus.
  Unsupported inputs currently stay unknown; these probes do not prove full
  NIST conformance.
- [ ] Accept publisher/product identity and version/build authentication; the
  internal signed-requirement stage exists, with browser/Apple bindings and receipts.
  Three original focused workflows passed; remaining signer evidence and full/platform acceptance are open. The current restored route records unsupported identities explicitly.
- [ ] Complete per-source provenance, targeted recovery and trusted-source
  acceptance before restoration. The earlier 113-case snapshot is historical.

No missing-feature notice is added to the UI, and this gate's success alone
does not permit restoring the screen.

| Trusted source | Required role | Current implementation |
| --- | --- | --- |
| Vendor/CNA advisories | Authoritative affected builds, fixes, withdrawal and conditions | Internal curl full-feed discovery implemented; upstream matches remain review leads pending downstream build verification. Other vendor/CNA adapters remain open |
| Homebrew | Installed source/version/revision identity and backported fixes | Internal explicit `brew vulns --json` adapter; unsupported/revision-ambiguous versions remain unchecked |
| OSV | Exact ecosystem/repository advisory discovery | Queried by the internal Homebrew adapter; an empty result is insufficient for a multi-source verdict |
| GitHub Security Advisories | Independent reviewed repository/ecosystem discovery and withdrawals | [SECURITY-PACKAGES-SOURCES-GITHUB] Reviewed Yarn discovery, pagination, withdrawal clocks, stale-request reset and source provenance pass in the 219-case published-v0.29.0 run. Four focused ARC accuracy workflows additionally prove range boundaries, budgets and uncertain repository identity. Three nominal signatures retain the workaround for Osprey #329. [UI-EFFECTS-HTTP-HEADERS] Header controls pass in Mac/iOS suites. Full changed-source coverage, source-profile breadth, installed-build and final UI acceptance remain open |
| CVE Program | CNA records and applicability/withdrawal cross-checks | [SECURITY-PACKAGES-SOURCES-CVE] Metadata/parser controls pass. [SECURITY-PACKAGES-SOURCES-CVE-CONFLICT] Current-ID attestation and rejection retention pass after causal failures; retry fixture uses the actual ticket. [SECURITY-PACKAGES-SOURCES-CVE-CONTINUE] Nineteen combined GC/ARC cases pass, including 65-ID completion, stale refusal and cancellation. Thirteen native envelopes pass five Osprey assertion cases with unchanged frozen inputs; this is functional proof, not ownership/soak acceptance. CNA affected-build applicability remains unimplemented |
| NIST NVD | Independent canonical CPE applicability, versions and enrichment | [SECURITY-PACKAGES-SOURCES-NVD] Reviewed zlib discovery passes four GC/ARC workflows. [SECURITY-PACKAGES-SOURCES-NVD-OPENSSL] Exact core OpenSSL 3 discovery and CVE warning links pass unchanged after 18 and five causal failures. All 226 cases pass GC/ARC; source/precision controls pass 15 GC/ARC cases. [SECURITY-PACKAGES-SOURCES-NVD-FRESHNESS] Three receipt-age/identity workflows fail 43 assertions before guards and pass unchanged in ARC; all 226 GC/ARC cases pass. Installed-build and native UI acceptance remain open |
| CISA KEV | Evidence of known exploitation for matched CVE IDs | Catalog parser exists internally; package correlation requires executed NVD configuration proof. Its workflow acceptance remains pending |
| Other vendor, CERT and ecosystem feeds | Add to an explicit provenance-reviewed registry as applicable | Not implemented; never silently count an unregistered source as checked |

- [ ] Generate typed source identity, coverage, freshness, provenance and failure models from typeDiagram.
  Source-kind, outcome, definition and receipt models are now generated and
  integrated, together with exact-identity/freshness boundary controls. Two
  consent/completion/Review component workflows passed in isolation and are
  registered in the main suite. Source fetching, authentication, applicability
  and persisted source-specific recovery are still incomplete; this item remains
  open. The earlier isolated 7/8-line measurement reproduced upstream #296.
  The integrated workflows pass in the v0.23.0 100/100 full run; application
  coverage is 1,601/1,703 lines (94.01%). No gate was weakened.
- [ ] Implement independent discovery where authoritative identity mappings exist; report unsupported mappings as incomplete.
  Curl's full public vendor feed now follows an approved aggregate check
  [SECURITY-PACKAGES-SOURCES-VENDOR]. The missing-request regression failed
  before the fix and passes afterward. A separate Osprey probe rejected the
  actual feed's legitimate two-component historical versions before correction;
  `make _vendor-source-check` now accepts the current full feed and discovers
  upstream 8.4.0 advisories independently. These are review leads, separate
  from Homebrew patch/build applicability. Disclosure, malformed metadata,
  withdrawal and full-suite verification remain in progress; this is not
  completion of vendor coverage or permission to restore Packages.
- [x] [UI-EFFECTS-HTTP-BOUNDS] Reproduce an oversized unfinished response waiting
  for completion before rejecting. Stream within the byte budget, cancel on
  exit and preserve previous output on failure. The exact-limit control passes.
- [x] Reproduce a trickling response bypassing the requested total deadline and
  publishing late output. Set the whole-resource timeout, retain the inactivity
  timeout and return the typed requested timeout. All four loopback TLS cases
  pass against unchanged production native code; the gate is required by CI.
  Apple documents [streamed bytes](https://developer.apple.com/documentation/foundation/urlsession/bytes(for:delegate:))
  and the separate [resource timeout](https://developer.apple.com/documentation/foundation/urlsessionconfiguration/timeoutintervalforresource).
- [x] Reproduce malformed UTF-8 replacing prior HTTP evidence with repaired text.
  Reuse the strict decoder; invalid bytes retain prior output and valid multibyte
  text remains unchanged. All 32 native tests and six real TLS cases pass.
- [ ] Complete iPhone/device and sustained resource/cancellation assessment;
  Mac loopback acceptance does not prove every platform or total process memory.
- [ ] Deduplicate CVE/GHSA/vendor aliases without conflating unrelated or withdrawn records; preserve conflicting applicability for review.
- [ ] Verify vendor-positive/aggregate-empty, patched revision, wrong identity, withdrawn advisory, stale feed, timeout, rate limit and benign controls through Osprey workflows.
- [ ] Make per-source missing checks and exact recovery visible; failed/unavailable sources cannot clear a package. The resolver now retains existing vulnerability warnings on aggregate absence; this guard is not multi-source completion.
- [ ] Verify an approved real scan and native UI. No installed inventory is sent from this coding session without explicit disclosure approval.
- [ ] Mark Packages complete only after this gate passes; until then keep its entire screen hidden. Never substitute a single-CVE hard-coded rule or “all trusted sources checked” copy for this work.

## Known exploited vulnerabilities installed [SECURITY-ADVISORIES-KEV]

Advisories matches CISA KEV entries with the CVEs completed checks listed for
exact installed versions internally. Navigation remains hidden pending acceptance.

- [x] Generate the `KnownExploited` rule from typeDiagram and give it a title, advice, NVD citation and resolution.
- [x] Record OSV's own outcome and every alias on Homebrew records, so a CVE keyed under an OSV ID still matches.
- [ ] [SECURITY-ADVISORIES-KEV-IDENTITY] Require authenticated subject/query proof, preserve partial discoveries and prevent unchecked outcomes clearing warnings. Both causal identity regressions pass on GC/ARC; authenticated positive/partial controls pass on GC/ARC. Current-source filtering fixes all six stale/failed assertions; unchanged workflow passes on GC/ARC. Elapsed-time and late-failure probes [SECURITY-ADVISORIES-KEV-FRESHNESS] failed causally (six assertions); both original observation-age regressions now pass unchanged on GC (zero skips). Empty-inventory clearance failed three assertions; the positive-check guard and all three age controls pass unchanged on GC/ARC. Package failure/retry disclosure failed twelve assertions; unchanged GC/ARC verification now passes all six operational scenarios. Genuine zero-inventory execution proof, ARC controls and full changed-source acceptance stay open.
- [x] Match the stored catalog again whenever the app check, package check or a new catalog is stored.
- [x] Show the match, catalog version and CISA's required action under Checks performed, and state what was compared in the section reason.
- [ ] Reverify all KEV workflows after identity and applicability corrections; historical three-case passes do not certify current accuracy.
- [ ] Restore Advisories only after accuracy and full acceptance. The thirteen-case quarantine guard passes; no restoration is accepted.
- [x] Rebuild and inspect quarantine in the actual Mac app: the 16:20 snapshot hides Apps, Packages and Advisories, preserves warnings and permits settings evidence drill-down. This is not detector restoration.

## Ownership and source layout [DELIVERY-OWNERSHIP]

This repository owns the security domain, features, the native backend, extension targets, deterministic fixtures, integration tests, release tooling and deployment documentation. Osprey Native and compiler/runtime defects belong upstream in Osprey with regression tests; Vigil consumes external packages and a released compiler, never compiler sources or an enclosing developer checkout.

| Path | Language and responsibility |
| --- | --- |
| `target/osprey/registry/@osprey/native/` | Osprey: the `@osprey/native` package shipped in the pinned Osprey release: centralized store, signals, regions, typed `Node` components, event resolution, capability effects, theme types and protocol encoding; its own suite lives with it upstream |
| `src/osprey/src/` | Osprey: evidence model, collectors' parsing and orchestration, rules, findings, retention, integrity, advisories, agent contract, theme values and every screen |
| `src/osprey/tests/` | Osprey: domain and workflow assertions driven through `start`/`dispatch` with fixture handlers |
| `src/swift/Sources/OspreyNative/` | Swift: generic library runtime, protocol decoding, region store, SwiftUI renderer and mechanical capability adapters; no Vigil vocabulary |
| `src/swift/Sources/VigilApp/` | Swift: entry point and bundled resources only |
| `src/swift/Tests/OspreyNativeTests/` | Swift: protocol, renderer, region store, adapters, packaged launch and signing |

The reference model is Osprey's macOS storage example; the framework generalises its boundary rather than copying its stringly typed node builders. The framework is the `@osprey/native` package in Nimblesite/osprey; Vigil uses Native and its Graphics/JSON dependencies from the published release that `scripts/osprey-toolchain.sh` pins and verifies [UI-PACKAGE-PIN]; and every change to it is made upstream. Preserve upstream MIT notices and inventory third-party licenses. The product's license, name and ownership metadata are release decisions.

## Milestone order and acceptance [DELIVERY-MILESTONES]

### Gate A: platform, distribution and runtime feasibility

- [ ] Record supported OS/device baselines; start Mac Apple silicon, add other architectures only with verified toolchain support. Match iOS minimum versions to the tested native framework APIs.
- [ ] Request/prove ES entitlement eligibility and a signed install on a stock Mac; document user approval, privacy access and supported event coverage without disabling SIP.
- [ ] Prototype the chosen Network Extension provider, prove process attribution and install/recovery; independently assess App Store eligibility and iOS URL-filter/tunnel constraints against current Apple tables.
- [ ] Produce a store-ready capability profile and a direct-distribution profile. Do not defer this decision until marketing or silently remove anti-spyware protections to pass review.
- [ ] Pin failing tests for runtime ownership/lifetime limitations, then implement a supported bounded-memory embedding contract. Verify Unicode, scalar ABI, copied inputs/outputs, disposal and repeated dispatch through Mac/iOS libraries.
- [ ] Deliver reproducible evidence: signed install/uninstall logs, permission-denied results, ABI suite and an allocation soak report. Unavailable ES means a clearly labeled read-only beta, not a continuous-protection launch.

This gate is first because a native framework cannot make unavailable privileges or unsafe long-running memory behavior disappear.

### Gate B: framework and ergonomic authoring

- [x] Implement the centralized store, signals, keyed regions, typed `Node` components, framework-issued event IDs, typed capability effects and the versioned protocol ([framework contract](ui-framework.md)). Prove each against the current compiler on the Mac slice.
- [x] Port UI composition and existing workflows to Osprey; reduce Swift to generic backend bindings. This completes the language migration only; the safety audit above governs feature availability.
- [ ] Deliver navigation, collections, forms, command menus, themes/localization, accessibility and lifecycle as framework components, not per-screen host branches.
- [ ] Run a second consumer through the same framework. Prove that adding a feature does not require editing renderer internals.
- [ ] Pass keyboard/VoiceOver, IME, live-update edit preservation, multiwindow, iPhone/iPad adaptation and large-list tests. Measure authoring boilerplate and revise the API until shared mechanisms replace it.

### Gate C: local read-only Mac investigation

- [ ] Build inventory/signing, running src/osprey/process, launch persistence and scoped metadata collectors with explicit coverage states.
- [ ] Implement permission distinctions, sandbox evidence, hidden-file context and trusted writable-configuration baselines.
- [ ] Implement local evidence storage, retention/migrations, deterministic findings, counterevidence, suppression and export.
- [ ] Deliver synthetic spyware/persistence scenarios and a substantial benign developer/business-workstation corpus. Each detection rule must have an independently asserted positive and negative case.
- [ ] Demonstrate every initial workflow without AI, cloud authentication or network availability; cached feed age remains visible.

### Gate D: production anti-spyware monitoring and intelligence

- [ ] Add approved ES collection with loss accounting, resume/restart reconciliation, bounded queues and process identity validation.
- [ ] Add authenticated, versioned advisory/rule snapshots and verified package/version matching, including Homebrew provenance and services.
- [ ] Build process/persistence/signing/file/network correlation for the threat scenarios in [the specification](specification.md). Distinguish observed evidence from inferred intent.
- [ ] Tune on labeled benign/attack fixtures, record false positives and missed scenarios, and require independent technical review of detection logic and coverage claims.

### Gate E: network protection and response

- [ ] Ship observation mode first; validate destinations and attribution under VPNs, QUIC, encrypted DNS, proxies, shared hosting, sleep and fast process churn.
- [ ] Implement explicit scoped rules, precedence, expiry, local approval, identity revalidation, rollback and collector-health UI.
- [ ] Test failure policy, captive portals, business-critical app exclusions, uninstall/recovery and restart behavior. Changes must leave an auditable outcome and verified postcondition.
- [ ] Independently assess any additional containment/quarantine functionality before adding it; no blanket process-killing or hidden-file cleanup feature qualifies as spyware remediation.

### Gate F: optional NIMBLESITE agent
- [ ] [AGENT-HANDOFF] [UI-EFFECTS-URL-QUERY] Finish installed-client draft receipt verification. Osprey preview, both-client requests, missing-handler recovery, unchanged-warning and specific protection-context workflows pass; Mac/simulator transport checks pass. Actual preview/buttons are verified; recipient draft contents remain unverified.

- [ ] Retrieve/pin the deployed API schema; verify native HTTP auth, end-user isolation, contract hashes, errors and cancellation with synthetic evidence.
- [ ] Provision approved model configurations and a user-selectable model catalog without client operator keys or shared mutable model settings.
- [ ] Implement disclosure previews/redaction, scoped tools, citations, cost controls and reviewable action proposals. Resolve provider terms, retention and deletion/export requirements for business customers.
- [ ] Pass AI-off parity, prompt-injection, denied disclosure, wrong-evidence, replay, model-switch and provider-outage tests. No privileged operation depends on AI availability.

### Gate G: iOS and business deployment

- [ ] Deliver native iOS investigation, report import where verified, local explanations, supported prevention capabilities and explicit OS coverage limits. Test on physical supported devices, not only simulators.
- [ ] Add opt-in paired Mac findings with authenticated pairing, device approval, replay protection, minimum synchronized fields and revocation. The iPhone does not acquire the Mac's permissions.
- [ ] Specify and verify MDM-assisted deployment/approval where Apple supports it, policy distribution/signature checks, organization roles, tenant/device separation, update rings, reporting and recovery. Personal use remains independent of organizational enrollment.
- [ ] Pilot with consenting business administrators and independent security practitioners. Publish what the test cohort establishes; do not claim that experts recommend the product before they have assessed it.

### Gate H: production release

- [ ] Pass threat-model review, independent penetration test, dependency/supply-chain review and findings remediation; retain a documented residual-risk register.
- [ ] Complete accessibility/usability, bounded-memory/performance/battery, service restart, migration, recovery, support and deployment tests against release artifacts.
- [ ] Generate software bills of materials, signed artifacts/provenance, vulnerability disclosure policy, incident-response runbook and signed update/rollback safeguards.
- [ ] Complete store metadata, privacy labels/manifests, entitlement justification, reviewer instructions, usable offline mode and evidence-backed protection claims for every store edition. Obtain actual approval before saying approved.
- [ ] Complete Developer ID signing, notarization/stapling, extension lifecycle and managed installation/uninstall for the full Mac edition. Verify from a clean machine and preserve protections/availability during updates.
- [ ] Establish a published support/patch policy, monitored feed/update health, release notes and correction process for erroneous reputational findings.

## Threat and quality evidence [DELIVERY-TESTS]

Use test-first domain/native work. Required scenario classes include legitimate background agents, disguised persistence referencing a writable hidden executable, invalid signatures, changed configuration with a known baseline, stale/withdrawn advisories, denied permission collection, attributed suspicious destinations, process identity swaps, malicious input aimed at the optional agent, and interrupted remediation with rollback. Keep benign controls and errors in the same suites; do not shrink scope to obtain green checks.

Measure UI latency, scan duration, CPU, memory, energy, disk writes and event loss against fixed small/large fixtures. Set documented release budgets from the first prototype measurements, then enforce them against release builds. A bounded-memory soak includes at least 24 hours of synthetic activity, repeated scans/navigation/edits, cancellation, sleep/resume and service restarts; extend duration in business pilots. This is a proposed minimum validation exercise, not a claim of safety after 24 hours.

Application implementation runs its own Osprey rules, native collector/domain and Mac/iOS build suites; product CI gets its own explicit gates. Never bypass existing compiler CI or treat signing/build success as application acceptance.

## Future Android adapter [DELIVERY-ANDROID]

- [ ] Reuse the same Osprey feature/core/UI modules and semantic protocol through the existing Android C ABI/JNI pattern.
- [ ] Implement native Kotlin presentation for the accepted component contracts, preserving interaction/accessibility behavior.
- [ ] Research Android permissions, package visibility, VPN exclusivity and Play distribution separately; test actual device capabilities and label differences.

Android is a portability proof and later product target. It does not introduce a nonnative Apple UI layer or delay Mac/iOS release.

## Current delivery checkpoint

The October 2026 investigation slices (inventory, review queue, snapshots and retention, finding lifecycle, selected-file baselines, socket observation, permission guidance, receipt parsing, KEV research and the optional end-user NIMBLESITE client) were first written as Swift and have been ported to Osprey on the Osprey Native framework; the iPhone edition imports Mac reports through the document picker, and the application's suites drive every page, action group and completion through `start`/`dispatch` ([DELIVERY-TESTS]). [Implementation status](implementation-status.md) records what has been verified, and the measured line-coverage result and remaining compiler limits (Osprey #291 and #296). Do not replace remaining work with gallery pages, fake data, permissive provider shells or unchecked “complete” boxes.

## Website publication [WEBSITE-DELIVERY]

Implement the local Eleventy publication under [WEBSITE], with the shared prose
layout, responsive journal grid and a captioned walkthrough of implemented checks. Validate generated
links, asset references, the raw CSS budget, and the Osprey analyzer/CI. Before
publication, verify desktop/mobile layout, keyboard navigation, VoiceOver,
reduced motion and video/caption playback in a browser. The old film and link are quarantined, with media excluded from output: at 00:28 it promotes hidden Apps controls. Replace it. Verify the replacement against the delivered UI and
hosting privacy policy. Public deployment has not occurred; a verified public documentation origin remains required before distribution.

### Investigation guidance [WEBSITE-GUIDANCE]

Use the website field guide for warning meanings, recovery instructions and all workflows. Keep per-state recovery visible on the overview and evidence page ([SECURITY-COVERAGE-NEXT]); link to the shared guides rather than duplicating long explanations. Verify Osprey workflow assertions, analyzer, measured application coverage, website build/links, and native layout. A published documentation origin remains a delivery prerequisite; local edits do not publish the repository source links.

- [ ] [UI-TESTING] Bring native backend coverage from Mac 1,255/1,764 and simulator 1,050/1,549 to 100% with
  meaningful interactive renderer/adapter scenarios; current Swift pass counts do
  not prove every platform path. [UI-HOST-AUTHORIZATION] The latest isolated 71-case gate passes 69 native tests but macOS requires authentication before UI automation initializes; keep the original gate failed until authorized execution succeeds. Keep application workflow assertions in Osprey.
- [ ] [WEBSITE-GUIDANCE] Configure and publish the documentation origin with explicit
  authorization, then replace interim repository-source destinations and verify
  every native guide link on Mac and iPhone.

## Protection status accuracy [SECURITY-PROTECTION-UNKNOWN]

Periodless-status follow-up: two new full workflows failed on the actual
periodless authenticated-root output format: disabled produced no warning and
enabled could not resolve a prior finding. The local Apple command reports
`Authenticated Root status: enabled`, and its binary contains the `%s` format
with both state values. Two exact matches have been added without broadening
the contradictory/custom-output handling. The unchanged regressions, earlier
protection cases and both drill-downs pass together (9/9). The historical
`make ci` run on the published v0.23.0 compiler completed its toolchain, real TLS,
analyzer, model/package and bounded-file prerequisites. Native interaction
and instrumented acceptance remain pending; ordinary workflows pass 132/132.

Command receipt follow-up [UI-EFFECTS-COMMAND-RECEIPTS]: a new failing regression
proved missing/wrongly typed command metadata defaulted to successful exit status.
The result decoder now returns a typed failure before parsing its output. Both
focused receipt cases pass, including valid-success and failed-command controls.
The full rescan regression passes and retains a disabled-protection finding
across malformed enabled output. It also passes in the 132-workflow ordinary run.

Confirmed regression: unknown protection output was interpreted as not disabled
and could resolve an earlier warning. The fix accepts only exact known statuses;
unknown output stays unassessed with partial coverage and recovery text. The
original regression is retained in `src/osprey/tests/protection.ospml`, with enabled,
disabled, malformed and collection controls. Those assertions remain unchanged.
The current nine focused workflows and all 132 ordinary workflows pass; strict
coverage and native interaction remain open. Package multi-source assessment
remains incomplete and its screen stays hidden.

## Completion correlation [SECURITY-COLLECTORS-COMPLETIONS]

Installed compiler acceptance is pinned by `make _toolchain-check`
([DELIVERY-RELEASE-TOOLCHAIN]) in addition to every existing CI gate. The initial
v0.23.0 CI candidate (`6f411f6e`) passed all ten toolchain checks. That historical publication blocker
is superseded by the verified published compiler b828868a; see the current
acceptance section above.
Canonical analysis and Mac bundling pass, but real launch and the frozen GC
suite initially crashed in socket formatting. The minimal #317 type annotation
passes its permanent regression in GC/ARC and restores actual Mac snapshot and
Overview/settings/Review navigation. The frozen v0.23.0 suite completes with
100/100 passing after correcting the completion-ticket fixture, with
1,601/1,703 application lines covered (94.01%). CI stops at strict coverage. No gates or detection requirements are weakened.
The historical v0.22.0 installation failed all Apple targets.
Do not mark toolchain delivery done until the actual release passes the check
on a clean installation. The earlier full-run handle disappeared without output;
the replacement full-suite/coverage run and its evidence are tracked in
[release readiness](release-readiness.md).

The isolated Osprey regression in `src/osprey/tests/unsolicited.ospml` failed: all
four safety assertions confirmed that an unrequested same-generation package
completion changes the review state, resolves a saved vulnerability warning,
requests `save:latest`/`save:findings`, and writes the package section. The
baseline assertions passed, including absent disclosure consent. This is a
release-blocking false negative. A candidate fix now requires the outstanding
generation/stage ticket, consumes it before routing, and registers the history
listing as outstanding. The unchanged isolated regression now passes: one test,
none skipped. The official Osprey 0.22.0 full-suite attempt failed at linking
before tests executed and produced no coverage evidence. A separate repeated-
inspection regression confirmed reused request IDs: two focused capability
workflows failed with five safety assertions, including an absent warning after
a genuine signature-verification failure. The candidate fix gives supplements
a fresh generation and rejects counter exhaustion with explicit recovery.
The two unchanged workflows now pass alongside a counter-exhaustion control:
three focused tests passed, none skipped. The redundant pre-fix UI diagnostic
was stopped without a result. The frozen full suite now verifies these completion
paths, including the UI-level repeated-inspection case and package-resolution
guard. The historical pre-drill-down CI-candidate run reached 100/100 passing and
1,601/1,703 lines (94.01%). Current published-source results are recorded above. The corrected fixture passes; strict coverage still fails. The same-release core runtime-location workaround is documented
in [the framework contract](ui-framework.md).

- [x] Verify the new unsolicited-result regression in isolation before changing
  production code. It must preserve a saved package warning when no check was
  requested, keep disclosure approval off, and issue no writes or save requests.
- [x] Verify the candidate request-correlation fix and prove legitimate, stale,
  cancelled and repeated completion behavior without bypassing disclosure
  approval. The original regression is unchanged; three additional Osprey
  workflows in `src/osprey/tests/correlation.ospml` passed in the frozen full suite.
- [x] Prove separate inspection identities, rejection of an earlier success,
  visibility of a genuine signature failure, and exhausted-counter recovery in
  `src/osprey/tests/inspection-ticket-core.ospml`: three focused tests passed.

Execution assumption: the user's release-preparation instruction and explicit
instruction never to ask questions authorize proceeding with the candidate fix
after reporting the verified false negative. This overrides the skill's separate
acknowledgment question; it does not alter the requirement to verify the failure
before changing production code or permit an unverified release.
