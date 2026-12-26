---
title: "Implementation Plan: Phase 1: shared-page-parts"
description: "Build the missing parts in the design system, change the plate in its one place and move no page."
trigger_phrases:
  - "shared page parts plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Phase 1: shared-page-parts

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | None |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The parts are built beside the present ones and shown on the components screen. The plate changes in the one view every list uses. No page imports a new part in this phase.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] The operator said that work goes on

### Definition of Done
- [ ] All acceptance criteria met
- [ ] The suites of the changed files print `issues 0`
- [ ] `python3 -I scripts/checks/convention_check.py app` prints `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Slot based shared parts

### Reused parts
- `TranscriberPageGrid`, `TranscriberFluidLength`, `TranscriberControlSize`, `TranscriberRowHeight`
- `TranscriberUnderlineTabs`, `TranscriberListSectionHeader`, `TranscriberSelectionPlate`, `TranscriberTableHeader`, `TranscriberSegmentedControl`, `TranscriberSearchField`

### Key Components
- **TranscriberPageBar**: title and facts or search, then controls
- **TranscriberDetailPane**: title, sections, pinned actions

### Data Flow
A host hands a part its strings, controls and content. The part reads the page width from the environment and decides what folds. Nothing flows back.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Every list and table with a selected row | Draws the plate with a highlight | Changes with the plate | Their suites and pictures |
| Action panel, global search panel, menus | Own top highlight on the surface | unchanged | Read in the code |
| Components screen and catalogue | Lists shared parts | New entries | Manifest tests |
| Design token export | Exports the highlight token | unchanged, the token stays in use | Token tests |

Required inventories:
- Every caller of `TranscriberSelectionPlate` and `transcriberTopHighlight`.
- Every test that pins the plate or a picture of it.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup measures the budget and takes pictures of the lists. Implementation changes the plate, then builds the page bar, the group heading and tab form, and the detail pane. Verification compares the budget and the pictures. This phase comes before all other phases of the parent.

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Layout rules of the bar and the pane | Design system suites |
| Regression | Lists that draw the plate | Page suites |
| Performance | Budget before and after | `PerformanceBudgetTests` |
| Visual | States at 100, 150 and 200 percent | Picture run |

Swift suites run with the filtered test command of `app/maintenance/README.md`, section 3. A run without a filter is not used.
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Go-ahead of the operator | Internal | Open | Nothing starts |
| Packet `144-resizable-panels` | Internal | Planned | None for this phase |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: A page suite fails or a step costs more.
- **Procedure**: Revert the commits of this phase. No stored data is involved.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | The go-ahead of the operator | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Phases 002 to 029 |
<!-- /ANCHOR:phase-deps -->
