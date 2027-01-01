# Product and security specification [SECURITY-PRODUCT]

See [implementation status](implementation-status.md) for delivered behavior, verification and outstanding work. The complete contract below remains the acceptance target.
**Status: acceptance contract; partially implemented as recorded in the implementation status.** [Research](research.md) owns source evidence and platform constraints. [The framework](ui-framework.md) owns application composition; [the agent contract](ai-agent.md) owns optional AI. Initial implementation targets a directly distributed native Mac app and a constrained native iOS companion.

## Anti-spyware mission and threat model [SECURITY-SPYWARE]

This is a production endpoint-protection application, not a language sample or a disk-cleanup utility. Guard against covert collection, persistence and outbound transfer through evidenced detection, supported preventive controls, investigation and recovery. [CIS Control 10](https://www.cisecurity.org/controls/malware-defenses) calls for controlling malicious installation, spread and execution; [NIST incident-response guidance](https://csrc.nist.gov/pubs/sp/800/61/r3/final) informs the response lifecycle. Mapping requirements to these sources does not establish compliance, certification or endorsement.

| Spyware behavior | Detection/prevention design | Required counterexample and coverage limit |
| --- | --- | --- |
| Credential/input capture ([T1056.001](https://attack.mitre.org/techniques/T1056/001/)) | Correlate available Accessibility/Input Monitoring authorization evidence, executable reputation, persistence and process/network behavior; guide revocation through supported controls. | Legitimate assistive tools and password managers. Having input access is not proof of keylogging; unrestricted live capture visibility is not established. |
| Screen capture ([T1113](https://attack.mitre.org/techniques/T1113/)) | Correlate screen-recording authorization evidence and observable execution/activity with known indicators. | Conferencing/recording tools. Do not install our own screen recorder to claim detection or assume every capture API produces observable process events. |
| Microphone/camera surveillance ([T1123](https://attack.mitre.org/techniques/T1123/)) | Correlate supported permission/device-activity evidence, signer identity and unexpected background/persistence/network context. | Legitimate calls. Per-app live sensor attribution must be proven per OS; unavailable activity remains unknown. |
| Hidden persistent implant ([T1543.001](https://attack.mitre.org/techniques/T1543/001/), [T1564.001](https://attack.mitre.org/techniques/T1564/001/)) | Observe persistence definitions and executable identity changes, suspicious writable/hidden targets and confirmed indicators. | Legitimate launch agents, developer tools and caches. Hidden or persistent alone is insufficient. |
| Command/control and outbound collection ([T1041](https://attack.mitre.org/techniques/T1041/)) | Correlate attributable connections with identity, destination intelligence and independent host evidence; enforce explicit network rules through an approved provider. | Backups, sync and large business transfers. Encryption and incomplete attribution limit payload conclusions. |
| Defense tampering | Verify our component signatures, service health, policy/update integrity, event gaps and allowed protection-state observations; surface degraded protection locally and to authorized administrators. | Legitimate OS/app updates and approved administrator changes. A hostile kernel/root administrator may defeat local observations. |

Before a protective-execution feature ships, prototype supported ES authorization events and a bounded local policy decision path. Use prevalidated rules and identity evidence; never wait for AI, remote reputation or UI interaction in an authorization callback. Define timeout/failure behavior, cache invalidation and operational recovery, then test them. Read-only inventory is a development milestone; the production anti-spyware claim requires measured, tested protective capabilities for the advertised scope.

Assets include business documents, credentials, communications, sensor access, evidence integrity and availability. Adversaries include malicious applications, scripts, compromised packages, deceptive signed software and persistence installed under a user account. Treat hostile evidence, compromised feeds, IPC peers, optional AI output and update infrastructure as attack surfaces. Remote kernel exploits, already-compromised boot chains and targeted mercenary spyware are not covered by an unqualified guarantee. [Apple's threat-notification guidance](https://support.apple.com/en-us/102174) establishes the need for specialist escalation; do not claim that a clean scan clears a targeted iPhone.

The product itself must not become employee surveillance software: do not record keystrokes, messages, screen/audio/video content or browsing histories to implement ordinary protection. Managed collection is transparent and policy-bound, with minimum necessary endpoint evidence. Confirmed/high-risk incidents offer evidence preservation and expert-response guidance; avoid blind cleanup that destroys investigation material.

## Production and business contract [SECURITY-BUSINESS]

Native macOS/iOS app quality, accurate store metadata and privacy disclosures, supportability and signed release artifacts are mandatory. App Store acceptance is evaluated per capability profile; privileges that cannot ship in that channel require the separately specified direct Mac edition. Do not label research documents or unsigned examples “App Store ready.”

The business edition requires authenticated device enrollment, policy version/signature verification, explicit administrative roles, tenant/device isolation, scoped audit export, update rings and documented MDM integration where supported. Enrollment must not grant administrators unrestricted file contents or access to personal AI conversations. Define user/admin conflict resolution, policy expiry/offline behavior, secure de-enrollment and lost-device token revocation. A management outage cannot stop the local detection engine or erase known policy without a recorded reason.

Separate endpoint security telemetry from employee productivity monitoring. Document collection categories, visibility, retention and administrator access; keep customer-controlled evidence export and deletion workflows. Require a customer-facing threat/coverage document, independent security assessment, responsible disclosure process, incident-response runbook and tested support/recovery procedures. Recommendations by cybersecurity experts are a validation objective, not marketing copy invented by the implementation team.

## Capability and coverage contract [SECURITY-COVERAGE]

Every collector reports one of `available`, `partial`, `denied`, `unsupported`, `failed` or `stale`, with observation time, scope and reason. An empty result under denied access never means a clean scan. An overall summary shows checks completed, checks incomplete and the age of each data source; there is no unsupported universal “device is safe” verdict.

### Check transparency [SECURITY-CHECK-PROVENANCE]

A visible security inventory must have an implemented check capable of producing
a warning. An inventory plus a disclaimer does not satisfy this requirement.
Hide unfinished detection screens; retain previously reported warnings.

Selecting an observation or finding must expose its actual check, recorded
outcome, exact subject/version, tool or vulnerability database, source/rule
version when recorded, time, supporting evidence and limitations. Missing
provenance is explicitly unavailable; never manufacture a database revision,
successful exit status or current result from imported/historical metadata.
Show incomplete, failed, stale and unperformed checks distinctly with recovery.
Collection completion, an HTTP success and zero matches are not security passes.
Developer test results establish implementation behavior, not a device verdict.

### File comparison evidence [SECURITY-INTEGRITY-CHECK]

A completed file-integrity check exposes its observed SHA-256, subject, byte
count, completion time, algorithm and the exact baseline hash/time used. Keep
that comparison input in the centralized Osprey state; recording or replacing a
baseline later must not manufacture a comparison that never ran. Missing prior
comparison evidence cannot become a match merely because the current baseline
now equals the observed hash. Hash equality establishes equality to that recorded
observation, not trusted origin or device safety.

Beginning another check clears the prior observation, comparison receipt and
matching-result message. Pending, cancelled and failed checks cannot display an
earlier match as their result. Expanding recorded details starts no I/O.

### Next collection step [SECURITY-COVERAGE-NEXT]

Every incomplete implemented collector names its next step on the overview and evidence page. Partial evidence retains its reason; stale evidence requires refresh. Failures name the cause before retrying. Partial app checks point to **Checks performed**, renewed NIST NVD approval and **Check apps for known vulnerabilities**; collection refresh alone does not rerun vulnerability checks (`appRetryGuidanceSuite`). Only visible, implemented checks offer collection actions. No instruction promises unavailable protection or tells users to disable protections. Counts include partial/stale observations and do not imply completed security checks.

### Honest feature availability [SECURITY-COVERAGE-HONESTY]

Unimplemented security features must have no navigation entry, result list, review-only filter, success badge or actionable collection controls. Navigation currently delivers Startup and macOS settings. Apps, Packages and Advisories stay hidden until publisher identity, trusted-source completeness and installed applicability meet acceptance [SECURITY-ADVISORIES-KEV-IDENTITY]. Processes, Files, Network and Permissions remain hidden until behavior detection and actual grant observation meet their acceptance tests; inventories without warning rules must remain hidden. Legacy routes and imported/historical sections must not bypass this restriction. A blocked legacy route offers the available checks without rendering an inventory or advertising unfinished features. Hiding a feature must never erase existing reviewable warnings from Overview or Review. Historical/imported views retain those warnings with an explicit stale, unverified label; ordinary hidden-area inventory remains excluded.

Every retained evidence screen states its implemented check and its evidence scope before results, even when collection is `available` or a filter hides every row. Available means collection succeeded within scope, never that a security assessment passed. Use neutral collection badges, no green clean-state banner or checkmarked shield for zero findings, and no claim of full security coverage. Overview describes the implemented checks. Do not list absent capabilities, missing databases or unfinished screens in user-facing feature announcements. Keep incomplete executions of implemented checks visible with recovery; never turn missing evidence or zero warnings into a safety verdict. Review, history, integrity, optional AI and iPhone imports also carry the safety limitation. Useful observations may remain visible only under these limits. Unavailable features belong in the documented implementation backlog, not reassuring empty screens. Tests drive navigation, blocked routes, filters, historical/imported reports and benign observations through start/dispatch.

### Bounded native file reads [UI-EFFECTS-BOUNDED-READ]

A mechanical file capability rejects special files without waiting for a pipe
writer, refuses symbolic links and enforces Osprey's byte limit on the bytes
actually read, including when the file grows after its initial metadata check.
Content and file identity must come from the same open descriptor. Recheck its
identity, size and change timestamps and the pathname after reading; replacement
or modification must return an error instead of a successful fingerprint.
Failures remain typed capability errors, never successful empty observations. [UI-EFFECTS-STORAGE-ACCURACY] Denied storage metadata/read/list/delete operations must fail; only confirmed absence permits an empty result or idempotent delete.
Regression tests use disposable local files; no device evidence is published.

### Coverage counter accuracy [UI-TESTING-CALLBACK-COVERAGE]

An executed function passed as a value to a generic mapper must receive coverage
hits. Runtime result assertions and coverage-counter acceptance are separate.
Retain minimal failing compiler regressions and strict application/native gates;
never rewrite production calls solely to manufacture hits or exclude missed
statements. A compiler defect does not excuse genuinely untested behavior. [UI-TESTING-NATIVE-COVERAGE] Missing or incomplete native counters fail the corresponding gate; CI includes strict iOS coverage in addition to ordinary simulator tests. [UI-HOST-SIMULATOR-MEMORY] Select an explicit simulator with genuine runtime memory-warning storage, preserve an explicit healthy request and reject unusable runtimes before compilation/dispatch; never repair shared devices or fabricate markers to obtain a pass.

### Native dispatch acceptance [UI-EFFECTS-NATIVE-DISPATCH]

Passing CLI tests or linking an archive does not establish native application
acceptance. Drive complete and partial collection completions through the actual
exported Mac application library using synthetic Osprey-generated state and
receipts. Osprey assertions must verify retained observations, coverage, change
counts and absence of unintended network requests. A signal, crash or malformed
envelope fails the gate. Keep it in CI before ordinary workflow acceptance.

### Capability result ownership [UI-EFFECTS-RECEIPT-OWNERSHIP]

Each native capability receives a stable snapshot of its request's input slices.
Output writes become visible together with that live successful completion,
before its event is dispatched. Cancelled, superseded and failed work publishes
no writes; a late completion cannot remove a replacement ticket or overwrite its
evidence. Cancellation remains an explicit failure completion. Native tests use
a controlled operation that ignores cancellation, plus successful-input controls.

### Unknown protection output [SECURITY-PROTECTION-UNKNOWN]

Only an exact recognized enabled status from the corresponding protection check
may establish `disabled=false`. Empty, custom, contradictory and unrecognized
output remains unassessed, retains the raw output, makes collection partial and
names the recovery step. Unknown evidence cannot resolve an existing disabled
protection finding. `src/osprey/tests/protection.ospml` covers classification, resolution,
recognized enabled/disabled controls and collection through start/dispatch.
The signed-system-volume check recognizes both exact periodless `csrutil`
statuses and the existing period-terminated forms. Contradictory multiline
output remains unknown; `src/osprey/tests/protection-status-format.ospml` drives warning
creation, inspection, rescan and resolution through real application events.

### Command request validation [UI-EFFECTS-REQUEST-VALIDATION]

Validate every required command member before launching the executable. Missing
or mistyped output format and destination fields must fail without process effects
or replacement of prior evidence. Native regression `RunValidationTests` proves
refusal with real filesystem side effects and preserves a valid execution control.

### Command success receipts [UI-EFFECTS-COMMAND-RECEIPTS]

Command output is usable only with a receipt containing an integer exit status
and text standard error. Missing or wrongly typed metadata is a typed failure,
never an implicit zero exit status. Malformed receipts cannot establish enabled
protection, validate signing or clear an earlier finding. Retain scalar controls
in `src/osprey/tests/command-receipts.ospml` and a complete malformed-receipt rescan in
`src/osprey/tests/protection.ospml`.

### HTTP response bounds [UI-EFFECTS-HTTP-BOUNDS]

Accumulate no more than the caller's response-byte budget. Reject the crossing
byte, cancel the transfer and preserve the previous output on size or timeout
failure. Enforce the whole-resource timeout as well as the inactivity timeout;
trickling data cannot extend the requested total deadline. Publish only a
complete response with valid UTF-8; malformed bytes return a typed error and
preserve the previous output rather than substituting replacement characters.
Never follow redirects or enable automatic cookies or disk
cache. These are mechanical native capabilities, not security verdicts. [UI-EFFECTS-DOCUMENT-PRESENTER] Reject an iOS document request without a presenter before initializing system picker facilities. [UI-EFFECTS-HTTP-HEADERS] Return status and platform-provided header name/value pairs, bounded to 100 fields and 16,384 decoded UTF-8 name/value bytes. Validate metadata before publishing the body; reject oversized or nontextual metadata with typed errors and preserve earlier output. Osprey owns origin, cursor, rate-limit and advisory interpretation; absent legacy headers remain unsupported, never certified empty.
`make _http-stream-check` exercises unchanged native sources over disposable
loopback TLS: an oversized open stream, exact-limit response, trickling timeout
and redirect, plus invalid-byte rejection and unchanged multibyte text. The test certificate is pinned only inside the test process;
temporary keys and server state are removed on every exit. Shared client
assertions live in `src/swift/Tests/OspreyNativeTests/HttpTestAssertions.swift`.

### Pending evidence order [UI-STORE-SLICE-ORDER]

When an update writes a slice more than once, every subsequent read and render
must use its last write, matching native persistence. An explicit empty final
write clears the slice; it cannot fall back to older pending or stored evidence.
`src/osprey/tests/slice-order.ospml` pins both controls. The checked-app workflow must
also display the assessed signature warning on its first completed render.

### Application applicability gate [SECURITY-APPS-VULNERABILITIES-NVD-ACCURACY]

An NVD candidate is not a confirmed affected configuration. Evaluate all
prerequisites against positive identity/version evidence; do not assume other
software is present or ignore operating-system versions, CPE attributes,
negation or malformed bounds. A versionless, unbounded vulnerable `apple:macos` criterion cannot distinguish classic Mac OS from modern macOS; retain it as unresolved, not affected or clear (see [NVD CVE-2001-0102](https://nvd.nist.gov/vuln/detail/CVE-2001-0102) and `appCheckFailures`). Unknown applicability remains incomplete and
cannot become a clear result. Keep Apps hidden until the current engine's
failing regressions and the complete app acceptance suite pass. Preserve
confirmed CVEs when a later page, transport request or evaluation fails. Keep
the vulnerability warning and source receipt, mark the section partial, and
show the interruption and retry step. A failed page with no confirmed match
must remain failed and must not invent a vulnerability. Preserve earlier
warnings and their provenance. NVD explains that Running On/With
criteria from both nodes
[must be present before applicability](https://nvd.nist.gov/vuln/Vulnerability-Detail-Pages).

### App vulnerability checks [SECURITY-APPS-VULNERABILITIES]

The Apps list stays hidden until every collected app has a recorded check
outcome; before then the page shows only the disclosure, the approval and the
run control. One approval runs one check and is cleared when it starts; a new
run clears earlier outcomes first. The check reads the macOS version with
`sw_vers`, then verifies each app's signature with
`codesign --verify --deep --strict` (60-second bound) before reading its
entitlements. Only a validated signature lets its bundle identity be sent.

Each app ends in one recorded outcome: `affected`, `clear`, `unlisted`,
`unversioned`, `unverified`, `identity-unverified` or `failed`, with database,
request, count of candidates actually evaluated (never the source's advertised total), matches and timestamps when a query ran; `nvdCandidateReceiptSuite` pins interrupted and completed paging. A `/System/`
path alone authenticates neither publisher nor version. Rows show text and a
symbol; an `unlisted` identity uses neutral information styling and describes Vigil's coverage limitation, never a security finding or proof of absence from NVD (`appCoveragePresentationSuite`). Outcomes other than `affected` or `clear`, and unresolved CVEs, make the
section partial. `appDeliverySuite` verifies production navigation and source drill-down [SECURITY-APPS-VULNERABILITIES-DELIVERY].
`affected` raises `AppVulnerability`. Only a later `clear` check of the same app
resolves that finding. No outcome establishes safety. `src/osprey/tests/app-checks.ospml`
and `src/osprey/tests/app-check-failures.ospml` drive this through start and dispatch.

#### NVD applicability [SECURITY-APPS-VULNERABILITIES-NVD]

Query the [NVD CVE API 2.0](https://nvd.nist.gov/developers/vulnerabilities)
with `virtualMatchString` set to the reviewed part/vendor/product prefix,
`noRejected`, 200 results per page and at most 5,000 candidates. Wait six seconds before every request, as NVD
asks unauthenticated clients. Permit at most two extra paced requests per app for HTTP 503.
Record issued queries even on failure. Reject wrongly typed pages. A failed, out-of-sequence or stalled
page fails that app; it never reads as no match. Evaluate each CVE's own
configurations for the full installed-version/platform CPE as `yes`, `no` or
`unknown`. Never send concrete version/platform qualifiers as candidate filters:
they omit wildcard/range CVEs [SECURITY-APPS-VULNERABILITIES-NVD-CANDIDATES]. A
vulnerable criterion must name the product, a macOS or unspecified target, and
the version by exact value or typed bounds. Update and edition qualifiers, other
software and versioned macOS prerequisites are `unknown`. Another operating
system is `no`. Unknown CVEs are recorded as unresolved and never counted as
affected or clear [SECURITY-APPS-VULNERABILITIES-NVD-ACCURACY]. NVD's
`cisaExploitAdd` marks a CVE as listed in CISA's Known Exploited Vulnerabilities
catalog.

#### Product identity [SECURITY-APPS-VULNERABILITIES-IDENTITY]

macOS is queried as `cpe:2.3:o:apple:macos:<version>`. An app is queried only
through a reviewed registry entry. Each entry maps a bundle identifier to a CPE
vendor and product confirmed in the NVD CPE dictionary, and is generated from
the `ProductIdentity` model. Names are never guessed. An app without an entry is
`unlisted`, and one whose version is not a URL-safe token is `unversioned`. A
vendor whose version scheme differs from NVD's is left out of the registry
rather than compared. Before querying an app, validate a reviewed Apple authority
or exact Developer Team ID together with its signing ID, signed bundle ID and
observed signed version. Generic signature validity and installation under
`/System/` do not establish that binding. Missing or failed authentication makes
the result partial, preserves earlier warnings and records the local verifier,
requirement, reviewed authority source, subject, status and observation time.
Authentication failure is distinct from a malformed signature.

### Trusted package sources [SECURITY-PACKAGES-SOURCES]
[SECURITY-MACHINE-CVE-TOOLS] Executed scanners must tie CVE/advisory warnings to exact installed locations and versions, record database revision/time and match rationale, and provide fix/retry steps; ignored or empty extraction cannot establish a completed check. [Acceptance](cve-tools.md).
Package checks must reconcile trusted vendor/CNA advisories, Homebrew revision and patch data, OSV, GitHub Security Advisories, CVE Program records, NVD applicability and CISA KEV exploitation context, adding relevant authoritative vendor/CERT/ecosystem feeds to an explicit reviewed registry. Record which sources were actually checked, their provenance, age, supported identity/range semantics and errors. Aggregation is not independent source coverage. A CVE-ID enrichment lookup is not independent package discovery. Never claim all known vulnerabilities or all trusted sources were checked without evidence. Missing mappings, stale feeds, rate limits, withdrawal, conflicts and failures remain visible and cannot clear a package. No fuzzy name match establishes applicability. Packages remains hidden until this contract is implemented and verified. Internal observations name sources actually checked; metadata freshness alone is not affected-version evidence.

#### Vendor discovery [SECURITY-PACKAGES-SOURCES-VENDOR]

After explicit package-check approval, independently download curl's complete
[vendor advisory feed](https://curl.se/docs/vuln.json) for standard Homebrew curl
receipts. The static HTTPS GET sends no installed identity or version to curl.
Validate the whole document before using exact, enumerated upstream versions;
never infer ranges or strip Homebrew revision suffixes. Preserve advisory IDs,
vendor URLs, modification timestamps, request endpoint and retrieval time.
A matching upstream version is a review lead, not proof of downstream build
applicability. Missing patch provenance remains incomplete. Empty, malformed,
withdrawn or failed observations cannot resolve earlier vulnerability warnings.
No vendor result alone permits an all-source pass.

#### Independent NVD discovery [SECURITY-PACKAGES-SOURCES-NVD]

Approved package checks independently query reviewed product identities even
after an aggregate no-match. Retrieve product candidates, then evaluate full
version/platform conditions using positively observed local environment evidence.
Record identity, query, database, page progress, source timestamp and check time.
[SECURITY-PACKAGES-SOURCES-NVD-FRESHNESS] Before requests and responses, require the same receipt identity/version/observation, an age of at most one day, and a response clock at or after its request. Reject malformed, stalled or out-of-sequence pages. Preserve positive discoveries
through later failure; retain unsupported prerequisites and downstream patch
ambiguity as unresolved. Neither a source no-match nor metadata freshness may
clear an existing warning or authorize full-source coverage. Controls must prove
independent discovery, wrong-platform rejection, partial retention and disclosure. [SECURITY-PACKAGES-SOURCES-NVD-OPENSSL] Map only exact core `openssl@3` receipts with canonical three-part `3.x.y` versions to `openssl:openssl`; retain revision/prerelease ambiguity and verify affected/fixed boundaries against the vendor/CNA record.

#### CNA record cross-checks [SECURITY-PACKAGES-SOURCES-CVE]

An approved package run may send reported CVE IDs to the public CVE Program API. Bound and deduplicate requests; verify each returned record's exact ID, supported format and publication/rejection metadata, and retain the endpoint, CNA provenance, revision and retrieval outcome. Failed, mismatched, unsupported or rejected records never silently clear another source's warning. Publish confirmed warnings before waiting for enrichment, without counting a single observation twice as a snapshot change. Explicitly label this as CVE-ID enrichment, with affected-build applicability unevaluated; it cannot count as independent package discovery or full source coverage.

[SECURITY-PACKAGES-SOURCES-CVE-CONTINUE] A capped metadata batch retains the exact remaining IDs and all completed receipts. Provide an explicit, newly approved continuation that checks only those remaining IDs; do not restart the same completed prefix or represent the cap as completion. Preserve warnings and inspectable errors throughout; completing metadata alone cannot establish full source coverage.

##### Conflicting identifier state [SECURITY-PACKAGES-SOURCES-CVE-CONFLICT]

A package KEV match requires a successful, exact-ID PUBLISHED receipt from the canonical CVE Program endpoint, retrieved after its current NVD evaluation, not in the future and at most one day old. Rejected or failed lookups cannot attest a current match. Source errors, repeated attempts and fresh local receipt collection cannot silently discard the last valid rejection. Keep original warnings inspectable and unresolved while current applicability is unassessed; a later valid PUBLISHED revalidation can restore correlation. Metadata enrichment never proves an unaffected build.

| Requested capability | Direct macOS | Consumer iOS | First delivery and limits |
| --- | --- | --- | --- |
| Unnecessary permissions | Signed entitlements; selected privacy observations where supported; guided review | Guidance and user-supplied evidence; no other-app grant enumeration | Distinguish requested capability, granted permission and observed use. Recommend review with a reason; lack of observed use does not prove unnecessary access. |
| Apps with security/privacy history | Versioned installed identity matched to reviewed advisories and incident records | User-selected src/osprey/report identity; no assumed complete inventory | Separate current applicable vulnerability, historical incident, disputed claim, remediation and unknown version. |
| Suspicious processes | Process snapshots and identity initially; ES events after entitlement approval | System-wide inspection unsupported | Combine executable identity, ancestry, persistence, permissions and network observations. No single name, CPU spike or unsigned build establishes maliciousness. |
| Background apps | Running apps, foreground state, agents, daemons and configured login items as distinct observations | Other-app background inventory unsupported | A background app is information, not automatically a finding. Configuration does not prove execution. |
| Hidden/problematic files | Scoped directory metadata and selective hashing | Container and explicitly selected files only | Dotfiles/hidden flags are inventory facts. Correlate writable persistence, executable identity and known indicators. Never traverse denied boundaries silently. |
| Modified system files | Signature checks, trusted baselines for selected writable configuration, supported protection-state observations | General system verification unavailable | Separate SSV-protected OS content from writable files. Unknown baseline or permission failure means unknown integrity. |
| Apps without sandboxing | Verify signed entitlement evidence and running context where available | Third-party apps use OS sandbox; no installed-app audit | Show declared sandbox entitlement as such; missing/invalid evidence is unknown. Non-sandboxed software is exposure context, not a malware verdict. |
| Suspicious outbound data / blocking | Network Extension feasibility, metadata attribution and observe mode before filtering | Provider-specific, OS/eligibility-dependent scope only | Metadata supports destination/behavior findings; no payload-theft claims from encrypted traffic. Blocking needs a separately verified provider. |
| Problematic Homebrew packages | Installed receipts, provenance, services and supported advisory matches | Not applicable | Old, disabled, unmaintained, externally tapped and known-vulnerable are distinct. Package identity/version mapping must be evidenced. |

An optional Mac App Store build is a separate capability profile of this contract, not a promise of direct-Mac parity. iOS does not gain Mac privileges by moving outside the App Store. Managed-device capabilities must be labeled and cannot be used to market a consumer feature.

## iOS edition [PLATFORM-IOS]

iOS does not expose other apps' processes, permissions or files, so the iPhone edition imports a Mac evidence report and reviews it. No live protection or synchronization is active; the phone never observes the device it runs on. The report is chosen through the system document picker as a JSON file of at most 8 MB and validated before any field is trusted; a cancelled, denied, malformed, duplicate-identity, oversized or unsupported import preserves previously imported evidence and says why. The exact 8 MB boundary remains accepted. The phone navigates with two tabs, investigation and the optional assistant, and its launch chain loads what it saved and stops. Osprey owns the import (`src/osprey/src/flows.ospml`, `src/osprey/src/phone.ospml`) and its tests (`src/osprey/tests/phone.ospml`); the iOS document picker and share sheet are mechanical adapters (`src/swift/Sources/OspreyNative/Documents.swift`).

### Development install [PLATFORM-IOS-INSTALL]

`make _ios-publish` signs a development build with the team's development provisioning profile, which must list the phone, and serves it from the Mac for over-the-air install. The page and a configuration profile holding a local authority's certificate are served over HTTP on port 8080, and the manifest and IPA over HTTPS on port 8443, as iOS requires. The authority is made once and kept outside the repository, and its name constraints limit it to `.local` names and private addresses. The phone trusts it once. While the server runs, anyone on the local network can download the build, so it is a development convenience, not distribution.

## Domain and finding model [SECURITY-EVIDENCE]

The source of truth is [typeDiagram](models.td): every `type` of `src/osprey/src`, areas, coverage, rules, evidence, sections, findings, baselines, the action unions and the store's slices. `make _models` runs `scripts/model-generate.py` to emit Osprey declarations from this diagram into their existing source locations, preserving functions and comments. `scripts/models.py check` renders the declarations back to the DSL and `make _check` rejects drift. The current generate/check round trip changes no inputs; broader typeDiagram Osprey/tdbin integration remains an external dependency, not a missing local emitter.

Osprey owns immutable `Asset`, `Observation`, `Coverage`, `Finding`, `Rule`, `Advisory`, `ActionPlan` and `ActionOutcome` concepts. Their required data is:

| Concept | Required information |
| --- | --- |
| Asset | Local ID, asset kind, observed identity and identity confidence. Apps include bundle ID, Team ID, signing identifier, designated requirement/hash where meaningful, version and executable path. Processes include PID plus start time/audit identity; PID alone is insufficient. |
| Observation | ID, collector and version, device-local ID, scan/session, wall and monotonic times, scope, result/error, redacted summary and evidence digest/reference. Keep original and normalized values distinguishable. |
| Finding | Stable rule/asset identity, category, severity, confidence, status, rule version, evidence IDs, counterevidence, source links, first/last seen, applicable version range and suggested action. |
| Advisory | Publisher, authoritative URL, publication/update/retrieval dates, affected identity/version range, applicability, aliases, withdrawal/remediation status, license and freshness. |
| ActionPlan | Local target identity, exact operation, prerequisites, expected change, risk, rollback, expiry and evidence digest. |
| ActionOutcome | Approval identity/time, preflight identity, operation/result, postcondition, rollback state and audit ID. |

Severity expresses potential impact; confidence expresses evidence strength. An observed signature failure can be high-confidence evidence without proving its cause. A historical privacy incident remains historical even if a current version belongs to the same vendor. Missing version mapping cannot become a definite CVE match through name similarity or AI inference. [SECURITY-EVIDENCE-STORED-FINDINGS] Validate saved findings before decoding: malformed JSON, non-array roots and incomplete entries require visible failure; they must never fabricate a review item or silently claim a complete empty queue. [SECURITY-EVIDENCE-STORED-FINDINGS-RECOVERY] Read failures identify findings.json and instruct reopening/retrying, checking access and restoring a known-good backup for corruption; a new scan cannot restore review decisions. Unknown or failed loads must block every findings-file write, including completed scans and review decisions, until a valid load or confirmed absence is established. Dismissing a dialog cannot unlock writes or remove persistent recovery guidance. [SECURITY-EVIDENCE-STORED-RECOVERY] Baseline, history-listing and latest-snapshot failures likewise name baselines.json, the history folder or latest.json and give a concrete reopen/access/retry action; acknowledgements do not establish successful reads. File reads require an explicit boolean presence outcome; missing, null or wrong-typed outcomes are visible failures, never confirmed absence. [SECURITY-EVIDENCE-STORED-BASELINES] Baselines require a bounded array of complete generated-model records with valid absolute paths, SHA-256 digests, integer metadata and unique paths before decoding; corrupt storage is a visible error, never an empty success or fabricated observation.

Finding lifecycle is `new`, `acknowledged`, `investigating`, `resolved` or `suppressed`. Resolution requires a relevant follow-up check, not dismissal. Suppressions bind to a rule and asset identity, record a reason/expiry, and are re-evaluated when signing, version or evidence changes. Preserve contrary evidence and corrections to reputational records.

## Collection contracts [SECURITY-COLLECTORS]

[SECURITY-COLLECTORS-OBSERVATION-TIME] Receipt observation times establish provenance and age, not content changes. Recollecting identical receipts or adding that metadata to legacy receipts must not inflate snapshot differences; real version, path and receipt-field changes remain detectable.

[UI-PACKAGE-PIN] Build only from the published Osprey release, pinned by archive and tree digest, including the Native, Graphics and JSON packages it ships; reject missing, extra, altered or symlinked files. Osprey decides what to collect, with which bounds, and how to interpret every result. It requests mechanical primitives through typed capabilities ([UI-EFFECTS]): bounded shell-free commands, directory listings, property-list and text reads, file fingerprints, private storage, HTTPS and running-application observations. Native adapters return raw facts or typed errors; parsing of `ps`, `lsof`, `codesign`, launch definitions, receipts, catalogs and agent replies happens in Osprey. Asynchronous work completes as correlated completion messages; no suspended dynamic control effect is assumed at the Apple C ABI.

The host must enforce bounded batches, explicit cancellation, scan generations, progress, maximum input size and deadlines. Ignore stale completions after scope changes; report partial data on event loss or failures. Catch-up/rescan after sleep, collector restart and ES/network event loss is required before continuous-monitoring claims. Never block ES response deadlines or network callbacks on AI, a database scan or the UI.

### Completion correlation [SECURITY-COLLECTORS-COMPLETIONS]

Separate operations must not reuse request identities. A duplicate result from
an earlier inspection or supplement must not authorize the next operation's
stage or conceal its failure, even when no full snapshot occurred between them.
The workflow regression is `src/osprey/tests/inspection-tickets.ospml`.

A result may change evidence or resolve a warning only when it completes the
outstanding capability request for that scan generation and stage. Unrequested,
duplicate, superseded and cancelled completions must not change observations,
findings or saved reports. A current generation alone is insufficient evidence
of an approved check. `src/osprey/tests/unsolicited.ospml` exercises this boundary through
the real launch and dispatch path.

### Bulk collection receipts [SECURITY-COLLECTORS-RECEIPTS]

Capture the typed directory/plist/text request's exact paths and output slice in
central scan state. Require one correctly shaped response row per requested path,
with no duplicates or unexpected paths. Missing arrays, malformed JSON and omitted
rows are failures, not empty collections. A genuinely requested empty read remains
valid. Native access errors must not be encoded as absence. Retain unresolved
warnings across failed observations and do not infer removals from failed scope.
Startup remains hidden until these guards and bounded directory coverage pass.

### App, process and persistence inspection [SECURITY-COLLECTORS-IDENTITY]

Inventory only readable app locations and record inaccessible roots. Validate signatures with Apple's Code Signing Services; distinguish on-disk validation from running-code evidence. Enumerate application state through NSWorkspace and supplement it with a verified process API adapter, then ES execution events when authorized. Observe app-list changes rather than relying solely on launch notifications, which omit some background applications. Normalize launch-agent/daemon definitions without executing their contents. Correlate referenced executables, owner, permissions, identity and observed execution. Detect process exit/reuse races and label unavailable parent identity.

Running-state receipts [SECURITY-COLLECTORS-IDENTITY-RUNNING] require an array of
unique positive PIDs, observed positive numeric launch times, boolean active/hidden
fields and a recognized activation policy. A successful empty array is valid.
Transport errors and malformed or ambiguous receipts retain the raw process
snapshot, mark collection partial, name the cause and tell the user to retry.
They cannot fabricate background state or establish a complete observation.
Processes remains hidden until its full assessment gate passes.

### Permission review [SECURITY-COLLECTORS-PERMISSIONS]

Extract entitlements from signing evidence, not untrusted Info.plist assertions. Usage-description strings are requests/explanations, not proof of grants. Supported permission APIs describe our app's access; they are not an all-app permission inventory. A future read-only TCC adapter is separately gated by explicit consent, actual authorization, known schema and OS tests; unknown schemas return unsupported. Never write TCC databases, revoke other apps' grants through private APIs, or claim that Full Disk Access overrides every restriction. Guide people to supported Settings controls for review/revocation.

### File and integrity inspection [SECURITY-COLLECTORS-FILES]

Reuse the storage walk's cancellation, unreadable-item accounting, hidden metadata and hard-link lessons. Constrain access to authorized roots; default to metadata, hash selectively, and do not upload contents. Record symlink identity and resolved target separately; do not follow symlinks outside scope. Detect mount boundaries, APFS identity, cloud placeholders and changes during hashing; never trigger cloud downloads by accident. Use file identity plus a fresh open for sensitive operations, not string-prefix containment alone.

A trusted integrity baseline records origin, OS/build or app version, signature, hash algorithm and creation conditions. A first scan is a baseline observation, not proof that the device began clean. OS updates invalidate incompatible baselines. Do not offer automatic “repair” of sealed OS files or require disabling SIP/SSV.

### Advisory and Homebrew inspection [SECURITY-COLLECTORS-ADVISORIES]

Use reviewed vendor advisories, CISA KEV, suitable OSV records and official regulator findings with explicit provenance. Record affected ranges and fixed versions; preserve withdrawn advisories and feed age. Validate and authenticate distributed rule/feed snapshots, with a pinned trust root, rollback protection and an emergency revocation path. Feed/network failure retains the last valid snapshot with a stale marker. Absence from a feed means no matching record found, not no vulnerability.

Read installed Homebrew receipts/metadata as data first. Never evaluate formula/cask Ruby, run tap hooks or execute an unknown `brew` binary as part of scanning. If a user explicitly permits CLI collection, verify the executable/provenance, constrain environment and arguments, disable automatic updates/analytics for the invocation, bound runtime/output and record that code executed. Preserve formula/cask distinction, tap, installed revision and upstream mapping; do not assume the Homebrew token is an OSV ecosystem identifier. Unsupported mappings remain unknown. No automatic `brew upgrade`, uninstall or service stop.

#### Known exploited vulnerabilities installed [SECURITY-ADVISORIES-KEV]

Advisories matches CISA's
[Known Exploited Vulnerabilities catalog](https://www.cisa.gov/known-exploited-vulnerabilities-catalog)
against the CVEs that completed checks listed for exact installed versions:
NIST NVD applicability for authenticated apps [SECURITY-APPS-VULNERABILITIES]
and reviewed formula identities [SECURITY-PACKAGES-SOURCES-NVD]. OSV aliases
and curl vendor-feed matches alone remain review leads and are not matched. Downloading the
catalog sends no device data; an imported file stays unverified.

- A matched entry raises the reviewable **Exploited vulnerability installed**
  rule and names each installed version and the check that listed it. Matched
  entries lead the list. The entry cites its NVD detail page and CISA's required action.
- [SECURITY-ADVISORIES-KEV-IDENTITY] App matches require authenticated publisher, signed version and actual NVD query evidence. Legacy outcomes and unqueried identities cannot match or clear findings. Positive partial discoveries survive later-page failures.

- [SECURITY-ADVISORIES-KEV-FRESHNESS] Limit reuse of version-observation receipts
  to 24 hours, matching the source-coverage daily policy. This does not prove an
  installation stayed unchanged. Compare the original query/version observation
  with current host time; a late failure must not renew it. Missing, future or
  expired receipts remain unassessed and cannot clear recorded warnings.
- An entry is **not matched** only when Apps and Packages are available and every
  record has a complete, authenticated applicability assessment. Empty inventories
  without positive check receipts remain **not assessed** and cannot resolve warnings. A failed,
  unverified, skipped or missing check can never clear an entry or resolve its finding.
- The catalog is matched again whenever the app check, the package check or a new
  catalog is stored. A scan without a catalog keeps the cached one, marked stale.
- The section reason states the catalog version, provenance, how many apps and
  formulae had completed checks and how many entries matched. No match does not
  establish safety.

### Network observation and filtering [SECURITY-COLLECTORS-NETWORK]

Start in observation mode. Collect the minimum available process/audit identity, destination address/port, domain evidence, protocol, byte counts and times, with attribution confidence. DNS observations, SNI and hostname availability are conditional; encrypted DNS, encrypted client hello, QUIC, VPNs and shared IP/CDN hosting limit inference. A foreign address, large transfer or tracker label alone is not confirmed exfiltration. Link findings to current source evidence and observed behavior.

Rules bind to validated app identity and scoped destination criteria, not display name or PID alone. Define precedence as explicit user exception, explicit deny, then configured default allow; an exception must identify the deny it overrides. Expiry, rule conflicts, already-open connections, redirects, child helpers, captive portals, DNS and VPN coexistence require tests. The monitor must say when traffic bypasses the provider. For the first release, provider failure defaults to allowing connectivity with a visible protection gap; explicitly selected stricter behavior is separate future scope. Undo and disabling filtering must remain available without cloud connectivity or AI.

## Response and privilege boundaries [SECURITY-ACTIONS]

The UI, agent transport, collectors and privileged services are separate trust boundaries. Start read-only and request elevated services only for demonstrated operations. Validate IPC callers using signing/audit identity and authorize every operation independently; an unprivileged UI parameter is never authority. Normalize and recheck targets at action time to prevent path swaps, PID reuse and stale findings.

Allowed initial actions are supported Settings navigation, reveal/export, suppression, and approved reversible network-rule changes once filtering is verified. Do not delete hidden files, kill arbitrary processes, alter system protections or silently quarantine business-critical data. Any later destructive/remediation feature needs its own evidence-preservation, authorization and recovery contract. AI can propose a plan but cannot approve one.

## Local data and privacy [SECURITY-PRIVACY]

Scanning runs locally. Store minimum evidence in an app-private versioned database with explicit migrations, restricted file permissions and platform protection; Keychain stores keys/tokens. Define a 30-day default for detailed observations, 90 days for local finding/action history, and 7 days for flow metadata, each configurable and bounded by storage quotas. These are proposed product defaults, not external requirements. User-requested case preservation is explicit and shows its retention. Purging includes caches, backups under our control and exports where applicable; do not promise remote deletion from a local purge.

No telemetry or document uploads by default. Threat-feed retrieval, software updates, optional AI and local diagnostics are separate settings with visible destinations. Usernames, home paths, command arguments, URLs and tokens are sensitive; redact them from logs and exports unless deliberately included. Render evidence as text, constrain links, reject control sequences and never execute scripts from findings or agent replies. [AGENT-PRIVACY-CATALOG-FAILURE] Failed catalog reads and invalid replacements preserve the current configuration, active request and usable Cancel control; an accepted replacement cancels the previous request. Export includes scope, time, rule/feed versions, evidence references and redaction choices. Hashes/audit chains can expose accidental changes but do not make local evidence invulnerable to a compromised administrator.

## Verification contract [SECURITY-VERIFICATION]

Each collector/rule needs positive, benign-negative, denied-access, malformed-input, partial-result and stale-result fixtures before its implementation. Use synthetic local artifacts, not live malware. [UI-HOST-AUTHORIZATION] Failed macOS test-automation authentication leaves the external UI gate failed; never bypass host authorization or extend deadlines to claim acceptance. Cross-check deterministic Osprey findings under the supported backends; verify native ABI and platform permission behavior on current supported devices. Examples that must remain informational include `.git`, a legitimate updater launch agent, a developer's unsigned tool, a normal background sync and a non-sandboxed signed application.

Release requires validated evidence for all nine capability rows, including explicit unsupported states, zero nonconsensual writes, action rollback tests, malformed feed/IPC resilience and the memory/lifecycle gate in [the plan](plan.md). Measure false positives on a labeled benign/attack-fixture corpus and publish the corpus scope and rates; do not invent detection efficacy from unit-test pass counts.

### Production release decision [DELIVERY-RELEASE-READINESS]

Record the current candidate's test results, measured coverage, detection scope,
distribution verification and remaining acceptance blockers in
[release readiness](release-readiness.md). Unverified or failing gates block
production distribution regardless of audience size or deadline. Restoring a
hidden feature requires its implemented warning behavior and verification;
changing navigation alone does not satisfy acceptance. [DELIVERY-ANALYSIS-WARNINGS]: `make _check` rejects analyzer warnings across app, tests and hunt while preserving all diagnostics, compiler failures and subsequent SDK/model drift checks; CLI-isolated permutation tests prove the gate without claiming detector acceptance. [DELIVERY-ANALYSIS-PYTHON]: `make _python-check` requires pinned offline typeshed, Ruff syntax/name/import/bug-prone construct checks, PEP typing and suppression audits as errors; checker defects remain visible and are reported upstream without suppressing them. [DELIVERY-TOOLS-SHARED]: `make _dedup-check` requires a whole-tree supported-language scan at zero counted clone lines, with unchanged fixture bytes, flags, cleanup and timeouts; unsupported languages still require separate review.

### Installed toolchain acceptance [DELIVERY-RELEASE-TOOLCHAIN]

`make _toolchain-check` must analyze its synthetic Osprey fixture, execute its
assertions with both GC and ARC, generate macOS, iOS and iOS Simulator archives
and ABI headers in unmanaged (`--memory=none`) and ARC modes. Link a standalone
C consumer for each target in both modes and run both macOS consumers. Audit all twelve packaged core/Apple archives: reject
missing, non-archive and foreign-installation targets before accepting the
installation. The next candidate's release workflow advertises these Apple ARC
archives; their presence alone does not prove usable runtimes. Failures remain
nonzero; temporary artifacts are deleted. Run against the actual installed
release, with its matching runtimes. This supplements every existing CI gate;
it does not prove application coverage, device behavior or bounded memory.

## Attention overview [SECURITY-ATTENTION]

The Mac opens on the overview: one list of every unsuppressed review item across collected areas, so a person does not need to know where to look. Warnings (signature review, startup items in hidden paths, protection reported off) come before exposure context (validated apps without the sandbox), which legitimate software shares. Suppressed findings leave the list until they expire or their evidence changes. Choosing an item inspects it beside the list with its rule's explanation, source and time; opening it shows its evidence in its area, narrowed to review items. Each sidebar area carries its warning count and the overview row the total. The coverage surface gives each area a segment and names every area that is uncollected or not fully covered, because an unchecked area is not a clean one. An empty list never states that the device is safe. Osprey owns the ordering, counts and gaps (`src/osprey/src/attention.ospml`) and their tests.

### Advised mitigation [SECURITY-ATTENTION-ADVICE]

Every review item says, in a sentence or two each, why it matters and what to do about it, and offers a compact info link to its website warning guide, which cites authoritative Apple support/platform security guides, Apple developer documentation or MITRE ATT&CK. The typed advice retains those authoritative source addresses for evidence attribution and tests. The overview, evidence area and review-queue inspectors show this advice; until a person chooses a flag, the overview inspects the first warning, without an open action. A disabled protection gets advice for that protection: System Integrity Protection, the signed system volume or Gatekeeper. Advice is guidance, not a verdict; it names benign causes where they are common, and Vigil performs no mitigation itself. The assessed record keeps the advice's explanation and first source as `rule.explanation` and `rule.source` (rule version 2). Osprey owns the advice (`src/osprey/src/advice.ospml`) and its tests.

## Implemented investigation acceptance [SECURITY-INVESTIGATION-BUILD]

The investigation build provides a review queue, snapshot history, selected-file integrity, explicit socket observation, permission-review guidance, receipt provenance, CISA catalog research and an optional one-turn NIMBLESITE client. Their rules below are Osprey behaviour with Osprey tests. These are development features, not completion of the production anti-spyware contract. [Implementation status](implementation-status.md) is the feature-level record.

A suppression needs a nonblank reason and expires within 90 days (the UI offers seven days). Reopening preserves the stable rule/asset identity. Changes in evidence invalidate suppression. A relevant known-clear follow-up can resolve that rule; missing records, partial collection and unknown signing cannot. Recurrence reopens the original finding. Detailed snapshot retention is bounded by both 30 records and 30 days (at most 8 MB each); finding storage is capped at 10,000 records/8 MB and 90 days. Osprey owns the stored JSON schema and retention; the native store capability only writes private files. This is schema-limited development persistence, not the full versioned database/migration contract.

A selected-file baseline is explicitly an observation baseline. Hash only local regular files up to 32 MB, reject a final-component symlink, compare descriptor identity/size/mtime/ctime around reads and check cancellation while hashing. This does not prove a trusted origin, prevent every adversarial filesystem race, or implement system-file repair. The workflow persists a baseline only after a separate user action.

Socket observations keep numeric endpoints and provisional PID attribution only. Permission rows are guidance with unknown grant status. Imported advisory files are unverified; HTTPS downloads identify the official CISA mirror but do not meet the independent signed-feed distribution contract. Catalog lookup never marks an installed package vulnerable without a verified identity/version mapping.

## Public website [WEBSITE]

The local Eleventy site in `website/` introduces Vigil without claiming production
readiness. [WEBSITE-FOUNDATIONS], [WEBSITE-JOURNAL] and [WEBSITE-FILM] in the
[design system](design-system.md#website-foundations-website-foundations) define
the 2,000-byte CSS budget, responsive article grid, shared prose and accessible
video presentation. Links must resolve; no fabricated downloads or signups.
No local investigation evidence is copied into website content. Publishing
requires separate authorization and media review.


### Contextual documentation [WEBSITE-GUIDANCE]

The shared prose field guide documents every evidence area, coverage state, warning rule and workflow, including safe next actions, benign explanations, privacy, export, iPhone import and optional AI. Native info links sit beside coverage and warning guidance with descriptive accessible labels. Immediate next actions stay in the app; longer explanations live in the website docs. Until a public website origin is configured and published, links target the same Markdown sources in the Vigil repository. This is an explicit interim destination, not a claim that new local documents are already online. No private investigation evidence belongs in documentation or screenshots shipped with it.

### Warning AI handoff [AGENT-HANDOFF]

Mac warning panels provide a collapsed **Expand or Fix With AI** preview. Only an
explicit client choice shares the displayed minimized context with an installed
Codex or Claude Code handler. No automatic submission, repair or warning
resolution occurs. Names, paths, credentials and raw evidence are excluded;
source-backed rationale, observation time and verification limits remain.
The bounded native query transport is [UI-EFFECTS-URL-QUERY].
Unavailable handlers give setup and retry instructions. See [the handoff contract](ai-agent.md#local-warning-handoff-agent-handoff).

Native controls retain their issued region and revision across updates
[UI-EVENTS-ISSUED-REVISION]. Delayed controls cannot impersonate a newer binding. [UI-HOST-FOREGROUND] The external test host must launch in the foreground with hittable controls before interaction; retain all issued-event assertions and the unchanged test deadline.

[UI-BOUNDARY-EXPORTED-RESULTS] An explicitly declared owned-result ABI releases each non-null returned string exactly once after copying it into host storage. Initialization failures, null returns and refused calls release nothing. Legacy entries never free pointers without that API. [UI-BOUNDARY-IMPORTED-SLICES] Explicit ABI v1 calls end all host slice-buffer borrows on success or failure, preserving logical slice text. Unknown ABIs, missing release callbacks, reentry and incompatible lifetime reuse are refused before foreign side effects. Legacy or unscoped borrows retain process lifetime. Verify actual entry wiring separately before release.
