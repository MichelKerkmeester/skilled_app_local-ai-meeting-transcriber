---
title: "Implementation Plan: Change shortcuts in their own row"
description: "The present table rows are redrawn with capture and actions in place. The recorder and setters stay."
trigger_phrases:
  - "shortcuts in row plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Change shortcuts in their own row

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | No new stored setting |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The layout logic gains a help line and a filter. The view draws two line rows and calls the record, clear, reset and reset all functions it already has.

### Sizes from the drawing

The drawing is a 1120 point frame. Each size maps to a step or a named length.

| Drawn | Used in the app |
|---|---|
| Row of two lines | `TranscriberRowHeight.twoLine` |
| Group gap 24 | `spacing24` |
| Heading to rows 8 | `spacing8` |
| Key cap 24 wide, gap 4 | Key cap named constant, `spacing4` |
| Keys column 128 | Named constant in the table metrics |
| Capture field 160 | Named constant in the table metrics |
| Buttons and filter chips 28 | `TranscriberControlSize.regular` |
| Content 680 | Present `TranscriberPageGrid` columns |

### Reused parts

- `HotkeyShortcutRecorder`
- `ShortcutConflictLogic` and `ShortcutRowStateLogic`
- `ShortcutsTableLogic.sections` for the search
- `controller.resetShortcutDefaults`
- The key cap and chip parts
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] Success criteria measurable
- [ ] Phase `001-shared-page-parts` is built
- [ ] The open questions that block a step have an answer

### Definition of Done
- [ ] All acceptance criteria met
- [ ] `swift test --package-path app/native --filter Shortcuts` prints `issues 0`
- [ ] All checkers print `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Redraw rows, keep actions

### Key Components
- **Row**: title, help, keys and actions, with a recording form
- **Filters**: a pure function over the entries
- **Bar**: count, Reset all and Actions

### Data Flow
Entries come from the config and the menu. Search and filter narrow them. A button calls the recorder or the setter, config changes and the rows draw again.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Shortcuts page | Table with columns | Two line rows | Row tests |
| Settings search | Draws shortcut hits from the same entries | Keeps its result form | Search suite |
| Recorder and setters | Save keys | Unchanged | Recorder suite |
| Onboarding key step | Records the dictation key on its own | Not a consumer | Read in the code |
| Feature tour | Points at the computer use row | Stays on that row | Feature tour suite |

Required inventories, taken from the live code before the build:

- Row menu of a global shortcut: Record new shortcut, Reset to default, Turn off or Turn on, and Review access while a permission is missing. Command-K on the page: Ask about meetings, Recording mode with its two choices, Turn on or Turn off hands-free mode, Show first conflict while a key is taken, Reset all to defaults, then the page commands Find in settings, Zoom in, Zoom out, Actual Size, every Settings section and the sidebar toggle. Every one of these stays, with Reset all asking first.
- Row entries of the table, each with its help line: the four global shortcuts by assignment; the 35 screen keys by area, title and help in `screenEntries`; and the menu bar rows by title in `menuHelpLine`, namely Settings, Hide with the app name, Hide others, Quit with the app name, Undo, Redo, Cut, Copy, Paste, Select all, Find, each numbered sidebar page, Show or hide sidebar, Zoom in, Zoom out, Actual size, Stop recording, Stop and discard recording, Minimize and Close window. No present row falls outside this list. The spec table names the same rows in its own words, and the menu resolver maps them by title.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Add help lines and the filter function with tests.
2. Draw the two line row and the key columns.
3. Move capture, clear and add into the row.
4. Add the filters, the clash chip and Reset all.
5. Pictures, documents and checks.

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Filters, help lines, key columns | `shortcuts-rows-tests.swift` |
| Regression | Conflicts, recorder, menu keys | `shortcuts-table-tests.swift`, `hotkey-shortcut-recorder-tests.swift`, `standard-menu-shortcut-tests.swift`, `shortcut-feature-enablement-policy-tests.swift` |
| Performance | Search and scroll | `performance-budget-tests.swift`, `window-resize-settings-pane-tests.swift` |
| Visual | Idle, recording, clash, off, filters, narrow | `settings-state-shots.swift` |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| `001-shared-page-parts` | Internal | Planned | No shared row parts |
| `023-settings-grouped-cards` | Internal | Planned | Old section list around the page |

### Order against the other phases

After 001 and 023. It does not block a later phase, though phase 027 reuses the key recording row.
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a shortcut cannot be recorded or a key is lost.
- **Procedure**: Revert the commits of this phase. The stored keys are untouched.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | `001-shared-page-parts` | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---
