---
title: "Implementation Plan: Phase 30: meetings-desk-and-cards"
description: "Add two view modes with one bar, move every present function to a named place and leave the old views as they are."
trigger_phrases:
  - "meetings desk and cards plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Phase 30: meetings-desk-and-cards

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | The stored view per place and the meeting notes, both of which exist |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
A pure layout groups the meetings and works out sums, open counts and card text. Two lazy views draw it. The page bar of phase 001 replaces the action and search rows in these two modes only. A tick uses the pure checkbox rule and the present guarded save.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] The operator said that work goes on
- [ ] Phases 001 and 002 landed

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
Two views, present browser

### Reused parts
- `FolderBrowserViewMode` and `FolderBrowserSettings`
- `FolderBrowserLogic.sections` for week and month groups
- `MeetingNotesStructure.parse`, `MeetingsPreviewCopy.summarySection`, `MeetingNotesCheckbox.toggled`
- `TranscriberActionItemRow`, `TranscriberDecisionRow`, `personLinks`, `MeetingsDetailPane` for notes without sections
- `folderActionSections` and `meetingSections` for menus and the panel
- The page bar and group heading of phase 001

### Key Components
- **Reading layout**: groups, sums, counts, card text
- **Desk view**: list and reading area
- **Cards view**: grid
- **Reading parts**: summary, decisions, action items, also used by phase 003
- **Page bar contents**: search, count, chips, Filter, switch, Views

### Data Flow
The place, filters and library give the meetings. The layout groups them. A click sets the browser selection. The reading area parses the notes of that meeting. A tick builds the new text and saves it against the old one, and the library change redraws rows and cards.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| `FolderBrowserViewMode` | Three cases | Adds Desk and Cards | Browser tests |
| Every switch over the view mode | Handles three | Handles five | Compiler and tests |
| Stored folder settings | Strict decode | Tolerant for the view | Decode test |
| `pageActions`, `searchChips` | Old rows | unchanged for old views, mapped for new ones | Function table tests |
| Notes storage | Written by the meeting page | Also written by a tick | Store tests |
| Onboarding, feature tour, sample library | May name the views | Read and update if they do | Search in the sources |

Required inventories:
- Every control of the path, action and search rows with its new place.
- Every `switch` and comparison on the view mode.
- Every writer of `formattedNotes`.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. List every function and test it in place. 2. Modes with tolerant decoding and the switch. 3. The bar and the Filter menu. 4. Desk with the reading parts. 5. Ticking. 6. Cards. 7. Keys, narrow widths, budget, pictures and documents. It follows 001 and 002 and precedes 003.

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Groups, sums, counts, card foot, decoding | Layout and browser tests |
| Behaviour | Function table, choice, ticking | `meetings-folder-browser-tests.swift` |
| Performance | Scroll, search and resize | `PerformanceBudgetTests`, `WindowResizeMeetingsListsTests` |
| Visual | States and zoom steps | `meetings-state-shots.swift` in the picture run |

Swift suites run with the filtered test command of `app/maintenance/README.md`, section 3. A run without a filter is not used.
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Phase `001-shared-page-parts` | Internal | Planned | No page bar |
| Phase `002-meetings-day-timeline` | Internal | Planned | The strip over the views is the old band |
| Phase `008-folders-in-one-list` | Internal, built after this phase | Planned | None. Folders are managed in the old views until then |
| Go-ahead of the operator to build | External | Open | Nothing starts |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: A function is lost, a step costs more, a tick damages notes or the operator rejects the views.
- **Procedure**: Revert the views and the bar but keep the tolerant decoding, so a stored Desk or Cards pick falls back to the width rule. Ticked items stay ticked in the notes.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | Phases 001 and 002 and the go-ahead of the operator | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Phase 003 |
<!-- /ANCHOR:phase-deps -->
