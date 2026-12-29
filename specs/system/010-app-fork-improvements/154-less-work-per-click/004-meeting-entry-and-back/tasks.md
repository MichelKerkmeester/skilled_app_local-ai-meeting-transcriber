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

Work in order after the entry gate. Check each item against recorded evidence.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [ ] T001 Fail rail and frames. Count mounts separately from bodies. Verify the failure on unchanged code.
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T002 Move reads and replace length keys.
- [ ] T003 Guard identical editor passes and verify undo.
- [ ] T004 Attach one browser model and restore offsets.
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T005 Run the named suites and compare the hidden measurements. Record removals and remaining gaps.
- [ ] T006 Update the report, design records and packet. Validate the documents.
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

- [ ] CHK-001 [P0] Save the initial MeetingEntry.rail failure.
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] Review the file boundary and rollback.
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] Check citations, attendance, deleted targets, Chat return, unsaved edits, undo and selection after rapid navigation.
- [ ] CHK-021 [P0] Attach both baseline and both candidate readings.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] Confirm zero visible windows and synthetic inputs only.
<!-- /ANCHOR:security -->

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P1] Record the decision and the remaining uncertainty.
<!-- /ANCHOR:docs -->

<!-- ANCHOR:file-org -->
## File Organization

- [ ] CHK-050 [P1] Keep the evidence with the phase report.
<!-- /ANCHOR:file-org -->

<!-- ANCHOR:summary -->
## Verification Summary

P0 verified 0 of 5. P1 verified 0 of 2. No verification yet.
<!-- /ANCHOR:summary -->
