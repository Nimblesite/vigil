# Osprey Native in Vigil [UI-FRAMEWORK]

**Status: implementation contract.** Vigil is an Osprey application. Its screens, state, workflows and policy are Osprey, composed with the reusable **Osprey Native** framework, the `@osprey/native` package shipped in the pinned Osprey release. Swift is a thin native backend: it renders the framework's typed description with SwiftUI controls, delivers events and performs mechanical platform capabilities. No Flutter, browser shell, Dart or JavaScript runtime belongs to this architecture.

The package's README defines the framework contract: centralized state [UI-STORE], signals and reactivity [UI-SIGNALS], regions [UI-REGIONS], typed components [UI-COMPONENTS] and splitters [UI-COMPONENTS-SPLITTER], bindings and events [UI-EVENTS] with the closure blocker [UI-CLOSURE-BLOCKER], effects and capabilities [UI-EFFECTS], theme [UI-THEME] and protocol [UI-PROTOCOL]. Vigil's code cites those IDs where it implements them; this document records how Vigil consumes the package and the parts Vigil owns: the Swift backend, diagnostics, the memory boundary, testing and acceptance.

## The installed package [UI-PACKAGE]

[UI-PACKAGE-PIN] `scripts/osprey-toolchain.sh` pins the published Osprey release named
in `scripts/osprey-version` by its archive SHA-256 and extracted tree digest, and
installs it into `target/osprey`: the compiler, its Apple runtime archives and the
Native, Graphics and JSON packages the release ships under `registry/@osprey`.
Application, test, hunt and generated consumer projects use those three package
source roots directly; nothing is copied or vendored, and no Osprey checkout or
commit is ever a build input. `make _check` re-verifies both digests, so a
missing, altered, extra or symlinked file fails closed.

## How Vigil uses the contract

- **One action union.** The encoder is instantiated at one action type ([UI-SIGNALS] constraints #277 and #278), so Vigil's one `Action` groups bindings by the value they deliver (`Press`, `Edit`, `Turn`, `Size`), each group a union per feature, and every handler matches its group exhaustively. A value that still reaches the wrong group raises a visible alert ([UI-EVENTS]).
- **Slices.** The small slices (`Route`, `Focus`, `Query`, `Activity`, `Scan`, `Review`, `Archive`, `Prints`, `Assistant`, `Demo`, `Phone`, `Clock`, `Columns`) round-trip in the opaque state; evidence sections, the opened snapshot and the imported report are host-held and fetched through `Slices.fetch`, answered by the `vigil_slice` import in the native build and by fixtures in tests ([UI-STORE]).
- **Splitters.** Vigil keeps two widths in its `Columns` slice: every inspector beside a list shares one, and the history's snapshot list has its own ([UI-COMPONENTS-SPLITTER]).
- **JSON.** Protocol text is produced only with Osprey's built-in `Json` type and `jsonEncode`/`jsonDecode` (Osprey #271). Vigil has no JSON escaper or serializer of its own.
- **Capabilities.** Vigil's tickets carry the scan generation and stage (`scan:3:ps`), so completions of a stopped or superseded scan never change state ([UI-EFFECTS]). Store files are written with data protection until the first unlock after boot, so a locked screen never refuses a save. On iOS `ChooseFile` is the document picker, which copies the chosen file into the app's temporary folder, and `SaveFile` is the share sheet; `ChooseFolder` and `Reveal` are refused there with a typed error.
- **Exports.** The library exports `int32_t osprey_main(void)`, `const char *osprey_app_start(const char *context)` and `const char *osprey_app_dispatch(const char *state, const char *event)` (the `app` namespace of [`src/osprey/main.ospml`](../src/osprey/main.ospml)) and imports `const char *vigil_slice(const char *key)` ([UI-PROTOCOL]). Host result shapes are decoded in [`src/osprey/src/results.ospml`](../src/osprey/src/results.ospml): `run` returns `{status, stderr}` with stdout in the named slice; `list-directories` writes `{paths:[{path, error, missing, truncated, entries:[{name, path, directory, link, hidden}]}]}`; `read-plists` writes `{files:[{path, error, values, suffixed}]}`; `read-texts` writes `{files:[{path, error, text}]}`; `fingerprint` returns `{path, sha256, bytes, device, inode}`; `store-read` returns `{found}`; `store-list` returns `{names}`; `http` returns `{status}` with the body in the slice; `running-applications` returns `[{pid, launched, active, hidden, policy}]`; the panels return `{path, cancelled}`.

Command adapters validate required members before process launch, including
the explicit `plist` boolean and output slice [UI-EFFECTS-REQUEST-VALIDATION].
`RunValidationTests` pins missing/mistyped refusal without process effects;
omitting `plist:false` is incompatible with this pinned wire contract.

Capabilities receive a stable input-slice snapshot. Output slices are published
only by their live successful completion, immediately before dispatching that
event; cancelled, superseded and failed work cannot publish staged output
([UI-EFFECTS-RECEIPT-OWNERSHIP]). `make _native-dispatch-check` calls the actual
Mac app archive with synthetic complete/partial protection completions. Fixture
construction and assertions are Osprey; its C host only bridges the ABI. This
checks native dispatch, not device interaction or complete detector efficacy.

Compiler notes that belong to Vigil rather than the package:

- **Osprey #329.**
  The type-checked GitHub workflow fails in `Facts.get` code generation until
  `GithubData.candidate`, `GithubData.value` and `GithubPage.matches` have nominal
  signatures. The identical six GC cases then pass without skips. A standalone
  empty/nonempty reader reduction passes; the remaining reproducer includes the
  workflow context. ARC/accuracy and strict current-source acceptance remain open.

- **Osprey #309.**
  The frozen `44e9090f` application analyzer passes, but a native sample records
  508/509 samples in redundant-annotation proof rebuilding through
  `infer_checked_with_rejection` [DELIVERY-ANALYSIS-COST]. The separate `758cb181`
  full-suite compilation was sampled in code generation (658/661 samples), not
  the warning pass; all 206 GC/ARC/instrumented cases subsequently pass. Preserve both cost diagnoses; neither sampling result is a
  terminal timeout, detector failure or permission to suppress checks.
- **Osprey #328.**
  `--check` returns success for warnings. Until an opt-in compiler error mode
  ships, `scripts/osprey-check.py` streams every diagnostic and rejects warnings
  [DELIVERY-ANALYSIS-WARNINGS]. All src/osprey/test/hunt entries and subsequent SDK/model
  drift checks remain mandatory. Seven CLI permutations preserve compiler errors,
  benign zero-warning output and fail-fast behavior; four warning cases failed
  causally before the wrapper. This adapter never suppresses diagnostics.
- **Osprey #293.** A record update whose new field value is a list literal holding a record, `prints(observedPrint = [observed])`, segfaults at runtime on every memory backend, after reading the record's strings back as null or neighbouring memory; `--check` and codegen accept it. A constructor with the same literal and `listAppend [] observed` both work, so Vigil writes the latter (`Fingerprints::hashed`), and the integrity suite is the regression. Osprey's symbolic bug hunter found the defect on the twelve-line repro in under a second, and the fix is on branch test/spec-enforcement-coverage, unreleased.
- **Osprey #288.** Release 7aa2f553 hangs when `Stages::files` loses its completing arm; the arm stays, with a comment.
- **Osprey #289.** Every export of the application carries a `(** ... *)` documentation comment; the `undocumented-export` warning shipped upstream in b3bdd6dd, after release 7aa2f553, so `make _check` on a development build is what proves the suites and the application warning-free until a release carries it.
- **Osprey #296.** Coverage misses the first line of a function run only through a function value from another file, so `Launch::init`, `Regions::render` and `Slices::save` read as uncovered on their header line although every envelope runs them.

- **[Native partial dispatch regression](compiler-native-dispatch.md).** The
  inferred collection-comparison helper crashed through the actual Mac ABI.
  Its explicit `(List<ui::SliceWrite>, Section) -> int` annotation passes the
  unchanged complete/partial native controls and a real Mac launch. A smaller
  standalone reduction passes. Osprey #320
  records the confirmed integration after the authorized CLI filed it.
  The permanent native gate remains required by `make test`/`make ci`.
- **Osprey #317.**
  v0.23.0 inferred structural-row formatting crashes in `Sockets::socket` during
  both the GC suite and actual macOS ARC dispatch. `src/osprey/src/observe.ospml` keeps
  the minimal explicit `(SocketScan, int) -> Evidence` annotation. The permanent
  `socket-runtime.ospml` regression failed with exit 139 before the annotation
  and passes unchanged under GC and ARC afterward. Simplified standalone
  reductions did not reproduce; the issue distinguishes integration evidence
  from a standalone compiler reproducer. The published-source suite completes without this crash (107/107 pass; strict
  coverage still fails). The rebuilt Mac app completes a snapshot and actual
  Overview/settings/Review navigation. This is limited interaction evidence,
  not memory-soak or complete detection acceptance.

## Swift backend [UI-HOST]

`make test` requires `native-interaction-check`: XcodeGen builds all 62 native
unit cases and the separate `NativeControlUITests` case. External clicks must
dispatch the exact issued state, region, revision, ordinal, value and clock;
disabled Submit must dispatch nothing. This replaces an invalid in-process
SwiftUI accessibility lookup while retaining every behavioral assertion. Direct
native UI execution independently passes those assertions with the shared
four-envelope fixture. The automatic XCUI runner's automation initialization is
still unverified; failure is a failing gate, never a skip or accepted coverage.
`scripts/native-control-preview.py` builds only a synthetic inspection host, using
temporary input/receipts; it is not a replacement for the mandatory CI test.

Historical baseline: the official Osprey 0.22.0 Homebrew installation lacks
`libosprey_runtime_macos.a`: a minimal `start`/`dispatch` project fails with the
missing-runtime error before a native archive can be produced. This is tracked
by Osprey #303.
Application and test analysis pass on that compiler, but neither analysis nor
native tests compiled with a different development toolchain prove released
native distribution. Do not copy mismatched development archives into the
official installation to bypass this blocker.

The same release also installs its core archives in `lib/` while runtime lookup
misses that location (Osprey #304).
A standalone JSON/assertion test failed at linking before a local installation
workaround and passed afterward: symlinks beside the compiler point to the
matching archives in that same official 0.22.0 installation. This does not supply
the missing Apple archives or establish application coverage.

`src/swift/Sources/OspreyNative` is generic and contains no Vigil vocabulary. It initializes the library once, calls it only from the main actor, copies every returned string immediately, keeps slices and the region store, renders nodes with native SwiftUI/AppKit/UIKit controls, maps tokens to colours, and runs capability adapters off the main thread before delivering completions back through the dispatcher. `src/swift/Sources/VigilApp` is the entry point and resources only. Swift must not filter, sort, label, validate, decide visibility, interpret evidence or compose app-specific screens. A binding that the platform sets while views are updating, such as a source list's selection, sends on the main queue's next turn, so the region store never publishes inside a view update. The Mac's disclosure measures what it reveals at zero width, so a page fits its window by the rule in [UI-COMPONENTS]; before it, an expanded disclosure of long paths made the window content thousands of points tall and the window centred it off-screen.

## Diagnostics [UI-DIAGNOSTICS]

The backend writes to the unified log under the app's bundle identifier, in three categories:

- `regions`: each envelope's patched and removed regions with their revisions and its requests; every Osprey diagnostic as an error; a failure to start or dispatch as a fault.
- `events`: control events by region, revision and ordinal; lifecycle phases; capability completions, with a failed completion as an error.
- `layout`: window content larger than its window, as a fault giving its size and position.

Region keys, revisions, ordinals, tickets, kinds and sizes are public. Control values and capability errors can hold evidence, so they are private and the log redacts them. Diagnostics also stay visible in the window. `make _logs` streams the running app's log at debug level; `log show --last 1h --info --debug --predicate 'subsystem == "local.vigil.security"'` reads recent history. Errors and faults are kept; debug traces exist only while something is streaming.

## Memory boundary [UI-BOUNDARY]

Vigil previously targeted Osprey v0.23.0. Its published Darwin compiler (`b828868a`, verified release-asset digest) ships
Apple ARC archives; all three targets compile in ARC and unmanaged (`none`)
modes, and the macOS C smoke consumer passes in both. The v0.23.0 CLI selects
ARC for Apple targets when no memory override is supplied. The generated C
header says returned strings belong to Osprey and must be copied before the
next library call. `Library` already copies immediately and must never free
Osprey pointers.

This supersedes the v0.22.0 Apple-only unmanaged-runtime limitation; it does not
prove bounded application memory. `SliceStore` still retains superseded import
buffers under the explicit
[host import contract](https://www.ospreylang.dev/spec/ioscodegen/#calling-the-host-ios-host-imports):
imported strings are not copied and must remain valid for the process lifetime.
Byte-identical writes now reuse the borrowed buffer. A failing-before/passing-after
native regression preserves stable pointers without duplicate retention; changed
values still retain previous pointers. Unicode comparison uses exact UTF-8 bytes,
so canonical equivalence cannot discard a byte-different update. All 35 native
tests and all 33 iPhone simulator backend tests pass, but this does not bound
retention across changing values.
The separate borrowed export-input copy guarantee does not authorize freeing
import results. Release requires
a demonstrated import/export ownership contract and native dispatch allocation
soak; bounded imported-string ownership is requested in
Osprey #318. The published-compiler annotated build completes a real Mac snapshot; final
Mac backend and simulator suites pass 27/27 and 25/25. Keep the #317 annotation
until direct evidence proves it unnecessary. Signals avoid unrelated slice work but cannot establish memory
safety by themselves.

## Native API migration [UI-EVENTS-NATIVE-MIGRATION]

The [native API migration report](compiler-native-api.md)
[UI-EVENTS-NATIVE-MIGRATION] records the eleven-handler change and an independent
published-compiler frame-constructor failure. A supplied package's own passing
tests do not prove Vigil compatibility. Upgrade only after actual app, GC/ARC,
native ABI and refusal regressions pass; no fake completion bridge is accepted.

## Bounded native file reads [UI-EFFECTS-BOUNDED-READ]

The generic reader opens nonblocking and refuses special files/symlinks, reads in
capped chunks, and checks cancellation before opening and between chunks. It
validates descriptor identity, size and change timestamps, then rechecks the
pathname. Fingerprints use that descriptor's identity. Read failure cannot become
a successful empty observation or a digest for a replaced pathname.

`make _bounded-read-check` compiles the real native bindings with a disposable-file
fixture. A test-only C interposer grows or replaces the file immediately after
its first stat; production code has no test hook. Both cases failed before their
fixes and pass afterward. The gate is required by `make ci`; temporary binaries,
interposer and test files are deleted. Native regressions separately cover FIFO
blocking, cancellation, invalid limits and benign/symlink/oversize controls.

### Higher-order coverage [UI-TESTING-CALLBACK-COVERAGE]

`make _callback-coverage-check` generates its synthetic models from typeDiagram,
then tests the same mapper under GC and ARC. Published v0.23.0 (`b828868a`) passes
both value assertions but reports the mapper with zero hits: helper coverage is
1/2 lines in both modes. This tighter CI gate stays failing until the compiler is
fixed. Evidence and the minimal repro are posted to
Osprey #296.
This defect explains some zero-hit headers, not every uncovered application path.
No production call shape or coverage exclusion was changed to hide it.
An independently frozen unpublished candidate (`96121521`, full digest below)
now passes the unchanged value assertions and records one mapper hit under both
GC and ARC (5/5 fixture lines). This does not change the published compiler pin
or waive the full application coverage gate.

## Testing [UI-TESTING]

Osprey tests drive `start`/`dispatch` and pure helpers with fixture handlers: signal-driven region refresh and retention, patch minimality, event resolution and stale rejection, capability request shapes, and every workflow transition. The application's suites are one project: `src/osprey/tests/main.ospml` is the entry, `drive.ospml` and `fixtures.ospml` hold the shared drivers and fixtures, `snapshot.ospml` holds the multi-step driver `Snap` (it keeps the slices the host would hold between dispatches) and the `Mac` fixtures of one machine's folders, commands and files, and each other file (`collection`, `phone`, `assistant`, `review`, `history`, `integrity`, `pipeline`, `inspection`, `supplements`) registers its cases from one `<topic>Suite ()` function that the entry calls, because a non-entry source may hold no top-level statement. `osprey test src/osprey/tests --coverage` measures the suite per source file (Osprey #291); [implementation status](implementation-status.md) records the figure. The package's own suite lives with it upstream. Swift tests cover the protocol decoder, renderer, region store, capability adapters, packaged launch and signing; `make _test-ios` runs the same bundle on an iPhone simulator through the platform's XCTest runner (`scripts/ios-tests.sh`). `src/osprey/hunt` is the entry for Osprey's symbolic bug hunter (`osprey hunt`, KLEE under it): it starts Vigil with nothing held and dispatches standard input as host events through the real update, so the hunter explores every event the dispatcher can receive; `make _hunt` runs it, and `make _check` keeps the entry compiling. Compilation and offscreen rendering do not prove interactive behaviour.

## Acceptance [UI-VERIFICATION]

The framework is accepted only when:

1. Every Vigil screen is an Osprey composition of `Node` constructors; the renderer has no Vigil-specific branch.
2. Changing one signal re-renders only regions that depend on it, proven by Osprey patch assertions and a Swift region-store test.
3. Events resolve only through framework IDs; stale, unknown and mismatched events are rejected in tests.
4. A second consumer, such as a storage browser, can use the framework without editing the renderer.
5. Mac and iOS render equivalent semantic state with native idioms; interaction and accessibility tests on devices prove behaviour.
6. Long-running memory growth is measured against fixed datasets, and continuous operation waits on [UI-BOUNDARY].

Android is a later native Kotlin backend over the same protocol. Apple delivery does not wait for it.

## Document presentation [UI-EFFECTS-DOCUMENT-LIFETIME]

Validate a native presentation window before staging any export bytes. A missing
window must return the typed platform error without retaining a temporary report.
The real iOS adapter regression failed this invariant, then passed unchanged
after moving presenter validation before staging. All 44 simulator backend tests
pass with coverage instrumentation. Successful sharing, cancellation, later I/O
failures and destination confirmation still need their own lifecycle acceptance.


## Native catalog correlation [SECURITY-ADVISORIES-KEV-FRESHNESS]

The real Mac archive passes three owned catalog completions: a recent match,
an expired observation and an empty inventory. Osprey assertions inspect the
actual C ABI envelopes, including retained original warning evidence and time.
The same seven protection/package/catalog envelopes pass against an explicit
ARC archive with frozen source inputs and an unchanged archive digest. This
proves functional ABI behavior only; import/export lifetime and sustained
whole-process allocation/cancellation acceptance remain open under #318.


### Independent candidate ownership proof [UI-BOUNDARY]

On 30 October, the supplied upstream candidate was copied with its runtime and
unchanged `scripts/mobile-abi.{osp,c}` into a disposable directory. SHA-256 pins:
compiler `96121521297c1a561692078b523bf1788de01adbe11bc215596123a9d64f9374`,
Mac ARC runtime `3d69e3b8e7c657ac68eb74a817241dc8b7153a23e5625f06a07ff7fc6f1eedd8`.
The generated ARC archive was
`044d95493ea22094296e0886be67396a132fe572ada8efd14b3e3542fc001020`.
Independent compilation, strict C-consumer linking and execution passed all original
assertions: 20,000 distinct 8-KiB imports, exact ARC live-byte/object plateau,
retained Unicode/empty/nested/list values and explicit exported-string release.
Twenty retained global objects remain at exit; this is a steady-state proof,
not zero-live shutdown. Temporary compiler, runtime, fixtures and binaries were
removed. This is an unpublished candidate, not the Vigil compiler pin. It proves
neither GC Apple support, actual Vigil ownership integration, cancellation/race
soak nor complete compiler acceptance. The published contract and Vigil buffers
remain unchanged until those gates pass and a complete release is verified.

On 31 October Vigil independently reproduced exported-input aliasing against the
published compiler: after the caller mutates its buffers, retained `before`
becomes `after!` and returned `stable` becomes `broken`; the copying control passes.
The old ABI has no string-release API, so only that unavailable release call was
made a no-op; all lifetime assertions were retained. The fixed candidate compiler
`56a3599ea6da91f1389a2b862582485a83158d349b9e07df51f7b2f282cf5997` and ARC runtime
`40bb53134aea3088e23b2b33c573a54b7ff1380886abcfdfdc5786241e576f00` independently
pass the byte-unchanged original oracle and full current 20,000-call ABI fixture,
including both exported-input positions, allocation churn, exact allocation
baseline recovery, retained imports and explicit result release. Frozen inputs
remain unchanged. Twenty-two persistent globals remain at exit; this is not a
zero-live shutdown proof. This is standalone macOS ARC evidence only: final
complete artifacts and actual Vigil ownership integration remain unaccepted.
Keep current pointer rules until that integration is verified.
The permanent `scripts/toolchain-fixture/host-input` oracle now runs in
`make _toolchain-check`/`make ci`: the published compiler fails 10/11 checks; the
unchanged new ownership case passes the frozen fixed candidate. The original
copying control remains, and missing legacy release APIs never bypass its
lifetime assertions. This does not certify the candidate’s missing package artifacts.


### Native entry refusal controls [UI-BOUNDARY]

Generic backend tests now exercise failed initialization and retry, null start
and dispatch results, single successful initialization, Unicode state transfer,
and the exact 16-MB UTF-8 event boundary. Oversize events must never invoke the
foreign dispatcher; null results remain typed failures. The full instrumented
runs pass 52 Mac and 50 simulator cases. Measured native line coverage remains
1,196/1,707 on Mac and 991/1,492 on iOS; these additional branch controls do not
complete the unchanged 100% gates or prove real-device detection efficacy.

The same frozen compiler also passes the full, unchanged 176-case Osprey entry
under GC with coverage (zero skips). Frozen inputs digest:
`e0a28573d458729b00aefa42d41d51c08721b1f175924e46ad6fdb2d0a6bcac5`.
Application coverage measures 2,360/2,495 lines. The 135 remaining missed lines
include real error/UI branches and unreachable arithmetic-policy handlers;
this result does not satisfy or alter the strict 100% gate. The new CVE Program
regressions were added after this frozen input and are outside its evidence.

### Owned exported results [UI-BOUNDARY-EXPORTED-RESULTS]

`LibraryEntry.releaseString` is an optional, explicitly supplied ABI callback.
The adapter copies a successful non-null result before invoking it exactly once;
initialization/null/event-limit failures invoke no release. Legacy entries do
not free results. Six causal assertions failed before the one-line deferred
release; the three unchanged cases now pass. The mock runtime overwrites and
frees its own buffers to prove the returned Swift values were copied first.
Full suites pass 55 Mac and 53 simulator cases. Instrumentation measures
1,198/1,709 Mac and 993/1,494 simulator lines, still below the unchanged 100% gates.
Vigil's entry binds both ABI functions. The frozen candidate Mac build succeeds;
two actual scans retain both warnings. Final runtime/header acceptance remains required. No libc free is applied
to actual Osprey pointers by the adapter.

### Imported slice scopes [UI-BOUNDARY-IMPORTED-SLICES]

An explicit host ABI v1 marker, paired with the declared result-release API,
opens a synchronous slice-borrow scope around initialization, start and dispatch.
After that call finishes or fails, only host-allocated C buffers are freed;
logical Swift slice text remains available. Unscoped/legacy borrows retain process
lifetime. A pool cannot switch contracts, and same-library or shared-pool reentry
cannot expire outer pointers. Unsupported versions and incomplete ABI bindings
fail before foreign entry. Off-main or unscoped pointer access conservatively
locks the pool to process retention; a later incompatible call is refused.
Twenty-three causal assertions failed before implementation; the seven unchanged
cases pass, including 128 changing dispatches with zero post-call C buffer bytes.
Full instrumented suites pass 62 Mac and 60 simulator cases; strict native coverage
remains below 100% at 1,246/1,755 and 1,041/1,540 lines respectively. This proves
generic adapter behavior; actual app verification, final artifact acceptance,
whole-application soak, physical devices and detection efficacy remain open.

The final instrumented runs measure `Library.swift` at 140/140 lines on both Mac
and simulator. Missing logical reads return no text, and private scope writes do
not become staged capability publications. This per-file result does not satisfy
the whole-backend coverage gates above or prove all concurrency interleavings.

`make _native-owned-dispatch-check` runs the actual Swift `Library`/`SliceStore` against the generated app archive/header, requires zero borrowed C bytes after dispatch, and feeds the resulting envelopes into the existing Osprey oracles. It passed 13 envelopes/five cases on the frozen candidate Mac archive before the stored-findings fix; it does not prove whole-app soak or current loader behavior. `make test` and CI require it alongside the existing C ABI gate.

[UI-HOST-FOREGROUND] A causal foreground/hit-testing regression failed on the accessory host. Normal activation policy and a non-agent test bundle pass the unchanged focused case and full 67-case isolated gate at the original 120-second bound. The exact regression is now retained in the repository and the canonical 67-case run also passes, zero failures/skips; this does not alter application policy, SDK sources or HTTP capabilities.

[UI-HOST-AUTHORIZATION] A later isolated HTTP-header prototype passes all 69 native unit cases, then testmanagerd reports “Writer daemon requires authentication to enable automation mode.” Neither UI case starts; the unchanged 71-case/120-second gate fails. No testmanagerd termination, authorization change or timeout extension is a remedy. Authenticate through the normal macOS flow before repeating this gate; earlier canonical 67-case success does not establish present host authorization.


[UI-EFFECTS-HTTP-HEADERS] The app-owned generic HTTP receipt now includes bounded raw header pairs alongside status. A fresh canonical eight-case regression failed fourteen assertions before the minimal adapter fix, then all eight passed unchanged. Exact 100-field and 16,384 decoded UTF-8 name/value-byte boundaries pass, including multibyte text; overflow preserves prior body slices. Application-specific pagination, identity and advisory interpretation remain in Osprey. This additive receipt does not edit the installed SDK; absent legacy metadata must remain unsupported. The full external gate now requires 75 cases (73 unit plus two UI), with the same 120-second bound; current complete native/UI/coverage acceptance is pending.

[UI-EFFECTS-DOCUMENT-PRESENTER] iOS file selection validates its presenter before constructing content types or a document picker. The unchanged windowless-request regression initially trapped during UTType initialization; the early guard now returns the expected typed refusal. [UI-HOST-SIMULATOR-MEMORY] The subsequent layout test still traps in `_dispatch_ios_simulator_memorypressure_init`, now through UIScreen initialization. The real `SIMULATOR_MEMORY_WARNINGS` path and its parent are missing for one of two booted simulators. Apple libdispatch opens that path and traps when the open fails ([source](https://github.com/apple-oss-distributions/libdispatch/blob/main/src/event/event_kevent.c)). The unchanged full 71-case suite passes on the existing healthy simulator, with the genuine file present before/after and unchanged source inputs; strict coverage remains 1,061/1,569. No simulator was restarted and no marker or environment value was fabricated. The selector now checks actual runtime storage and passes five unchanged permutations after three causal failures, preserving explicit healthy requests and existing boot/wait behavior. The real default run passes all 71 cases with unchanged inputs. [UI-TESTING-NATIVE-COVERAGE] Two additional regressions confirmed incomplete/missing counters were accepted; all four unchanged gate controls now pass. `native-coverage-ios` invokes the unchanged strict checker and is a CI prerequisite; the real gate correctly fails at 1,061/1,569. No native test, assertion, threshold or timeout was removed.
