---
title: "Tasks: Make, move and resize within one frame"
description: "Drag layer for new, moved, resized and copied blocks, 8.3 ms per step"
trigger_phrases:
  - "calendar drag tasks"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: Make, move and resize within one frame

<!-- ANCHOR:notation -->
## Task Notation

Work in order after the entry condition. Check each item against recorded evidence.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Write the drag behaviour tests and the frame probe. Proof: `calendar-screen-drag-tests.swift` and the multi column case in `calendar-time-drag-tests.swift`.
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 Build the SwiftUI layer and measure it. Proof: SwiftUI layer built; times in the implementation summary.
- [ ] T003 Move the layer to AppKit only if the measure fails. Open: the optimised readings miss at worst on a loaded Mac, with no extra work behind the slow steps.
- [ ] T004 Record both readings. Open: the SwiftUI layer is read in Debug and optimised builds, no AppKit layer exists.
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T005 Run the named checks and record proof and gaps. Proof: run `joined-caldrag-10`, 49 suites.
- [x] T006 Write the implementation summary and validate this folder. Proof: `implementation-summary.md` and `validate.sh` on this folder.
<!-- /ANCHOR:phase-3 -->

<!-- ANCHOR:completion -->
## Completion Criteria

Every P0 requirement is Met or the gap is recorded and accepted by the owner.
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

- [x] CHK-001 [P0] Record that the entry condition holds. Proof: the grid, strip and month of phases 003 and 004 are in the code.
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] Only the named files changed, or the extra one is reported. Proof: extra files are listed in the implementation summary.
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] Every requirement has its proof. Open: REQ-001 is not met at worst in the readings, see the implementation summary.
- [x] CHK-021 [P0] Name the tests that did not run. Proof: listed in the implementation summary.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] Invented data and fakes only; no real account, calendar or library. Proof: invented events in hidden windows; no provider client is called.
<!-- /ANCHOR:security -->

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Design records of changed parts are updated in the same commit. Proof: `design-system/components/atoms/drag-hand-cursor/README.md`.
<!-- /ANCHOR:docs -->

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Keep evidence names in the implementation summary. Proof: run names in the implementation summary.
<!-- /ANCHOR:file-org -->

<!-- ANCHOR:summary -->
## Verification Summary

Behaviour is verified. The frame budget is not: see AC-001.
<!-- /ANCHOR:summary -->
