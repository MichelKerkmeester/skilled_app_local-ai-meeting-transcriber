---
title: "Tasks: Read a long waveform without blocking the next one"
description: "Checks and tasks for waveform read."
trigger_phrases:
  - "waveform read tasks"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: Read a long waveform without blocking the next one

<!-- ANCHOR:notation -->
## Task Notation

Mark only verified tasks.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [ ] T001 Fail WaveRead.buffer on more than one allocation. Fail WaveRead.leave on continued reading.
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T002 Expose read and lifetime counters to the fixture.
- [ ] T003 Await the actor with cancellation intact.
- [ ] T004 Move allocation and verify tail accounting.
- [ ] T005 Exercise both players and two concurrent consumers.
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T006 Compare wave-switch plus cold, memory and disk controls.
- [ ] T007 Save allocation, peak and hold evidence. Document player parity and validate.
<!-- /ANCHOR:phase-3 -->

<!-- ANCHOR:completion -->
## Completion Criteria

Require faster switching, complete identical peaks and safe recording holds.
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

- [ ] CHK-001 [P0] WaveRead.buffer demonstrates the original failure.
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] Verify rollback.
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] Verify no stale cache, sound or released hold.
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
