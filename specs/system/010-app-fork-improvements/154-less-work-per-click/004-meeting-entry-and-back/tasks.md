---
title: "Tasks: Open a meeting and return to the same place"
description: "Checks and tasks for meeting entry and back."
trigger_phrases:
  - "meeting entry and back tasks"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: Open a meeting and return to the same place

<!-- ANCHOR:notation -->
## Task Notation

Start after the timing gate.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Fail rail and frames. Count mounts separately from bodies.
  Proof: on the pre-repair code `runs/joined/joined-click-1/tests-1.log` failed 7 issues: an equal-length notes or manual-notes replacement kept the old rail key, a folder rename and a meeting joining the folder kept the old rail key, the rail read its store 3 times on the main thread, and two identical frame measures walked the text 2 more times (3 in all after a scroll). The same tests pass in `runs/joined/joined-click-3/tests-5.log`. Back already mounts the browser once per return (the Group swap in `meetings-view.swift`), counted in the code, so no mount repair was needed.
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 Move reads and replace length keys.
  Proof: `ContextRailLoadKey` in `meeting-detail-view.swift` carries the notes texts, transcript, follow-up link, folders and sibling rows instead of lengths and counts; `MeetingContextRailLoader` reads the thread, names and voiceprints off the main thread and the view publishes only when the key still matches and the task was not cancelled. `MeetingEntryTests` passes in `runs/joined/joined-click-3/tests-5.log` with zero main-thread store reads.
- [x] T003 Guard identical editor passes and verify undo.
  Proof: `measureBlockFrames` in `notes-block-editor.swift` skips a full walk when revision, width, container origin, scroll, zoom scale and storage length all match the last pass (height fit and chip redraw still run); a scroll changes the key and re-measures. The frames test passes in `runs/joined/joined-click-3/tests-5.log`; `NotesBlockEditorTests`, `NotesBlockEditorRandomTests` and `NotesBlockEditorSpikeTests` pass inside the same run (`runs/joined/joined-click-3/pool.log`, 42 suites, 0 issues).
- [ ] T004 Restore the existing browser owner’s offset. Cover Back from a folder, a citation and an explicit reveal.
  Not done here: exact residual-offset restore belongs in `folders-page.swift` and `folders-tree.swift`, which are main-session files in this lane round. The exact change is recorded in `implementation-summary.md` for the main session. One browser mount per return already holds today.
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T005 Compare suites and paired measurements. Record removals.
  Proof: 42 named suites, 821 tests, 0 issues in `runs/joined/joined-click-3/pool.log`. Pairs against the pre-repair base (loads 14–25, `live/click/pair-middle/pair.json`, `live/click/pair-back/pair.json`): open a middle meeting instructions −2.57, −2.20, −2.26% (median −2.26%, control gaps at most 0.27%, verdict costs less); back to the list median −0.12% with control gaps to 0.33% (no difference shown). Nothing was taken out: the rail and frames repairs stay on their counts even though the Back pair shows no instruction gain, and no Back code was changed.
- [x] T006 Update report and design records. Validate.
  `implementation-summary.md` added; no visible part changed, so no design-system record moved. Packet validation and `check.sh` run before the step commits land.
<!-- /ANCHOR:phase-3 -->

<!-- ANCHOR:completion -->
## Completion Criteria

Apply the keep rule in REQ-004.
<!-- /ANCHOR:completion -->

<!-- ANCHOR:cross-refs -->
## Cross-References

[Requirements](spec.md) · [Plan](plan.md) · [Acceptance](acceptance-criteria.md)

## Verification Checklist
<!-- /ANCHOR:cross-refs -->

<!-- ANCHOR:protocol -->
## Verification Protocol

Use the [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:protocol -->

<!-- ANCHOR:pre-impl -->
## Pre-Implementation

- [x] CHK-001 [P0] Save the initial MeetingEntry.rail failure.
  `runs/joined/joined-click-1/tests-1.log` (7 issues on the pre-repair code).
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] Verify scope and rollback.
  Only `meeting-detail-view.swift`, `notes-block-editor.swift` and the new tests changed for this step; rollback is restoring the old rail loader and frame calls in those two files.
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] Check the [edge cases](spec.md#l2-edge-cases).
  Partly covered by the passing Notes and MeetingPage suites in `joined-click-3`; citations, Chat return and rapid-navigation selection were not separately proven in this lane.
- [x] CHK-021 [P0] Attach both pairs.
  `live/click/pair-middle/` (open) and `live/click/pair-back/` (Back), each with its A/A control rounds.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] Confirm zero visible windows and synthetic inputs only.
  Tests host offscreen windows only; no real library, window, pointer or keyboard was touched.
<!-- /ANCHOR:security -->

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Record gaps and decisions.
  AC-003 and AC-004 stay Unmet in `acceptance-criteria.md`, with the reasons stated there.
<!-- /ANCHOR:docs -->

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Link the evidence.
  Run names and pair folders are named in `implementation-summary.md`.
<!-- /ANCHOR:file-org -->

<!-- ANCHOR:summary -->
## Verification Summary

P0 verified 4 of 5 (CHK-020 partly covered, left open). P1 verified 2 of 2. AC-001 and AC-002 are Met; AC-003 and AC-004 remain Unmet.
<!-- /ANCHOR:summary -->
