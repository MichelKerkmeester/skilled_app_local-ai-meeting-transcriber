---
title: "Tasks: Templates page with a standing list, note blocks and a command line"
description: "Ordered tasks for the templates list, the note blocks and the templates command."
trigger_phrases:
  - "templates list and command line tasks"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/043-templates-list-and-command-line"
    last_updated_at: "2026-12-27T00:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the ordered tasks for this phase"
    next_safe_action: "Build, draw and check"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-043-templates-list-and-command-line"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Templates page with a standing list, note blocks and a command line

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:notation -->
## Task Notation

| Prefix | Meaning |
|--------|---------|
| `[ ]` | Pending |
| `[x]` | Completed |
| `[P]` | Parallelizable |
| `[B]` | Blocked |

**Task Format**: `T### [P?] Description (file path). Verify: <command> prints <expected output>`. `T <Suite>` means `swift test --package-path app/native --filter <Suite>`. When `spec.md` declares a Watch Set, a `[x]` task appends `[VERIFIED_AT:<sha>]` naming the commit its Verify ran at, plus `:<digest12>` copied from the `expected_digest` detail EVIDENCE_STATE_FINGERPRINT prints with `--digests`.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [ ] T001 Add the command line origin and date to the stored template and the codec (`app/native/sources/transcriber-core/custom-meeting-template-codec.swift`). Verify: T TemplatesCommandTests prints `issues 0`
- [ ] T002 Add the Action items kind and the template relay contract (`app/native/sources/transcriber-core/meeting-templates.swift`). Verify: T TemplatesCommandTests prints `issues 0`
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T003 Build the standing list with the offered draft and opening on the default (`app/native/sources/native-app/meeting-templates-view.swift`). Verify: T TemplatesCommandTests prints `issues 0`
- [ ] T004 Restyle the blocks as a note with the top head, the form menu and copy (`app/native/sources/native-app/meeting-templates-blocks-view.swift`). Verify: T TemplateBlockEditorTests prints `issues 0`
- [ ] T005 Add the plus between blocks with the shared kinds menu (`app/native/sources/native-app/meeting-templates-blocks-view.swift`). Verify: the picture run writes `templates-b-5`
- [ ] T006 Build the templates command (`app/native/sources/transcriber-cli/templates-command.swift`). Verify: T TemplatesCommandTests prints `issues 0`
- [ ] T007 Serve the template relay with the refusal while edited (`app/native/sources/native-app/settings-apply-relay.swift`). Verify: T TemplatesRelayTests prints `issues 0`
- [ ] T008 Write the skill chapter with one worked example (`sk-cli--skilled-transcriber/references/templates-and-vocabulary.md`). Verify: the chapter stands and names check and create
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T009 Run the template and command suites (`app/native/tests/transcriber-tests/templates-command-tests.swift`). Verify: the filters print `issues 0`
- [ ] T010 Draw and look at the chosen states (`app/native/tests/transcriber-tests/templates-state-shots.swift`). Verify: the picture run writes `templates-b-1`, `templates-b-2` and `templates-b-5`
- [ ] T011 Update documents (`app/design-system/pages/templates/README.md`). Verify: `bash L/check.sh . 6` shows no FAIL and `violations=0`
- [ ] T012 Validate this phase (`specs/system/010-app-fork-improvements/146-layout-upgrades/043-templates-list-and-command-line/spec.md`). Verify: `validate.sh --strict` prints `RESULT: PASSED`
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`
- [ ] No `[B]` blocked tasks remaining
- [ ] Manual verification passed
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:cross-refs -->
## Cross-References

- **Specification**: See `spec.md`
- **Plan**: See `plan.md`
<!-- /ANCHOR:cross-refs -->

---

## Verification Checklist

<!-- ANCHOR:protocol -->
## Verification Protocol

| Priority | Handling | Completion Impact |
|----------|----------|-------------------|
| **[P0]** | HARD BLOCKER | Cannot claim done until complete |
| **[P1]** | Required | Must complete OR get user approval |
| **[P2]** | Optional | Can defer with documented reason |
<!-- /ANCHOR:protocol -->

---

<!-- ANCHOR:pre-impl -->
## Pre-Implementation

- [ ] CHK-001 [P0] Requirements documented in spec.md
- [ ] CHK-002 [P0] Technical approach defined in plan.md
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] `python3 scripts/checks/convention_check.py app` prints `violations=0`
- [ ] CHK-011 [P0] The compile log holds no error
- [ ] CHK-012 [P1] Comments explain the durable why and name no packet or task
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The templates command, block editor and page suites print `issues 0` on the joined run
- [ ] CHK-021 [P0] Tests use a config of their own, never the real library or config
- [ ] CHK-022 [P1] The smallest window, a zoom change and a template being edited are covered
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] No meeting content or key enters a templates call, a log or a tracked file
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P1] Skill, catalog, playbook and design system describe the change as built
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [ ] CHK-050 [P1] Logs and trial pictures live outside the tracked tree
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|----------|-------|----------|
| P0 Items | 7 | 0/7 |
| P1 Items | 4 | 0/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: none, the lane build is pending in the queue
<!-- /ANCHOR:summary -->

---
