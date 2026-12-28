---
title: "Tasks: Transcript with rows, speaker choice and a player with lanes"
description: "Ordered tasks for meeting transcript player."
trigger_phrases:
  - "meeting transcript player tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Transcript with rows, speaker choice and a player with lanes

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

- [x] T001 Measure scroll of a long transcript while playing (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`. [VERIFIED_AT:5540a9f5f737851d205d77873bd5fae3f0d99053:4fc0fd3aaed5]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 Write lane and skip span rules (`app/native/sources/native-app/meeting-speaker-lanes.swift`). Verify: `meeting-speaker-lanes-tests.swift` prints `issues 0`. [VERIFIED_AT:5540a9f5f737851d205d77873bd5fae3f0d99053:dc906904a03d]
- [x] T003 Redraw the turn row and the find line with the speaker button (`app/native/sources/native-app/meeting-transcript-view.swift`). Verify: the transcript suites print `issues 0`. [VERIFIED_AT:5540a9f5f737851d205d77873bd5fae3f0d99053:d114586f2b00]
- [x] T004 Move the player to the foot with waveform, speed and toggles and keep skip back and forward (`app/native/sources/native-app/meeting-recording-player-view.swift`). Verify: the closed picture matches the drawing. [VERIFIED_AT:5540a9f5f737851d205d77873bd5fae3f0d99053:1c26f3a7ceca]
- [x] T005 Draw the lanes with jump and name press (`app/native/sources/native-app/meeting-speaker-lanes.swift`). Verify: the open picture matches the drawing. [VERIFIED_AT:5540a9f5f737851d205d77873bd5fae3f0d99053:82b298419763]
- [x] T006 Add the playback floor to the silence scan and cache the gaps (`app/native/sources/native-app/meeting-silence-scanner.swift`). Verify: the split suite still prints `issues 0`. [VERIFIED_AT:5540a9f5f737851d205d77873bd5fae3f0d99053:cdfb6508436f]
- [x] T007 Pass over skip spans in the playback model (`app/native/sources/native-app/meeting-playback-model.swift`). Verify: the playback suite prints `issues 0`. [VERIFIED_AT:5540a9f5f737851d205d77873bd5fae3f0d99053:47001edeaeef]
- [x] T008 Add the Add to notes row to the Actions panel, keys and VoiceOver labels (`app/native/sources/native-app/meeting-detail-view.swift`). Verify: the page and accessibility tests print `issues 0`. [VERIFIED_AT:5540a9f5f737851d205d77873bd5fae3f0d99053:dcfd2e73bbc8]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T009 Sweep widths and zoom steps (`app/native/tests/transcriber-tests/window-resize-meeting-page-tests.swift`). Verify: `issues 0`. Proof: WindowResizeMeetingPageTests passed in joined-36-speed (runs/joined/joined-36-speed/WindowResizeMeetingPageTests.log)
- [ ] T010 Measure scroll while playing again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no step costs more than in setup.
- [x] T011 Run the picture run (`app/native/tests/transcriber-tests/meeting-page-state-shots.swift`). Verify: one picture per state. [VERIFIED_AT:5540a9f5f737851d205d77873bd5fae3f0d99053:44dfe0f264d8]
- [x] T012 Update catalog, playbook, design system and changelog (`app/changelog`). Verify: all checkers print `violations=0`. [VERIFIED_AT:5540a9f5f737851d205d77873bd5fae3f0d99053:463f0d5c9c12]
- [x] T013 Validate this packet (`spec.md`). Verify: `RESULT: PASSED`. [VERIFIED_AT:5540a9f5f737851d205d77873bd5fae3f0d99053:fc54839c21b0]
- [ ] T014 Run the drawing loop of the parent spec for `transcript-1`, `transcript-2`, `transcript-3` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 005` prints `RESULT: PASSED`.
- [x] T015 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`. Proof: DesignSystemManifestTests passed in joined-36 tests-4.log, DesignSystemCatalogTests passed in joined-36 tests-1.log, design system meeting page stands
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

- [x] CHK-001 [P0] Requirements documented in spec.md Proof: spec.md:172, requirements table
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

- [ ] CHK-020 [P0] The transcript, playback, split, performance and new lane suites print `issues 0`
- [x] CHK-021 [P0] Tests use a store of their own, never the library or the settings of the app Proof: meeting-page-tests.swift:1153 builds under temporaryDirectory, MeetingPageTests passed in joined-36 tests-114.log
- [x] CHK-022 [P1] No recording, no times, one speaker, many speakers and a three hour meeting are tested Proof: meeting-speaker-lanes-tests.swift:66, :74 and :57 passed in joined-36 tests-14.log, no-recording picture stands in app/design-system/pages/meeting/screenshots/
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No meeting title, transcript text or person is written to a log Proof: LogContentTests passed in joined-36 tests-19.log
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built Proof: app/feature-catalog/meetings-library/transcript-view.md and its playbook stand, catalog and playbook checkers print violations=0 (run 2026-12-28), design system meeting pictures stand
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

**Verification Date**: 2026-12-26. Built and drawn in lane runs round2 to round5. Tests compiled in those runs and did not run, under the code-first instruction of 26 December 2026. T009, T010, T013, T014 and T015 stay open for the joined test run, the packet validation after this record, the drawing review and the operator answer.
<!-- /ANCHOR:summary -->

---

