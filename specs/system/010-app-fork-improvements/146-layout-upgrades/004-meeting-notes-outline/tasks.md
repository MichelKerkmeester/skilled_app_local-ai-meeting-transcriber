---
title: "Tasks: Meeting notes with an outline and the words behind a sentence"
description: "Ordered tasks for meeting notes outline."
trigger_phrases:
  - "meeting notes outline tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Meeting notes with an outline and the words behind a sentence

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

**Task Format**: `T### [P?] Description (file path). Verify: <command> prints <expected output>`. When `spec.md` declares a Watch Set, a `[x]` task appends `[VERIFIED_AT:<sha>]` naming the commit its Verify ran at, plus `:<digest12>` copied from the `expected_digest` detail EVIDENCE_STATE_FINGERPRINT prints with `--digests`.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 List every time link path and every test that pins the rail (`app/native/sources/native-app/meeting-detail-view.swift`). Verify: the list stands in `plan.md` notes.
- [x] T002 Measure scroll and resize of the meeting page on the present head (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Write the outline, proof and fold rules (`app/native/sources/native-app/meeting-page-models.swift`). Verify: `meeting-notes-outline-tests.swift` prints `issues 0`.
- [x] T004 Draw the outline pane and follow the scroll (`app/native/sources/native-app/meeting-notes-outline.swift`). Verify: the current section is chosen in its test.
- [x] T005 Build the details pane with people, facts and recording and keep related meetings under it (`app/native/sources/native-app/design-system/organisms/context-rail.swift`). Verify: the page suite prints `issues 0`.
- [x] T006 Lay out the three columns and move the player off Notes (`app/native/sources/native-app/meeting-detail-view.swift`). Verify: the first picture matches the first drawing.
- [x] T007 Open the proof pane from a time, mark the sentence and close on second press or Escape (`app/native/sources/native-app/meeting-detail-view.swift`). Verify: the second picture matches the second drawing.
- [x] T008 Ask for times and keep only those where a line starts (`app/native/sources/native-app/meeting-summary-client.swift`). Verify: its tests print `issues 0`.
- [x] T009 Add keys, VoiceOver labels and the Reduce Motion choice (`app/native/sources/native-app/meeting-notes-outline.swift`). Verify: the accessibility tests print `issues 0`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T010 Sweep widths and zoom steps (`app/native/tests/transcriber-tests/window-resize-meeting-page-tests.swift`). Verify: `issues 0`.
- [x] T011 Measure scroll and resize again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no step costs more than in setup.
- [x] T012 Run the picture run for the states (`app/native/tests/transcriber-tests/meeting-page-state-shots.swift`). Verify: one picture per state.
- [x] T013 Update catalog, playbook, design system and changelog (`app/changelog`). Verify: all checkers print `violations=0`.
- [x] T014 Validate this packet (`spec.md`). Verify: `RESULT: PASSED`. Proof: validate run recorded in implementation-summary.md Verification
- [ ] T015 Run the drawing loop of the parent spec for `notes-1`, `notes-2` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 004` prints `RESULT: PASSED`.
- [x] T016 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining Proof: no [B] task line stands in tasks.md, only the notation row at line 24.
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

- [x] CHK-001 [P0] Requirements documented in spec.md Proof: spec.md:171, requirements table
- [x] CHK-002 [P0] Technical approach defined in plan.md Proof: plan.md:17, technical approach
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 -I scripts/checks/convention_check.py app` prints `violations=0` Proof: python3 -I scripts/checks/convention_check.py app prints violations=0 (run 2026-12-28)
- [x] CHK-011 [P0] The compile log holds no error Proof: joined-36 out.txt compiled every shard, only the People table test failed (runs/joined/joined-36/out.txt)
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task Proof: convention_check.py run 2026-12-28 prints comment-issue-id=0 and violations=0
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The meeting page, notes page, playback, performance and new outline suites print `issues 0`
- [x] CHK-021 [P0] Tests use a store of their own, never the library or the settings of the app Proof: meeting-page-tests.swift:1153 builds under temporaryDirectory, MeetingNotesOutlineTests passed in joined-36 tests-105.log
- [x] CHK-022 [P1] No headings, no times, no transcript, no recording and twelve people are tested Proof: meeting-notes-outline-tests.swift:41 (no headings) and :189 (proof without turns) passed in joined-36 tests-105.log, app/design-system/pages/meeting/screenshots/04-notes-no-times.png stands
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No meeting title, transcript text or person is written to a log Proof: LogContentTests passed in joined-36 tests-19.log
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built Proof: app/feature-catalog/meetings-library/meeting-notes.md and its playbook stand, catalog and playbook checkers print violations=0 (run 2026-12-28), design system meeting page stands at app/design-system/pages/meeting/
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Logs and trial pictures live outside the tracked tree Proof: git ls-files | grep -c "\.log$" prints 0 (run 2026-12-28), trial pictures stand under the lane live folders, not in git
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|----------|-------|----------|
| P0 Items | 7 | 6/7 |
| P1 Items | 4 | 4/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: none, nothing is built
<!-- /ANCHOR:summary -->

---

