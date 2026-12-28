---
title: "Acceptance Criteria: Show every dictionary word with its category, what it was heard as and its corrections"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "dictionary words acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/013-dictionary-words"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "scaffold"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Drawing review and operator answer stay open"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-013-dictionary-words"
      parent_session_id: null
    completion_pct: 90
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Show every dictionary word with its category, what it was heard as and its corrections

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/013-dictionary-words`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given entries that share a written form, When the list is built, Then they make one row with all forms | Dictionary browser and table suites print `issues 0` | Met | - | 39471b96a |
| AC-002 | REQ-002 | Given words of several categories, When a chip and a search are used, Then rows and counts match | Dictionary browser suite prints `issues 0` | Met | - | 39471b96a |
| AC-003 | REQ-003 | Given a config with and without a category, When it is saved, imported and edited, Then the category is kept and old files open | Config file, import and command line tests print `issues 0` | Met | - | 39471b96a |
| AC-004 | REQ-004 | Given a word with recorded corrections, When the pane is shown, Then the sentences come from the stored transcripts | Pane tests print `issues 0` | Met | - | 39471b96a |
| AC-005 | REQ-005 | Given a word with three forms, When it is edited and deleted, Then the config holds the change and a dated backup exists as today | Dictionary edit tests print `issues 0` | Met | - | 39471b96a |
| AC-006 | REQ-006 | Given two transcriptions of one meeting, When the log is read, Then it holds the second alone and nothing after deletion | Correction log tests print `issues 0` | Met | - | 39471b96a |
| AC-007 | REQ-007 | Given each width and zoom step, When the page is laid out, Then no control is cut | Layout tests sweep widths and zoom steps and print `issues 0`, `scripts/checks/convention_check.py app` prints `violations=0` | Met | - | 39471b96a |
| AC-008 | REQ-008 | Given a large invented dictionary, When search and scroll run, Then no figure is worse | `PerformanceBudgetTests` and `custom-word-matcher-perf-tests.swift` print `issues 0` with numbers before and after | Met | - | 39471b96a |
| AC-009 | REQ-009 | Given the action ids before, When the new page builds, Then none is missing | An action id test and the dictionary CLI suites print `issues 0` | Met | - | 39471b96a |
| AC-010 | REQ-010 | Given focus in the list, When keys are used, Then the named outcome happens | Key outcome tests print `issues 0` | Met | - | 39471b96a |
| AC-011 | REQ-011 | Given the page labels, When read, Then the words match | Accessibility tests print `issues 0` | Met | - | 39471b96a |
| AC-012 | REQ-012 | Given Reduce Motion, When a row is chosen, Then the pane appears at once | A render test prints `issues 0` | Met | - | 39471b96a |
| AC-013 | REQ-013 | Given the picture run, When it finishes, Then each state has a picture | `screenshot-reference-render-tests.swift` writes the pictures and prints `issues 0` | Met | - | 39471b96a |
| AC-014 | REQ-014 | Given the documents, When the checkers run, Then they print zero violations | All checkers print `violations=0` | Met | - | 39471b96a |
| AC-015 | REQ-015 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 013` | Unmet | - | - |
| AC-016 | REQ-016 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Met | - | 39471b96a |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Paperwork pass, 2026-12-28: Dictionary suites passed in joined-36 (DictionaryBrowserTests tests-36.log, DictionaryTableTests tests-53.log, DictionaryWordsTests tests-54.log). AC-015 stays Unmet until a reviewer who did not build the page judges the pairs and the operator answers. `drawing-check.py check 013` printed no check yet, RESULT: FAILED. Every other row stays Met on its earlier evidence.
<!-- /ANCHOR:closure -->

---

