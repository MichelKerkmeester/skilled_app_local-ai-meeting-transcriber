---
title: "Feature Specification: Phase 4: windows, menus and dialogs"
description: "Windows list, navigate, resize, zoom, menu panels, context menus, sheets, floating panels and dialogs answered through the session."
trigger_phrases:
  - "windows menus dialogs"
  - "phase 4 windows menus dialogs"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Phase 4: windows, menus and dialogs

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | Planned |
| **Created** | 2026-12-30 |
| **Branch** | `layout-drive` |
| **Parent Spec** | ../spec.md |
| **Phase** | 4 of 8 |
| **Predecessor** | 003-person-input |
| **Successor** | 005-ids-tree-diffs |
| **Handoff Criteria** | Every window, menu, sheet, panel and dialog of the coverage list can be opened, read and answered by a bot on the headless session |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** 003 (input). **Owner:** tries menus and dialogs on the scratch build. **Worker:**
writes the surface commands and the dialog answer path.
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
A person meets the app through windows, menus, sheets, panels and dialogs, not only through one
page. The app hosts them all in-process (the menu panel is an NSPanel, `menu-panel.swift:882`;
sheets and floating panels are windows), and the registries open the same trigger a click does
(`menu-panel.swift:1315`, `item-context-menu.swift:116`). A blocking alert would hold the session's
main thread — today's `ui` server replies before pressing for exactly that reason.

### Purpose
`bot windows`, `bot navigate`, `bot resize`, `bot zoom`, `bot menu <trigger-id>`,
`bot choose <row-id>`, and a dialog answer path: every surface of the coverage list opens, is read
in the tree and can be answered without blocking the session.

### Measured Behavior

N/A: planning only. Precedents read on 2026-12-30: window listing and selectors
(`ui-inspection-server.swift` `UIInspector.windows`, `UIWindowSelector`), navigate destinations
(`ui-command.swift` `UINavigateCommand`), menu trigger registry (`menu-panel.swift:1315`), secondary
click registry (`item-context-menu.swift:116`), floating panels (`NotchIndicatorPanel`,
`InteractiveFloatingPanel`, `TranscriberHoverTipWindow`, `DictionarySuggestionPanel`,
`MeetingDisplayPanel`), reply-before-press for modal alerts (`ui-inspection-server.swift`).
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- `bot windows [--json]` — every window, sheet and panel with name, frame, visible and key state.
- `bot navigate <screen>` — all sidebar destinations and Settings sections (the `ui navigate` names).
- `bot resize <width>x<height>` and `bot zoom <percent>` — window width and the zoom step, as the
  View menu does; the tree places follow.
- `bot menu <trigger-id>` — opens a pull-down, pop-up or Command-K panel through
  `TranscriberMenuTriggerRegistry` (the same trigger a click opens); `bot choose <row-id>` picks a
  row; the menu's tree is readable while open.
- Context menus via right click (phase 003) read through `TranscriberSecondaryClickRegistry`.
- Sheets and floating panels in the tree and `windows`: search sheet, settings window, people
  sheet, person card, import sheet, permission guides, hover tip, menu panel host, notch and
  floating indicators, dictionary suggestion prompt, Meeting now overlay, detected-meeting prompt,
  Marauder's Map countdown, agent terminal.
- Dialogs answered through the session: an alert that would block the main thread is presented as
  a session dialog (its buttons in the tree) and answered by `bot choose`, never by a blocking
  modal; the reply-before-press pattern of the `ui` server is kept.
- Coverage rows of `../coverage.md` sections 2-4 marked with phase 004 become testable.

### Out of Scope
- Uniform stable ids, tree shape, diffs, exit codes, session file (phase 005).
- Element pictures, before/after, audit walk (006); refusal matrix (007); docs (008).
- Native menu-bar menu tracking beyond reading (stand-in named in phase 007).

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/bot-mode.swift` | Modify | Windows, navigate, resize, zoom, menu and dialog handling |
| `app/native/sources/transcriber-cli/bot-command.swift` | Modify | `windows`, `resize`, `zoom`, `menu`, `choose` |
| `app/native/sources/transcriber-core/bot-session.swift` | Modify | Window and dialog reply types |
| `app/native/tests/transcriber-tests/bot-surfaces-tests.swift` | Create | One test per surface group of the coverage list |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | `bot windows` lists every window, sheet and panel with name, frame and state | AC-001: the list matches the app's real windows on the invented library, including floating panels |
| REQ-002 | `bot resize` and `bot zoom` change width and zoom as the window and View menu do | AC-002: the tree places and a snapshot follow the new width and zoom; the zoom step is the app's own |
| REQ-003 | `bot menu <trigger-id>` opens the same panel a click opens, and `bot choose <row-id>` picks a row | AC-003: a pull-down, a pop-up and the Command-K panel each open through the registry and their rows are choosable; the tree reads the open panel |
| REQ-004 | Sheets and floating panels are readable in the tree and `windows` | AC-004: each coverage row of sections 2 and 4 marked phase 004 has a test that opens, reads and closes it |
| REQ-005 | A blocking alert is presented as a session dialog and answered by `bot choose`, never by a blocking modal | AC-005: a planted alert on the invented library appears in the tree with its buttons; choosing one answers it and the session keeps answering |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-006 | `bot navigate` covers every sidebar destination and Settings section | AC-006: each destination of the coverage list section 1 opens and its page reads in the tree |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- SC-001: `BotSurfacesTests` passes in the gate; every coverage row marked phase 004 has a test.
- SC-002: A bot script opens a menu, chooses a row, resizes, zooms and answers a dialog with exit 0
  throughout and the hiddenness proof holding.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Risk | A modal alert blocks the session's main thread | The session stops answering | Session dialogs, never blocking modals; REQ-005 test with a planted alert |
| Risk | Floating panels order themselves on screen | A visible window appears | The off-screen guard covers panels too (the test guard already does); hiddenness proof after each batch |
| Risk | Native menu-bar menus are not in-process windows | They cannot be read like panels | Read-only stand-in named in phase 007; custom panels are the app's own menus anyway |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:not-covered -->
## 7. WHAT IS NOT COVERED

- Uniform ids, tree shape, diffs, exit codes, session file — phase 005.
- Element pictures, before/after pairs, audit walk — phase 006. Refusal matrix — phase 007.
- Docs, catalog entries, rehearsal — phase 008.
<!-- /ANCHOR:not-covered -->

---

<!-- ANCHOR:questions -->
## 8. OPEN QUESTIONS

- None beyond the parent's.
<!-- /ANCHOR:questions -->
