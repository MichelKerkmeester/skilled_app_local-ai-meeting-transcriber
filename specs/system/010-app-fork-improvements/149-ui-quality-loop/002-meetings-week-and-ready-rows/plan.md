---
title: "Implementation Plan: Repair the Meetings findings, hide empty days and keep ready rows and week"
description: "The plan for meetings-week-and-ready-rows: what changes, in which order, and how it is proved."
trigger_phrases:
  - "meetings-week-and-ready-rows plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Repair the Meetings findings, hide empty days and keep ready rows and week

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later, AppKit where the present parts use it |
| **Framework** | The design system of the app |
| **Storage** | None changed; no user data touched |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` and the order filter |

### Overview
Setup reads the fifteen findings and writes failing tests. Implementation repairs the findings, the week head, empty days, notice, speaker icon, speed step and ready values. Verification runs suites, pictures and speed numbers.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] The lane worktree is based on `join-1225` and the earlier orders it needs are merged
- [ ] The order and its files are read and the failing tests are written

### Definition of Done
- [ ] All acceptance criteria met
- [ ] The order suites print `issues 0` and `verify_item.py meetings-week` prints PASS
- [ ] Pictures at 100 and 150 percent are drawn and looked at
- [ ] `validate.sh --strict --quiet` prints `RESULT: PASSED`
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Split content from layout, plain value models

### Key Components
- **Folders content model**: built from library, filter, sort, search text, folder state, calendar events, recording and minute; layout reads width only.
- **`ReadyWeek` and `ReadyRow`**: plain value types with no view, shared with the new Calendar.
- **Selections and facts**: one shared selection store clearing on change; one dictionary for names and colours.
- **Week head and notice**: shared week header parts; notice line inside the scrolling list.

### Data Flow
Library and calendar changes rebuild the content model once; width changes only lay it out. The week builds one event per meeting and keyed lookups replace repeated searches. Ready values are snapshots passed to views.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| | `folders-page.swift` | Content built inside geometry; fixed notice; speaker accessory | split content and layout; notice in list; remove accessory | content build test, pictures |
| | `meetings-week.swift` | Doubles meetings, guesses Join room | one entry, keyed lookups, Join room rule | match-call and Join room tests |
| | `design-system/molecules/event-card.swift` | Join room always kept; transparent button edge | Join at rest only, edge property | button edge and week tests |
| | `context-rail.swift`, `meeting-detail-view.swift` | Speaker icon carries fact | fact in player and panel line | rail and meeting tests |
| | `ready-week-rows.swift` | None | plain values for the Calendar | `ReadyWeekRowsTests` |
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Follow the ordered tasks in `tasks.md`. It owns the Setup, Implementation and Verification phase checkboxes and task state. Setup reads the fifteen findings and writes failing tests. Implementation repairs the findings, the week head, empty days, notice, speaker icon, speed step and ready values. Verification runs suites, pictures and speed numbers.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| | Unit | Findings, selection, freshness, Join room, week head, empty days, notice, ready values | Swift Testing suites with `Folder|Meetings|Calendar|Week|Drag|Shortcut|DesignSystem|Convention` |
| | Visual | Week with 3 busy days, 1 day, none, hidden, narrow and wide, 100 and 150 percent | live pictures and report |
| | Speed | Five named steps, three runs each before and after | present speed tests |
| | Convention | Shared event card and notice | convention checker |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| | Packet 151 speed-marks | Internal | Runs partly early | `ready-rows` verifies after it |
| | Packet 148 cut | Internal | Elsewhere | Notice text loses one phrase there |
| | Packet 150 parts | Internal | Later | Corners, sizes and inks wait for it |
| | Shared build slot | External | One line at low priority | Builds wait |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a Meetings or Calendar suite fails, freshness breaks, a speed step loses gain, or VoiceOver order breaks.
- **Procedure**: revert the commits of the failing finding or step; ready value types stay plain and no stored data changes.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► fifteen findings ──► week and empty days ──► notice and speaker ──► speed and ready rows ──► Verification
```
| Phase | Depends On | Blocks |
|---|---|---|
| Setup | join-1225 | All repairs |
| Findings | Setup | Week and selection work |
| Week, empty days, notice, speaker | Findings | Speed step |
| Speed and ready rows | Week work; speed-marks for verify | Verification |
| Verification | All | Close |
<!-- /ANCHOR:phase-deps -->

---
