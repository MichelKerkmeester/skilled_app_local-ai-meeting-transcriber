---
title: "Tasks: The page for people"
description: "The public install page for the free build: download, Open Anyway rescue, checksum, uninstall that protects the library, and the one manual reinstall"
trigger_phrases:
  - "download and updates public page and install tasks"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: The page for people

<!-- ANCHOR:notation -->
## Task Notation

Work in order after the entry condition. Check each item against recorded evidence. A task line that starts with `Owner:` is done in person by the owner; every other line is a worker task.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [ ] T001 Owner: approve the page's warning order and the Homebrew question (`008-public-page-and-install/page-record.md`). Verify: the approval is recorded with the tap decision
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T002 Draft the install page from proved rows only (`README.md`). Verify: every behavioural sentence traces in `page-record.md` to a phase 007 row or is removed
- [ ] T003 Prove the checksum command on a clean download (`008-public-page-and-install/page-record.md`). Verify: the printed command, run as printed, matches the hosted artifact's SHA-256
- [ ] T004 Write uninstall and manual-reinstall wording from observed paths (`README.md`). Verify: app and library folder are named separately and today's-installs sentence is present and dated
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T005 Owner: publish by hand after reading the final texts (`008-public-page-and-install/page-record.md`). Verify: the committed appcast copy matches the served feed byte for byte at publication
- [ ] T006 Write the implementation summary and validate this folder (`008-public-page-and-install/implementation-summary.md`). Verify: `bash .skilled/skills/system-spec-kit/runtime/cli/spec/validate.sh specs/system/010-app-fork-improvements/157-download-and-updates/008-public-page-and-install --strict --quiet` prints `RESULT: PASSED`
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
