---
title: "Implementation Plan: Phase 3: meetings-timeline-view"
description: "Add a Timeline view mode that lays two weeks of the present data on one hour axis and reuses the reading parts of phase 030."
trigger_phrases:
  - "meetings timeline view plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Phase 3: meetings-timeline-view

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | The stored view per place, which exists |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
A pure layout groups the meetings of the place into weeks, days and lanes. A lazy view draws them. The switch, the panel and the key handling of the browser get one more case. The pane is built from the reading parts of phase 030.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] The operator said that work goes on
- [ ] Phases 001, 002 and 030 landed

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
One more view, present browser

### Reused parts
- `FolderBrowserViewMode`, `FolderBrowserSettings` and the view switch
- The card, lane and hour rules of phase 002
- The page bar, switch and reading parts of phase 030, `TranscriberListSectionHeader` with facts, `TranscriberDetailPane`
- `appState.folderBrowserMeetings`, `appState.todayBandEvents`

### Key Components
- **Timeline layout**: two weeks, day rows, lanes, figures
- **Timeline view**: axis, headings, rows, cards
- **Switch entry**: the Timeline segment

### Data Flow
The place, filters and library give the meetings. Events of today and the next days are added. The layout returns weeks and rows. A click sets the browser selection, which the present preview path draws.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| `FolderBrowserViewMode` | Five cases after phase 030 | Timeline case | Browser tests |
| Every switch over the view mode | Handles five | Handles six | Compiler and tests |
| Stored folder settings | Tolerant after phase 030 | unchanged | Decode test of phase 030 |
| Onboarding, feature tour and sample library | May name the views | Read and update if they do | Search in the sources |
| Activity feed | Scope menu page | not a consumer | Read in the code |

Required inventories:
- Every `switch` and comparison on the view mode.
- Every test that counts the views.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Layout rules with tests. 2. The Timeline mode. 3. The view with cards and selection. 4. Pane, hidden strip, empty states. 5. Keys, VoiceOver, narrow widths. 6. Budget, pictures and documents. It follows 001, 002 and 030.

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Weeks, days, lanes, figures, decoding | New timeline layout tests |
| Behaviour | Switch, choice, keys, pane | `meetings-folder-browser-tests.swift` |
| Performance | Scroll, search and resize in Timeline | `PerformanceBudgetTests`, `WindowResizeMeetingsListsTests` |
| Visual | States and zoom steps | `meetings-state-shots.swift` in the picture run |

Swift suites run with the filtered test command of `app/maintenance/README.md`, section 3. A run without a filter is not used.
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Phases 001, 002 and 030 | Internal | Planned | No card rules, switch or reading parts |
| Go-ahead of the operator to build | External | Open | Nothing starts |
| Packet `145-layout-proposals` | Internal | In Progress | Its rule about the band applies |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: Another view changes, a step costs more or the operator rejects it.
- **Procedure**: Revert the commits of this phase. The tolerant decoding of phase 030 stays, so a stored Timeline pick falls back to the default.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | Phases 001, 002 and 030 and the go-ahead of the operator | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->
