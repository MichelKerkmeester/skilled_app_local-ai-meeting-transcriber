---
title: "Feature Specification: Let every panel be dragged to another width"
description: "Every side panel and column can be dragged wider or narrower and keeps the width a person gave it."
trigger_phrases:
  - "resizable panels"
  - "drag panel width"
  - "panel divider"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Let every panel be dragged to another width

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, operator request of 2026-12-25 |
| **Status** | Planned |
| **Created** | 2026-12-25 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent** | `specs/system/010-app-fork-improvements` |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator wrote on 2026-12-25: "also  i want to be able to manuallly resize all panels". On building this the operator chose: "Create needed specs folders but dont inplement". On 2026-12-26 the operator chose "Build all, after joins (Recommended)": the divider is built and used on every panel in scope once the other page layouts of packet 146 are joined.

### Problem Statement
Every panel has a width the app works out from the window, and no divider can be dragged. A person who wants a wider preview or a slimmer sidebar cannot have it.

### Purpose
A person drags the line between two panels, the panel follows at once and has the same width the next time the app opens.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ git show 8ce6f269f:app/native/sources/native-app/design-system/molecules/browser-metrics.swift | grep -n 'static let places\|static let ancestor\|static let preview:\|static let compactPreview'
16:    static let places: CGFloat = 268
18:    static let ancestor: CGFloat = 220
25:    static let preview: CGFloat = 344
26:    static let compactPreview: CGFloat = 284

$ git show 8ce6f269f:app/native/sources/native-app/dashboard-root-view.swift | grep -n 'static let sidebarWidth\|static let collapsedSidebarWidth\|static let minimumContentWidth'
17:    static let minimumContentWidth: CGFloat = 520
21:    static let sidebarWidth: CGFloat = 196
23:    static let collapsedSidebarWidth: CGFloat = 68

$ git grep -c 'HSplitView\|NSSplitView\|resizeLeftRight' 8ce6f269f -- app/native/sources/native-app/ || echo 'no match'
no match
```

The widths are fixed numbers or a share of the window between two limits. The app has no split view and no resize cursor.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Sidebar, folder and place columns and the preview of the Meetings page.
- The rail of a meeting page, the details beside the Models list and the Settings list.
- The history and the inspector of the chat, and the chat docked beside a page.
- A minimum and a maximum per panel, a double click that brings the standard width back, and a stored width per panel.
- The resize cursor, the keyboard and VoiceOver.

### Out of Scope
- The collapsed sidebar rail, whose width follows from its icons.
- The Dictionary tag picker and the chat skills sheet. Both are floating surfaces, not panels of a page. The operator is told about it.
- The panels of the Templates page. Phase 016 of packet 146 uses the same divider there and sets their limits.
- Heights, the order of panels and panels that float over other apps.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/design-system/` | Create | One divider part with drag, cursor, keyboard and reset |
| `app/native/sources/native-app/design-system/tokens/fluid.swift` | Modify | A chosen width stands above the share of the window |
| `app/native/sources/native-app/meetings-list-layout.swift` | Modify | Panes of the Meetings page take the chosen widths |
| `app/native/sources/native-app/dashboard-root-view.swift` | Modify | Sidebar width |
| `app/native/sources/native-app/meeting-page-models.swift`, `app/native/sources/native-app/models-list-layout.swift`, `app/native/sources/native-app/settings-page.swift`, `app/native/sources/native-app/chat-popover-metrics.swift` | Modify | Their panels use the divider |
| `app/native/tests/transcriber-tests/` | Modify | Tests and pictures |
| `app/` | Modify | Documents follow |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/design-system/tokens/fluid.swift
app/native/sources/native-app/design-system/molecules/browser-metrics.swift
app/native/sources/native-app/meetings-list-layout.swift
app/native/sources/native-app/dashboard-root-view.swift
app/native/sources/native-app/meeting-page-models.swift
app/native/sources/native-app/models-list-layout.swift
app/native/sources/native-app/settings-page.swift
app/native/sources/native-app/chat-popover-metrics.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | Every panel in scope can be dragged between its minimum and its maximum. | Panel width tests print `issues 0` |
| REQ-002 | The main list or page beside the panels keeps its least width, 400 points for a list. | Panel width tests sweep every window width at 100 and 150 percent |
| REQ-003 | Resizing the window and dragging a divider cost no more per step than resizing costs before this packet. | `PerformanceBudgetTests` and the window resize suites print `issues 0`, with the numbers before and after |
| REQ-004 | Each panel keeps its width in unzoomed points, also after a restart. | Storage tests with a store of their own print `issues 0` |
| REQ-005 | A double click on a divider brings back the standard width. | Panel width tests print `issues 0` |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-006 | The pointer shows the resize cursor over a divider and never fights with the hand cursor of drag handles. | Cursor tests print `issues 0`, tried by the operator |
| REQ-007 | The keyboard and VoiceOver change a width too. | Accessibility tests print `issues 0` |
| REQ-008 | Documents and changelog are true. | All checkers print `violations=0` |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Every panel in scope is on a list with its minimum, standard and maximum width.
- **SC-002**: The numbers of a resize step before and after stand in the summary.
- **SC-003**: The operator drags a panel in the next installed version and finds it smooth.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | Dragging makes the whole window draw again and feels slow | High | The operator called resizing "Still laggy" on 2026-12-25. Only the two sides of the divider may be laid out, and the width is stored at the end of the drag |
| Risk | Chosen widths leave no room in a narrow window | Medium | The least width of the main part comes first, the chosen width waits |
| Risk | Two cursors at one place | Low | One owner decides, as the hand cursor already has |
| Dependency | Packet `133-loop-performance` | High | Its measure of a resize step is the budget of this packet |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: During a drag no text outside the two panels is measured again, and nothing is written until the pointer is released.

### Security

- **NFR-S01**: Only numbers per panel are stored.

### Reliability

- **NFR-R01**: A stored value that is missing, broken or outside its limits counts as the standard width.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- The window is narrower than all chosen widths together.
- The zoom changes while a panel has a chosen width.
- The sidebar turns into its rail below 760 points and returns with the chosen width.
- A path of three folder levels has several dividers in one row.
- The pointer leaves the window during a drag.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 17/25 | One part and about nine places |
| Risk | 18/25 | Resizing speed, narrow windows and stored widths meet |
| Research | 6/20 | Limits per panel have to be measured |
| **Total** | **41/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- Assumption: the Dictionary tag picker and the chat skills sheet stay as they are, because they float over the page.
- Assumption: all folder columns of one path share one chosen width.
- The limits in the plan are a first proposal. They are looked at in pictures before the build ends.
<!-- /ANCHOR:questions -->

---
