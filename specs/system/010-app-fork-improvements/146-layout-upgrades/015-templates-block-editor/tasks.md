---
title: "Tasks: Edit a template as blocks beside a live example"
description: "Ordered tasks for templates block editor."
trigger_phrases:
  - "templates block editor tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Edit a template as blocks beside a live example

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

- [x] T001 Write the block reader (`app/native/sources/transcriber-core/meeting-template-blocks.swift`). Verify: T TemplateBlockDocumentTests prints `issues 0`
- [x] T002 Add round trip and edit tests for all starters and hostile text (`app/native/tests/transcriber-tests/template-block-document-tests.swift`). Verify: T TemplateBlockDocumentTests prints `issues 0`
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Add the `blockColumn` and `exampleColumn` roles and the fold rule (`app/native/sources/native-app/design-system/tokens/fluid.swift`). Verify: T TemplateBlockEditorTests prints `issues 0`
- [x] T004 Build the page bar, block list and editor cards (`app/native/sources/native-app/meeting-templates-blocks-view.swift`). Verify: T TemplateBlockEditorTests prints `issues 0`
- [x] T005 Add drag, grip menu, hint and keyboard (`app/native/sources/native-app/meeting-templates-blocks-view.swift`). Verify: T TemplateBlockEditorTests prints `issues 0`
- [x] T006 Add invented sample lines per block kind (`app/native/sources/transcriber-core/meeting-template-skeleton.swift`). Verify: T MeetingTemplatePlaceholderTests prints `issues 0`
- [x] T007 Build the example panel and meeting choice (`app/native/sources/native-app/meeting-templates-blocks-view.swift`). Verify: T TemplateBlockEditorTests prints `issues 0`
- [x] T008 Move the old editors into Text mode and the list into the name menu (`app/native/sources/native-app/meeting-templates-view.swift`). Verify: T MeetingTemplatesPageTests prints `issues 0`
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T009 Run the template and budget suites (`app/native/tests/transcriber-tests/meeting-templates-page-tests.swift`). Verify: T MeetingTemplates prints `issues 0` and T PerformanceBudgetTests prints `issues 0`
- [x] T010 Draw and look at the states (`app/native/tests/transcriber-tests/templates-state-shots.swift`). Verify: the picture run writes one picture per state
- [x] T011 Update design system, catalog, playbook and changelog (`app/design-system/README.md`). Verify: `python3 scripts/checks/convention_check.py app` prints `violations=0`
- [ ] T012 Validate this phase (`specs/system/010-app-fork-improvements/146-layout-upgrades/015-templates-block-editor/spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`
- [ ] T013 Run the drawing loop of the parent spec for `templates-1`, `templates-2`, `templates-3` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 015` prints `RESULT: PASSED`.
- [x] T014 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`.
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

- [ ] CHK-020 [P0] The template block, template page and budget suites print `issues 0`
- [ ] CHK-021 [P0] Tests use a store of their own, never the data of the app
- [ ] CHK-022 [P1] Fences, repeated headings, mixed line endings and narrow windows are tested
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] No template text or meeting text is written to a log
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built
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

**Verification Date**: none, nothing is built
<!-- /ANCHOR:summary -->

---
