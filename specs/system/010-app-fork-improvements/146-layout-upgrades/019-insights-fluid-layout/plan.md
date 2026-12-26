---
title: "Implementation Plan: Let every Insights card follow the window width"
description: "One pure column and packing rule feeds the existing flow layout."
trigger_phrases:
  - "insights fluid layout plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Let every Insights card follow the window width

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|--------|-------|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | None beyond the saved card order |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The page width divided by the zoom factor gives a column count. Packing takes cards with spans. The flow layout places them as today.

### Parts reused
- `InsightsCardFlowLayout`, which already keeps card identity through a reorder
- `InsightsPageLogic.column` for margin, gutter and content
- `TranscriberFluidLength.columns` and the roles `pageGutter`, `cardGap` and `sideColumn`
- `TranscriberFluidScale`, which already sets the factor
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] The decisions in `implementation-summary.md` are read
- [ ] Phase `001-shared-page-parts` is built

### Definition of Done
- [ ] All acceptance criteria met
- [ ] The suites of the changed files print `issues 0`
- [ ] `python3 scripts/checks/convention_check.py app` prints `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Pure packing, one layout

### Key Components
- **Column rule**: one to three
- **Packing with spans**: rows from order
- **Flow layout**: placement and drop marks

### Data Flow
Window width sets the scale. Page width over factor sets the columns. Order and hidden names give rows. The layout places cards.

### Order against other phases
- After `018-insights-story-and-ranking`
- Packet 144 may later resize the ranking list, which this folding rule must keep
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---------|--------------|--------|--------------|
| Card packing | Half or full | update to spans | Card layout tests |
| Flow layout and drop marks | Two columns | update | Card layout tests |
| Fluid scale | Window driven | unchanged | Zoom tests |
| Share image | Fixed size | unchanged | Read in the code |
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup writes the packing tests. Implementation changes packing, layout and sizes. Verification sweeps widths and zooms and compares pictures with the drawings.

### What happens per card

Widths are unzoomed page widths. Window widths at 100 percent: 520 gives 509, 760 gives 647, 1000 gives 914, 1440 gives 1243, 1920 gives 1723, 2560 gives about 2313 and 5120 gives about 4374.

| Card | 520 and 760 (one column) | 1000 (two columns) | 1440 to 5120 (three columns, column at most 1240) |
|---|---|---|---|
| Story | Whole row, fewer labels | Whole row | Whole row |
| Four figures | Two by two at 520, four or two by two at 760 | Four in one line | Four in one line |
| Daily activity | Whole row | One of two | Two of three |
| Who you meet with | Whole row | One of two | One of three |
| Dictation streaks | Whole row, calendar whole | One of two | One of three |
| Dictations by app | Whole row | One of two | One of three |
| Meetings by type | Whole row, legend under the ring below 420 | One of two | One of three |
| Dictations by model | Whole row, meters go below 480 | One of two | One of three |
| Typing suggestions | Whole row, figures stack | One of two | One of three |
| Words per day, when added | Whole row, calendar whole | One of two | One of three |
| Most used words | Whole row, one column of words | Whole row, two columns of words from 760 | Whole row |
| Achievements | Whole row, narrow grid | Whole row | Whole row |
| All time totals | Whole row, compact | Whole row | Whole row |
| Curiosities | Whole row | Whole row | Whole row |

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|-----------|-------|-------|
| Unit | Column rule and packing | `InsightsCardLayoutTests` |
| Layout | Widths 520 to 5120 and zoom 100, 150, 200 | `InsightsLayoutTests` |
| Visual | 520, 760, 1000, 1440, 1920, 2560 and 5120 wide | `insights-state-shots.swift` |
| Performance | Resize step | `PerformanceBudgetTests` |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|------------|------|--------|-------------------|
| Phase `018-insights-story-and-ranking` | Internal | Planned | Story and ranking do not exist yet |
| Fluid scale | Internal | In the code | None |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: A card is lost, drag breaks or a resize costs more than the budget
- **Procedure**: Revert the commits of this phase. The page returns to one and two columns
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup --> Implementation --> Verification
```

| Phase | Depends On | Blocks |
|-------|------------|--------|
| Setup | Phase 018 | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---
