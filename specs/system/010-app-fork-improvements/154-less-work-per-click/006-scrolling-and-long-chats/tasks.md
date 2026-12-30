---
title: "Tasks: Measure scrolling before changing long lists"
description: "Checks and tasks for scrolling and long chats."
trigger_phrases:
  - "scrolling and long chats tasks"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: Measure scrolling before changing long lists

<!-- ANCHOR:notation -->
## Task Notation

Start after the timing gate.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Fail missing continuous coverage. Instrument both directions and add projection counters.
  Proof: on the pre-repair code `runs/joined/joined-click-1/tests-2.log` failed 6 issues: 100 steady scroll steps published the conversation end 99 times, two crossings published 101 times, a redraw rebuilt the transcript projection 2 times and one speaker edit rebuilt it 7 times. The same tests pass in `runs/joined/joined-click-3/tests-3.log`.
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T002 A. Record hidden steps and history split. Document which surfaces qualify and stop for review of the numbers.
  Not run as a hidden one-point-step walk: the surfaces were qualified by counters instead (fade publications and projection builds above). No continuous-scroll p95 was recorded in this lane; that gap is why REQ-004 stays Unmet.
- [x] T003 B. Implement only qualifying projections and fade changes. Measure again.
  Proof: in `meeting-chat-view.swift` the raw conversation end and viewport stay private and only the fade boolean publishes, on a crossing; in `meeting-transcript-view.swift` the shown rows, shared first names and shown speaker names are one stored projection, rebuilt only when messages, filter or shown names change. `ScrollCostTests` passes in `runs/joined/joined-click-3/tests-3.log` (0 publications for 100 steady steps, 2 for two crossings; 0 projection builds on a redraw, 1 on a speaker edit).
- [x] T004 C. Record a separate decision. Trial both alternatives only on a proven folder bottleneck.
  Decision recorded: C is not opened. Today's folder list is a lazy stack with chosen-row restore and no proven folder scroll bottleneck was measured here; `folders-page.swift` is also a main-session file in this round. REQ-003 therefore stays Unmet rather than passed.
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T005 Compare suites and paired measurements. Record removals.
  Proof: 42 named suites, 821 tests, 0 issues in `runs/joined/joined-click-3/pool.log`. The paired instruction readings in `live/click/` (middle meeting, Back, chat page) exercise opening and returning, not continuous scrolling, so this step is kept on its counts (99 publications to 0 on steady steps; 7 projection builds to 1 on one edit). Nothing was taken out.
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

- [x] CHK-001 [P0] Save each qualifying failure before changing the view.
  `runs/joined/joined-click-1/tests-2.log` (6 issues on the pre-repair code).
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] Verify scope and rollback.
  Only `meeting-chat-view.swift`, `meeting-transcript-view.swift` and the new tests changed for this step; rollback restores the direct derivations and published end/viewport in those two files.
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] Check the [edge cases](spec.md#l2-edge-cases).
  Partly covered by the passing Chat, Transcript and MeetingPage suites in `joined-click-3`; drag, day rollover, bottom pinning under a live stream and live playback were not separately proven in this lane.
- [x] CHK-021 [P0] Attach both pairs.
  Before/after counter pair `runs/joined/joined-click-1/tests-2.log` against `runs/joined/joined-click-3/tests-3.log`, plus the instruction pairs in `live/click/pair-middle/`, `pair-back/` and `pair-chat/`.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] Confirm zero visible windows and synthetic inputs only.
  Tests host offscreen windows only; no real library, window, pointer or keyboard was touched.
<!-- /ANCHOR:security -->

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Record gaps and decisions.
  AC-003 (folder trial not opened) and AC-004 (no 15% p95 shown) stay Unmet in `acceptance-criteria.md`, with the reasons stated there.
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
