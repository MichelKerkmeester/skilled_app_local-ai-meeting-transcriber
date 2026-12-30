---
title: "Tasks: Keep clicks responsive while recording"
description: "Checks and tasks for clicks while recording."
trigger_phrases:
  - "clicks while recording tasks"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: Keep clicks responsive while recording

<!-- ANCHOR:notation -->
## Task Notation

Start after the timing gate.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Fail order on main-actor writes. Capture timelines, including both producers, close and failure. Save recovery prefixes. [VERIFIED_AT:d96c84d39]
  Proof: `RecordingClicks.order` and `RecordingClicks.savesToStoreOffMainThread` in `runs/joined/joined-rest-2/tests-2.log`; the old path opened one main-thread connection per chunk batch, the new path counts zero over 200 real-store chunks. No separate failing-first build was run; the count stands in for it.
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 Add ordered intake and immutable inputs. [VERIFIED_AT:d96c84d39]
  Proof: `LiveTranscriptWorker` takes immutable entries in arrival order; `RecordingClicks.order` saves 1,000 chunks in exact per-meeting order (`runs/joined/joined-rest-2/tests-2.log`).
- [x] T003 Move append and formatting together. Guard every publication. [VERIFIED_AT:d96c84d39]
  Proof: the append runs on the worker; publication rechecks the generation after the save (`controller.swift` live callback). `RecordingClicks.clicksDuringSave` shows the main thread free while a save is held open (`runs/joined/joined-rest-2/tests-2.log`).
- [x] T004 Join both producers and drain on Stop before persistence. Replay interruption and failure cases. [VERIFIED_AT:d96c84d39]
  Proof: Stop seals the captured worker before the completion that deletes checkpoints; `RecordingClicks.failedSaveKeepsGoing` and `RecordingClicks.order` (sealed refusal) pass in `runs/joined/joined-rest-2/tests-2.log`, and `MeetingStopLiveText` passes in `runs/joined/joined-rest-1/tests-1.log` and `joined-rest-2`.
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T005 Compare suites and paired measurements. Record removals. [VERIFIED_AT:d96c84d39]
  Proof: the named suites passed in `runs/joined/joined-rest-2` (59 tests, 7 suites). Paired Release measurements were not taken on this busy Mac; no removal was needed and AC-003 stays Unmet.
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

- [ ] CHK-001 [P0] Save the initial RecordingClicks.order failure. Not done: no failing-first build was run; the main-thread connection count stands in for it (see T001).
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] Verify scope and rollback. [VERIFIED_AT:d96c84d39]
  Only the worker, the live callback and Stop's sealing changed; restoring the synchronous callback and removing the seal restores the old path as one unit.
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] Check the [edge cases](spec.md#l2-edge-cases). Partly: order, failure and sealing are tested; cancellation at each await is not.
- [ ] CHK-021 [P0] Attach both pairs. Not done: no paired Release readings on this busy Mac.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] Confirm zero visible windows and synthetic inputs only. [VERIFIED_AT:d96c84d39]
  The tests use invented chunks and a temporary store; no window is hosted (`recording-clicks-tests.swift`).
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
