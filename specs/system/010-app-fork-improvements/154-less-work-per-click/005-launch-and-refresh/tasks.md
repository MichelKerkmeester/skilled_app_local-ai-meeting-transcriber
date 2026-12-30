---
title: "Tasks: Refresh only changed library sections"
description: "Checks and tasks for launch and refresh."
trigger_phrases:
  - "launch and refresh tasks"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: Refresh only changed library sections

<!-- ANCHOR:notation -->
## Task Notation

Start after the timing gate.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Fail unchanged and filters. Measure the preseeded hidden process and first visits separately. Count statements on kept handles too. [VERIFIED_AT:d96c84d39]
  Proof: `LibraryRefresh.unchangedSyncDerivesNothing` and `folderChangeRereadsOnlyMeetings` in `runs/joined/joined-rest-2/tests-3.log`. The hidden first-page process was not measured separately; no milliseconds are claimed.
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 Introduce section keys and map reuse. [VERIFIED_AT:d96c84d39]
  Proof: `PeopleBox` in `library-read-cache.swift` derives names once per participants read; the folder order is kept while folders and order stand. Zero derivations over ten unchanged refreshes (`runs/joined/joined-rest-2/tests-3.log`).
- [x] T003 Publish changed results with consistent pagination. [VERIFIED_AT:d96c84d39]
  Proof: assignments into the app state are unchanged, so kept results restore sections written directly; the whole `LibraryRefresh` suite passes in `runs/joined/joined-rest-2/tests-3.log`.
- [ ] T004 Overlap only proven independent cold reads. Left out: no count showed the serial cold reads dominating the first page.
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T005 Compare suites and paired measurements. Record removals. [VERIFIED_AT:d96c84d39]
  Proof: the named suites passed in `runs/joined/joined-rest-2` (59 tests, 7 suites). No paired timings were taken; AC-003 stays Unmet and nothing was removed.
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

- [ ] CHK-001 [P0] Save the initial LibraryRefresh.unchanged failure. Not done as a separate old-code run; the derivation counts stand in for it (see T001).
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] Verify scope and rollback. [VERIFIED_AT:d96c84d39]
  Only the read cache and the refresh derivations changed; each kept derivation can return to recomputing per refresh independently.
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] Check the [edge cases](spec.md#l2-edge-cases). Partly: a missing version reads afresh and a partial figures reading is not kept; slow old reads and live additions are covered by the existing refresh suites, not replayed here.
- [ ] CHK-021 [P0] Attach both pairs. Not done: no paired first-page readings on this busy Mac.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] Confirm zero visible windows and synthetic inputs only. [VERIFIED_AT:d96c84d39]
  The tests use a temporary store and invented meetings (`library-refresh-tests.swift`).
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
