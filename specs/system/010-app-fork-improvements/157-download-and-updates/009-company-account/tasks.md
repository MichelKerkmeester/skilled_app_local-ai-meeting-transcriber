---
title: "Tasks: The company account"
description: "What an organisation enrolment needs, who may sign for the company, who holds the Developer ID and update keys, what happens when a person leaves, and the question to send"
trigger_phrases:
  - "download and updates company account tasks"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: The company account

<!-- ANCHOR:notation -->
## Task Notation

Work in order after the entry condition. Check each item against recorded evidence. A task line that starts with `Owner:` is done in person by the owner; every other line is a worker task.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [ ] T001 Owner: approve and send the company question (`009-company-account/company-account.md`). Verify: the sent text is the recorded three sentences, and the send date is recorded
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T002 Inventory organisation enrolment needs from Apple's pages (`009-company-account/company-account.md`). Verify: entity, D-U-N-S path, signatory rule, website and domain mail each cite the page read and date
- [ ] T003 Draft key custody and leaver steps (`009-company-account/company-account.md`). Verify: escrow with at least two holders, same-day access removal, same-team reissue and the EdDSA transition path are each written
- [ ] T004 Record the app-under-company fit question (`009-company-account/company-account.md`). Verify: name, bundle ID and licence-and-weights fit are listed as an owner-and-company decision with no legal conclusion
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T005 Record fee, duration and roles as read or UNKNOWN (`009-company-account/company-account.md`). Verify: no figure stands without its page, and every gap names its settling step
- [ ] T006 Write the implementation summary and validate this folder (`009-company-account/implementation-summary.md`). Verify: `bash .skilled/skills/system-spec-kit/runtime/cli/spec/validate.sh specs/system/010-app-fork-improvements/157-download-and-updates/009-company-account --strict --quiet` prints `RESULT: PASSED`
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
