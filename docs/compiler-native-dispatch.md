# Native partial dispatch regression [UI-EFFECTS-NATIVE-DISPATCH]

The published Osprey v0.23.0 Darwin compiler (`b828868a`) accepts the inferred
collection-comparison helper, but a partial collection completion crashes through
the actual Mac application ABI. The named `Section` signature avoids the crash
without changing the helper body or any assertions.

The confirmed integration is filed as Osprey #320,
related to Osprey #317 without claiming
the precise root cause is identical. The GitHub connector returned HTTP 403;
the existing authorized GitHub CLI login successfully filed #320. OspreyClaude1
was contacted through TMC. No device data or local reports were transmitted.

## Confirmed integration reproduction

The fixture uses the existing [generated models](models.td), codec, store and
application exports. All state and source receipts are synthetic:

1. An initial store awaits `scan:1:gatekeeper`, with two positively recognized
   enabled protection observations, an empty scan queue and a named prior
   command failure in its issues list.
2. Osprey serializes this store with a synthetic macOS context and empty frames.
3. The host supplies `previous/protection`: a valid, available section holding
   three synthetic observations; `work/run` contains `assessments enabled`.
4. A C host calls the actual `osprey_app_dispatch` with a successful gatekeeper
   completion. It only bridges strings and the slice import; Osprey generates
   inputs and asserts collection behavior.
5. A control with no issues uses the same archive and completes successfully.

The partial case terminated with exit -11 before the signature was added. Its
stack reaches a comparison closure, `History.current`, `History.changes` and
`Scanning.changed`. A real application launch also crashed in `osprey_list_get`,
`History.changes` and `Scanning.changed`.

## Minimal consumer workaround

Keep this signature in [scan.ospml](../src/osprey/src/scan.ospml):

```osprey
changed : (List<ui::SliceWrite>, Section) -> int
```

The body remains:

```osprey
changed (writes, final) = match (final.coverage == Available || final.coverage == Partial)
    false => 0
    true => match Flow::earlier (writes, final.area)
        Success item =>
            previous = Pick::either (final.coverage == Available, item.records, filterList (item.records, \prior => Lists::any (final.records, \current => current.evidenceId == prior.evidenceId)))
            length (History::changes (previous, final.records))
        Error _ => 0
```

## Acceptance evidence and limits

`make _native-dispatch-check` rebuilds the actual application archive and runs
[the permanent native gate](../scripts/native-dispatch-check.py). Both complete and
partial controls return valid envelopes after the signature. Osprey assertions
verify the three retained observations, their exact collection state, zero
unrelated change counts, no diagnostics and no unintended HTTP request. The
native gate is a prerequisite of `make test` and therefore `make ci`.

The corrected Mac app was relaunched and completed a real snapshot. Its existing
warnings remain visible; macOS settings shows all three observations and the
actual check/output/source/time/database disclosure. This does not certify
whole-suite coverage, detector completeness, ownership safety or distribution.

A smaller standalone native record/filter/captured-row reduction passes. It is
not claimed as a failing standalone repro. The confirmed integration, nominal
signature workaround and actual exported-ABI regression must remain until an
upstream fix is independently verified; neither a successful compile nor a
promise is sufficient.
