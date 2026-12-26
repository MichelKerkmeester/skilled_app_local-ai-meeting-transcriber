---
title: "Implementation Plan: Phase 9: Folders drag target"
description: "The present drag session gets a page target, spring opening and a hand that holds."
trigger_phrases:
  - "folders drag target plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Phase 9: Folders drag target

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | None, the drag is view state |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The page rows use the drop delegate of the sidebar with a target report. The drag session holds the source, the target, the opened folders and the hand claim. The hand owner sets the closed hand again during a system drag.

### Steps
1. Trial: claim the closed hand for a system drag from a page row and set it again on each move. Look under a real pointer. Choose the system drag or an own drag.
2. Pure rules for the target, its words and the spring state, with tests.
3. Page rows report the target and dim the source.
4. The plate and the words in the tree and the sidebar.
5. Spring opening with the hover delay and closing after the drag.
6. Escape, lost window and drop outside.
7. Pictures and documents.

### Reused Parts
- `FolderDragSession`, `FolderDropDelegate`, `FolderDragFeedback` and `FolderDragChip`
- `DragHandCursorOwner` with `beginSystemDrag` and `endSystemDrag`
- `FolderOrder.moved` for the reorder rule
- `TranscriberBrowserMetrics.hoverDelay`, `TranscriberMotion` and the info blue of the palette

### Sizes of the Drawing

The drawing is 1120 points wide. Each size takes a ladder step, a token, a fluid length or a named constant.

| In the drawing | In the app |
|---|---|
| Plate of 208 by 28 points | Height of the regular control, width by content up to the present chip maximum |
| Corner of 6 points | Button and chip corner |
| Gap of 8 in the plate | `spacing8` |
| Padding of 12 in the plate | `spacing12` |
| Outline of 1 point | Hairline |
| Faint source at 40 percent | `opacityMedium` |
| Blue outline and words | `TranscriberPalette.infoBlueHex` through a theme role |
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] Success criteria measurable
- [ ] Phase `001-shared-page-parts` is built and the open questions that block a step are answered

### Definition of Done
- [ ] All acceptance criteria met
- [ ] The suites of the changed files print `issues 0`
- [ ] `PerformanceBudgetTests` prints `issues 0` with the numbers before and after
- [ ] `python3 scripts/checks/convention_check.py app` prints `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One drag session, pure target rules

### Key Components
- **Target rule**: Source and row give accept or refuse and the words
- **Spring state**: Which folders this drag opened and when
- **Hand claim**: The closed hand from start to end

### Data Flow
A row starts the session with its source and hand claim. Entering a row asks the rule and stores the target. The row and the bar read the session. A drop runs the present controller call. Every ending clears the session.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Page rows | Start a drag, accept drops silently | Report target and dim | `FolderBrowserTests`, pictures |
| Sidebar rows | Target and chip | Same plate and hand | Sidebar suites |
| Hand cursor owner | Skips reassert in system drags | Holds the hand | `DragHandCursorTests` |
| Controller move and reorder | Stores the drop | Unchanged, not a consumer | Present store tests |
| Section and card drags | Own drags | Unchanged | Their suites |

Required inventories:
- Every call of `folderDrag.begin`, `.onDrag` and `.onDrop(of: [FolderDragSession.type]`.
- Every test that reads `FolderDragFeedback` words.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup measures the present state and settles the questions that block a step. Implementation builds the pure rules and their tests first and then the views. Verification runs the suites, the budget and the pictures. The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Target words, spring timing, every ending, store result | `meetings-folder-browser-tests.swift` |
| Cursor | Closed hand in a system drag and release on each ending | `drag-hand-cursor-tests.swift` |
| Performance | Rows redrawn per target change | `performance-budget-tests.swift` |
| Visual | Drag over a folder, over a refusing row, narrow window | `meetings-state-shots.swift` |
| Manual | Hand and Escape under a real pointer | The operator |

A suite runs with the gate command of `app/maintenance/README.md` section 3, with the suite name as the filter. Pictures run with `TRANSCRIBER_SCREENSHOT_RENDER=1` and `TRANSCRIBER_SCREENSHOT_ONLY` set to the new names, in the same command with `--filter ScreenshotReferenceRenderTests`. Tests use a store and a settings home of their own.
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Phase `008-folders-in-one-list` | Internal | Planned | No tree to drag in |
| A trial under a real pointer | Internal | Open | The drag kind stays undecided |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: A drop stores something else or a hand stays behind.
- **Procedure**: Revert the commits of this phase. The drag returns to its present form and no stored data differs.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
008 folders in one list ──► 009 folders drag target
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | Phase 8 and the trial under a real pointer | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---
