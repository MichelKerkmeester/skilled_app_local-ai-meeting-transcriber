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

- [ ] T001 Fail order on main-actor writes. Capture timelines, including both producers, close and failure. Save recovery prefixes.
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T002 Add ordered intake and immutable inputs.
- [ ] T003 Move append and formatting together. Guard every publication.
- [ ] T004 Join both producers and drain on Stop before persistence. Replay interruption and failure cases.
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T005 Compare suites and paired measurements. Record removals.
- [ ] T006 Update report and design records. Validate.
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

- [ ] CHK-001 [P0] Save the initial RecordingClicks.order failure.
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] Verify scope and rollback.
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] Check the [edge cases](spec.md#l2-edge-cases).
- [ ] CHK-021 [P0] Attach both pairs.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] Confirm zero visible windows and synthetic inputs only.
<!-- /ANCHOR:security -->

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P1] Record gaps and decisions.
<!-- /ANCHOR:docs -->

<!-- ANCHOR:file-org -->
## File Organization

- [ ] CHK-050 [P1] Link the evidence.
<!-- /ANCHOR:file-org -->

<!-- ANCHOR:summary -->
## Verification Summary

Verified 0/5 P0 and 0/2 P1.
<!-- /ANCHOR:summary -->
