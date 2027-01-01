typeDiagram

type Guide {
  guideTitle: String
  guideAddress: String
}

type Advice {
  risk: String
  remedy: String
  guides: List<Guide>
}

type Flag {
  flagArea: Area
  flagged: Evidence
}

type Gap {
  gapArea: Area
  gapState: String
  gapHeld: Bool
}

union BulkKind {
  NoBulk
  DirectoryBulk
  PlistBulk
  TextBulk
}

union Incoming {
  Control { controlRegion: String, controlRevision: Int, controlOrdinal: Int, controlValue: Json }
  Finished { doneTicket: String, doneOk: Bool, donePayload: String }
  Lifecycle { phaseName: String }
  Tick { tickElapsed: Float }
}

type Snapshot {
  snapshotName: String
  created: Int
}

type ProductIdentity {
  identityBundle: String
  identityVendor: String
  identityProduct: String
}

type Specimen {
  specimenKey: String
  specimenTitle: String
  specimenApp: String
  specimenSymbol: String
  specimenSeverity: String
  specimenDetail: String
  specimenEvidence: String
}

union Area {
  Apps
  Processes
  Startup
  Files
  Protection
  Packages
  Network
  Permissions
  Advisories
}

union Coverage {
  Available
  Partial
  Denied
  Unsupported
  Failed
  Stale
}

union Rule {
  Information
  SignatureReview
  SandboxExposure
  HiddenStartup
  ProtectionDisabled
  PackageVulnerability
  PackageCheckIncomplete
  AppVulnerability
  KnownExploited
  Unassessed
}

union Status {
  Fresh
  Acknowledged
  Investigating
  Resolved
  Suppressed
}

type Fact {
  factKey: String
  factValue: String
}

type Evidence {
  evidenceId: String
  heading: String
  summary: String
  path: String
  source: String
  observed: Int
  facts: List<Fact>
  rule: Rule
}

type Section {
  area: Area
  coverage: Coverage
  reason: String
  records: List<Evidence>
  collected: Int
}

type Finding {
  findingId: String
  findingArea: Area
  findingRule: Rule
  subject: Evidence
  status: Status
  firstSeen: Int
  lastSeen: Int
  note: String
  expires: Int
}

type Baseline {
  baselinePath: String
  sha256: String
  bytes: Int
  device: Int
  inode: Int
  recorded: Int
}

type AgentConfig {
  configName: String
  provider: String
  model: String
  configId: String
  contractHash: String
}

type Change {
  changeKind: String
  changed: Evidence
}

union CpeTruth {
  CpeTrue
  CpeFalse
  CpeUnknown
}

type CpeProof {
  proofValue: CpeTruth
  proofTrue: CpeTruth
  proofFalse: CpeTruth
}

type CpeContext {
  contextOs: String
  contextNames: List<String>
}

type NvdAssessment {
  assessmentMatches: List<Json>
  assessmentUnknowns: List<String>
}

type SocketScan {
  socketPid: String
  socketCommand: String
  descriptor: String
  protocol: String
  endpoint: String
  socketState: String
  pending: Bool
  found: List<Evidence>
  socketError: String
}

type Running {
  runningPid: Int
  launched: Float
  active: Bool
  hiddenWindows: Bool
  policy: String
}

union PublisherAuthority {
  ApplePublisher
  DeveloperPublisher { publisherTeam: String }
}

type PublisherBinding {
  publisherBundle: String
  publisherAuthority: PublisherAuthority
  publisherSource: String
}

type Entry {
  entryName: String
  entryPath: String
  directory: Bool
  link: Bool
  hiddenEntry: Bool
}

type Listing {
  listedPath: String
  listedError: String
  missing: Bool
  truncated: Bool
  entries: List<Entry>
}

type Read {
  readPath: String
  readError: String
  content: Json
  suffixed: List<String>
}

type Ran {
  exitStatus: Int
  stdout: String
  stderr: String
}

union Action {
  Press { press: Tap }
  Edit { edit: Input }
  Turn { turn: Switch }
  Size { size: Column }
}

union Tap {
  Collecting { collecting: Collection }
  Deciding { deciding: Decision }
  Using { using: Tool }
  Demoing { demoing: DemoTap }
}

union Collection {
  Refresh
  Stop
  ChooseFolder
  ObserveNetwork
  DownloadCatalog
  CheckPackages
  CheckNpmPackages
  ContinuePackageCve
  CheckApps
  ImportCatalog
  ExportReport
  Inspect
  RevealRecord
  OpenRecord
  OpenSettings
  DismissAlert
}

union Decision {
  Acknowledge
  Investigate
  Suppress
  Reopen
}

union Tool {
  ChooseFingerprint
  RecordBaseline
  ImportModels
  Ask
  CancelAsk
  ImportReport
  BackToSnapshot
  OpenWarningAI { aiArea: Area, aiEvidence: Evidence, aiClaude: Bool }
}

union DemoTap {
  DemoSave
  DemoClear
  DemoReveal
}

union Input {
  Moving { moving: Navigation }
  Configuring { configuring: Setting }
}

union Navigation {
  Navigate
  PickRecord
  Filter
  PickFinding
  ReviewNote
  PickSnapshot
  PickAttention
}

union Setting {
  PickModel
  Bearer
  Question
  DemoCoverage
  DemoNote
  PickDemoFinding
  PickImported
}

union Switch {
  Consent
  ReviewOnly
  ScopeLimits
  EnableAssistant
  Approve
  DemoAlerts
  CheckDetailsOpen
  WarningAIOpen
}

union Column {
  InspectorColumn
  SnapshotColumn
}

type Route {
  tab: String
  platform: String
  studio: Bool
}

type Focus {
  focusArea: Area
  picked: String
}

type Clock {
  offset: Int
}

type Query {
  queryText: String
  reviewOnly: Bool
  scopeOpen: Bool
  checksOpen: Bool
  warningAIOpen: Bool
  consent: Bool
}

type Activity {
  busy: Bool
  progress: String
  alerts: List<String>
  differences: Int
}

type Scan {
  generation: Int
  queue: List<Area>
  inflight: String
  bulkKind: BulkKind
  bulkPaths: List<String>
  bulkSlice: String
  folder: String
  carry: List<String>
  partial: List<Evidence>
  issues: List<String>
  inspecting: String
}

type Review {
  findings: List<Finding>
  chosenFinding: String
  reviewNote: String
  findingsReady: Bool
  findingsProblem: String
}

type Archive {
  snapshots: List<Snapshot>
  openedSnapshot: String
  archiveFailure: String
}

type Prints {
  baselines: List<Baseline>
  observedPrint: List<Baseline>
  comparedPrint: List<Baseline>
  printMessage: String
  printBusy: Bool
}

type Assistant {
  aiEnabled: Bool
  approved: Bool
  bearer: String
  question: String
  replyText: String
  aiFailure: String
  configs: List<AgentConfig>
  chosenConfig: String
  asking: String
}

type Demo {
  demoCoverage: String
  demoNote: String
  demoAlerts: Bool
  demoSaved: Bool
  demoRevealed: Bool
  demoFinding: String
}

type Columns {
  inspectorWidth: Int
  snapshotWidth: Int
}

type Phone {
  importFailure: String
  importPick: String
}

type Store {
  route: Route
  focus: Focus
  query: Query
  activity: Activity
  scan: Scan
  review: Review
  archive: Archive
  prints: Prints
  assistant: Assistant
  demo: Demo
  phone: Phone
  clock: Clock
  columns: Columns
}

type Civil {
  year: Int
  month: Int
  day: Int
}

union PackageSourceKind {
  VendorAdvisories
  HomebrewMetadata
  OsvAdvisories
  GithubAdvisories
  CveRecords
  NvdRecords
  KevCatalog
  CertAdvisories
}

union SourceCheckState {
  SourcePending
  SourceChecked
  SourceFailed
  SourceStale
  SourceUnmapped
}

type SourceDefinition {
  definitionProvider: PackageSourceKind
  definitionEndpoint: String
  definitionRecovery: String
}

type SourceCheck {
  checkProvider: PackageSourceKind
  checkEndpoint: String
  checkIdentity: String
  checkRetrieved: Int
  checkPublished: Int
  checkState: SourceCheckState
  checkProblem: String
  checkRecovery: String
}

type Sections {
  sectionKeys: List<String>
  sectionTexts: List<String>
}

type Opened {
  openedText: String
}

type Imported {
  importedText: String
}
