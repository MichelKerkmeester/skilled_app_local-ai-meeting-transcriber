---
title: "Acceptance Criteria: Settings in cards grouped by when they apply"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "settings grouped cards acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/023-settings-grouped-cards"
    last_updated_at: "2026-12-26T09:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-023-settings-grouped-cards"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Settings in cards grouped by when they apply

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/023-settings-grouped-cards`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a config with every option set, When each pane is drawn, Then each setting id appears once in the pane the table names and writes the same key as before | `swift test --package-path app/native --filter SettingsGroupedCards` compares the set of rows per pane with the table and prints `issues 0` | Met | - | 8e68d3f413acb781f72fd42e768162a4b3dda897:9d34a7f71e0d |
| AC-002 | REQ-002 | Given each entry of the search index and each caller of `openSettings`, When it is chosen, Then the page opens on the pane that draws the row and scrolls to its heading | `--filter SettingsSectionList` prints `issues 0` | Met | - | 8e68d3f413acb781f72fd42e768162a4b3dda897:1d8368765a2f |
| AC-003 | REQ-003 | Given the Meetings section, When it opens, Then headings and rows stand in the order above | `--filter SettingsGroupedCards` reads the headings and row order and prints `issues 0`, with a picture beside the drawing | Met | - | 8e68d3f413acb781f72fd42e768162a4b3dda897:bece0d032cb3 |
| AC-004 | REQ-004 | Given each parent switch of the table, When it is off and then on, Then its children keep their place and are disabled and then enabled | `--filter SettingsGroupedCards` toggles each parent and prints `issues 0` | Met | - | 8e68d3f413acb781f72fd42e768162a4b3dda897:0bc3785d6dd8 |
| AC-005 | REQ-005 | Given cards with short names and with 80 character names, When the panes are drawn, Then each card has one menu width between 160 and 240 and no row grows wider than its card | `--filter SettingsGroupedCards` measures every menu and prints `issues 0` | Met | - | 8e68d3f413acb781f72fd42e768162a4b3dda897:da1a63d754bc |
| AC-006 | REQ-006 | Given a stored last section from the present version, When the page opens, Then it shows that section and an unknown value opens General | `--filter SettingsWindow` prints `issues 0` | Met | - | 8e68d3f413acb781f72fd42e768162a4b3dda897:7e0de6849306 |
| AC-007 | REQ-007 | Given the window at any width from its smallest to 1920 points, When the zoom is 100, 150 or 200 percent, Then nothing is cut, no control overlaps another and no free number was added | `swift test --package-path app/native --filter Settings` sweeps window widths and prints `issues 0`. `python3 scripts/checks/convention_check.py app` prints `violations=0` | Met | - | 8e68d3f413acb781f72fd42e768162a4b3dda897:7a119cb75d45 |
| AC-008 | REQ-008 | Given the settings page with no pointer, When the listed keys are pressed, Then each action of the page runs and focus stays visible | `swift test --package-path app/native --filter Settings` prints `issues 0`, then the operator tries it | Unmet | - | - |
| AC-009 | REQ-009 | Given VoiceOver on, When the person moves through the settings page, Then each item says what it is and what it would do | Accessibility expectations in `app/native/tests/transcriber-tests/settings-grouped-cards-tests.swift` print `issues 0`, then one pass with VoiceOver | Unmet | - | - |
| AC-010 | REQ-010 | Given Reduce Motion on, When the page changes state, Then nothing slides, pulses or scrolls by itself | `app/native/tests/transcriber-tests/settings-grouped-cards-tests.swift` checks the reduced motion path and prints `issues 0` | Met | - | 8e68d3f413acb781f72fd42e768162a4b3dda897:0622ed79c9fc |
| AC-011 | REQ-011 | Given the measures taken before the change, When the same measures run after it, Then no number is over its budget or above the earlier one beyond its noise | `swift test --package-path app/native --filter PerformanceBudgetTests` and `--filter WindowResize` print `issues 0`, with numbers before and after | Met | - | 8e68d3f413acb781f72fd42e768162a4b3dda897:3b8549517f42 |
| AC-012 | REQ-012 | Given the picture run, When it finishes, Then each listed state has a picture that was looked at | The screenshot reference run writes one picture per state from `app/native/tests/transcriber-tests/settings-state-shots.swift` | Met | - | 8e68d3f413acb781f72fd42e768162a4b3dda897:722ba7241189 |
| AC-013 | REQ-013 | Given the built change, When the document checkers run, Then every one passes and no document names a control that is gone | `python3 scripts/checks/convention_check.py app`, `check_catalog_anchors.py` and `check_playbook_scenarios.py` print no violation and the changelog shape check passes | Met | - | 8e68d3f413acb781f72fd42e768162a4b3dda897:cc21b3d2ce82 |
| AC-014 | REQ-014 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 023` | Unmet | - | - |
| AC-015 | REQ-015 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record Proof: DesignSystemManifestTests and DesignSystemCatalogTests passed in joined-36, sk-code--skilled-transcriber/references/swiftui/settings-and-finite.md names SettingsGroup, app/design-system/pages/settings/README.md stands. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:c714a7b4241d |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No
12 of 15 criteria Met and 0 Superseded. Still Unmet: AC-008 AC-009 AC-014. Each Unmet row names its missing run or its person in its Verification cell. Strict validation ran in the paperwork pass of 2026-12-28.
<!-- /ANCHOR:closure -->
