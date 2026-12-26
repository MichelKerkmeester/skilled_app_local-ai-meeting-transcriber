---
title: "Feature Specification: Tell how meeting time changed and rank who you meet with"
description: "Insights opens with a weekly meeting chart in a story, keeps four figures and daily activity, adds a ranking card and its page and keeps every other card draggable."
trigger_phrases:
  - "insights story and ranking"
  - "phase 18 insights story and ranking"
  - "who you meet with"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Tell how meeting time changed and rank who you meet with

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 2 |
| **Priority** | P1, layout approved by the operator on 2026-12-26 |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 18 of 33 |
| **Predecessor** | 017-dictations-feed |
| **Successor** | 019-insights-fluid-layout |
| **Handoff Criteria** | The new cards and the ranking page stand at the two column size, so phase 019 can set the column rules |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 18** of the Build the approved page layouts specification.

**Scope Boundary**: The content of the Insights page and the ranking page. Column counts and folding across window widths are phase 019.

**Dependencies**:
- Phase `001-shared-page-parts` for the page bar and card head
- Packet `137-insights-editable-dashboard` for card order, drag, hide and undo
- Packet `144-resizable-panels` for the list panel of the ranking page

**Deliverables**:
- A story block with a weekly line chart
- A ranking card and its page for people, folders and templates
- The new page bar
- Figures and colours as drawn
- Tests and pictures
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator wrote on 2026-12-25: "A but also add feature c sonehow in existing setup new proposal". On 2026-12-26 he answered the final drawing with the word "Approved".

### Problem Statement
Insights shows totals and breakdowns of one period. It does not say whether meeting time went up or down and it cannot show who the time was spent with.

### Purpose
A person reads one sentence and one line about their meeting time and opens a ranking to see who, which folder and which template took it.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root on 2026-12-26.

```text
$ grep -rn 'LineMark\|TranscriberLineChart' app/native/sources/native-app | wc -l
       0

$ grep -c 'Who you meet\|meeting_participants' app/native/sources/native-app/insights-view.swift
0

$ grep -n 'case periodTotals\|case half\|return .full' app/native/sources/native-app/insights-layout.swift
12:    case periodTotals
62:            return .full
68:    case half, full

$ grep -n 'id: "refresh"\|id: "copy-image"\|id: "save-image"' app/native/sources/native-app/insights-view.swift
669:            TranscriberAction(id: "refresh", title: "Refresh insights", symbol: "arrow.clockwise",
671:            TranscriberAction(id: "save-image", title: "Save image", symbol: "arrow.down.to.line",
673:            TranscriberAction(id: "copy-image", title: "Copy image", symbol: "photo",

$ grep -n 'public var speechSeconds\|public var personID' app/native/sources/transcriber-core/speaker-identity-store.swift
18:    public var personID: String?
22:    public var speechSeconds: Double
80:    public var personID: String
114:    public var personID: String
126:    public var personID: String
2184:    public var personID: String
```

There is no line chart in the app, no ranking and no participant figure on Insights. The cards are either half or full width. Saved card order is a list of card names.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Add the story block with its weekly chart and Fold
- Add the Who you meet with card and its page with People, Folders and Templates
- Set the page bar and the four figures as drawn
- Keep the other cards with drag, hide, show, undo and reset

### What changes for the person
- The action bar reads All stats stay on this Mac in place of the page name. The line at the foot of the page goes.
- Save image moves from the action bar to the page bar and stays the one white button.
- Cards stays in the page bar beside the range, Copy summary and Save image. The operator answered on 2026-12-26 to keep it there. Its menu shows and hides cards and carries Undo and Redo and Reset layout. When the header is tight the button shows its glyph alone. The same entries stay in Actions with Command K. Refresh and Copy image leave the page bar and stay in Actions. Copy image keeps Shift Command C.
- Every card draws a small quiet grip at rest. The operator answered on 2026-12-26 for a grip that always shows and a Hide button on hover. The grip clears under the pointer or with the keyboard on the card. Hide appears under the pointer or with the keyboard in the card controls. The grip covers no figure or control at the right of a card heading and takes no press at rest. A saved or copied image draws no grip.
- A story block stands above the cards. Some cards move below the window. Fold shortens it.
- Words transcribed reads Meeting words with the note Transcribed. Sessions under Words dictated reads dictations.
- The four figures lose their small icons as drawn.
- Each figure line draws one point per week in place of one per day. Green stands for dictation and blue for meetings.
- Daily activity draws dictated days in one green with a lighter peak and Dictation streaks colours days by streak, as drawn. The colour scale for words per day moves to its own card Words per day, which a person adds from Cards.
- A new card Who you meet with joins the standard order after Daily activity. A saved order keeps its places and gets the card before Dictation streaks.
- Dictation streaks keeps its figures, pager and drag. Dictations by app, Meetings by type, Most used words, Dictations by model, Typing suggestions, Achievements, All time totals and Curiosities stay as today and can be dragged and hidden.

### Out of Scope
- Column counts per window width, which is phase 019
- Names of people in Save image, Copy image or Copy summary
- Any figure that needs a model run or a network call
- Editing people, folders or templates from the ranking

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/native/sources/native-app/insights-view.swift` | Modify | Page bar, story, figures, ranking card |
| `app/native/sources/native-app/insights-ranking-view.swift` | Create | The ranking page |
| `app/native/sources/native-app/insights-ranking.swift` | Create | Pure story sentence, week buckets and ranking rows |
| `app/native/sources/native-app/insights-layout.swift` | Modify | New cards `ranking` and `wordScale`, the second hidden until added, and the standard order |
| `app/native/sources/native-app/design-system/organisms/line-chart.swift` | Create | Weekly line chart with the bklit chrome and motion |
| `app/native/sources/transcriber-core/storage-models.swift` | Modify | Meeting seconds per day and of the period before |
| `app/native/sources/transcriber-core/dictation-store.swift` | Modify | Those two readings and the ranking queries |
| `app/native/sources/native-app/dashboard-root-view.swift` | Modify | Open in People, open folder, open template, open meeting |
| `app/native/tests/transcriber-tests/insights-ranking-tests.swift` | Create | Figures, story, ranking, privacy |
| `app/native/tests/transcriber-tests/insights-card-layout-tests.swift` | Modify | New card in saved orders |
| `app/native/tests/transcriber-tests/insights-bklit-chart-tests.swift` | Modify | New chart and new page bar |
| `app/native/tests/transcriber-tests/insights-state-shots.swift` | Modify | Pictures |
| `app/design-system/` | Modify | Line chart entry and the Insights page |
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
app/native/sources/native-app/insights-share-view.swift
app/native/sources/transcriber-core/dictation-store.swift
app/native/sources/transcriber-core/storage-models.swift
app/native/sources/native-app/design-system/tokens/theme.swift
app/design-system/DESIGN.md
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables. `T <Suite>` in a check means `swift test --package-path app/native --filter <Suite>` prints `issues 0`.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | **Page order.** Page bar, story, the four figures, then the cards. Standard order: period totals, daily activity, Who you meet with, dictation streaks, apps, meeting types and then the rest as today. At the two column size Daily activity and the ranking share a row. The story is fixed on top and is no card. | T InsightsCardLayoutTests |
| REQ-002 | **Page bar.** Overview with the date range under it, the range button such as 30 days with the five ranges, Copy summary, Cards and Save image as the one white button. Cards shows its glyph alone when the header is tight. Its menu shows and hides cards and carries Undo and Redo and Reset layout. The operator answered on 2026-12-26 to keep Cards in the header. The action bar keeps All stats stay on this Mac, Ask with Command J, Actions with Command K, undo, redo, toasts and the updating note. Cards, Refresh and Copy image are also in Actions. | T InsightsBklitChartTests |
| REQ-003 | **Story.** The head says how recorded meeting time changed against the period of the same length before it: "You spent 2 hours less in meetings." or "more". A difference under 15 minutes reads "about the same time". Under one hour it counts minutes. The line under it reads "You recorded 12h 40m in the last 30 days, down from 14h 40m between" and the two dates. With no earlier meeting or with All time it states the recorded time only. With no meeting in the period it reads "No meetings in this period." and draws no chart. | T InsightsRankingTests |
| REQ-004 | **Weekly chart.** A line with a dot per week starting Monday, clipped to the range, labelled with its days. A value stands over each dot where it does not touch a neighbour and otherwise shows on hover. 7 days draws days and 12 months and All time draw months. The caption reads Meeting hours per week or names the other unit. The chart follows the bklit rules: dashed grid, hover crosshair and tooltip, left to right reveal of 1100 ms, 500 ms morph on a range change, a loading skeleton and no motion with Reduce Motion. Its colour is `chartCategory1`. | T InsightsBklitChartTests |
| REQ-005 | **Fold.** Fold hides the chart and keeps the two lines. The button then reads Unfold. The choice is kept for the next visit. | T InsightsRankingTests |
| REQ-006 | **Four figures.** In one card split by hairlines: Words dictated with "N dictations", Meeting words with "Transcribed", Meetings with "12h 40m recorded" and Dictation pace with "Words per minute". Each has a weekly line, green for the two dictation figures and blue for the two meeting figures, with its hover label. The card can be dragged and hidden as today. | T InsightsBklitChartTests |
| REQ-007 | **Daily activity.** Title, the Dictated and Meetings control, one bar per day, a grey stub for a day without activity, a lighter bar for the peak, date labels, "Busiest day" with its date and count and "24 of 30 days active". A click still pins a day. | T InsightsBklitChartTests |
| REQ-008 | **Ranking card.** Title Who you meet with and Open. Up to five rows: rank, face, name, a meter against the first row and the time together in the period, most first and by name on a tie. A long name ends in an ellipsis with the full name as help. With no participant the card says "No people in these meetings yet." with Open People. A click on a row opens the page with that person chosen. The card drags, hides and shows in Cards as every card does. | T InsightsRankingTests |
| REQ-009 | **Ranking page.** The bar reads a back step to Insights, then Who you meet with, the date range, People, Folders and Templates and the range button. Left is the whole list with rank, face or icon, name, meter and time and the chosen row filled. Right for a person: face, name, "9 meetings in 30 days", Open in People, the three figures Together, Talk time and Tasks closed, Hours per week with Week starting Monday and Last meetings with three rows of title, folder or Unfiled and date. A row opens the meeting. Back and Escape return to the page with focus on the card. The list is lazy and scrolls. | T InsightsRankingTests and the picture `insights-ranking-people` |
| REQ-010 | **What the figures mean.** Together is the recorded length of the meetings in the period that list the person as a participant who is not removed or carry their voice. Talk time is their speech seconds over all speech seconds of those meetings that have voice data and reads Not measured without any. Tasks closed counts done against all action items of those notes whose owner is their name and reads No tasks without any. The owner of the Mac is left out when the app knows their voice, which means a voice print of the speaker You carries a person id. Without that link the app cannot tell and lists that person like any other. Nothing is guessed. | T InsightsRankingTests |
| REQ-011 | **Streak colours and Words per day.** Dictation streaks colours its days as drawn with No dictation and Upcoming in its legend. A card Words per day keeps the calendar colour scale by words per day with its legend. It is hidden in the standard layout and in a saved layout from before, is added from Cards, drags and hides as every card and Reset layout hides it again. | T InsightsCardLayoutTests and T InsightsBklitChartTests |
| REQ-012 | **Folders and Templates.** The same list and page for folders and for applied templates, with Unfiled and Unclassified as rows. They show Together and Tasks closed and no Talk time. The button reads Open folder or Open template and is absent for Unfiled and Unclassified. | T InsightsRankingTests |
| REQ-013 | **Names stay on this Mac.** No name of a person or folder reaches Save image, Copy image, Copy summary, a log or the saved card order. Ranking figures are read from the local store only. | T InsightsRankingTests and T InsightsBklitChartTests |
| REQ-014 | **Cards as today.** Every card of today draws, drags, hides, shows, undoes, redoes and resets as packet 137 built it. Every shown card draws a quiet grip at rest and Hide on hover or focus in its controls. The grip takes no press at rest and covers no figure or control at the right of a card heading. A quiet period, a first dictation, loading, error and empty states behave as today and the story and ranking stay hidden where there is no activity. | T InsightsCardLayoutTests and T InsightsTests |
| REQ-015 | **Fluid scale.** The new parts use rem tokens and ladder steps: faces `row` (22) in the card and `person card` (36) in the page head and meter rows at control height regular. The drawing goes before this requirement on the first screen: the story plot takes the lower named step `plotHeightStory` at 80 between its axis lines in place of `plotHeightNarrow`, the page starts 12 under the page bar, the four figures take the dense strip size at 85 high and the gaps between cards are 12 down the page and across a row. Daily activity takes the lowest height at which its plot and axis labels and foot line stand. The ranking hours chart takes `plotHeightStory` too. The list of the ranking page is a `sideColumn` page length that packet 144 can resize. At 100, 150 and 200 percent from the smallest window to 1920 nothing is cut. Under 760 the ranking page shows the list alone and a pick opens the details with Back. Column rules of the dashboard are in phase 019. | T InsightsLayoutTests and the pictures |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-016 | **Keyboard, VoiceOver and Reduce Motion.** Fold, the segments, Open, each row and each button have keys and names. Up and down move in the list. The chart is described by its points and a row reads rank, name and time. The dashboard cards keep their keys. With Reduce Motion nothing sweeps or grows. | T InsightsRankingTests |
| REQ-017 | **Speed.** The new figures are read off the main thread after the saved snapshot shows. The details of one row are read when it is chosen. Scroll and search are no slower. | T PerformanceBudgetTests |
| REQ-018 | **Pictures, documents and changelog.** Pictures of the page, the folded story, further down, the ranking page for each segment, no people, long names, many rows, loading and 150 percent. Documents and changelog are true. | the picture run and `python3 scripts/checks/convention_check.py app` prints `violations=0` |
| REQ-019 | Blocks the phase: the built page matches its approved drawings `insights-1`, `insights-2`, `insights-3` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 018` prints `RESULT: PASSED` |
| REQ-020 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: The story matches the hand count of two periods
- **SC-002**: A saved card order from today loads with every card and the new one
- **SC-003**: No export holds a name
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Risk | Meetings without participants make the ranking look wrong | High | The card says what it counts in its help and shows the empty line when no one is listed |
| Risk | Action item owners are free text and do not match a name | Medium | Count exact name matches only and say No tasks otherwise |
| Risk | Reading notes of many meetings makes the page slow | Medium | Read tasks for the chosen row only |
| Risk | Exports leak a name | High | Ranking data is kept outside the snapshot that exports read and is tested |
| Risk | The app rarely knows the voice of the owner, so the owner can rank first | Medium | The rule leaves them out only on a stored link and the limitation is written down |
| Dependency | Packet `144-resizable-panels` | Low | The list takes its fluid width until the divider exists |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
- **NFR-P01**: No figure is worked out on the main thread

### Security
- **NFR-S01**: Names are read and shown on this Mac only

### Reliability
- **NFR-R01**: A meeting without length, voice data or notes counts what it has and fails nothing
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- One meeting in the period: the chart has one point and the sentence states the time
- A period that starts in the middle of a week
- Two people with the same name are two rows when their person ids differ
- A person merged on the People page appears once
- A deleted meeting or folder leaves the figures
- A chosen person has no meeting after a range change: the first row is chosen
- The card is hidden: its figures are not read
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|-----------|-------|-------|
| Scope | 21/25 | Two pages, one new chart, new queries |
| Risk | 16/25 | Figures from several sources and privacy |
| Research | 9/20 | Meaning of talk time and tasks |
| **Total** | **46/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None. The planner settled each question and the decisions stand with their reasons in `implementation-summary.md`.
<!-- /ANCHOR:questions -->

---
