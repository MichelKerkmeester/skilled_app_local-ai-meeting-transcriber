---
title: "Implementation Plan: Show people in one table with a card, a timeline and their voice"
description: "The People page becomes a table with contact over 30 days and a panel with Card, Timeline and Voice for one person."
trigger_phrases:
  - "people table and panel plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Show people in one table with a card, a timeline and their voice

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | None new |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The present table keeps its parts and gains a contact column. A new panel view shows one person from reads the store mostly has. Two reads are new, the meetings of the last 30 days per person and the speaking seconds per person.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] Success criteria measurable
- [ ] The operator said that work goes on

### Definition of Done
- [ ] All acceptance criteria met
- [ ] The suites of the changed files print `issues 0`
- [ ] All checkers print `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Existing page extended

### Key Components
- **People table**: Present `PeopleTable` with a contact column and a two line name
- **Person panel**: New view with `TranscriberUnderlineTabs`
- **Person reads**: Meetings, tasks, decisions, samples and seconds for one id
- **Chat scope**: The meeting ids of one person through `MeetingChatScope`

### Data Flow
The page reads people, counts and last meetings as today plus the 30 day counts. A selection starts one detached read for the panel. A change of names reloads both as today.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| People page | Table and fold-out | update | People suites and pictures |
| Meeting notes | Source of tasks and decisions | update through the present write only | Notes tests |
| Chat | Scope of a question | update | Chat scope test |
| Command line | `speakers people` | unchanged | Its tests |

Required inventories:
- Every caller of each changed type, found with `git grep` before the change.
- Every test that pins a changed column, text, key or field.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup records the starting figures. Implementation goes in this order. Verification follows. The ordered tasks and their state stand in `tasks.md`.

1. Add the 30 day meeting counts and speaking seconds reads.
2. Add the contact column, the People group, the default sort and the column order.
3. Draw the contact bar, the plain voice cell and the two line name.
4. Build the panel with Card.
5. Add Timeline and Voice.
6. Wire row click, keys, action bar, narrow cover and the close.
7. Open the chat limited to the person.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Columns, sort, keys, counts, talk time | `people-table-tests.swift`, `people-view-model-tests.swift`, `people-list-layout-tests.swift`, a new `person-card-tests.swift` |
| Performance | People tab of the budget library | `performance-budget-tests.swift` |
| Visual | States named in the requirements | `screenshot-reference-render-tests.swift` |

Every test uses invented data and a store and support folder of its own.
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Go-ahead of the operator | Internal | Open | Nothing starts |
| `001-shared-page-parts` for the page bar, panel frame and tabs | Internal | Open | The phase waits |
| Stored meetings, speaker names, voice prints and meeting notes | Internal | Open | The phase waits |

Order against the other phases: `001-shared-page-parts` comes first. This phase then comes before `012-people-personal-details`, which adds the Details tab to its panel.
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a budget figure gets worse, or a present test fails for a reason of this phase.
- **Procedure**: Revert the commits of this phase. No stored data changes.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | The go-ahead of the operator and the earlier phases | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---

