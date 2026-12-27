---
title: "Implementation Plan: Let every panel be dragged to another width"
description: "One divider part and one store of chosen widths serve every panel."
trigger_phrases:
  - "resizable panels plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Let every panel be dragged to another width

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | One number per panel in the settings of the app |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
One divider part is drawn on the line between two panels. It changes a chosen width, and the present rule for that panel takes the chosen width in place of the share of the window.

The limits as built, in unzoomed points. A standard that follows the window stands at its tier
width, so a missing or outside stored value returns to the tier, not to one number:

| Panel | Minimum | Standard | Maximum |
|---|---|---|---|
| Sidebar | 168 | 196 | 320 |
| Places column | 200 | 268, 220 or 200 by tier | 400 |
| Folder column | 160 | 220 by ancestor tier | 400 |
| Meetings preview | 240 | 284 to 344 by tier | 560 |
| Meeting page rail | 240 | 284 to 344 by fluid share | 560 |
| Models details | 240 | 284 to 344 by fluid share | 480 |
| Settings list | 180 | 180 | 320 |
| Chat history | 180 | 200 to 268 by fluid share | 400 |
| Chat inspector | 240 | 284 to 344 by fluid share | 480 |
| Chat page pane | 240 | 284 to 344 by fluid share | 480 |
| Floating chat panel | 400 | 560 | 720 |
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] Success criteria measurable
- [ ] The operator said that work goes on

### Definition of Done
- [ ] All acceptance criteria met
- [ ] The suites of the changed files print `issues 0`
- [ ] The cost of a resize step is measured before and after
- [ ] All checkers print `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One shared divider, one store, the present width rules as the standard

### Key Components
- **Panel divider**: a thin line with a wider area to grab, drag, double click, arrow keys and the resize cursor
- **Panel width store**: a chosen width per panel in unzoomed points, or none
- **`TranscriberFluidLength` and `MeetingsPaneWidths`**: work out the standard width and fit a chosen one

### Data Flow
A drag changes the width in the view alone. Releasing the pointer stores it. Every layout asks the store first, fits the answer into the window and falls back to the standard width.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Meetings page | Widths from the window | Chosen width first | Pane tests, pictures |
| Meeting page | Rail from the window | Chosen width first | Resize suite of the meeting page |
| Sidebar | Fixed 196 | Chosen width first | Sidebar suites |
| Settings, Models, chat | Fixed or from the window | Chosen width first | Their suites |
| Floating pickers and sheets | Own widths | unchanged | Read in the code |

Required inventories:
- Every fixed or fluid width that belongs to a panel.
- Every test that pins one of these widths.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup lists the panels, settles their limits and measures a resize step. Implementation builds the divider and the store, then moves the panels over one page at a time. Verification compares the cost of a step and looks at every page at 100 and 150 percent. The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Limits, narrow windows, zoom, storage, reset | New panel width suite |
| Performance | Cost of a resize step and a drag step | `PerformanceBudgetTests`, window resize suites |
| Regression | Folder browser, sidebar, hand cursor | Their suites |
| Visual | Least, standard and most width at 100 and 150 percent | Reference pictures |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Go-ahead of the operator | Internal | Open, all work is paused | Nothing starts |
| Packet `133-loop-performance` | Internal | In progress, paused | No trusted budget for a step |
| Packet `145-layout-proposals` | Internal | Proposals open | A new layout can add or remove a panel, so it is asked first |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a resize step costs more than before, or a present test fails for a reason of this packet.
- **Procedure**: revert its commits. Stored widths are then ignored and every panel follows the window again.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | `8ce6f269f` or later and the go-ahead of the operator | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---
