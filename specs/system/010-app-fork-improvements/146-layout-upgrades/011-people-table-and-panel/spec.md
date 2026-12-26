---
title: "Feature Specification: Show people in one table with a card, a timeline and their voice"
description: "The People page becomes a table with contact over 30 days and a panel with Card, Timeline and Voice for one person."
trigger_phrases:
  - "people table and panel"
  - "people contact bars"
  - "person card timeline voice"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Show people in one table with a card, a timeline and their voice

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, operator pick of 2026-12-26 |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 11 of 33 |
| **Predecessor** | 010-search-panel |
| **Successor** | 012-people-personal-details |
| **Handoff Criteria** | Every row of `acceptance-criteria.md` is closed and strict validation passes |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 11** of the Build the approved page layouts specification.

**Scope Boundary**: The People page as it shows and moves through the people it lists. No new stored data.

**Dependencies**:
- `001-shared-page-parts` for the page bar, panel frame and tabs
- Stored meetings, speaker names, voice prints and meeting notes

**Deliverables**:
- The table with contact bars
- The person panel with Card, Timeline and Voice
- Tests, pictures and documents
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

In round 1 the operator wrote on People: "Conbine a and b with current existing in new proposal".

In round 2 the People drawing was chosen without a note. In round 4 the common note was: "Improve design make more consistent and balanced, details etc Check sk code frontend and apply good design principles".

The round 5 drawing named the two losses below and was answered with a new wish that phase `012-people-personal-details` holds. The drawings of round 5 are the model of this phase. The round 6 drawing shows the same table with the added Details tab and was answered "Approved" on 2026-12-26.

### Problem Statement
The People page is a table with fold-out meetings and no place that shows one person. A reader cannot see how much contact there was lately, what is still open with someone or what was said about them across meetings without opening meeting after meeting.

### Purpose
A person scans the table, opens one row and sees who this is, how often you met, what is open and what their voice sounds like.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ git grep -n 'case name, email, source, meetings, lastMet, voice\|static let standard = PeopleSort' 52b693e8a -- app/native/sources/native-app/people-table-layout.swift
52b693e8a:app/native/sources/native-app/people-table-layout.swift:16:    case name, email, source, meetings, lastMet, voice
52b693e8a:app/native/sources/native-app/people-table-layout.swift:41:    static let standard = PeopleSort(key: .name, ascending: true)

$ git grep -n 'case .person: return .edit' 52b693e8a -- app/native/sources/native-app/people-table-layout.swift
52b693e8a:app/native/sources/native-app/people-table-layout.swift:714:            case .person: return .edit

$ git grep -n 'section.id == "unnamed" ? "Needs a name" : "Voices"' 52b693e8a -- app/native/sources/native-app/people-table-layout.swift
52b693e8a:app/native/sources/native-app/people-table-layout.swift:449:        section.id == "unnamed" ? "Needs a name" : "Voices"

$ git grep -n 'func peopleWithVoices\|func meetingCountsByPerson\|func personMeetings' 52b693e8a -- app/native/sources/transcriber-core/speaker-identity-store.swift
52b693e8a:app/native/sources/transcriber-core/speaker-identity-store.swift:1178:    public func peopleWithVoices() throws -> [(
52b693e8a:app/native/sources/transcriber-core/speaker-identity-store.swift:1240:    public func meetingCountsByPerson() throws -> [String: Int] {
52b693e8a:app/native/sources/transcriber-core/speaker-identity-store.swift:1279:    public func personMeetings(personID: String, limit: Int = 50) throws -> [(

$ git grep -c 'ContextRailModel\|TranscriberUnderlineTabs' 52b693e8a -- app/native/sources/native-app/people-view.swift || echo 'no match'
no match
```

The table sorts by name from A by default, Return on a person edits the name and the named group is called Voices. The store already reads meeting counts and the meetings of one person. The page has no tabs and no person panel.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- A table with Name, Email, Source, Contact over 30 days, Meetings, Last met and Voice
- Search over names and emails and the scope control Everyone, Named voices and Unnamed voices
- The groups Needs a name and People, each with its count
- A panel for one person with the tabs Card, Timeline and Voice
- The action bar of the drawing with Open card, Ask and Actions

### What changes for the person
- The separate sort button goes. A click on a column heading sorts. The operator approved this.
- The small voice wave pictures go. Play and the sample count stay. The operator approved this.
- The named group is called People instead of Voices.
- A new table starts sorted by Last met with the newest first. A sort a person chose before stays.
- Return on a person opens the card. Command-R and the Edit button rename.
- A click anywhere on a row opens the card, the name and the email included. A double click on the name renames it and a double click on the email edits it.
- The fold triangle goes, with its arrow keys. The meetings move to the panel. Card shows the newest three and Timeline shows all.
- While the panel is open the table hides Email and Voice. Both show in the panel.

### What stays and where it lives
- Rename, Edit email, Play sample, Play a chosen sample, Open a meeting, Merge with, Delete a sample and Forget voice stay in the Actions panel and in the right click menu.
- Forget all voices, Review older meetings and Voice settings and calibration stay in the Actions panel.
- The lock beside a name from Contacts, the line on where to change it, the empty page states, the note on the 20 newest unnamed voices and the failed load state stay as they are.
- The hint to play a sample stays on the Needs a name line when it fits.
- Source keeps the words Contacts, Calendar, Manual and Local. The word Meeting in the drawing is sample text.

### Out of Scope
- Typed details, the Details tab, the job title under a name and the note about a person. Phase `012-people-personal-details` owns them.
- Dragging the panel to another width. Packet `144-resizable-panels` owns it.
- Who is listed. The page keeps listing people with a confirmed voice and the person another page linked to.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/people-view.swift` | Modify | Page layout, panel, action bar, row click and keys |
| `app/native/sources/native-app/people-table.swift` | Modify | Contact bar cell, voice cell without waves, two line name cell |
| `app/native/sources/native-app/people-table-layout.swift` | Modify | Contact column, default sort, group title, columns while the panel is open |
| `app/native/sources/native-app/people-view-model.swift` | Modify | Contact counts, person panel data |
| `app/native/sources/native-app/person-card-view.swift` | Create | Panel with Card, Timeline and Voice |
| `app/native/sources/transcriber-core/speaker-identity-store.swift` | Modify | Meetings per person in the last 30 days and speaking seconds per person |
| `app/native/sources/native-app/controller.swift` | Modify | Open chat limited to the meetings of one person |
| `app/native/tests/transcriber-tests` | Modify | People suites, a panel suite and pictures |
| `app/feature-catalog/meetings-library/people-page.md` | Modify | Page as built |
| `app/manual-testing-playbook` | Modify | People scenario |
| `app/changelog` | Modify | Entry of the version that ships it |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/people-view.swift
app/native/sources/native-app/people-table.swift
app/native/sources/native-app/people-table-layout.swift
app/native/sources/native-app/people-view-model.swift
app/native/sources/native-app/controller.swift
app/native/sources/transcriber-core/speaker-identity-store.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | The table shows the columns Name, Email, Source, Contact · 30 days, Meetings, Last met and Voice in this order. Needs a name stands above People and each heading has its count. A new install sorts by Last met, newest first. A click on a heading sorts by it and a second click turns the order. | People table suite prints `issues 0` |
| REQ-002 | The contact cell shows a bar of the meetings of the last 30 days that included the person over all meetings of the last 30 days. Hover and keyboard focus show the words `n of N meetings in the last 30 days`. The line under the table says what the bar means with the same N. With no meeting in 30 days there is no bar and the line says `No meetings in the last 30 days.` Deleted meetings never count. | A store test with meetings on both sides of the 30 day border prints `issues 0` |
| REQ-003 | A click anywhere on a person row or Return opens a panel that stays beside the table. A double click on the name renames it, or says where to change a name from Contacts. A double click on the email edits it. Command-R and Edit rename. Rows have no fold triangle. Its head has the face, the name, the count of meetings and a close button. The tabs are Card, Timeline and Voice and Card is chosen on open. Close, Escape and a second Return on the same row close it. Choosing another row keeps the chosen tab. | Panel tests print `issues 0` |
| REQ-004 | Card shows the email with `From` and its source, the figure Talk time and the figure Together, 30 days, then Open with and the first name with its count, then Recent meetings with the newest three and an Edit button. Talk time is the share of the measured speaking seconds in the meetings of the last 30 days. It shows a dash when no voice was measured. Open with lists the unticked tasks of meeting notes whose owner is this person, with their due date. A tick marks the task done in those notes, the same write as on the meeting page. A recent meeting opens its meeting. | Panel data tests with invented meetings print `issues 0` |
| REQ-005 | Timeline lists every meeting of the person, newest first, with date and time, title and one line. The line is the count of their open tasks there, else the first decision of that meeting, else nothing. No model writes it. A click opens the meeting. The list is lazy and reads in pages of 20. | Panel data tests print `issues 0` |
| REQ-006 | Voice lists every stored sample with meeting title, date and length, a play button and a delete button, then Forget voice. Delete and Forget keep their present confirmations. A person with no sample reads `No voice yet`. | People view model tests and panel tests print `issues 0` |
| REQ-007 | Every action of the People page today still exists in the place this spec names. | An action list test compares the action ids before and after and prints `issues 0` |
| REQ-008 | The page follows the window width. Every page length is a theme token, a step of the size ladder or a `TranscriberFluidLength`. Person row uses `TranscriberRowHeight.twoLine` (44). Faces in rows use `TranscriberAvatarSize.face` (24) for the 28 of the drawing and the panel head uses `TranscriberAvatarSize.card` (36). Controls of the search line use `TranscriberControlSize.regular` (28). The panel width is `TranscriberFluidLength.sidePanel` (284 to 344) for the 300 of the drawing. Page inset is `pageGutter`. Gaps are `spacing8`, `spacing12`, `spacing16` and `spacing24`. The two figures sit in cards with `spacing12` inset and `cornerLarge`. It holds from the smallest window to 1920 points at 100, 150 and 200 percent. | Layout tests sweep the widths and zoom steps and print `issues 0`, `scripts/checks/convention_check.py app` prints `violations=0` |
| REQ-009 | When the window narrows the table columns leave in the present order, Source first, then Email, then Last met, then Meetings. Contact leaves before Source. Name and Voice stay. When less than the 400 point least width of a list is left beside the panel, the panel covers the page and close brings the table back. | Layout tests print `issues 0` |
| REQ-010 | Search, sort, scroll and a row change are no slower than before and a resize step measures no new cell. | `PerformanceBudgetTests` prints `issues 0` with numbers before and after and the width memory test keeps `measurementsMade` |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-011 | The keyboard works alone: arrows move rows, Return opens the card, Command-R renames, Tab walks from name to email while one is edited, Space plays, Command-J asks, Command-K opens Actions, Escape closes the panel before it clears the search. Tab reaches the tabs, the task ticks and the sample buttons. | Key outcome tests print `issues 0` |
| REQ-012 | VoiceOver reads each row as name, email, source, contact words, meetings, last met and samples. The tabs say which is chosen, the panel is a named group and the bars are never read as decoration alone. | Accessibility tests print `issues 0` |
| REQ-013 | The panel does not slide or fade when Reduce Motion is on. | A render test with Reduce Motion prints `issues 0` |
| REQ-014 | Ask about the person opens the chat limited to the meetings of that person, with no other data added to the request. | Chat scope test prints `issues 0` |
| REQ-015 | The picture run holds the full table, the open Card, Timeline and Voice, an empty person, long names, 60 meetings and a narrow window. | `screenshot-reference-render-tests.swift` writes the pictures and prints `issues 0` |
| REQ-016 | Catalog, playbook and changelog describe the page as built and no user library is read by a test. | All checkers print `violations=0` |
| REQ-017 | Blocks the phase: the built page matches its approved drawings `people-1`, `people-2`, `people-5` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 011` prints `RESULT: PASSED` |
| REQ-018 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: A person can answer how often, when and about what you met someone without leaving the page.
- **SC-002**: No action of the old page is missing.
- **SC-003**: The operator opens a card in the next installed version and finds it like the drawing.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | Talk time and open tasks read many transcripts and notes | Medium | Read them off the main thread for the chosen person alone and cache until the store changes |
| Risk | A double click on a name also counts as a click | Medium | The first click opens the card and the second starts the rename, tried by the operator |
| Dependency | Phase `001-shared-page-parts` | High | It comes first and gives the page bar and the panel frame |
| Dependency | Packet `144-resizable-panels` | Low | The panel takes a chosen width once that packet lands |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: Contact counts for every person are read in one query. Panel data is read for one person at a time off the main thread.

### Security

- **NFR-S01**: Nothing new leaves this Mac. Voice prints stay inside the read task as today.

### Reliability

- **NFR-R01**: A failed read keeps what is shown and offers the read again.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- No people: the present empty states stay.
- No search hit: the present nothing found state with its button stays.
- A very long name or email: the name ends in an ellipsis with the whole name in the tooltip and a cut address is not drawn in a cell.
- A person with 500 meetings: Timeline reads in pages.
- A person with no meeting in 30 days: the bar is empty and the figure reads 0.
- Two people with one name: the panel follows the id and never the name.
- Forget voice on the open person: the person leaves the list and the panel closes.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 19/25 | Table, panel, three tabs and three reads |
| Risk | 14/25 | Keys and clicks of a table that edits in place |
| Research | 8/20 | Talk time and task reads are new for one person |
| **Total** | **41/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

None.

### Decided by the planner
- A click on a row opens the card, Command-R and Edit rename and a double click on the name renames. Reason: one click then does one thing and renaming stays two ways away.
- A double click on the email edits it. Reason: the email follows the rule of the name, and Edit email stays in Actions.
- The fold triangle goes and its meetings live in the panel as drawn. Reason: the panel shows the same meetings and more.
- The Voice tab is the sample list with play, delete and Forget voice. Reason: it holds every voice action of today.
- The Timeline line is the count of open tasks, else the first decision. Reason: both are already in the notes and no model is asked.
- Edit starts a rename until phase 012 opens its Details editing. Reason: the name is the one thing to edit before then.
<!-- /ANCHOR:questions -->

---

