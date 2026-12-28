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

- [x] T001 Add the command line origin and date to the stored template and the codec (`app/native/sources/transcriber-core/custom-meeting-template-codec.swift`). Verify: T TemplatesCommandTests prints `issues 0` Proof: TemplatesCommandTests passed in joined-36 (tests-58.log rc=0), app/native/tests/transcriber-tests/templates-command-tests.swift:12; app/native/sources/transcriber-core/custom-meeting-template-codec.swift stands. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:863b01d7ec51]
- [x] T002 Add the Action items kind and the template relay contract (`app/native/sources/transcriber-core/meeting-templates.swift`). Verify: T TemplatesCommandTests prints `issues 0` Proof: TemplatesCommandTests passed in joined-36 (tests-58.log rc=0), app/native/tests/transcriber-tests/templates-command-tests.swift:12; app/native/sources/transcriber-core/meeting-templates.swift stands. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:c12b88483f39]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Build the standing list with the offered draft and opening on the default (`app/native/sources/native-app/meeting-templates-view.swift`). Verify: T TemplatesCommandTests prints `issues 0` Proof: TemplatesCommandTests passed in joined-36 (tests-58.log rc=0), app/native/tests/transcriber-tests/templates-command-tests.swift:12; app/native/sources/native-app/meeting-templates-view.swift stands. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:ca9bce0bc6e2]
- [x] T004 Restyle the blocks as a note with the top head, the form menu and copy (`app/native/sources/native-app/meeting-templates-blocks-view.swift`). Verify: T TemplateBlockEditorTests prints `issues 0` Proof: TemplateBlockEditorTests passed in joined-36 (tests-56.log rc=0), app/native/tests/transcriber-tests/template-block-editor-tests.swift:15; app/native/sources/native-app/meeting-templates-blocks-view.swift stands. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:48c27feb94b2]
- [x] T005 Add the plus between blocks with the shared kinds menu (`app/native/sources/native-app/meeting-templates-blocks-view.swift`). Verify: the picture run writes `templates-b-5` Proof: app/design-system/pages/templates/screenshots/templates-b-5.png stands. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:88db07a5b566]
- [x] T006 Build the templates command (`app/native/sources/transcriber-cli/templates-command.swift`). Verify: T TemplatesCommandTests prints `issues 0` Proof: TemplatesCommandTests passed in joined-36 (tests-58.log rc=0), app/native/tests/transcriber-tests/templates-command-tests.swift:12; app/native/sources/transcriber-cli/templates-command.swift stands. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:d609c6de2e91]
- [x] T007 Serve the template relay with the refusal while edited (`app/native/sources/native-app/settings-apply-relay.swift`). Verify: T TemplatesRelayTests prints `issues 0` Proof: TemplatesRelayTests passed in joined-36 (tests-59.log rc=0), app/native/tests/transcriber-tests/templates-command-tests.swift:364; app/native/sources/native-app/settings-apply-relay.swift stands. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:9b84704b4df5]
- [x] T008 Write the skill chapter with one worked example (`sk-cli--skilled-transcriber/references/templates-and-vocabulary.md`). Verify: the chapter stands and names check and create Proof: sk-cli--skilled-transcriber/references/templates-and-vocabulary.md:102 chapter stands, with the check and create example at line 111. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:9a2559659481]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T009 Run the template and command suites (`app/native/tests/transcriber-tests/templates-command-tests.swift`). Verify: the filters print `issues 0` Proof: TemplatesCommandTests passed in joined-36 (tests-58.log rc=0), app/native/tests/transcriber-tests/templates-command-tests.swift:12; app/native/tests/transcriber-tests/templates-command-tests.swift stands. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:f3eb144e7525]
- [x] T010 Draw and look at the chosen states (`app/native/tests/transcriber-tests/templates-state-shots.swift`). Verify: the picture run writes `templates-b-1`, `templates-b-2` and `templates-b-5` Proof: app/design-system/pages/templates/screenshots/templates-b-1.png stands, with templates-b-2.png and templates-b-5.png beside it. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:c5ba3723b69e]
- [x] T011 Update documents (`app/design-system/pages/templates/README.md`). Verify: `bash L/check.sh . 6` shows no FAIL and `violations=0` Proof: bash L/check.sh . 6 prints no FAIL and violations=0 (run 2026-12-28). [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:1642610d0610]
- [x] T012 Validate this phase (`specs/system/010-app-fork-improvements/146-layout-upgrades/043-templates-list-and-command-line/spec.md`). Verify: `validate.sh --strict` prints `RESULT: PASSED` Proof: validate.sh --strict prints RESULT: PASSED for this phase (run 2026-12-28). [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:9da7e6a9de7a]
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [x] All tasks marked `[x]` Proof: every T task stands ticked above. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:c7731fd1ffd3]
- [x] No `[B]` blocked tasks remaining Proof: no task line carries [B]. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:6449c3525e9a]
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

- [x] CHK-001 [P0] Requirements documented in spec.md Proof: spec.md:134 stands. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:222df1ca4712]
- [x] CHK-002 [P0] Technical approach defined in plan.md Proof: plan.md:15 stands. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:1f2f5fa1a668]
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 scripts/checks/convention_check.py app` prints `violations=0` Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:77c297a71ef7]
- [x] CHK-011 [P0] The compile log holds no error Proof: joined-36 build exit 0, runs/joins/join36/result.txt. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:7a7569fb3ccb]
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task Proof: convention_check.py prints violations=0 with comment-issue-id=0 (run 2026-12-28). [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:02cef5e24bbe]
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [x] CHK-020 [P0] The templates command, block editor and page suites print `issues 0` on the joined run Proof: TemplatesCommandTests, TemplateBlockEditorTests and MeetingTemplatesPageTests passed in joined-36, app/native/tests/transcriber-tests/templates-command-tests.swift:12. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:48feaffa9d8b]
- [x] CHK-021 [P0] Tests use a config of their own, never the real library or config Proof: joined-36 ran sealed (tests-58.log), so no test opened the library or settings of the person, app/native/tests/transcriber-tests/templates-command-tests.swift:12. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:77996653df09]
- [x] CHK-022 [P1] The smallest window, a zoom change and a template being edited are covered Proof: TemplatesCommandTests passed in joined-36, app/design-system/pages/templates/screenshots/templates-b-smallest.png stands. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:4179836872e8]
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No meeting content or key enters a templates call, a log or a tracked file Proof: TemplatesCommandTests passed in joined-36 (tests-84.log rc=0), app/native/tests/transcriber-tests/templates-command-tests.swift:12. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:24624d8b8149]
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Skill, catalog, playbook and design system describe the change as built Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:369c64cccd08]
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Logs and trial pictures live outside the tracked tree Proof: git ls-files '*.log' prints nothing, and trial runs stand outside the tree in L/runs. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:f2a0a6c4b608]
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|----------|-------|----------|
| P0 Items | 7 | 7/7 |
| P1 Items | 4 | 4/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-28 paperwork pass against joined-36 and the current tree
<!-- /ANCHOR:summary -->

---
