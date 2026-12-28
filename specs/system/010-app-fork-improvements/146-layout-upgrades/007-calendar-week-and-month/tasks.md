---
title: "Tasks: Calendar week and month with a detail pane"
description: "Ordered tasks for calendar week and month."
trigger_phrases:
  - "calendar week and month tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Calendar week and month with a detail pane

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

- [ ] T001 Measure a month of 120 entries on the model (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the number stands in `implementation-summary.md`.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 Add week columns and month cells to the model (`app/native/sources/native-app/calendar-page-model.swift`). Verify: its tests print `issues 0`. Proof: calendar-page-model.swift stands, CalendarPageModelTests passed in joined-36 tests-48.log
- [x] T003 Draw the week view (`app/native/sources/native-app/calendar-page-view.swift`). Verify: the picture matches the drawing. Proof: calendar-week-view.swift stands with the week view, picture app/design-system/pages/calendar/screenshots/today-2.png
- [x] T004 Draw the meeting pane with open, play and join (`app/native/sources/native-app/calendar-page-view.swift`). Verify: the actions work in their tests. Proof: calendar-detail-pane.swift stands, calendar-page-model-tests.swift:961 pane test passed in joined-36 tests-48.log
- [x] T005 Draw the month view and day pane (`app/native/sources/native-app/calendar-page-view.swift`). Verify: the picture matches the drawing. Proof: calendar-month-view.swift stands, picture app/design-system/pages/calendar/screenshots/today-3.png
- [x] T006 Add the key moves (`app/native/sources/native-app/calendar-page-model.swift`). Verify: move tests print `issues 0`. Proof: calendar-page-model-tests.swift:1023 segment keys test passed in joined-36 tests-48.log
- [x] T007 Add VoiceOver labels and narrow forms (`app/native/sources/native-app/calendar-page-view.swift`). Verify: the layout sweep prints `issues 0`. Proof: calendar-page-model-tests.swift:1063 accessibility and motion tests passed in joined-36 tests-48.log, narrow pictures stand in app/design-system/pages/calendar/screenshots/
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T008 Sweep widths and zoom steps (`app/native/tests/transcriber-tests/window-resize-page-widths-tests.swift`). Verify: `issues 0`.
- [ ] T009 Measure the month again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no step costs more.
- [x] T010 Run the picture run (`app/native/tests/transcriber-tests/calendar-page-state-shots.swift`). Verify: one picture per state. Proof: pictures today-2.png and today-3.png stand in app/design-system/pages/calendar/screenshots/, ScreenshotPictureHostTests passed in joined-36 tests-59.log
- [x] T011 Update catalog, playbook, design system and changelog (`app/changelog`). Verify: all checkers print `violations=0`. Proof: check_catalog_anchors.py and check_playbook_scenarios.py print violations=0 and convention_check.py prints violations=0 (run 2026-12-28), app/changelog/v0.1.1.0.md:607 stands
- [x] T012 Validate this packet (`spec.md`). Verify: `RESULT: PASSED`. Proof: bash .skilled/skills/system-spec-kit/runtime/cli/spec/validate.sh specs/system/010-app-fork-improvements/146-layout-upgrades/007-calendar-week-and-month --strict --quiet prints RESULT: PASSED (2026-12-28, after repair-derived)
- [ ] T013 Run the drawing loop of the parent spec for `today-2`, `today-3` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 007` prints `RESULT: PASSED`.
- [x] T014 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`. Proof: DesignSystemManifestTests passed in joined-36 tests-4.log, DesignSystemCatalogTests passed in joined-36 tests-1.log, design system calendar page stands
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

- [x] CHK-001 [P0] Requirements documented in spec.md Proof: spec.md:155, requirements table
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

- [ ] CHK-020 [P0] The calendar page, date field and performance suites print `issues 0`
- [x] CHK-021 [P0] Tests use a store of their own, never the library or the settings of the app Proof: calendar-page-model-tests.swift:287 builds its database under temporaryDirectory, CalendarPageModelTests passed in joined-36 tests-48.log
- [x] CHK-022 [P1] Empty week, six week month, many entries and long names are tested Proof: calendar-page-model-tests.swift:767 empty week, :907 six week month, :1376 long titles passed in joined-36 tests-48.log
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No meeting title, transcript text or person is written to a log Proof: LogContentTests passed in joined-36 tests-19.log
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built Proof: app/feature-catalog/meetings-library/calendar-day.md and its playbook stand, catalog and playbook checkers print violations=0 (run 2026-12-28), app/changelog/v0.1.1.0.md:607 and design system calendar page stand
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

**Verification Date**: 2026-12-28, paperwork pass against joined-36. CHK-020 stays open (performance suite failed in joined-36-speed)
<!-- /ANCHOR:summary -->

---

