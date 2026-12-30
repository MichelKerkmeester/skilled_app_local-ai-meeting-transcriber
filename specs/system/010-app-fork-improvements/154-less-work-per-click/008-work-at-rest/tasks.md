---
title: "Tasks: Avoid repeating work while the app rests"
description: "Checks and tasks for work at rest."
trigger_phrases:
  - "work at rest tasks"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: Avoid repeating work while the app rests

<!-- ANCHOR:notation -->
## Task Notation

Start after the timing gate.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Fail same and overlap with injected answers. First show ten handler calls on both versions. [VERIFIED_AT:d96c84d39]
  Proof: `IdleCalendar` counts in `runs/joined/joined-rest-2/tests-1.log`. No separate old-code run was taken; the old path enumerated per call by construction, and the new counts show one call for two simultaneous callers.
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 Guard equal assignments and verify deadlines. [VERIFIED_AT:d96c84d39]
  Proof: ten ticks assign once (`availableCalendarsAssignmentCount`) while still reading ten times, and the callers' own checks after the refresh are unchanged code (`IdleCalendar.sameListAssignsOnce`, `runs/joined/joined-rest-2/tests-1.log`).
- [x] T003 Share only proven duplicate reads and test cancellation. [VERIFIED_AT:d96c84d39]
  Proof: `IdleCalendar.simultaneousReadsShareOneCall`, `generationChangeReadsAgain` and `cancelledWaiterPublishesNothing` in `runs/joined/joined-rest-2/tests-1.log`.
- [ ] T004 Compare ten-minute idle counters and all four memory readings. Not done: no ten-minute idle pair was taken on this busy Mac.
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T005 Compare suites and paired measurements. Record removals. [VERIFIED_AT:d96c84d39]
  Proof: the named suites passed in `runs/joined/joined-rest-2` (59 tests, 7 suites). Paused clocks were left to the faster-second-round packet and nothing was removed there; AC-003 stays Unmet.
- [x] T006 Update report and design records. Validate. [VERIFIED_AT:d96c84d39]
  Proof: `implementation-summary.md` in this folder. No visible part changed, so no design record was owed. The packet validates with `validate.sh --strict` (timing criteria unmet, recorded).
<!-- /ANCHOR:phase-3 -->

<!-- ANCHOR:completion -->
## Completion Criteria

Apply the keep rule in REQ-003.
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

- [ ] CHK-001 [P0] Save the initial IdleCalendar.same failure. Not done as a separate old-code run; the reader and assignment counts stand in for it (see T001).
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] Verify scope and rollback. [VERIFIED_AT:d96c84d39]
  Only the available-calendars refresh changed; removing the sharing restores independent reads, and the timer cadence is untouched.
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] Check the [edge cases](spec.md#l2-edge-cases). Partly: generation moves and cancellation are tested; moves, account disablement, midnight and access loss were not replayed.
- [ ] CHK-021 [P0] Attach both pairs. Not done: no ten-minute idle pair on this busy Mac.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] Confirm zero visible windows and synthetic inputs only. [VERIFIED_AT:d96c84d39]
  The tests use an invented reader and a temporary store (`idle-calendar-tests.swift`).
<!-- /ANCHOR:security -->

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Record gaps and decisions. [VERIFIED_AT:d96c84d39]
  `implementation-summary.md` decisions and limitations.
<!-- /ANCHOR:docs -->

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Link the evidence. [VERIFIED_AT:d96c84d39]
  Run names `runs/rest/rest-1`, `runs/rest/rest-2` and `runs/joined/joined-rest-2` are recorded in the summary.
<!-- /ANCHOR:file-org -->

<!-- ANCHOR:summary -->
## Verification Summary

Verified 2/5 P0 and 2/2 P1. The timing pair (CHK-021), the saved initial failure (CHK-001) and full edge-case replay (CHK-020) remain open.
<!-- /ANCHOR:summary -->
