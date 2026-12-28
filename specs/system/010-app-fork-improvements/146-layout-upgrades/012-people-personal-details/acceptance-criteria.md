---
title: "Acceptance Criteria: Let a person keep typed details about the people they meet"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "people personal details acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/012-people-personal-details"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "scaffold"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Budget and drawing rows stay Unmet"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-012-people-personal-details"
      parent_session_id: null
    completion_pct: 85
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Let a person keep typed details about the people they meet

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/012-people-personal-details`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a database of the version before, When it is migrated twice, Then the two tables exist, every old row is unchanged and the second run does nothing | Migration tests on a fresh, an old and a twice migrated database print `issues 0` | Met | - | PersonDetailsMigrationTests passed in joined-36 tests-22.log, person-details-store-tests.swift:90 |
| AC-002 | REQ-002 | Given a backup folder that cannot be written, When the app migrates, Then no table is created and a later run succeeds | Migration tests with a backup folder of their own print `issues 0` | Met | - | PersonDetailsMigrationTests passed in joined-36 tests-22.log with its own backup folders |
| AC-003 | REQ-003 | Given a person with empty details, When a contact and a calendar invitation are attached, Then every field stays empty | A test that runs contact and calendar attach on a person with details prints `issues 0` and `git grep` shows writes only from the details store | Met | - | PersonDetailsStoreTests passed in joined-36 tests-24.log, person-details-store-tests.swift:187 |
| AC-004 | REQ-004 | Given marker values in every field, When chat history SQL, summary prompt, export, command line people and search are run, Then no marker appears | A privacy test prints `issues 0` | Met | - | PersonDetailsPrivacyTests passed in joined-36 tests-23.log, person-details-privacy-tests.swift:94 |
| AC-005 | REQ-005 | Given a person with some fields, When Details is shown, Then each group lists its fields in this order with Add for empty ones | Details view tests print `issues 0` | Met | - | PersonDetailsViewTests passed in joined-36 tests-25.log, person-details-view-tests.swift:240 |
| AC-006 | REQ-006 | Given edit mode with changed values, When Save or Cancel is used, Then the store holds the new values or the old ones | Details edit tests print `issues 0` | Met | - | PersonDetailsDraftTests passed in joined-36 tests-18.log and PersonDetailsViewTests in tests-25.log |
| AC-007 | REQ-007 | Given a birthday of 29 February and a fixed today, When the age is worked out, Then it is right before and after 1 March | Value tests with a fixed date print `issues 0` | Met | - | PersonDetailsLogicTests passed in joined-36 tests-19.log, person-details-view-tests.swift:71 |
| AC-008 | REQ-008 | Given two people with different details, When they are merged and undone, Then the first state returns unless a value was edited in between | Merge and undo tests print `issues 0` | Met | - | PersonDetailsMergeRemovalTests passed in joined-36 tests-20.log, person-details-store-tests.swift:412 |
| AC-009 | REQ-009 | Given a person who only has details, When a typed name is undone and meetings are cleared, Then the person is kept by the undo and removed by the clear | Removal and clear tests print `issues 0` | Met | - | PersonDetailsMergeRemovalTests passed in joined-36 tests-20.log |
| AC-010 | REQ-010 | Given a person with details whose voice was forgotten, When People loads, Then the person is listed with the details | People view model tests print `issues 0` | Met | - | PeopleViewModelTests passed in joined-36 tests-16.log, people-view-model-tests.swift:12 |
| AC-011 | REQ-011 | Given each width and zoom step, When Details is laid out in both states, Then every field and Save can be reached | Layout tests sweep widths and zoom steps and print `issues 0`, `scripts/checks/convention_check.py app` prints `violations=0` | Met | - | PersonDetailsViewTests passed in joined-36 tests-25.log, width test at person-details-view-tests.swift:503, python3 -I scripts/checks/convention_check.py app prints violations=0 (run 2026-12-28) |
| AC-012 | REQ-012 | Given the invented library with details for all, When the suite runs, Then no People figure is worse | `PerformanceBudgetTests` prints `issues 0` with numbers before and after | Unmet | - | - |
| AC-013 | REQ-013 | Given a person with a typed company, When it is searched on People and in the global search, Then People finds the person and the global search does not | People list and global search tests print `issues 0` | Met | - | PeopleViewModelTests passed in joined-36 tests-16.log and GlobalSearchTests in tests-100.log |
| AC-014 | REQ-014 | Given private mode, When a detail is typed and saved, Then it is stored | Store tests with private mode on print `issues 0` | Met | - | PersonDetailsStoreTests passed in joined-36 tests-24.log |
| AC-015 | REQ-015 | Given edit mode, When keys are used, Then focus moves as written | Key and focus tests print `issues 0` | Met | - | PersonDetailsViewTests passed in joined-36 tests-25.log |
| AC-016 | REQ-016 | Given the Details tab, When VoiceOver labels are read, Then each field has label and value | Accessibility tests print `issues 0` | Met | - | PersonDetailsViewTests passed in joined-36 tests-25.log |
| AC-017 | REQ-017 | Given Reduce Motion, When Edit is chosen, Then the boxes appear at once | A render test with Reduce Motion prints `issues 0` | Met | - | PersonDetailsViewTests passed in joined-36 tests-25.log |
| AC-018 | REQ-018 | Given a person without a note, When one is typed and saved, Then Card shows it after a restart | Card tests print `issues 0` | Met | - | PersonDetailsStoreTests passed in joined-36 tests-24.log |
| AC-019 | REQ-019 | Given the picture run, When it finishes, Then each named state has a picture | `screenshot-reference-render-tests.swift` writes the pictures and prints `issues 0` | Met | - | 7934ffa5b1e9b34985d4241826450d831cec25b9, lane run repair7 RESULT PASSED, pictures in live/012/repair-1 |
| AC-020 | REQ-020 | Given the documents, When the checkers run, Then they print zero violations | All checkers print `violations=0` | Met | - | convention, catalog anchor and playbook checkers print violations=0 (run 2026-12-28) |
| AC-021 | REQ-021 | Given the Details tab and the documents, When they are read, Then each states that the details are stored like meetings and can be read by a program that runs as the person | Details view tests find the line at every width and zoom step and print `issues 0`, `git grep -c 'agent in the Terminal page' -- app/database-schema.md app/feature-catalog app/changelog` names all three | Met | - | git grep agent in the Terminal page names app/database-schema.md:496, app/feature-catalog/meetings-library/people-page.md:57 and app/changelog/v0.1.1.0.md:2327 (run 2026-12-28), PersonDetailsViewTests passed in joined-36 tests-25.log |
| AC-022 | REQ-022 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 012` | Unmet | - | - |
| AC-023 | REQ-023 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Met | - | DesignSystemManifestTests passed in joined-36 tests-4.log, DesignSystemCatalogTests passed in joined-36 tests-1.log |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Paperwork pass, 2026-12-28: the phase is built and the joined run carried its suites. PersonDetailsMigrationTests, PersonDetailsStoreTests, PersonDetailsPrivacyTests, PersonDetailsViewTests, PersonDetailsLogicTests, PersonDetailsMergeRemovalTests, PersonDetailsDraftTests and PeopleViewModelTests passed in joined-36, so the test criteria are Met. AC-012 stays Unmet (PerformanceBudgetTests failed in joined-36-speed). AC-022 stays Unmet (`drawing-check.py check 012` printed no check yet, RESULT: FAILED, and the operator has not answered).
<!-- /ANCHOR:closure -->

---

