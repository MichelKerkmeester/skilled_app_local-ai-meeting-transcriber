---
title: "Implementation Plan: Settings in cards grouped by when they apply"
description: "Panes are regrouped in place with one indented row and one menu width per card in the shared row parts."
trigger_phrases:
  - "settings grouped cards plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Settings in cards grouped by when they apply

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
The panes keep their setting controls. Only the grouping, the row indent, the menu widths and the section list change.

### Sizes from the drawing

The drawing is a 1120 point frame. Each size maps to a step or a named length.

| Drawn | Used in the app |
|---|---|
| Gap between cards 24 | `spacing24` |
| Heading to card 8 | `spacing8` |
| Card side inset 16 | `spacing16`, corner `cornerLarge` |
| Row 44 high | `TranscriberRowHeight.twoLine` as the least height, wrapped words make it taller |
| Child indent 24 | `spacing24` |
| Menu 160 wide | New named constants `SettingsLayout.menuMinimumWidth` 160 and `menuMaximumWidth` 240 |
| Form 680 wide | Present `TranscriberPageGrid.formColumn` |
| Section list 180 wide | Present `SettingsPageMetrics.listPoints` |

### Reused parts

- `SettingsGroup`, `SettingsRow`, `SettingsDivider` and `SettingsNote`
- `TranscriberSettingControl` and the settings definitions
- `SettingsSearchIndex` and its test
- The switch style and the disclosure style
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
- [ ] `swift test --package-path app/native --filter Settings` prints `issues 0`
- [ ] All checkers print `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Move rows, keep controls

### Key Components
- **Row part**: gains an indented form
- **Settings layout**: menu width limits and one width per card
- **Panes**: one view per pane, the new three built from present rows
- **Search index**: the single list of where a row stands

### Data Flow
A control reads and writes through its setting definition as today. The pane only decides where it is drawn.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Settings panes | Draw the rows | Regroup | Inventory test |
| Search index | Names heading and pane | Follow the rows | Index test |
| Callers of `openSettings` | Open a pane and heading | Point at the new place | Read with `grep -rn openSettings app/native/sources` |
| Feature tour targets | Point at rows | Follow the rows | Feature tour suite |
| Settings definitions and chat tools | Change values by id | Unchanged | No id changes |

Required inventories:
- Every `settingsSection`, `settingsRow` and `settingsCompactRow` call, also the rows the search index does not list.
- Every caller that names a pane or an anchor.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Write the inventory test against today, then change its table to the new places.
2. Add the indented row and the card menu width.
3. Add the three sections and move their rows.
4. Regroup Meetings, then Dictation, General, Appearance and Experimental.
5. Move the search field and fix the narrow header.
6. Pictures, documents and checks.

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Rows per pane, indent, disabled children, card menu widths | `settings-grouped-cards-tests.swift` |
| Regression | Search index, section history, settings window | `settings-section-list-tests.swift`, `settings-window-tests.swift`, `settings-definition-order-tests.swift`, `settings-review-tests.swift` |
| Performance | Resize step of a settings pane | `window-resize-settings-pane-tests.swift`, `performance-budget-tests.swift` |
| Visual | Each pane at 100 and 200 percent, narrow and wide | `settings-state-shots.swift` |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| `001-shared-page-parts` | Internal | Planned | No shared card parts |
| Operator answers | Internal | Open | Audio and summary rows stay as planned |

### Order against the other phases

Phase 001 first. This phase comes before 024 and 026, which live in its section list. Phase `144-resizable-panels` also touches the settings list, so the two are not built at the same time.
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a setting is missing or a stored value changes.
- **Procedure**: Revert the commits of this phase. No data changed, so nothing is migrated back.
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
