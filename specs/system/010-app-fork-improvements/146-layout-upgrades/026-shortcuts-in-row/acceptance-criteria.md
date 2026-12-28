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
| AC-001 | REQ-001 | Given a global shortcut row, When recording starts and keys are pressed or Escape, Then the new key is saved through the present verified setter or nothing changes | `swift test --package-path app/native --filter ShortcutsRows` prints `issues 0` Proof: ShortcutsRowsTests passed in joined-36 (tests-79.log rc=0), app/native/tests/transcriber-tests/shortcuts-rows-tests.swift:14. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:39b1314197a5 |
| AC-002 | REQ-002 | Given two shortcuts on the same key and one refused chord, When the rows are drawn and the chord is pressed, Then the sentences stand under the right rows and nothing is saved for the refused chord | `--filter ShortcutsRows` and `--filter ShortcutsTable` print `issues 0` Proof: ShortcutsRowsTests passed in joined-36 (tests-79.log rc=0), app/native/tests/transcriber-tests/shortcuts-rows-tests.swift:14; ShortcutsTableTests passed in joined-36 (tests-81.log rc=0), app/native/tests/transcriber-tests/shortcuts-table-tests.swift:14. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:6fbc60a23279 |
| AC-003 | REQ-003 | Given each global shortcut, When Clear and then Add shortcut are pressed, Then it stops listening and then listens to the new key | `--filter ShortcutsRows` prints `issues 0` Proof: test "Clear turns a global shortcut off and keeps its stored key in its row" (app/native/tests/transcriber-tests/shortcuts-rows-tests.swift:153) passed in joined-36. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:7de0df32e087 |
| AC-004 | REQ-004 | Given changed keys and delays, When Reset all is pressed and then cancelled or confirmed, Then Cancel leaves the config as it was and confirm makes it equal a present reset | `--filter ShortcutsRows` compares the config after it with the present reset and prints `issues 0` Proof: ShortcutsRowsTests passed in joined-36 (tests-79.log rc=0), app/native/tests/transcriber-tests/shortcuts-rows-tests.swift:14. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:d03a6ec613ef |
| AC-005 | REQ-005 | Given the menu and screen rows, When the page is drawn, Then none has a button that would change it | `--filter ShortcutsRows` prints `issues 0` Proof: ShortcutsRowsTests passed in joined-36 (tests-79.log rc=0), app/native/tests/transcriber-tests/shortcuts-rows-tests.swift:14. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:b65a57f7f2f6 |
| AC-006 | REQ-006 | Given no changed and no free shortcut, When Changed or Free is chosen, Then the empty text and its button show | `--filter ShortcutsRows` prints `issues 0` Proof: test "Changed lists a global shortcut whose key or on state differs, Free lists one that is off" (app/native/tests/transcriber-tests/shortcuts-rows-tests.swift:72) passed in joined-36. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:307f6ade9c20 |
| AC-007 | REQ-007 | Given every row of the app, When the page is drawn, Then each old row is there with its help line | `--filter ShortcutsTable` prints `issues 0` Proof: ShortcutsTableTests passed in joined-36 (tests-81.log rc=0), app/native/tests/transcriber-tests/shortcuts-table-tests.swift:14. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:885728645964 |
| AC-008 | REQ-008 | Given the window at any width from its smallest to 1920 points, When the zoom is 100, 150 or 200 percent, Then nothing is cut, no control overlaps another and no free number was added | `swift test --package-path app/native --filter Shortcuts` sweeps window widths and prints `issues 0`. `python3 scripts/checks/convention_check.py app` prints `violations=0` Proof: ShortcutsScrollZoomTests passed alone in joined-insights-zoom1 (tests-0.log rc=0 issues=0) with TRANSCRIBER_ZOOM_GLOBAL_TESTS=1, test "At 150 percent the small page keeps the Quill delay whole below the conflict chip" (app/native/tests/transcriber-tests/shortcuts-table-tests.swift:469). ShortcutsRowsTests, ShortcutsTableTests and DesignSystemConventionTests passed in joined-insights-proof3, and convention_check.py prints violations=0. | Met | - | 4fc2c4b14fb7c0a429e49511a928209aa62e0d6f:6ad55e658bef |
| AC-009 | REQ-009 | Given the Shortcuts page with no pointer, When the listed keys are pressed, Then each action of the page runs and focus stays visible | `swift test --package-path app/native --filter Shortcuts` prints `issues 0`, then the operator tries it | Unmet | - | - |
| AC-010 | REQ-010 | Given VoiceOver on, When the person moves through the Shortcuts page, Then each item says what it is and what it would do | Accessibility expectations in `app/native/tests/transcriber-tests/shortcuts-rows-tests.swift` print `issues 0`, then one pass with VoiceOver | Unmet | - | - |
| AC-011 | REQ-011 | Given Reduce Motion on, When the page changes state, Then nothing slides, pulses or scrolls by itself | `app/native/tests/transcriber-tests/shortcuts-rows-tests.swift` checks the reduced motion path and prints `issues 0` Proof: ShortcutsRowsTests passed in joined-36 (tests-79.log rc=0), app/native/tests/transcriber-tests/shortcuts-rows-tests.swift:14. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:a3d7980ec92f |
| AC-012 | REQ-012 | Given the measures taken before the change, When the same measures run after it, Then no number is over its budget or above the earlier one beyond its noise | `swift test --package-path app/native --filter PerformanceBudgetTests` and `--filter WindowResize` print `issues 0`, with numbers before and after | Unmet | - | - |
| AC-013 | REQ-013 | Given the picture run, When it finishes, Then each listed state has a picture that was looked at | The screenshot reference run writes one picture per state from `app/native/tests/transcriber-tests/settings-state-shots.swift` | Met | - | d0933840e1a0e363b8e345a483f224dbe254bfcc:7f21f59d18e6 |
| AC-014 | REQ-014 | Given the built change, When the document checkers run, Then every one passes and no document names a control that is gone | `python3 scripts/checks/convention_check.py app`, `check_catalog_anchors.py` and `check_playbook_scenarios.py` print no violation and the changelog shape check passes Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:a24d3c0b8ce1 |
| AC-015 | REQ-015 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 026` | Unmet | - | - |
| AC-016 | REQ-016 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record Proof: DesignSystemManifestTests and DesignSystemCatalogTests passed in joined-36, sk-code--skilled-transcriber/references/swiftui/settings-and-finite.md:56 names ShortcutsTableLogic.keyColumns, app/design-system/pages/shortcuts/README.md stands. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:d15e2c16989e |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No
11 of 16 criteria Met and 0 Superseded. Still Unmet: AC-008 AC-009 AC-010 AC-012 AC-015. Budget criteria wait for a run that holds PerformanceBudgetTests. Criteria that name a try in the running app, a voice, VoiceOver or the operator answer wait for a person. Strict validation ran in the paperwork pass of 2026-12-28.
<!-- /ANCHOR:closure -->
