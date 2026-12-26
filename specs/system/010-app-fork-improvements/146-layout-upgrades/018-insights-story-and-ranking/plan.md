---
title: "Implementation Plan: Tell how meeting time changed and rank who you meet with"
description: "Pure story and ranking figures, a line chart part, then the two pages."
trigger_phrases:
  - "insights story and ranking plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Tell how meeting time changed and rank who you meet with

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|--------|-------|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | No new table. Fold is one preference and the card order keeps its key |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
Meeting seconds per day and of the earlier period come from the existing record cache. Ranking rows come from participants, voice data and meetings. Pure functions build the sentence, buckets and rows.

### Parts reused
- `InsightsCardLayout`, `InsightsLayoutSession` and the drag code of packet 137
- `TranscriberStatStrip`, `TranscriberSparkline`, `TranscriberBarChart`, `TranscriberDonutChart` and `TranscriberCalendarHeatmap`
- `TranscriberChartMotion` and chart colour roles
- `TranscriberSegmentedControl`, `TranscriberMenuTrigger` and the person face parts
- `actionSections`, which already holds Cards, Refresh and Copy image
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
Pure figures, existing cards

### Key Components
- **Story builder**: sentences and week buckets
- **Ranking figures**: rows and details per person, folder and template
- **Line chart**: new organism with bklit chrome
- **Ranking page**: list and details

### Data Flow
The loader shows the saved snapshot. Ranking rows are read beside it off the main thread. A chosen row reads its details and tasks. Exports read the snapshot only.

### Order against other phases
- After `001-shared-page-parts`
- Before `019-insights-fluid-layout`
- The list panel takes dragging from packet 144 once built
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---------|--------------|--------|--------------|
| Insights page | Overview row and cards | update | Insights suites |
| Share image and summary text | Read the snapshot | unchanged, no names | Privacy test |
| Saved card order | Names of cards | two new names | Card layout tests |
| People page and Meetings | Targets of the buttons | new entry from Insights | Read in the code and tested |
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup writes the figures and their tests against an invented library. Implementation builds the chart, the story, the figures and card, then the page. Verification runs suites, budget and pictures.

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|-----------|-------|-------|
| Unit | Story, buckets, ranking, talk time, tasks, privacy | `InsightsRankingTests` |
| Regression | Cards, order, chart, exports | `InsightsTests`, `InsightsCardLayoutTests`, `InsightsBklitChartTests`, `InsightsLayoutTests` |
| Visual | States of the picture requirement | `insights-state-shots.swift` |
| Performance | Stored budget | `PerformanceBudgetTests` |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|------------|------|--------|-------------------|
| Phase `001-shared-page-parts` | Internal | Planned | Page bar is built twice |
| Packet `137-insights-editable-dashboard` | Internal | In the code | None |
| Packet `144-resizable-panels` | Internal | Planned | The list keeps a fluid width |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: A card is lost, an export holds a name or the budget fails
- **Procedure**: Revert the commits of this phase. A saved order with the cards `ranking` and `wordScale` still loads because unknown names are skipped
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup --> Implementation --> Verification
```

| Phase | Depends On | Blocks |
|-------|------------|--------|
| Setup | Phase `001-shared-page-parts` | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---
