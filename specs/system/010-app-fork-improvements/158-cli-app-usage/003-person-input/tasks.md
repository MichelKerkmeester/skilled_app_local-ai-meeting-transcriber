---
title: "Tasks: Phase 3: person-input"
description: "Task Format: T### [P?] Description (file path). Verify: <command> prints <expected output>"
trigger_phrases:
  - "person input tasks"
importance_tier: "normal"
contextType: "general"
---

<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: Person input
<!-- ANCHOR:notation -->
## Task Notation

Work in order after the entry condition. Check each item against recorded evidence. A task line that starts with `Owner:` is done in person by the owner; every other line is a worker task.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [ ] T001 Owner: try the input commands on the scratch build once 002 exists (parent spec.md). Verify: the try is recorded in the phase summary
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T002 Write the input layer and the transparent order-in (app/native/sources/native-app/bot-mode.swift). Verify: BotInputTests hover, drag, hiddenness
- [ ] T003 Write hover, click --double/--right, drag, scroll, type, key, press, wait (app/native/sources/transcriber-cli/bot-command.swift). Verify: BotInputTests per command
- [ ] T004 Extend the request and reply types (app/native/sources/transcriber-core/bot-session.swift). Verify: encoding tests
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T005 Write the three rehearsal tests for the research UNKNOWNs (app/native/tests/transcriber-tests/bot-input-tests.swift). Verify: results recorded in implementation-summary.md
- [ ] T006 Run BotInputTests through the shared pool. Verify: passes; each test fails without its code; hiddenness holds after each batch
- [ ] T007 Validate this folder. Verify: validate.sh --strict prints RESULT: PASSED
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

Use the [shared gates](../spec.md#shared-gates). Name every test that did not run.
<!-- /ANCHOR:protocol -->

<!-- ANCHOR:pre-impl -->
## Pre-Implementation

- [ ] CHK-001 [P0] Record that the entry condition holds (this folder `spec.md`). Verify: the waits-for line of `spec.md` names only phases marked Planned or Complete in `../spec.md`.
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] Only the named files changed, or the extra one is reported (the phase files list). Verify: `git status --porcelain` names no file outside the files list of `spec.md`.
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] Every requirement has its proof in `acceptance-criteria.md`. Verify: each row of `acceptance-criteria.md` section 2 names a check that was run and where its output is recorded.
- [ ] CHK-021 [P0] Name the tests that did not run (the implementation summary). Verify: the summary lists each skipped check with its reason.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] No key, password, certificate name or private file content in any tracked file (the phase diff). Verify: the diff is read once end to end and holds no secret, no email address and no key material.
<!-- /ANCHOR:security -->

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P1] Every visible sentence this phase proves wrong is corrected in the same change. Verify: the corrected sentence and its evidence row appear together, or the summary names the phase that owns the correction.
<!-- /ANCHOR:docs -->

<!-- ANCHOR:file-org -->
## File Organization

- [ ] CHK-050 [P1] Keep evidence names in the implementation summary (`implementation-summary.md`). Verify: every proof the summary claims names the file or command output that holds it.
<!-- /ANCHOR:file-org -->

<!-- ANCHOR:summary -->
## Verification Summary

Planned: nothing has run. Fill this section when the phase runs, with the commands and their outputs.
<!-- /ANCHOR:summary -->
