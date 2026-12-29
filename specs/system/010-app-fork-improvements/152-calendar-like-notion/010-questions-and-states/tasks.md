---
title: "Tasks: Questions, limits and failures"
description: "The commit gate: ask before mail, ask which occurrences, say what a provider cannot do"
trigger_phrases:
  - "calendar questions and states tasks"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: Questions, limits and failures

<!-- ANCHOR:notation -->
## Task Notation

Work in order after the entry condition. Check each item against recorded evidence.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Write the failing gate tests with a fake client. The gate did not exist, so no red run was made.
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 Build the card and the gate.
- [x] T003 Add states, notices and the menu.
- [x] T004 Compare with A 08, 09, 14, 15, 21. Differences are in the summary.
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T005 Run the named checks and record proof and gaps.
- [x] T006 Write the implementation summary and validate this folder.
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

- [x] CHK-001 [P0] Record that the entry condition holds.
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] Only the named files changed, or the extra one is reported.
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [x] CHK-020 [P0] Every requirement has its proof. Where the proof is partial the criterion stays Unmet and the gap is recorded.
- [x] CHK-021 [P0] Name the tests that did not run.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] Invented data and fakes only; no real account, calendar or library.
<!-- /ANCHOR:security -->

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Design records of changed parts are updated in the same commit.
<!-- /ANCHOR:docs -->

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Keep evidence names in the implementation summary.
<!-- /ANCHOR:file-org -->

<!-- ANCHOR:summary -->
## Verification Summary

The items hold at `851b6b20f`. The proof and the gaps are in `implementation-summary.md`. Unmet criteria are listed in `acceptance-criteria.md`.
<!-- /ANCHOR:summary -->
