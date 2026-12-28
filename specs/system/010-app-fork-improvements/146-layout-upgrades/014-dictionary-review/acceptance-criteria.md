---
title: "Acceptance Criteria: Review one suggested word at a time with its sound and fix every match"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "dictionary review acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/014-dictionary-review"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "scaffold"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Open rows stay Unmet for the reasons in the closure"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-014-dictionary-review"
      parent_session_id: null
    completion_pct: 80
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Review one suggested word at a time with its sound and fix every match

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/014-dictionary-review`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given suggestions of both kinds, When the view opens, Then rows, badges and order are as written | Review list tests print `issues 0` | Met | - | DictionaryReviewTests passed in joined-36 tests-49.log, dictionary-review-tests.swift:14 |
| AC-002 | REQ-002 | Given a suggestion with matches in three meetings, When it is open, Then the box names 4 matches across 3 meetings | Review view tests print `issues 0` | Met | - | DictionaryReviewTests passed in joined-36 tests-49.log, test at dictionary-review-tests.swift:142 writes four matches in three meetings |
| AC-003 | REQ-003 | Given meetings with and without recordings, When the evidence is read, Then play is offered only where the file holds the line | Evidence tests with an invented recording print `issues 0` | Met | - | DictionaryReviewTests passed in joined-36 tests-49.log, test at dictionary-review-tests.swift:41 a place is offered only with a kept recording |
| AC-004 | REQ-004 | Given each button, When pressed, Then the config holds exactly that change | Review action tests print `issues 0` | Met | - | DictionaryReviewAnswerTests passed in joined-36 tests-48.log, dictionary-review-tests.swift:354 dismiss and later test |
| AC-005 | REQ-005 | Given four matches and one meeting changed in between, When the fix runs, Then three are replaced, one is skipped and Undo restores the three | Rewrite tests on copies of invented meetings print `issues 0` | Met | - | DictionaryReviewTests passed in joined-36 tests-49.log, test at dictionary-review-tests.swift:142 skips a recording one and undoes exactly |
| AC-006 | REQ-006 | Given a transcript with a near miss and no Accessibility permission, When it is saved with the near match switch on and off, Then a suggestion appears only when on and the text is unchanged | Evidence tests print `issues 0` | Unmet | - | - |
| AC-007 | REQ-007 | Given a suggestion with evidence, When it is saved and logged, Then no sentence appears in either | A test with marker words reads config and log lines and prints `issues 0` | Met | - | DictionaryReviewTests passed in joined-36 tests-49.log, test at dictionary-review-tests.swift:261 no sentence stands in the config |
| AC-008 | REQ-008 | Given each width and zoom step, When the view is laid out, Then every button can be reached | Layout tests sweep widths and zoom steps and print `issues 0`, `scripts/checks/convention_check.py app` prints `violations=0` | Met | - | DictionaryReviewViewTests passed in joined-36 tests-50.log, narrow test at dictionary-review-tests.swift:533, python3 -I scripts/checks/convention_check.py app prints violations=0 (run 2026-12-28) |
| AC-009 | REQ-009 | Given a large invented library, When the view opens, Then the page draws before the evidence arrives | `PerformanceBudgetTests` prints `issues 0` with numbers before and after | Unmet | - | - |
| AC-010 | REQ-010 | Given focus in the queue and in the field, When keys are used, Then the outcomes differ as written | Key outcome tests print `issues 0` | Met | - | DictionaryReviewViewTests passed in joined-36 tests-50.log, keys test at dictionary-review-tests.swift:452 |
| AC-011 | REQ-011 | Given an answer, When pressed, Then the result is announced | Accessibility tests print `issues 0` | Met | - | DictionaryReviewAnswerTests passed in joined-36 tests-48.log, result words test at dictionary-review-tests.swift:571 |
| AC-012 | REQ-012 | Given Reduce Motion, When sound plays, Then nothing animates | A render test prints `issues 0` | Met | - | DictionaryReviewViewTests passed in joined-36 tests-50.log, test at dictionary-review-tests.swift:495 under Reduce Motion the played fill stands still |
| AC-013 | REQ-013 | Given no suggestion and both switches off, When the view opens, Then the text and both buttons show | Empty state tests print `issues 0` | Met | - | DictionaryReviewViewTests passed in joined-36 tests-50.log |
| AC-014 | REQ-014 | Given the picture run, When it finishes, Then each state has a picture | `screenshot-reference-render-tests.swift` writes the pictures and prints `issues 0` | Met | - | 8a3d13592 |
| AC-015 | REQ-015 | Given the documents, When the checkers run, Then they print zero violations | All checkers print `violations=0` | Met | - | convention, catalog anchor and playbook checkers print violations=0 (run 2026-12-28) |
| AC-016 | REQ-016 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 014` | Unmet | - | - |
| AC-017 | REQ-017 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Met | - | DesignSystemManifestTests passed in joined-36 tests-4.log, DesignSystemCatalogTests passed in joined-36 tests-1.log |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Paperwork pass, 2026-12-28: DictionaryReviewTests, DictionaryReviewViewTests, DictionaryReviewAnswerTests and DictionarySuggestionConfigTests passed in joined-36, so the test criteria are Met. AC-006 stays Unmet: no test covers the near match with no Accessibility permission. AC-009 stays Unmet (PerformanceBudgetTests failed in joined-36-speed). AC-016 stays Unmet (`drawing-check.py check 014` printed no check yet, RESULT: FAILED, and the operator has not answered). AC-014 stays Met on its picture run.
<!-- /ANCHOR:closure -->

---

