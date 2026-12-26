---
title: "Acceptance Criteria: Change shortcuts in their own row"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "shortcuts in row acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/026-shortcuts-in-row"
    last_updated_at: "2026-12-26T09:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-026-shortcuts-in-row"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Change shortcuts in their own row

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/026-shortcuts-in-row`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a global shortcut row, When recording starts and keys are pressed or Escape, Then the new key is saved through the present verified setter or nothing changes | `swift test --package-path app/native --filter ShortcutsRows` prints `issues 0` | Unmet | - | - |
| AC-002 | REQ-002 | Given two shortcuts on the same key and one refused chord, When the rows are drawn and the chord is pressed, Then the sentences stand under the right rows and nothing is saved for the refused chord | `--filter ShortcutsRows` and `--filter ShortcutsTable` print `issues 0` | Unmet | - | - |
| AC-003 | REQ-003 | Given each global shortcut, When Clear and then Add shortcut are pressed, Then it stops listening and then listens to the new key | `--filter ShortcutsRows` prints `issues 0` | Unmet | - | - |
| AC-004 | REQ-004 | Given changed keys and delays, When Reset all is pressed and then cancelled or confirmed, Then Cancel leaves the config as it was and confirm makes it equal a present reset | `--filter ShortcutsRows` compares the config after it with the present reset and prints `issues 0` | Unmet | - | - |
| AC-005 | REQ-005 | Given the menu and screen rows, When the page is drawn, Then none has a button that would change it | `--filter ShortcutsRows` prints `issues 0` | Unmet | - | - |
| AC-006 | REQ-006 | Given no changed and no free shortcut, When Changed or Free is chosen, Then the empty text and its button show | `--filter ShortcutsRows` prints `issues 0` | Unmet | - | - |
| AC-007 | REQ-007 | Given every row of the app, When the page is drawn, Then each old row is there with its help line | `--filter ShortcutsTable` prints `issues 0` | Unmet | - | - |
| AC-008 | REQ-008 | Given the window at any width from its smallest to 1920 points, When the zoom is 100, 150 or 200 percent, Then nothing is cut, no control overlaps another and no free number was added | `swift test --package-path app/native --filter Shortcuts` sweeps window widths and prints `issues 0`. `python3 scripts/checks/convention_check.py app` prints `violations=0` | Unmet | - | - |
| AC-009 | REQ-009 | Given the Shortcuts page with no pointer, When the listed keys are pressed, Then each action of the page runs and focus stays visible | `swift test --package-path app/native --filter Shortcuts` prints `issues 0`, then the operator tries it | Unmet | - | - |
| AC-010 | REQ-010 | Given VoiceOver on, When the person moves through the Shortcuts page, Then each item says what it is and what it would do | Accessibility expectations in `app/native/tests/transcriber-tests/shortcuts-rows-tests.swift` print `issues 0`, then one pass with VoiceOver | Unmet | - | - |
| AC-011 | REQ-011 | Given Reduce Motion on, When the page changes state, Then nothing slides, pulses or scrolls by itself | `app/native/tests/transcriber-tests/shortcuts-rows-tests.swift` checks the reduced motion path and prints `issues 0` | Unmet | - | - |
| AC-012 | REQ-012 | Given the measures taken before the change, When the same measures run after it, Then no number is over its budget or above the earlier one beyond its noise | `swift test --package-path app/native --filter PerformanceBudgetTests` and `--filter WindowResize` print `issues 0`, with numbers before and after | Unmet | - | - |
| AC-013 | REQ-013 | Given the picture run, When it finishes, Then each listed state has a picture that was looked at | The screenshot reference run writes one picture per state from `app/native/tests/transcriber-tests/settings-state-shots.swift` | Met | - | d0933840e1a0e363b8e345a483f224dbe254bfcc |
| AC-014 | REQ-014 | Given the built change, When the document checkers run, Then every one passes and no document names a control that is gone | `python3 scripts/checks/convention_check.py app`, `check_catalog_anchors.py` and `check_playbook_scenarios.py` print no violation and the changelog shape check passes | Unmet | - | - |
| AC-015 | REQ-015 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 026` | Unmet | - | - |
| AC-016 | REQ-016 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

The page is built and drawn, and the pictures for AC-013 were looked at, again after the first repair round at commit `d0933840e`. The criteria that rest on a test run stay open because this phase builds and draws only, and the full test run belongs to the joined version. The reviewer pair and the operator answer for AC-015 stay open, and the changelog and code skill texts wait in the handover for the main session to join. The operator's try in the running app stays open.
<!-- /ANCHOR:closure -->
