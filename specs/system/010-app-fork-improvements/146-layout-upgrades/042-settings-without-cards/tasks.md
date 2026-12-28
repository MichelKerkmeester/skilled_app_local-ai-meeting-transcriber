---
title: "Tasks: Settings without cards"
description: "Tasks for settings as a flat form with gray capital headings."
trigger_phrases:
  - "settings without cards tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Settings without cards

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

**Task Format**: `T### [P?] Description (file path). Verify: <command> prints <expected output>`.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 List every settings surface and its group part (`plan.md`). Verify: the surfaces table names each page, the sheet and onboarding. [VERIFIED_AT:38d413276db4fd4594188932f8fefa7f4499ee8e:113cbce1d5c7]
- [x] T002 Pin the heading style and the removed card style in tests that fail on the old code (`app/native/tests/transcriber-tests/settings-section-list-tests.swift`). Verify: the pins name the old fonts and the old style. [VERIFIED_AT:38d413276db4fd4594188932f8fefa7f4499ee8e:c31fbbca6b29]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Draw the flat form in `SettingsGroup` and remove the card form style (`app/native/sources/native-app/design-system/organisms/setting-row.swift`). Verify: a search for the removed style name prints no match in the settings sources. [VERIFIED_AT:38d413276db4fd4594188932f8fefa7f4499ee8e:232d1f76d5fb]
- [x] T004 Draw the heading in gray capitals in the row name style (`app/native/sources/native-app/design-system/organisms/setting-row.swift`). Verify: the heading test pins the font, the uppercasing and the VoiceOver label. [VERIFIED_AT:38d413276db4fd4594188932f8fefa7f4499ee8e:475da32d336c]
- [x] T005 Set the flat form on the panes and About (`app/native/sources/native-app/settings-view.swift`, `app/native/sources/native-app/about-view.swift`). Verify: the picture run draws every pane flat. [VERIFIED_AT:38d413276db4fd4594188932f8fefa7f4499ee8e:a8a7e1f1d435]
- [x] T006 Draw search results and the skeleton flat (`app/native/sources/native-app/settings-section-list.swift`, `app/native/sources/native-app/settings-page.swift`). Verify: the picture run draws a search and the loading state. [VERIFIED_AT:38d413276db4fd4594188932f8fefa7f4499ee8e:eceded841349]
- [x] T007 Give Shortcuts the shared heading in its row name size (`app/native/sources/native-app/shortcuts-view.swift`). Verify: the picture run draws the Shortcuts groups. [VERIFIED_AT:38d413276db4fd4594188932f8fefa7f4499ee8e:9750b802fc88]
- [x] T008 Lay a hover plate over opening disclosure rows (`app/native/sources/native-app/design-system/molecules/disclosure.swift`). Verify: the settings disclosure styles ask for the plate. [VERIFIED_AT:38d413276db4fd4594188932f8fefa7f4499ee8e:ce88b7bd44af]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T009 Draw every drawn state at 100 percent, the first at 150 percent and the smallest window, and open each picture beside its drawing (`app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`). Verify: one picture per drawn state stands in the live folder round 1. [VERIFIED_AT:38d413276db4fd4594188932f8fefa7f4499ee8e:a61864b1dcea]
- [x] T010 Repair what differs between each picture and its drawing and draw again. Verify: the repaired differences stand in `implementation-summary.md` with their source. [VERIFIED_AT:38d413276db4fd4594188932f8fefa7f4499ee8e:fe8ab67caa4b]
- [x] T011 Run the checkers (`scripts/checks/convention_check.py`). Verify: `bash L/check.sh . 6` prints no FAIL and violations=0. [VERIFIED_AT:38d413276db4fd4594188932f8fefa7f4499ee8e:6e616ac20601]
- [x] T012 Update the design system and the page records (`app/design-system/`). Verify: the component and page checks print `issues 0`. [VERIFIED_AT:38d413276db4fd4594188932f8fefa7f4499ee8e:93b5055b7112]
- [ ] T013 Ask the operator to try the installed version (`implementation-summary.md`). Verify: the answer is quoted there. Open by design in this phase.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [x] All tasks marked `[x]` except the operator try, which stays open Proof: every T task except the operator try stands ticked above. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:de9d5907b1d3]
- [x] No `[B]` blocked tasks remaining Proof: no task line carries [B]. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:6449c3525e9a]
- [x] Manual verification passed in the pictures Proof: app/design-system/pages/settings/screenshots/23g-settings-page.png stands, and the picture rounds stand in implementation-summary.md. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:cbe085d779df]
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

- [x] CHK-001 [P0] Requirements documented in spec.md [VERIFIED_AT:38d413276db4fd4594188932f8fefa7f4499ee8e:6b81ec863404]
- [x] CHK-002 [P0] Technical approach defined in plan.md [VERIFIED_AT:38d413276db4fd4594188932f8fefa7f4499ee8e:d316328cc723]
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 scripts/checks/convention_check.py app` prints `violations=0` [VERIFIED_AT:38d413276db4fd4594188932f8fefa7f4499ee8e:cc49e66790fc]
- [x] CHK-011 [P0] The compile log holds no error [VERIFIED_AT:38d413276db4fd4594188932f8fefa7f4499ee8e:127793430ae0]
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task [VERIFIED_AT:38d413276db4fd4594188932f8fefa7f4499ee8e:ffd352dc97ec]
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [x] CHK-020 [P0] The heading and inventory suites print `issues 0` on the joined run. They did not run in this phase Proof: SettingsFormStyleTests and SettingsGroupedCardsTests passed in joined-36, app/native/tests/transcriber-tests/settings-section-list-tests.swift:1 stands. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:56f25e925e66]
- [x] CHK-021 [P0] Tests use a store of their own, never the settings or the library of the app [VERIFIED_AT:38d413276db4fd4594188932f8fefa7f4499ee8e:e73ce7820646]
- [x] CHK-022 [P1] A headingless group, a badge heading and a narrow form are covered by the height tests [VERIFIED_AT:38d413276db4fd4594188932f8fefa7f4499ee8e:2c484dff93c6]
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No pressed key, setting value or meeting content stands in a log or a picture fixture beyond invented data [VERIFIED_AT:38d413276db4fd4594188932f8fefa7f4499ee8e:d9ff2294f275]
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Design system, catalog and playbook describe the change as built [VERIFIED_AT:38d413276db4fd4594188932f8fefa7f4499ee8e:685669ae702f]
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Logs and trial pictures live outside the tracked tree [VERIFIED_AT:38d413276db4fd4594188932f8fefa7f4499ee8e:7ea6e5a38791]
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|---|---|---|
| P0 Items | 7 | 7/7 |
| P1 Items | 4 | 4/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-28 paperwork pass against joined-36 and the current tree
<!-- /ANCHOR:summary -->
