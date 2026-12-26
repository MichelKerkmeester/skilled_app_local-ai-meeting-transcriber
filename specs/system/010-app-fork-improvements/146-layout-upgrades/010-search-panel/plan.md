---
title: "Implementation Plan: Phase 10: Search panel"
description: "The panel rows gain a second line and two columns, and a small local store feeds the state before typing."
trigger_phrases:
  - "search panel plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Phase 10: Search panel

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | One JSON value in the settings of the app, words and meeting ids |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The row model splits title, second line, count and date. A recents store holds two short lists. The panel draws them while the field is empty and walks them with the same keys.

### Steps
1. Measure the letter cost of global search.
2. Write the recents store with its rules and tests.
3. Change the row model and the list arithmetic to two line rows.
4. Draw the rows, the recent state and the foot.
5. Record opened meetings from the navigation state and searches from a result open.
6. Add the clear actions and the history hooks.
7. Pictures and documents.

### Reused Parts
- `TranscriberSearchBar`, `TranscriberActionBar`, `TranscriberListRow` with its title first line and `TranscriberListSectionHeader`
- `GlobalSearchRowLogic`, `GlobalSearchPanelLayout` and `GlobalSearchCutList`
- `TranscriberDateFormatting.listDate` and `MeetingsListFormatting.recordingLength`
- `ContentPrivacy` for privacy mode

### Sizes of the Drawing

The drawing is 1120 points wide. Each size takes a ladder step, a token, a fluid length or a named constant.

| In the drawing | In the app |
|---|---|
| Panel of 680 points | `GlobalSearchPanelLayout.width`, a named constant of the panel |
| Top of 80 points | `GlobalSearchTransition.topInset`, a named constant |
| Corner of 12 points | Panel corner of the ladder |
| Search line of 56 points | `searchLineHeight`, a named constant |
| Row of 44 points | `TranscriberRowHeight.twoLine` |
| Columns of 64 points | Widths from sample strings "12 matches" and "28.12.2026" |
| Foot of 44 points | `TranscriberActionBar.height` (38), the one action bar |
| Glyphs of 14 points | `glyphSmall` |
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
Pure rows, a small local store, the present panel

### Key Components
- **Recents store**: Two lists with limits, remove and clear
- **Row model**: Title, second line, count, date
- **Recent state**: The empty field rows, the kind buttons under them and their keys

### Data Flow
Opening a result or a meeting writes the store. The panel reads it when the field is empty, resolves ids to present titles off the main thread and draws them. Clearing writes the store at once.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Typed results | One line rows | Two lines and columns | Row and layout tests, pictures |
| Empty field | Kind buttons | Recent lists over the buttons | Presentation tests, pictures |
| People and preview | Own views | Row height only | Their tests |
| History clearing | Two controller paths | Also empties recents | Recents tests |
| Meeting navigation | Several openers | One observer records | Recents tests |
| Privacy mode | Stops content writes | Stops recording and showing | Recents tests |

Required inventories:
- Every use of `TranscriberListMetrics.rowHeight` in the panel arithmetic.
- Every path that opens a meeting page or clears a history.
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
| Unit | Store rules, limits, clear, privacy | `global-search-recents-tests.swift` |
| Unit | Row model, sizes, list fit, keys | `global-search-layout-tests.swift`, `global-search-presentation-tests.swift` |
| Performance | Letter in global search | `performance-budget-tests.swift` |
| Visual | Typed, empty with history, empty first use, narrow, 150 and 200 percent | `chat-search-state-shots.swift` |

A suite runs with the gate command of `app/maintenance/README.md` section 3, with the suite name as the filter. Pictures run with `TRANSCRIBER_SCREENSHOT_RENDER=1` and `TRANSCRIBER_SCREENSHOT_ONLY` set to the new names, in the same command with `--filter ScreenshotReferenceRenderTests`. Tests use a store and a settings home of their own.
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Phase `001-shared-page-parts` | Internal | Planned | Rows use local parts |
| Answers to the open questions | Internal | Open | Defaults in `spec.md` are used |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: A panel function stops working or a letter costs more.
- **Procedure**: Revert the commits of this phase. The stored value stays unread and can be removed with the settings.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
001 shared parts ──► 010 search panel
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | Phase 1 | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---
