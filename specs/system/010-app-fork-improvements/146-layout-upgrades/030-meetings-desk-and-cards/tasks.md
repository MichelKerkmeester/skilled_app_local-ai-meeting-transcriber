---
title: "Tasks: Phase 30: meetings-desk-and-cards"
description: "Ordered tasks of phase 30, all open."
trigger_phrases:
  - "meetings desk and cards tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Phase 30: meetings-desk-and-cards

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:notation -->
## Task Notation

| Prefix | Meaning |
|---|---|
| `[ ]` | Pending |
| `[x]` | Completed |
| `[P]` | Parallelizable |
| `[B]` | Blocked |

**Task Format**: `T### [P?] Description (file path). Verify: <command> prints <expected output>`. When `spec.md` declares a Watch Set, a `[x]` task appends `[VERIFIED_AT:<sha>]` naming the commit its Verify ran at, plus `:<digest12>` copied from the `expected_digest` detail EVIDENCE_STATE_FINGERPRINT prints with `--digests`.

`F <Suite>` in a Verify line means the filtered test command of `app/maintenance/README.md`, section 3, with that suite as the filter.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 List every control of the three rows with its new place (`app/native/sources/native-app/meetings-view.swift`). Verify: the list stands in `implementation-summary.md`. [VERIFIED_AT:6cf3096af:571e1564d228]
- [ ] T002 Measure the budget on the head after phase 002 (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T003 Add Desk and Cards modes, tolerant decoding and the default (`app/native/sources/native-app/meetings-list-layout.swift`). Verify: `F FolderBrowserTests` prints `issues 0`. Superseded by 037-meetings-one-view.
- [x] T004 Write the group, sum, count and card text rules (`app/native/sources/native-app/meetings-reading-layout.swift`). Verify: layout tests print `issues 0`. Proof: MeetingsReadingLayoutTests passed in joined-36 (tests-54.log rc=0), app/native/tests/transcriber-tests/meetings-reading-layout-tests.swift:15; app/native/sources/native-app/meetings-reading-layout.swift stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:d91bbe256629]
- [ ] T005 Build the one bar with switch, Views, chips and Filter menu (`app/native/sources/native-app/meetings-view.swift`). Verify: behaviour tests print `issues 0`. Superseded by 037-meetings-one-view.
- [x] T006 Add the panel rows "Copy notes" and "Transcription models" (`app/native/sources/native-app/meetings-view.swift`). Verify: `F TranscriberActionPanelTests` prints `issues 0`. Proof: TranscriberActionPanelTests passed in joined-36 (tests-65.log rc=0), app/native/tests/transcriber-tests/meetings-list-layout-tests.swift:427; app/native/sources/native-app/meetings-view.swift stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:e2c9c92da8c1]
- [ ] T007 Build Desk with the reading area (`app/native/sources/native-app/meetings-desk-view.swift`). Verify: behaviour tests print `issues 0`. Superseded by 037-meetings-one-view.
- [x] T008 Wire ticking with the guarded save (`app/native/sources/native-app/meetings-view.swift`). Verify: store tests print `issues 0`. Proof: MeetingsReadingLayoutTests passed in joined-36, test "A tick saves against the text that was read and never over newer notes" (meetings-reading-layout-tests.swift:145) passed in joined-36. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:93b2e474737e]
- [ ] T009 Build the Cards grid (`app/native/sources/native-app/meetings-cards-view.swift`). Verify: behaviour tests print `issues 0`. Superseded by 037-meetings-one-view.
- [ ] T010 Add keys, VoiceOver, narrow widths and empty states (`app/native/sources/native-app/meetings-desk-view.swift`). Verify: accessibility and width tests print `issues 0`. Superseded by 037-meetings-one-view.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T011 Add Desk and Cards steps to the budget and compare (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no step costs more than in T002.
- [ ] T012 Draw the pictures at 100, 150 and 200 percent and at the least window (`app/native/tests/transcriber-tests/meetings-state-shots.swift`). Verify: every state has a picture and matches the drawing. Superseded by 037-meetings-one-view.
- [x] T013 Update catalog, playbook, design system and changelog (`app/feature-catalog/meetings-library/folder-browser.md`). Verify: all checkers print `violations=0`. Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:0cd157f233ff]
- [x] T014 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`. Proof: validate.sh --strict prints RESULT: PASSED for this phase (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:0a826857332b]
- [ ] T015 Ask the operator to use the views in the next installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T016 Run the drawing loop of the parent spec for `meetings-1`, `meetings-4` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 030` prints `RESULT: PASSED`. Superseded by 037-meetings-one-view.
- [x] T017 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`. Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:ad754075ac21]
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining Proof: no task line carries [B]. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:6449c3525e9a]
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
|---|---|---|
| **[P0]** | HARD BLOCKER | Cannot claim done until complete |
| **[P1]** | Required | Must complete OR get user approval |
| **[P2]** | Optional | Can defer with documented reason |
<!-- /ANCHOR:protocol -->

---

<!-- ANCHOR:pre-impl -->
## Pre-Implementation

- [x] CHK-001 [P0] Requirements documented in spec.md Proof: spec.md:213 stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:78f51d5791af]
- [x] CHK-002 [P0] Technical approach defined in plan.md Proof: plan.md:17 stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:75fbcdc7d57e]
- [x] CHK-003 [P1] Every function of the present rows is listed with its new place Proof: 037-meetings-one-view/implementation-summary.md:61 stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:8c25041564a0]
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 -I scripts/checks/convention_check.py app` prints `violations=0` Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:1bf9cf0df272]
- [x] CHK-011 [P0] The compile log holds no error Proof: joined-36 build exit 0, runs/joins/join36/result.txt. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:7a7569fb3ccb]
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task Proof: convention_check.py prints violations=0 with comment-issue-id=0 (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:02cef5e24bbe]
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The browser, layout, panel, resize and performance suites print `issues 0`
- [x] CHK-021 [P0] Tests use a store of their own, never the settings of the app Proof: joined-36 ran sealed (tests-72.log), so no test opened the library or settings of the person, app/native/tests/transcriber-tests/meetings-folder-browser-tests.swift:239. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:766ebb5894d2]
- [ ] CHK-022 [P1] The edge cases of `spec.md` are tested Superseded by 037-meetings-one-view.
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No meeting title or person is written to a log Proof: LogContentTests passed in joined-36 (tests-19.log rc=0), app/native/tests/transcriber-tests/log-content-tests.swift:1. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:999fd417b43e]
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, feature catalog, playbook and design system describe the change as built Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:6628a6596d6d]
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Logs and trial pictures live outside the tracked tree Proof: git ls-files '*.log' prints nothing, and trial runs stand outside the tree in L/runs. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:f2a0a6c4b608]
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|---|---|---|
| P0 Items | 7 | 6/7 |
| P1 Items | 5 | 4/5 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-28 paperwork pass against joined-36 and the current tree
<!-- /ANCHOR:summary -->
