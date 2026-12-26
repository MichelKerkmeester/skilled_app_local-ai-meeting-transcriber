---
title: "Feature Specification: Phase 2: meetings-day-timeline"
description: "The Today band becomes a day timeline whose height the person pulls to two rows, one row or folded."
trigger_phrases:
  - "meetings day timeline"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Phase 2: meetings-day-timeline

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, operator note of round 5 |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 2 of 33 |
| **Predecessor** | 001-shared-page-parts |
| **Successor** | 003-meetings-timeline-view |
| **Handoff Criteria** | The strip has its three heights, keeps them after a restart and every Today function has a place |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 2** of the Build the approved page layouts specification.

**Scope Boundary**: The Today band of the Meetings page. The browser below it and its views stay as they are.

**Dependencies**:
- Phase `001-shared-page-parts`
- The round 6 drawing of Meetings, approved on 2026-12-26

**Deliverables**:
- Today drawn on an hour axis with a card per meeting
- A lower edge that snaps to two rows, one row or folded
- A stored row count
- Tests, pictures and documents
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator chose on 2026-12-25: "B and C 2 view options (toggle)". In round 2 he asked: "Where is the timeline tho". In round 5 he wrote: "Time line in first screenshot needs to be resizeable vertically so you van condense it to 1 card or 2 cards like you see currently in top screen".

The operator approved the round 6 drawing of Meetings on 2026-12-26 with the word "Approved".

### Problem Statement
The Today band shows the day as equal cards side by side with a thin line under them. A card does not stand at its time and the line has no hour labels. The band can be folded or open, with no height between. A person cannot trade band height for list rows.

### Purpose
The person sees today on a clock and pulls the strip to the height they want.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ git rev-parse --short HEAD
52b693e8a

$ git grep -n 'bySettingHour: \(8\|18\)' -- app/native/sources/native-app/meetings-today-overview.swift
app/native/sources/native-app/meetings-today-overview.swift:541:        let defaultStart = calendar.date(bySettingHour: 8, minute: 0, second: 0, of: day) ?? day
app/native/sources/native-app/meetings-today-overview.swift:542:        let defaultEnd = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: day) ?? day.addingTimeInterval(18 * 3_600)

$ git grep -n 'static var dayLineHeight\|static var dayTrackHeight\|static let compactHeightThreshold\|static let secondRowHeightThreshold' -- app/native/sources/native-app/meetings-today-overview.swift
app/native/sources/native-app/meetings-today-overview.swift:155:    static let compactHeightThreshold: CGFloat = 620
app/native/sources/native-app/meetings-today-overview.swift:162:    static let secondRowHeightThreshold: CGFloat = 860
app/native/sources/native-app/meetings-today-overview.swift:1842:    static var dayLineHeight: CGFloat { rem(10) }
app/native/sources/native-app/meetings-today-overview.swift:1843:    static var dayTrackHeight: CGFloat { rem(4) }

$ git grep -n 'var meetingsTodayFolded\|meetingsTodayRows' -- app/native/sources/native-app/models.swift
app/native/sources/native-app/models.swift:2318:    var meetingsTodayFolded: Bool = false

$ git grep -c '@Test' -- app/native/tests/transcriber-tests/today-band-tests.swift
app/native/tests/transcriber-tests/today-band-tests.swift:62
```

The day line runs from 8 to 18 and widens to fit. It is 10 points high with a 4 point track. The band is compact under a page height of 620 and allows two card rows from 860. Only the fold is stored, and no row count exists. The band has 62 tests.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Today on an hour axis: hour labels, hour lines, a coral now line and one card per meeting at its start.
- A bar on each card for its true length.
- A resize edge under the strip with the stops two rows, one row and folded. It uses the part of packet `144-resizable-panels` if that has landed. Otherwise this phase builds it so that packet 144 can take it over.
- The stored row count and the keyboard and VoiceOver way to change it.
- A place for every function of the present band.

### Out of Scope
- The browser views under the strip.
- The Timeline view, which is phase 003.
- Removing the band. Packet `145-layout-proposals` rules out removing or shrinking it with its day line. The person shrinking it by hand is what the round 5 note asks for. The approved drawing ends the thin day line and puts the hour axis in its place.
- The Desk and Cards views and the one page bar, which are phase 030.
- Calendar events beyond what the app holds today.

### How the drawing reads

| State | What it shows |
|---|---|
| Two rows | Header with Today, the date and the counts. At the right the line "Select a meeting to see it below" and the fold caret. Hour axis. Two lanes of cards. Join on the next card. Grip under the strip |
| One row | Same header. At the right "Next", the title, "in 25 min" and Join. One lane. A card ends before the next start, so a tight title ends in an ellipsis. The start never moves |
| Being pulled | A line across the lower edge, the up and down pointer and a small label that names the stop it will snap to |
| Folded | The drawn header, as in one row: Today, the date and the counts, then Next, its title, its start and wait ("14:00, in 25 min"), Join and the caret, with capture mode and model glyph menus directly before Join. No axis and no cards |

### Where each function of the present band lives

| Function today | Place in the new layout |
|---|---|
| Title, date, counts, the next event of a later day, "No more meetings today", "Nothing today yet" | Header. The counts read "N to come" in every state, for the header, the tooltip and VoiceOver. The Command-T hint leaves before the date shortens |
| Command-T and its hint | Key unchanged. The hint stays in the header at the right |
| Fold caret and "Hide today's meetings" in Command-K | Unchanged. Unfolding returns to the stored row count |
| Calendar access notice with its button and close | Row under the header, unchanged, in all heights |
| Stop on the live card with its warning | Button on the live card. In one row it stands in the header |
| Join, Join only and Add to meetings | Button on the next card. In one row and folded in the header. The strip carries the short word beside its glyph, with the full action in the tooltip, to VoiceOver and in the menus. Every card keeps it in its menu and on Return |
| Capture mode switch on upcoming and live cards | Card menu, Command-L, the Actions panel and the folded header glyph menu, with its present menu and its mode in words in the tooltip and to VoiceOver. The card is too low for the switch |
| Meeting model control | Folded header glyph menu, with its present menu and both model names in words in the tooltip and to VoiceOver. Unchanged in the card menu |
| Recording, Paused, Interrupted, Processing and Failed | Second line of the card in the same colours, with the live clock |
| Finished disclosure, its rows and "earlier in the list below" | Finished meetings stand on the strip as cards and the disclosure stays in the header |
| Click, double click, Return, arrows, card menu, VoiceOver actions | Unchanged on the new cards, in start order |
| Arrows and fade for a long card row | Shown while the day is wider than the strip |
| Band in a folder and Unfiled, hidden in a search and a person filter | Unchanged |
| Whole page scrolls when the list would get too little room | Unchanged |

### What changes for the person
- A card stands at its start time and no longer beside the card before it.
- The thin day line and its marks are replaced by an hour axis, a now line and a length bar on each card.
- A recorded card reads start and length. An upcoming card reads start and length in place of start and end.
- The key caps for Return and Command-period leave the card buttons. The keys work and the tooltips name them.
- The capture mode switch leaves the card face.
- In one row a long title is cut and Join moves to the header.
- The number of card rows follows the person and no longer the page height. A low page still draws one row.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/meetings-today-timeline-layout.swift` | Create | Pure rules: hour window, lanes, card width, stops |
| `app/native/sources/native-app/meetings-today-overview.swift` | Modify | The band draws the strip |
| `app/native/sources/native-app/design-system/molecules/pane-divider.swift` | Create | Horizontal resize edge, unless packet 144 made the part |
| `app/native/sources/native-app/meetings-view.swift` | Modify | Row count, menu actions, keyboard |
| `app/native/sources/native-app/meetings-list-layout.swift` | Modify | Selection order by start time |
| `app/native/sources/native-app/meetings-today-line.swift` | Modify | Header group for the one row state shares its parts |
| `app/native/sources/native-app/models.swift` | Modify | Stored row count |
| `app/native/tests/transcriber-tests/today-band-tests.swift` | Modify | New cards and states |
| `app/native/tests/transcriber-tests/meetings-list-layout-tests.swift` | Modify | Order and lanes |
| `app/native/tests/transcriber-tests/today-state-shots.swift` | Modify | Pictures |
| `app/feature-catalog/meetings-library/today-overview.md` | Modify | Behaviour as built |
| `app/manual-testing-playbook/meetings-library/today-overview.md` | Modify | Steps as built |
| `app/changelog/` | Modify | The pending entry |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/meetings-today-overview.swift
app/native/sources/native-app/meetings-today-line.swift
app/native/sources/native-app/today-finished-group.swift
app/native/sources/native-app/today-card-action.swift
app/native/sources/native-app/meetings-view.swift
app/native/sources/native-app/meetings-list-layout.swift
app/native/sources/native-app/models.swift
app/native/tests/transcriber-tests/today-band-tests.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | Each meeting of today is one card whose leading edge stands at its start on the hour axis. A bar along its foot has the true length, also when the words are wider. The hours follow the present rule, 8 to 18 widened to whole hours. A coral line marks now with its time on the axis. | Layout tests in `F TodayTimelineLayoutTests` and `F TodayBandPageTests` print `issues 0`, picture |
| REQ-002 | A card reads title, then start and length. The next event reads "in 25 min" in the info tone. Recorded cards are grey with a grey bar, upcoming ones tinted with an info bar, the live one coral. The chosen card is a raised plate with a strong edge. A card is `TranscriberRowHeight.twoLine` 44 high, at least `cardMinimumWidth` 136 and at most `stripCardMinimumWidth` 176 wide unless it holds Join, with one line for the title and an ellipsis. | `F TodayBandCalendarTests`, `F TodayBandPageTests` and `F TodayInterruptedCardTests` prints `issues 0`, pictures of each state |
| REQ-003 | Two rows: two lanes 4 apart, 92 high in all. A card takes the first lane that is free at its start. Where both are taken a "+N" control at that time opens a menu that lists the hidden meetings, each with the actions of its card. | Lane tests in `F TodayTimelineLayoutTests` and `F TodayBandPageTests` print `issues 0` |
| REQ-004 | One row: one lane, 44 high. A card ends 4 before the next start and gives up the end of its title. A start never moves. A card with too little room for any title joins a "+N" control. Join or Stop stands in the header. | `F TodayBandCalendarTests`, `F TodayBandPageTests` and `F TodayInterruptedCardTests` prints `issues 0`, picture |
| REQ-005 | The lower edge drags between two rows, one row and folded and snaps on release. While held it shows a line, the up and down pointer and the name of the stop. The strip already draws the row count of that stop. A double click returns to two rows. | Divider tests print `issues 0`, tried by the operator |
| REQ-006 | The row count and the fold are kept after a restart. `meetings_today_folded` stays. A new `meetings_today_rows` holds 1 or 2 and reads 2 when missing or invalid. It is written on release only. A low page draws one row and keeps the stored value. | Config tests with a store of their own print `issues 0` |
| REQ-007 | Every function in the table "Where each function of the present band lives" works. | `F TodayBandCalendarTests`, `F TodayBandPageTests` and `F TodayInterruptedCardTests`, `F TranscriberListSelectionTests` and `F MeetingsShortPageTests` print `issues 0` |
| REQ-008 | Fluid scale: the strip follows the window width through rem tokens, the size ladder and `TranscriberFluidLength`, and holds from the smallest window to 1920 points at 100, 150 and 200 percent. An hour has a named least width. When the day is wider than the strip, the axis and cards scroll sideways together, now stays in view on open and the arrows show. In a narrow header the sentence leaves first, then the Command-T hint leaves before the date shortens, and then the counts leave. Under 760 the next meeting and its button take a second header line. | Width tests in `F TodayBandCalendarTests`, `F TodayBandPageTests` and `F TodayInterruptedCardTests` print `issues 0`, pictures with `@scale90` and at 150 and 200 percent |
| REQ-009 | No search and no scroll is slower than before, and a drag step redraws only the band and lays out the list. | `PerformanceBudgetTests` prints `issues 0`, with the numbers before and after |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-010 | Keyboard: the arrows walk the cards by start time and then enter the list. The focused edge takes Up for fewer rows and Down for more. VoiceOver reads the edge as adjustable with "2 rows", "1 row" or "Folded". Cards read title, time, state and capture mode in start order. The Actions panel offers the row counts. | Accessibility tests in `F TodayBandCalendarTests`, `F TodayBandPageTests` and `F TodayInterruptedCardTests` print `issues 0` |
| REQ-011 | With Reduce Motion the strip snaps and scrolls without animation. Without it the snap uses `TranscriberMotion.feedback`. | Motion test prints `issues 0` |
| REQ-012 | An empty day shows the header alone as today, with no axis and no grip. Many meetings stay reachable through lanes, "+N" and sideways scroll. A long title ends in an ellipsis and reads in full on hover and to VoiceOver. | Pictures and `F TodayBandCalendarTests`, `F TodayBandPageTests` and `F TodayInterruptedCardTests` |
| REQ-013 | The picture run shows two rows, one row, being pulled, folded, Cards or Icons under the strip, a live meeting, an empty day and a narrow window. | `ScreenshotReferenceRenderTests` with `TRANSCRIBER_SCREENSHOT_RENDER=1` prints `issues 0` |
| REQ-014 | Feature catalog, playbook, design system and changelog describe the strip. | All checkers of `scripts/checks/` print `violations=0` |
| REQ-015 | Blocks the phase: the built page matches its approved drawings `meetings-1`, `meetings-2`, `meetings-3`, `meetings-5` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 002` prints `RESULT: PASSED` |
| REQ-016 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: The strip has three heights that survive a restart.
- **SC-002**: No function of the present band is missing.
- **SC-003**: The operator pulls the edge in an installed build and finds it right.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | A card 44 high loses a control people use | High | The function table is the test list, and the capture mode question is asked before the build |
| Risk | The 62 band tests pin the present cards and hide a loss when rewritten | High | Each test is mapped to a function before it is changed |
| Risk | Meetings close together cannot be told apart in one row | Medium | "+N" and the hover title |
| Risk | Dragging lays out the whole list and feels slow | Medium | Only the stop changes the layout, so a drag lays out at most twice |
| Dependency | Go-ahead of the operator to build | High | The drawing is approved. Building starts only on his word |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: The strip rules run once per overview and width, not per frame.

### Security

- **NFR-S01**: Only the row count is stored. Meeting titles stay on this Mac.

### Reliability

- **NFR-R01**: A broken stored count reads as two rows.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- No meeting today, one meeting and nine meetings.
- A recording that started before midnight begins at the left edge of the day.
- A meeting before 8 or after 18 widens the hours.
- A note with no recorded second has a card and no bar.
- An interrupted recording keeps its saved length and a dimmed Stop.
- The zoom changes or the window narrows while the edge is held.
- Three or more meetings at one time.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 18/25 | The band view, its rules and about ten files |
| Risk | 18/25 | Many functions move and many tests change |
| Research | 8/20 | Least hour width and overflow need pictures |
| **Total** | **44/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None. The planner settled capture mode, the Finished disclosure and "+N", see `implementation-summary.md`. The approved drawing goes before the planner words: the counts read "N to come" and the folded state is the drawn header. Desk, Cards and the one bar are phase 030.
<!-- /ANCHOR:questions -->

