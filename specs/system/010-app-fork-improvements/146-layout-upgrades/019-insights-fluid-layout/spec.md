---
title: "Feature Specification: Let every Insights card follow the window width"
description: "Insights takes one, two or three columns from the page width, keeps its column at 1240 and follows the fluid scale from the smallest window to 5120."
trigger_phrases:
  - "insights fluid layout"
  - "phase 19 insights fluid layout"
  - "insights three columns"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Let every Insights card follow the window width

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 2 |
| **Priority** | P1, layout approved by the operator on 2026-12-26 |
| **Status** | Planned |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 19 of 33 |
| **Predecessor** | 018-insights-story-and-ranking |
| **Successor** | 020-chat-page |
| **Handoff Criteria** | Every card and both Insights pages hold at every window width and zoom step |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 19** of the Build the approved page layouts specification.

**Scope Boundary**: Sizes, columns, spans and folding of the Insights pages. Content is phase 018.

**Dependencies**:
- Phase `018-insights-story-and-ranking`
- The fluid scale in `zoom.swift` and `TranscriberFluidLength`

**Deliverables**:
- A column rule of one to three columns
- Spans per card with drag still working
- Width tests and pictures at seven window widths
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator wrote on 2026-12-26: "Makensure all of this is also affected by our fluid responsive". He then approved the drawings of a window 1000 wide and a window 1920 wide with the word "Approved".

### Problem Statement
Insights has one or two columns only. A wide window shows the same two columns and the new story, figures and ranking need a stated place at every width.

### Purpose
A person gets one, two or three columns as the window allows, with text and charts following the fluid scale.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root on 2026-12-26.

```text
$ grep -n 'static var narrowBreakpoint\|static var wordsColumnsBreakpoint\|static var tightBreakpoint\|static var modelTightBreakpoint' app/native/sources/native-app/insights-view.swift
80:    static var wordsColumnsBreakpoint: CGFloat { rem(760) }
90:    static var modelTightBreakpoint: CGFloat { rem(480) }
98:    static var narrowBreakpoint: CGFloat { rem(900) }
100:    static var tightBreakpoint: CGFloat { rem(420) }

$ grep -n 'static let wideColumn' app/native/sources/native-app/design-system/tokens/page-grid.swift
37:    static let wideColumn: CGFloat = 1240

$ grep -n 'static func packing\|if narrow { return' app/native/sources/native-app/insights-layout.swift
120:    static func packing(_ cards: [InsightsCard], narrow: Bool) -> [[InsightsCard]] {
121:        if narrow { return cards.map { [$0] } }

$ grep -n 'static let sidebarOverlayBreakpoint\|static let sidebarWidth\|static let collapsedSidebarWidth' app/native/sources/native-app/dashboard-root-view.swift
21:    static let sidebarWidth: CGFloat = 196
23:    static let collapsedSidebarWidth: CGFloat = 68
26:    static let sidebarOverlayBreakpoint: CGFloat = 760

$ grep -n '| 1000 and narrower\|| 1920 to 5120\|| 5120 and wider' app/design-system/README.md
182:| 1000 and narrower | 0.90 |
185:| 1920 to 5120 | a straight line from 1.00 to 1.12 |
186:| 5120 and wider | 1.12 |
```

The page changes from one to two columns at 900 and stops growing at 1240. No rule gives three columns.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Choose one, two or three columns from the page width
- Set the span of every card
- Keep drag, drop marks and keyboard moves in all column counts
- State every card from the smallest window to 5120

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

### What changes for the person
- From a page of 1160 the cards stand in three columns. Daily activity takes two of them.
- The saved order stays. In three columns the same order packs into other rows.
- Nothing is removed. On a very wide screen the column stays in the middle with empty sides.

### Out of Scope
- Changing the fluid scale steps
- Card content and figures, which is phase 018
- Growing the column beyond 1240

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/native/sources/native-app/insights-view.swift` | Modify | Column count, chart and strip sizes |
| `app/native/sources/native-app/insights-layout.swift` | Modify | Packing for one to three columns and spans |
| `app/native/sources/native-app/insights-card-editing.swift` | Modify | Flow layout and drop marks for spans |
| `app/native/sources/native-app/insights-ranking-view.swift` | Modify | Folding of the ranking page. File comes from phase 018 |
| `app/native/tests/transcriber-tests/insights-layout-tests.swift` | Modify | Width and zoom sweep |
| `app/native/tests/transcriber-tests/insights-card-layout-tests.swift` | Modify | Packing for three columns |
| `app/native/tests/transcriber-tests/insights-state-shots.swift` | Modify | Pictures at the named widths |
| `app/design-system/README.md` | Modify | Column rule of Insights |
| `app/feature-catalog/search-and-insights/insights.md` | Modify | Behavior as built |
| `app/manual-testing-playbook/search-and-insights/insights.md` | Modify | Steps as built |
| `app/changelog/` | Modify | Entry of the pending version |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/insights-view.swift
app/native/sources/native-app/insights-layout.swift
app/native/sources/native-app/insights-card-editing.swift
app/native/sources/native-app/zoom.swift
app/native/sources/native-app/design-system/tokens/fluid.swift
app/native/sources/native-app/design-system/tokens/page-grid.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables. `T <Suite>` in a check means `swift test --package-path app/native --filter <Suite>` prints `issues 0`.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | **Column rule.** Under a page of `InsightsPageMetrics.narrowBreakpoint` (900) there is one column. From it the count is `TranscriberFluidLength.columns` for the content width with a column of 360, gap `cardGap` and a limit of 3. Three columns start at a content of 1112. The content is the page less two `pageGutter` and never wider than `wideColumn` (1240), centred, with the page bar on the same edges. | T InsightsLayoutTests |
| REQ-002 | **Spans.** Story, figures, Most used words, Achievements, All time totals and Curiosities take the whole row. Daily activity takes one column of two and two of three. Ranking, streaks, apps, meeting types, models, typing suggestions and Words per day take one. Cards that share a row stretch to one height. A row that cannot be filled shares its width among its cards. The standard cards give these rows at three columns: daily activity with the ranking, then streaks, apps and meeting types, then models and typing suggestions. | T InsightsCardLayoutTests |
| REQ-003 | **Smallest window.** At 520 wide with the sidebar rail the page is about 509. All cards stack. The figures stand two by two. The range button and buttons of the page bar take a second line. The calendar fits whole and the donut legend stands under the ring below `tightBreakpoint` (420). | T InsightsLayoutTests and the picture `insights-520` |
| REQ-004 | **1000 and 1920 as drawn.** At 1000 the scale is 0.90, two columns show and the four figures fit in one line. At 1920 the scale is 1.00, the column stops at 1240 and streaks, apps and meeting types share one row. | the pictures `insights-1000` and `insights-1920` compared with the approved drawings |
| REQ-005 | **Up to 5120.** At 2560 the scale is about 1.02 and at 5120 it is 1.12. The layout of 1920 stays. Only the scale and the side margins grow. At 5120 the column is about 1389 points wide with equal empty sides. | T InsightsLayoutTests and the pictures `insights-2560@scale102` and `insights-5120@scale112` |
| REQ-006 | **Zoom.** Every breakpoint compares in unzoomed points. At 150 and 200 percent the same window gives fewer columns. At 1920 that is two columns at 150 and one at 200. Every width, gap and plot height is a rem token, a ladder step or a fluid page length and no text is under 11. | T InsightsLayoutTests and T InsightsBklitChartTests |
| REQ-007 | **Story and figures fluid.** The story chart takes the card width and keeps the plot step `plotHeightNarrow`. Week labels thin with the existing rule when they would touch. Value labels give way to hover. The figures are four in one line when they fit whole and two by two otherwise, never three. | T InsightsBklitChartTests |
| REQ-008 | **Ranking page fluid.** From 760 the list is a `sideColumn` beside the details. Under 760 the list shows alone and a pick opens the details with Back. The three figure cards stack under 420. The details column stops at `readingColumn` and the chart takes its width. The bar segments and range button take a second line when they do not fit. | T InsightsLayoutTests and the pictures of the ranking at both sizes |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-009 | **Drag in every column count.** A card is dragged by grip or heading in one, two and three columns. The drop mark stands on the side the card will go. Arrow keys and VoiceOver moves follow the order. A resize during a drag cancels nothing and loses nothing. | T InsightsCardLayoutTests |
| REQ-010 | **Reduce Motion and resize.** A change of column count does not animate cards or replay a chart reveal. With Reduce Motion a reorder snaps. | T InsightsBklitChartTests |
| REQ-011 | **Speed.** A resize step costs no more than before and reads no figure. Scroll is as fast as before. | T PerformanceBudgetTests |
| REQ-012 | **Documents and changelog.** The column rule and widths are written down. | `python3 scripts/checks/convention_check.py app` prints `violations=0` |
| REQ-013 | Blocks the phase: the built page matches its approved drawings `insights-4`, `insights-5` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 019` prints `RESULT: PASSED` |
| REQ-014 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Seven window widths have a picture
- **SC-002**: One, two and three columns pack every card
- **SC-003**: A resize step stays inside the budget
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Risk | The flow layout assumes two columns and drag breaks in three | High | Make packing pure and test it first |
| Risk | A streak and a daily card pairing keeps its own width and clashes with spans | Medium | The fixed calendar width applies only when the two share a row of two |
| Risk | Wide screens look empty | Low | Kept by decision, as the approved drawing stops the column at 1240 |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
- **NFR-P01**: A resize step lays out cards without reading the store

### Security
- **NFR-S01**: Nothing new is stored beyond the card order

### Reliability
- **NFR-R01**: An unmeasured page takes the widest form as the fluid lengths do
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- The sidebar turns into its rail and the page widens in one step
- A card is hidden so a row has one gap: the rest share the width
- Only Daily activity is left in a row of three: it takes the whole row
- The operator step is 200 percent on a small screen
- Loading shapes use the same column count as the figures
- The first dictation and quiet period states show fewer cards
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|-----------|-------|-------|
| Scope | 13/25 | One rule and one layout |
| Risk | 12/25 | Drag with spans and many widths |
| Research | 3/20 | Widths are computed below |
| **Total** | **28/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None. The planner settled each question and the decisions stand with their reasons in `implementation-summary.md`.
<!-- /ANCHOR:questions -->

---
