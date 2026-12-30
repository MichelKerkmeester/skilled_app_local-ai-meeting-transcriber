---
title: "Tasks: Decisions and the free signature"
description: "Settle the free Stage A signature, bundle, licences, version and update key before any DMG is promised"
trigger_phrases:
  - "download and updates decisions and free signature tasks"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: Decisions and the free signature

<!-- ANCHOR:notation -->
## Task Notation

Work in order after the entry condition. Check each item against recorded evidence. A task line that starts with `Owner:` is done in person by the owner; every other line is a worker task.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [ ] T001 Owner: run the Sparkle key presence check in person (`001-decisions-and-free-signature/decisions.md`). Verify: the record says present or absent and where a backup will live, and holds no key material
- [ ] T002 Owner: read the Apple Development certificate categories in person (`001-decisions-and-free-signature/decisions.md`). Verify: the record holds only an expiry year and a yes-or-no on a personal name or mail address in the subject, never the subject itself
- [ ] T003 Owner: search the display name for trademark conflicts (`001-decisions-and-free-signature/decisions.md`). Verify: the record names the search, its date and its result
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T004 Inventory licences and bundled weight files (`001-decisions-and-free-signature/script-disposition.md`). Verify: every licence path named by `scripts/check_licenses.sh` appears, and the bundle weight listing names each file over 1 MB under `Contents/Resources` with its terms or UNKNOWN
- [ ] T005 Read every release script and write its free-mode verdict (`001-decisions-and-free-signature/script-disposition.md`). Verify: one row per script in In Scope, each ending usable, needs change with the change, or drop, with a file and line reference
- [ ] T006 Write the signature comparison (`001-decisions-and-free-signature/signature-choice.md`). Verify: all three identities are judged on permission survival, keychain readability, Sparkle acceptance, duration and personal-data exposure, each with a pinned source or an UNKNOWN rehearsal
- [ ] T007 Draft the decision record with a recommendation per question (`001-decisions-and-free-signature/decisions.md`). Verify: each question in section 10 of `spec.md` has a decided value or an UNKNOWN with its settling check
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T008 Run the reader check over all three documents (`001-decisions-and-free-signature/decisions.md`). Verify: every decision phases 002 to 008 needs is answered or UNKNOWN with a named check, and the diff holds no secret
- [ ] T009 Write the implementation summary and validate this folder (`001-decisions-and-free-signature/implementation-summary.md`). Verify: `bash .skilled/skills/system-spec-kit/runtime/cli/spec/validate.sh specs/system/010-app-fork-improvements/157-download-and-updates/001-decisions-and-free-signature --strict --quiet` prints `RESULT: PASSED`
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
