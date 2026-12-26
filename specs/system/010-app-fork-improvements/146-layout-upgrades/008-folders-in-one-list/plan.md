---
title: "Implementation Plan: Phase 8: Folders in one list"
description: "A new Folders page draws one tree with columns, and then the three old views of Meetings are removed."
trigger_phrases:
  - "folders in one list plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Phase 8: Folders in one list

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | The meeting notes through a tick and the present stored view settings, read tolerantly, no new stored data |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
A new page draws the pure list rows, extended with meetings and a more row per open folder, with one column set and the preview. The navigation gets one more state. When phases 030 and 003 and the new page work, the old views and their code are removed in a commit of their own.

### Steps
1. Confirm phases 030 and 003 are built and measure the budget.
2. Extend the pure list rows: meetings per open folder, the more row, search opening, depth. Test them.
3. Add the page state, the entry All folders, the sidebar way in and Back.
4. Draw the tree row with guide lines and the column set, with sample strings for column widths.
5. Draw the page with search row, keys and the present drag and drop.
6. Draw the preview with the reading parts, ticking and the foot button.
7. Test every row of the function table while the old views still stand.
8. Remove the old views in one commit, with old stored values read as no pick.
9. Pictures, documents and changelog.

### Reused Parts
- The open count and the guarded tick of phase 030 with `meetings-reading-layout.swift`
- `MeetingNotesCheckbox.toggled` and `updateMeetingNotes`
- `FolderBrowserLogic.listRows`, `visibleItems` and the folder summaries for the tree
- `TranscriberTableColumnLayout`, `TranscriberTableHeader` and `TranscriberTableDisclosure` for columns and arrows
- `EquatableMeetingRowView`, `TranscriberAvatarStack` and `MeetingsStateLabel` for meeting rows
- `MeetingsDetailPane`, `MeetingNotesView` and `FolderSummaryDetail` for the preview
- `FolderMenu`, `TranscriberFolderSections` and the folder name field

### Sizes of the Drawing

The drawing is 1120 points wide. Each size takes a ladder step, a token, a fluid length or a named constant.

| In the drawing | In the app |
|---|---|
| Row of 32 points | `TranscriberRowHeight.list` (36), one height for list rows |
| Column head of 32 points | The present table header |
| Indent of 24 points per level | `spacing24` |
| Glyphs of 14 points | `glyphSmall` |
| Faces of 18 to 20 points | `TranscriberAvatarSize.face` ringed, as list rows use |
| Columns 48, 60, 68, 32 and 40 points | Widths measured from sample strings, never numbers |
| Preview of 300 points | `TranscriberFluidLength.sidePanel` |
| Gutter of 20 points | `TranscriberFluidLength.pageGutter` |
| Title of 20 points | Section title role |
| Column words of 11 points | Metadata role |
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
Pure row rules, one row view, one page

### Key Components
- **Folders page**: Header, search row, tree and preview
- **Tree rows**: Pure rule that turns folders, meetings and the open set into rows with depth and a more row
- **Tree row view**: Arrow, glyph, name, count and the columns, with guide lines

### Data Flow
The library rows and the open set make the tree rows, the column layout measures them and the views draw them. Opening a folder changes only the open set. A tick saves against the old text and the library change redraws the counts.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Meetings page views | Icons, List, Columns, Desk, Cards and Timeline | Three go and one entry comes | `FolderBrowserTests`, pictures |
| Stored view settings | Hold the three old values | Read as no pick | Decode test |
| Sidebar folder | Opens the browser | Opens the Folders page | Sidebar suites |
| Page history | Browser and document | Adds the Folders page | `MeetingsNavigationTests` |
| Preview | Facts and notes | Same parts plus tick and button on this page | Pictures |
| Notes storage | Written by the meeting page and by Desk | Also written here through the same guard | Store tests |

Required inventories:
- Every caller of `openFolderBrowser` and every switch over `MeetingsNavigationState`.
- Every writer of `formattedNotes`.
- Every user of each removed type, mode and metric, in sources, tests and the design system.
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
| Unit | Rows, depth, more row, search opening, sort and keys | `meetings-folder-browser-tests.swift` |
| Navigation | Entry, sidebar, Back and history | `meetings-navigation-tests.swift` |
| Removal | Old stored values, removed keys and actions, the function table | `meetings-folder-browser-tests.swift` |
| Store | Tick and refused tick with a temporary library | `meetings-folder-browser-tests.swift` |
| Layout | Widths and zoom sweep | `meetings-folder-browser-tests.swift` |
| Performance | Open a folder in place, letter in the list search, scroll | `performance-budget-tests.swift` |
| Visual | Tree open and closed, folder chosen, empty, search, narrow, 100, 150 and 200 percent | `meetings-state-shots.swift` |

A suite runs with the gate command of `app/maintenance/README.md` section 3, with the suite name as the filter. Pictures run with `TRANSCRIBER_SCREENSHOT_RENDER=1` and `TRANSCRIBER_SCREENSHOT_ONLY` set to the new names, in the same command with `--filter ScreenshotReferenceRenderTests`. Tests use a store and a settings home of their own.
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Phase `030-meetings-desk-and-cards` | Internal | Planned | No open count and no safe tick, so this phase waits |
| Phase `003-meetings-timeline-view` | Internal | Planned | The removal waits |
| Phase `001-shared-page-parts` | Internal | Planned | No shared parts |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: A measure of the budget rises or a folder action stops working.
- **Procedure**: Revert the removal commit alone to bring the old views back, then the rest of the phase if needed. Stored settings were never rewritten by the removal unless the person picked a view. Ticked tasks stay ticked in the notes.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
001 ──► 002 ──► 030 desk and cards ──► 003 timeline ──► 008 folders page ──► 008 removal ──► 009
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | Phases 1, 30 and 3 | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---
