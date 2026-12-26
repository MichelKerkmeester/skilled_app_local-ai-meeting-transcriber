---
title: "Implementation Plan: Drag the panels of the Templates page wider or narrower"
description: "The shared divider on two edges, a pure fit rule and a label while pulling."
trigger_phrases:
  - "templates resizable panels plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Drag the panels of the Templates page wider or narrower

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|--------|-------|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | Two numbers in the width store of packet 144 |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
A pure function takes the page width, the two stored widths and the zoom factor and returns three widths. The dividers change one stored value each.

### Parts reused
- Divider, cursor, keyboard, reset and store of packet `144-resizable-panels`
- `blockColumn` and `exampleColumn` of phase 015 as standards
- `DragHandCursorOwner` for cursor arbitration
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] The decisions in `implementation-summary.md` are read
- [ ] Phase `001-shared-page-parts` is built

### Definition of Done
- [ ] All acceptance criteria met
- [ ] The suites of the changed files print `issues 0`
- [ ] `python3 scripts/checks/convention_check.py app` prints `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Shared part, pure fit

### Key Components
- **Templates panel fit**: three widths from page width and stored values
- **Widths label**: two numbers beside the pointer

### Data Flow
A pull changes a width held in the view. The fit limits it. Release stores it. Every layout asks the store first and falls back to the fluid standard.

### Order against other phases
- After `001-shared-page-parts` and `015-templates-block-editor`
- After the divider and store of `144-resizable-panels`
- Packet 144 must drop its Templates list panel. These limits take its place on this page
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---------|--------------|--------|--------------|
| Templates page | Fixed standard widths after phase 015 | update | Width tests and pictures |
| Divider of packet 144 | Shared by all pages | update only for rest mark and label | Its own suite |
| Sidebar | Owned by packet 144 | unchanged | Read in the code |
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup confirms the divider of packet 144 and measures a layout step. Implementation adds the fit rule, the two edges and the label. Verification sweeps widths and zooms and looks at the pictures.

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|-----------|-------|-------|
| Unit | Limits, fit order, reset, readout, storage in an own store | `TemplatePanelWidthTests` |
| Performance | Layout cost of a step | `PerformanceBudgetTests` |
| Visual | Pulled edge at 100 and 150 percent | `templates-state-shots.swift` |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|------------|------|--------|-------------------|
| Packet `144-resizable-panels` | Internal | Planned | Nothing can start |
| Phase `015-templates-block-editor` | Internal | Planned | There are no three panels yet |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: A pull is slower than the budget allows or a panel can leave the window
- **Procedure**: Revert the commits of this phase. Stored numbers are then ignored
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup --> Implementation --> Verification
```

| Phase | Depends On | Blocks |
|-------|------------|--------|
| Setup | Phase 015 and packet 144 | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---
