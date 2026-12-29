---
title: "Feature Specification: Phase 40: insights cards panel and Terminal row"
description: "Cards opens a right panel with search and switches. Terminal always stands in the side nav."
trigger_phrases:
  - "insights cards panel"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | In Progress |
| **Created** | 2026-12-27 |
| **Parent Spec** | ../spec.md |
| **Phase** | 40 |
| **Success Criteria** | The panel and the Terminal row work as the drawings show and no function is lost |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

**Scope Boundary**: The Cards control of Insights and the Terminal row and its Privacy face. Card drag and reorder on the page stay as they are. The Actions panel keeps its card rows.

**Dependencies**:
- `SettingsSectionHeading` for the group headings
- The chart parts for the card pictures
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
Cards opens a menu with plain rows. The drawing shows a panel with a picture and a switch per card and a search. Terminal leaves the side nav while Privacy is on and the page then only points at a switch on another page.

### Purpose
The person sees what a card draws before a switch turns it on or off. The person finds Terminal in the nav and reads on its page why a shell is off.
<!-- /ANCHOR:problem -->

---


<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ git grep -n 'sidebarItemVisible' -- app/native/sources/native-app/agent-terminal-start-policy.swift
140:    static func sidebarItemVisible(privateMode: Bool) -> Bool {

$ git grep -n 'TranscriberMenuTrigger' -- app/native/sources/native-app/insights-view.swift | grep insights.cards
(no line after this phase. Cards opens the panel)

$ git grep -n 'case periodTotals' -- app/native/sources/native-app/insights-layout.swift
```
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- A right panel over the Insights page with a soft shade behind it. The page keeps its width.
- Close by cross and Escape and a click beside the panel.
- Header with Cards and the count and Undo and Redo and Reset and a transparent close button.
- A search field under the header.
- Groups with the real cards of the app. A heading is an all caps gray caption in the style of `SettingsSectionHeading`. VoiceOver reads the normal words.
- One wide row per card with a small picture of its chart and its name and one line and a switch. The whole row is the button.
- A change shows at once behind the panel.
- The Terminal row always stands in the side nav.
- With Privacy on the Terminal page says why it is off. It offers Turn Privacy off and Open Privacy settings.
- Turning Privacy off uses the setting path of the app.

### Out of Scope
- New cards on the Insights page.
- Changes to the chat window Terminal face.
- Changes to the dashboard shell of the fix-t lane.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/insights-card-editing.swift` | Modify | Panel groups and rows and the flow layout plan |
| `app/native/sources/native-app/insights-view.swift` | Modify | The panel host and card pictures |
| `app/native/sources/native-app/insights-copy.swift` | Modify | Panel words |
| `app/native/sources/native-app/agent-terminal-start-policy.swift` | Modify | The row always stands |
| `app/native/sources/native-app/design-system/organisms/sidebar-view.swift` | Modify | Row comment in step |
| `app/native/sources/native-app/terminal-page-view.swift` | Modify | The Privacy face of the page |
| `app/native/sources/native-app/terminal-copy.swift` | Modify | Face words |
| `app/native/tests/transcriber-tests/insights-card-layout-tests.swift` | Modify | Panel search and Undo after a switch |
| `app/native/tests/transcriber-tests/agent-terminal-guardrail-tests.swift` | Modify | Row with Privacy on and no shell |
| `app/native/tests/transcriber-tests/insights-state-shots.swift` | Modify | Panel pictures |
| `app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift` | Modify | Terminal private picture words |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | Cards opens a panel from the right above the page with a shade behind it. The page keeps its width. Cross and Escape and a click beside it close it. | Behaviour test and picture |
| REQ-002 | The header holds Cards and the count and Undo and Redo and Reset and a transparent close button. A search follows. Groups follow. Headings use `SettingsSectionHeading` in capitals with normal words for VoiceOver. | Picture and source test |
| REQ-003 | Each card is one wide row with a picture from the chart parts and a name and one line and a switch. The whole row is the button. The list holds the real cards. | Picture |
| REQ-004 | A switch changes the page at once. Undo after a switch restores the layout. Every function of `menuSections` stays in the Actions panel. | Tests print issues 0 |
| REQ-005 | Search filters the panel by card name and line and is case insensitive. | Pure logic test |
| REQ-006 | The Terminal row always stands in the side nav. | Policy test |
| REQ-007 | With Privacy on the page says why Terminal is off and offers Turn Privacy off and Open Privacy settings. No shell starts while Privacy is on and no shell waits to start. | Policy and source tests and picture |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: The panel opens and closes as the drawing shows.
- **SC-002**: Search and switches and Undo work in the panel.
- **SC-003**: Terminal stands in the nav with Privacy on and its page explains itself.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 12/25 | One panel and one page face |
| Risk | 10/25 | Keyboard order and merge neighbors |
| Research | 4/20 | The parts stand in the design system |
| **Total** | **26/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Risk | Mitigation |
|---|---|
| The panel steals the page width | The panel overlays the page with a shade and keeps the page width |
| Privacy mode hides Terminal again | The policy keeps the row in every mode |
| A switch changes the wrong card | The panel lists the real cards and Undo restores the layout |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- **Open:** the panel pictures, the drawing review and the operator try stay open.
<!-- /ANCHOR:questions -->
