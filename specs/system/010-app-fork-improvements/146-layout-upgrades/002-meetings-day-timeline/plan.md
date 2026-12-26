---
title: "Implementation Plan: Phase 2: meetings-day-timeline"
description: "Put the strip rules in one pure file, draw them in the present band and add a stored row count with a resize edge."
trigger_phrases:
  - "meetings day timeline plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Phase 2: meetings-day-timeline

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | Two values in the settings file of the app |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
`TodayOverviewLogic` keeps building the day. A new pure layout turns its cards into positions, lanes and overflow for a width. The band draws them in place of the card grid and the day line. The edge is the part of packet 144 turned across, or a new part with the same rules that packet 144 takes over.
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
Pure layout, present band

### Reused parts
- `TodayOverview`, `TodayOverviewLogic.dayWindow`, `TodayHeaderLogic`, `TodayFinishedGroupLogic`, `TodayCardActionLogic`
- `FolderBrowserTodayLine` for the folded state
- The divider of packet `144-resizable-panels`, if it has landed
- The equatable band shell and the minute timeline in `meetings-view.swift`

### Key Components
- **Timeline layout**: hour width, card frames, lanes, overflow, stop for a drag height
- **Strip view**: axis, now line, cards, "+N"
- **Resize edge**: three stops

### Data Flow
Meetings and events become a `TodayOverview`. The layout takes it with the width and the row count and returns frames. A drag changes the shown stop in the view. Release writes the config and the next draw reads it.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| `TodayOverviewBand` | Grid or card row, day line | Strip | Band tests and pictures |
| `MeetingsListLogic.order` | Active cards, disclosure, finished rows | Cards by start time | List layout tests |
| `AppConfig` | Fold flag | Adds the row count | Config tests |
| `FolderBrowserTodayLine` | Folded band | unchanged behaviour | Band tests |
| Menu bar and upcoming window | Own lists | not a consumer | Read in the code |

Required inventories:
- Every test in `today-band-tests.swift` with the function it covers.
- Every caller of `TodayOverviewBand`, its layout enums and `meetingsTodayFolded`.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Map the 62 band tests to the function table. 2. Write the layout rules with tests. 3. Draw two rows, then one row, then "+N". 4. Add the edge, the stored count, keys and VoiceOver. 5. Pictures, budget and documents. This phase follows 001 and comes before 003, which reuses the layout rules and cards.

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Positions, lanes, overflow, stops, storage | `today-band-tests.swift`, `meetings-list-layout-tests.swift` |
| Behaviour | Every function of the table on the hosted page | `today-band-tests.swift` |
| Performance | Search, scroll and resize steps | `PerformanceBudgetTests`, `WindowResizeMeetingsListsTests` |
| Visual | All states and zoom steps | `today-state-shots.swift` in the picture run |

Swift suites run with the filtered test command of `app/maintenance/README.md`, section 3. A run without a filter is not used.
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Phase `001-shared-page-parts` | Internal | Planned | No shared parts |
| Packet `144-resizable-panels` | Internal | Planned | This phase builds the horizontal edge itself |
| Go-ahead of the operator to build | External | Open | Nothing starts |
| Packet `145-layout-proposals` | Internal | In Progress | Its rule about the band applies |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: A band function is lost, a step costs more or the operator rejects it in use.
- **Procedure**: Revert the commits of this phase. The stored row count is then ignored and the present band returns.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | Phase 001 and the go-ahead of the operator | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Phase 003 |
<!-- /ANCHOR:phase-deps -->
