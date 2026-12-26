---
title: "Feature Specification: Phase 10: Search panel"
description: "The global search panel keeps every function, gets two line rows with their own columns and a state before typing with last searches and last opened meetings."
trigger_phrases:
  - "search panel"
  - "phase 10 search panel"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Phase 10: Search panel

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, approved drawing of the operator |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 10 of 33 |
| **Predecessor** | 009-folders-drag-target |
| **Successor** | 011-people-table-and-panel |
| **Handoff Criteria** | Every function of the panel works and the recent lists can be cleared |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 10** of the Build the approved page layouts specification.

**Scope Boundary**: The global search panel that floats over the window. The search itself, its index and the in page search fields do not change.

**Dependencies**:
- Phase `001-shared-page-parts` is built

**Deliverables**:
- Result rows with the title above the text and columns for match count and date
- A state before typing with last searches and last opened meetings
- A way to clear both lists
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

Round 1 noted "Combine a with c" for search. Round 2 approved the present page as it stays ("no note, the page stays as it is"). Round 4 noted "Improve design make more consistent and balanced, details etc Check sk code frontend and apply good design principles". Round 5 approved Search without a note on 2026-12-26.

### Problem Statement
A result is one line that holds the title, the excerpt, the app, the count and the date, so text starts at different places. Before a person types, the panel offers only kind buttons. It remembers neither the last searches nor the last opened meetings.

### Purpose
A person reads results in one column of titles with counts and dates in their own columns, and finds the last searches and meetings without typing.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root at `52b693e8a`.

```text
$ grep -rniE 'recentSearch|lastSearch|lastOpened|recentlyOpened' app/native/sources | wc -l | tr -d ' '
0

$ grep -n 'static let width: CGFloat\|static let maximumHeight\|static let searchLineHeight\|static let topInset\|static let cornerRadius' app/native/sources/native-app/global-search-layout.swift
476:    static let topInset: CGFloat = 70
478:    static let cornerRadius: CGFloat = 14
493:    static let width: CGFloat = 620
494:    static let maximumHeight: CGFloat = 580
495:    static let searchLineHeight: CGFloat = 48

$ grep -n 'static let rowHeight' app/native/sources/native-app/design-system/molecules/list-row.swift
24:    static let rowHeight = TranscriberRowHeight.list.height

$ grep -n 'private var startChoices\|private var showsStartChoices' app/native/sources/native-app/global-search-panel.swift
826:    private var showsStartChoices: Bool {
867:    private var startChoices: some View {
```

Nothing stores a recent search or an opened meeting. The panel is 620 points wide, at most 580 high and lists rows of 36 points. Before typing it draws the start choices.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Draw each result as two lines: title over excerpt, then the match count column and the date column
- Show Last searches and Last opened before typing, stored on this Mac
- Let a person remove one entry and clear each list
- Draw the foot as count or Type to search with Open, Actions and Close
- Set the panel to the width and row height of the drawing

### What changes for the person
- Every result is two lines high, so fewer rows are visible before scrolling.
- The kind buttons before typing move under the recent lists.
- The word Search with its magnifier leaves the foot. The count or Type to search stands there and Searching still shimmers in that place.
- The app name of a result moves from a column to its second line.
- The panel keeps a list of your last searches and opened meetings on this Mac.

### Where every present feature lives

| Feature today | Place in the new layout |
|---|---|
| Scope menu with All, every kind and People | Same trigger in the search line |
| Sort by date or by matches | Scope menu as today |
| Date range and app filter | Actions and the filter row as today |
| People list, then the meetings of one person with Back to people | Unchanged, rows two lines high |
| Text preview of a dictation or command with Copy text and Back to results | Unchanged |
| Show more meetings | Unchanged, under the rows |
| Kind headings with their counts and the plus of a cut list | Unchanged |
| Right click menu of a row and Actions | Unchanged, with Remove from recent on recent rows |
| No match, error, unavailable sources and retry states | Unchanged |
| Arrows, Return, Escape to empty then close, Tab inside the panel | Unchanged, arrows also walk the recent rows |
| Highlight of the typed words and match counts | Unchanged, the count keeps its own column |
| Fade in, Reduce Motion, click outside to close, focus return | Unchanged |

### Out of Scope
- A change to the search index or ranking
- Recent entries of pages other than this panel
- Syncing the recent lists between Macs
- Searching inside the recent lists

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/global-search-layout.swift` | Modify | Row model with second line and columns, panel sizes, the recent rows and foot words |
| `app/native/sources/native-app/global-search-panel.swift` | Modify | Draw rows, the recent state and the clear actions |
| `app/native/sources/native-app/global-search-recents.swift` | Create | The stored lists with add, remove, clear and limits |
| `app/native/sources/native-app/controller.swift` | Modify | Record an opened meeting and clear the lists with the history |
| `app/native/tests/transcriber-tests/global-search-recents-tests.swift` | Create | The store rules with a settings home of its own |
| `app/native/tests/transcriber-tests/global-search-layout-tests.swift` | Modify | Rows, sizes and keys |
| `app/native/tests/transcriber-tests/global-search-presentation-tests.swift` | Modify | The state before typing |
| `app/native/tests/transcriber-tests/chat-search-state-shots.swift` | Modify | Pictures of the states |
| `scripts/gate-config.sh` | Modify | The new suite |
| `app/scripts/run_ci_test_shard.sh` | Modify | The new suite |
| `app/design-system/README.md` | Modify | The panel |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/global-search-panel.swift
app/native/sources/native-app/global-search-layout.swift
app/native/sources/native-app/controller.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables. A new requirement takes the highest REQ id plus one. The criteria that decide closing stand in `acceptance-criteria.md`.

### What the Drawing Shows

Typed state:

- The panel floats over the dimmed window with a search line that holds a magnifier, the words, a clear button and the chip All kinds, By date.
- Group headings Meetings and Dictations.
- Each row has the kind glyph, the title with matched words marked, the excerpt on a second line, a column "1 match" or "2 matches" and a column for the date.
- The first row is chosen. The foot shows "7 results" at the left and Open with Return, Actions with Command K and Close with esc at the right.

Empty field:

- The placeholder reads Search meetings and dictations.
- Last searches: a clock glyph, the words and the day. The drawing shows three.
- Last opened: meetings with title over folder and length and the day. The drawing shows four.
- The first row is chosen. The kind buttons of today stand under the lists. The foot shows "Type to search".

### P0 - Blockers (MUST complete)

| ID | Requirement | Check |
|---|---|---|
| REQ-001 | Every function of the present panel works as the table in Scope says. | The global search suites print `issues 0` |
| REQ-002 | A result row is `TranscriberRowHeight.twoLine` high: glyph, title, excerpt under it, a fixed match count column and a fixed date column, so all titles and excerpts start at one edge. A title or excerpt too long ends in dots. A row with no excerpt keeps its height and shows the app name on the second line when there is one. | `GlobalSearchRowTests` prints `issues 0` and pictures |
| REQ-003 | With an empty field the panel lists Last searches (up to three, newest first) and Last opened meetings (up to four, newest first) with the folder, length and day. The first row is chosen. Return on a search runs it and Return on a meeting opens it. The present kind buttons with their sentence stand under the lists, also when both are empty. Lists and buttons scroll together when they do not fit. | `GlobalSearchPresentationTests` and `GlobalSearchRecentsTests` print `issues 0` |
| REQ-004 | The lists are stored in the settings of the app on this Mac under `globalSearch.recents.v1`. A search entry holds its words and time. An opened entry holds a meeting id and time and no title. They are sent nowhere and written to no log. | `GlobalSearchRecentsTests` prints `issues 0` and a source test finds no other writer |
| REQ-005 | Clearing: Clearing one entry is a row action, Remove from recent. Clear last searches and Clear last opened are commands in Actions. Clear dictation history and clear meeting history empty both lists. A deleted meeting leaves Last opened. In privacy mode nothing new is recorded and the lists are not shown. | `GlobalSearchRecentsTests` prints `issues 0` |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Check |
|---|---|---|
| REQ-006 | A search is recorded when a result is opened from the panel with typed words. A meeting is recorded when its page opens from anywhere in the app. The same entry moves to the top and is not listed twice. | `GlobalSearchRecentsTests` prints `issues 0` |
| REQ-007 | The foot shows the result count, "Type to search" or "Searching…" at the left and Open, Actions and Close with their keys at the right. The kind headings keep their counts. | `GlobalSearchRowTests` prints `issues 0` and pictures |
| REQ-008 | Keyboard and VoiceOver reach every row, the clear actions and the scope menu. A row is read as title, excerpt, match count and date, a recent search as its words and day. | `GlobalSearchActionTests` prints `issues 0`, tried with VoiceOver |
| REQ-009 | Fluid scale: the panel follows the window width with rem tokens and ladder steps and takes `TranscriberFluidLength` for its gutter. From 520 by 600 to 1920 points at 100, 150 and 200 percent it stays inside the window. In a narrow window the match count column folds first, then the date moves to the second line, then the foot keeps the keys alone. | `GlobalSearchLayoutTests` sweeps the widths and prints `issues 0`, pictures at three zoom steps |
| REQ-010 | The fade follows Reduce Motion as today. Choosing a row and switching to the recent state move nothing. | `GlobalSearchLayoutTests` prints `issues 0` |
| REQ-011 | A typed letter costs no more than today and opening the panel reads no note text. Recent titles are read by id in one query off the main thread. | `PerformanceBudgetTests` prints `issues 0` with the letter in global search before and after |
| REQ-012 | Pictures, the design system page, the catalog, the playbook and the changelog are true. | The picture run writes the new names and the checkers print `violations=0` |
| REQ-013 | Blocks the phase: the built page matches its approved drawings `search-1`, `search-2` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 010` prints `RESULT: PASSED` |
| REQ-014 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: The two states of the drawing are in the picture run.
- **SC-002**: Every present panel function passes its suite.
- **SC-003**: A person can clear the lists and they stay clear after a restart.
- **SC-004**: The letter cost of global search stands before and after in the summary.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | Search words are sensitive | High | Local only, never logged, cleared with the history and off in privacy mode |
| Risk | Two line rows change the whole list arithmetic of the panel | Medium | Row edges and list fit use the new height and their tests move with it |
| Risk | A recent meeting that is gone | Low | Missing ids are dropped on read |
| Dependency | Phase `001-shared-page-parts` | Medium | Use its row and column parts where they fit |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: Showing the recent lists needs one read of up to four titles.

### Security

- **NFR-S01**: The stored value holds words and ids and no note or transcript text. It is local.

### Reliability

- **NFR-R01**: A stored value that is missing or broken gives empty lists.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- First use: both lists empty and the start choices show.
- Only searches or only opened meetings exist: one group shows.
- A search of 500 characters is stored cut to 200 and shown with dots.
- A meeting renamed after opening shows its new title.
- A folder moved or a meeting unfiled shows the present folder or Unfiled.
- A dictation result is never listed under Last opened.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 14/25 | Rows, sizes, a small store |
| Risk | 11/25 | Privacy and layout arithmetic |
| Research | 6/20 | When to record |
| **Total** | **31/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

None. No question of this phase is open.

### Decisions of the Planner

- A search is recorded when a result is opened, so half typed words are never kept.
- Three searches and four meetings are kept, the numbers of the drawing.
- Clear is a row action and a command in Actions, because the drawing shows no button.
- The kind buttons stay under the lists, so no present function leaves the panel.
- Headings keep their counts, because a count is information the panel gives today.
<!-- /ANCHOR:questions -->

---
