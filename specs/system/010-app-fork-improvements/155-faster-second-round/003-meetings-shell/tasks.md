---
title: "Tasks: Keep width changes in the Meetings layout"
description: "Checks and tasks for meetings shell."
trigger_phrases:
  - "meetings shell tasks"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: Keep width changes in the Meetings layout

<!-- ANCHOR:notation -->
## Task Notation

Mark only verified tasks.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [ ] T001 Fail ShellCost.width and ShellCost.days with a busy past week and unchanged input.
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T002 Trace input, header and placement separately.
- [ ] T003 Split out current page inputs. Keep selection reads local.
- [ ] T004 Calculate shown days once and extract the stable header.
- [ ] T005 Verify live changes, picker dismissal and geometry.
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T006 Rerun meetings-shell and the unchanged ten actions. Separate step and commit costs.
- [ ] T007 Save decision, frame gaps and design checks. Validate.
<!-- /ANCHOR:phase-3 -->

<!-- ANCHOR:completion -->
## Completion Criteria

Keep each qualifying reduction separately. Report how far each path remains from one frame.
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

- [ ] CHK-001 [P0] ShellCost.width demonstrates the original failure.
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] Verify rollback.
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] Compare all three header forms at fluid zoom.
- [ ] CHK-021 [P0] Retain paired readings.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] Verify isolation.
<!-- /ANCHOR:security -->

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P1] Record unknowns.
<!-- /ANCHOR:docs -->

<!-- ANCHOR:file-org -->
## File Organization

- [ ] CHK-050 [P1] Link evidence.
<!-- /ANCHOR:file-org -->

<!-- ANCHOR:summary -->
## Verification Summary

Verified 0/5 P0 and 0/2 P1.
<!-- /ANCHOR:summary -->
