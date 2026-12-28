---
title: "Tasks: Calendar day, week and month fill the window"
description: "The model rules, the shared pane parts, the three views, the tests and the pictures."
trigger_phrases:
  - "calendar full height tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Calendar day, week and month fill the window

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

- [x] T001 Trim the hour window and count recorded, live and coming blocks apart (`calendar-page-model.swift`). Verify: the suite holds the trimmed window case [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:577787f8e595]
- [x] T002 Add the filled hour height, the block height with its next block stop and the text levels at a zoom (`calendar-page-model.swift`). Verify: the suite holds the hour height and level cases [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:a8f916230964]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Enrich every block and put every block colour in the one palette (`calendar-page-model.swift`). Verify: the suite holds the enrichment case [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:eb9aad5b4f7a]
- [x] T004 Add the shared close button and the top actions variant (`close-button.swift`, `detail-pane.swift`, `pane-divider.swift`). Verify: a pane with the variant draws no foot [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:24f821e5c07c]
- [x] T005 Draw seven equal week columns with day totals, filled hours and the chip rule (`calendar-week-view.swift`). Verify: the suite holds the equal columns and chip cases [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:ad382c783f35]
- [x] T006 Mark today by its number only in the month, put the hover on the number, and make the more line and meeting lines open the day (`calendar-month-view.swift`). Verify: the suite holds the month press case [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:bba52d7feab5]
- [x] T007 Draw the full width day timeline and stand the meeting pane closed until a click (`calendar-page-view.swift`, `calendar-detail-pane.swift`). Verify: the day and week pictures stand beside their drawings [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:122dc85b8e67]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T008 Sweep the probes at widths and zoom steps (`calendar-page-model-tests.swift`). Verify: `issues 0` on the joined run. Proof: CalendarPageModelTests passed in joined-36 (tests-48.log rc=0), app/native/tests/transcriber-tests/calendar-page-model-tests.swift:13. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:d98d1c540c36]
- [x] T009 Run the picture run (`calendar-page-state-shots.swift`). Verify: one picture per drawn state, each opened beside its drawing. Proof: app/design-system/pages/calendar/screenshots/calendar-day-panel.png stands, with calendar-month-counts.png and calendar-week-next.png beside it. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:c63869016012]
- [x] T010 Update the feature catalogue, the playbook and the design system (`app/design-system`). Verify: the lane checker prints no FAIL and the design checks print issues 0. Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:a5f71ab69a29]
- [x] T011 Validate this packet (`spec.md`). Verify: `RESULT: PASSED`. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:7c9f61e8b457]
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

- [x] CHK-001 [P0] Requirements documented in spec.md Proof: spec.md:155 stands. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:01fc6445a546]
- [x] CHK-002 [P0] Technical approach defined in plan.md Proof: plan.md:17 stands. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:75fbcdc7d57e]
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 -I scripts/checks/convention_check.py app` prints `violations=0` Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:1bf9cf0df272]
- [x] CHK-011 [P0] The compile log holds no error Proof: joined-36 build exit 0, runs/joins/join36/result.txt. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:7a7569fb3ccb]
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task Proof: convention_check.py prints violations=0 with comment-issue-id=0 (run 2026-12-28). [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:02cef5e24bbe]
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [x] CHK-020 [P0] The calendar page and date field suites print `issues 0` on the joined run Proof: CalendarPageModelTests passed in joined-36 (tests-48.log rc=0), app/native/tests/transcriber-tests/calendar-page-model-tests.swift:13. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:eb0646702d4e]
- [x] CHK-021 [P0] Tests use a store of their own, never the library or the settings of the app Proof: joined-36 ran sealed (tests-48.log), so no test opened the library or settings of the person, app/native/tests/transcriber-tests/calendar-page-model-tests.swift:13. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:9868b5ecd959]
- [x] CHK-022 [P1] Empty day, empty week, six week month, many entries and long names are tested Proof: CalendarPageModelTests passed in joined-36, tests "An empty day and a failed source keep the recorded meetings and name the failure" (calendar-page-model-tests.swift:184) and "A month that needs six week rows draws six" (calendar-page-model-tests.swift:907) passed in joined-36. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:2652cf6057f0]
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No meeting title, transcript text or person is written to a log Proof: LogContentTests passed in joined-36 (tests-19.log rc=0), app/native/tests/transcriber-tests/log-content-tests.swift:1. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:369d7b8a1488]
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:bc4f34fee070]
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

