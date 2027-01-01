# Native package migration [UI-EVENTS-NATIVE-MIGRATION]

The historical v0.23.0 migration installed a snapshot with source digest
`80b208d569daaa88033eb4a4942c62443d56bfef3910ac45c0b07db601e85fa6`
and archive SHA-256 `5b7dcbad2c043a81f9f8dc22807a690fa226ca90b400f2b8c4e6ad63191b4160`.
It is superseded by the published v0.29.0 release pinned in `scripts/osprey-toolchain.sh`.
Final app, workflow and native ABI acceptance remain required.

## Verified failures on published v0.23.0

The native owners supplied an immutable archive with SHA-256
`136c42e961d2d7ace7f3904584d0020d11896bbd4ae9c016e83da3c4d8d6cca0`.
The now-retired native-only archive verifier checked that digest and every file
against the supplied receipt before testing a disposable Vigil copy. Its install
path has been replaced by `scripts/osprey-toolchain.sh`, which verifies the published
release and the Native/Graphics/JSON packages it ships and preserves all three licenses and notices.

The overlay failed with the expected routing mismatch: `Messages::route` now
requires eleven arguments; Vigil previously supplied seven. New stroke, lasso,
frame and scene inputs require explicit handling. Refusals must be visible,
produce no capabilities or writes, preserve existing evidence, and allow normal
navigation and alert dismissal. The Osprey regression template covers these
requirements. Actual `Update` now supplies all eleven handlers, with four explicit
refusals. Both unchanged workflow cases now pass on published v0.23.0 under GC
and ARC: exactly two executed cases per mode, zero failures and zero skips.

The first filtered invocations selected zero cases: Osprey's filter matches exact
names, not prefixes. Those exit-zero runs are rejected. The runner now calls the
unchanged suite from a disposable entry and requires exactly two executed cases,
zero skips and no failures; its count gate rejects a mismatched-count control.

The published-compiler Mac bundle also builds, launches and completes a real
snapshot. Apps is absent from navigation. The macOS settings page and its
signed-volume result/raw-output/source/time/database disclosure were inspected
through real native controls. This bundle predates publisher authentication;
these receipts do not certify that later implementation or a production release.

The same overlay also found three unknown `ui::Frames::plain` references inside
the package. A standalone project containing the supplied `presentation.ospml`
and this test reproduces that failure without any Vigil implementation:

```osprey
namespace ui
test ("released compiler resolves native frames", \() =>
    frame = Frames::bar 12
    expect (frame.frameHeight, 12))
```

Adding a nominal type annotation to `plain` still fails. In each of `Frames.inset`,
`bar` and `text`, binding `style = plain` before `style(field = value)` passes the
unchanged frame assertion on the published compiler. This is a verified local
control, not an upstream fix receipt. The owners were notified through TMC;
upstream must supply a corrected snapshot and regression evidence.

The upstream source and corrected installed snapshot now contain the three aliases.
Actual Vigil migration acceptance remains pending. Upstream's corrected full native
suite passes 72 tests under GC and ARC on its development compiler. Published
v0.23.0 passes the focused frame controls under both modes, but rejects newer syntax
in the full upstream test suite; those are distinct results.

The later upstream sealed receipt was independently checked: all listed source
hashes match, native host tests pass 97 cases, and SDK logs pass 72 cases per
memory mode with zero skips. Its compiler stamp is `59e999bb-worktree`, explicitly
not a clean source revision. These receipts do not certify installed Vigil or
published v0.23.0 compatibility, and do not close compiler/runtime blockers.

Osprey #326 records the further
one-field-model reduction: direct module-record update fails under GC and ARC,
while a local alias passes the unchanged assertion under both memory modes.

## Acceptance remains open

- Prove the implemented eleven-handler migration with the refusal tests.
- Verify the corrected package with the published compiler under GC and ARC.
- Run the complete application suite and actual Mac/iOS ABI and device gates.
- Preserve cancellation, request ownership and source evidence assertions.
- Keep publisher authentication, trusted-source completeness, coverage and
  retained-string lifetime gates open independently of this API migration.

The serializer's omission of `plist:false` was separately reproduced and fixed
upstream. Its focused failing/passing logs were inspected; this does not prove
the rest of the package compatible. Vigil's native request validation regression
also proved malformed output options could execute a process before returning
an error. That host fix passes all 41 Mac and 38 simulator backend tests
[UI-EFFECTS-REQUEST-VALIDATION].

## Independently verified mapper development fix [UI-TESTING-CALLBACK-COVERAGE]

The isolated development compiler at SHA-256
`f8afc7b953300e024be18f3563a8def7687102a04eaa5b5687550bf5f80c062a`
passes Vigil's exact current typeDiagram-generated mapper fixture under both GC
and ARC. Its mapper header at `steps.ospml:11` records one hit in each mode;
the unchanged functional assertions pass. Independent preparation produced
byte-identical fixture source, and all three upstream sealed source hashes match.
Only the unchanged `prepare`/`verify` helpers ran for this scoped proof. Published
Apple archives, compiler provenance, complete application coverage and the other
runtime blockers remain separate acceptance gates; the project pin is unchanged.
