---
title: "Feature Specification: Phase 39: People and Dictionary panels"
description: "Both side panels pull to a remembered width and close by cross and Esc. Head actions, full-width rows, own fields per group, a week Timeline, and a measured speed repair."
trigger_phrases:
  - "people and dictionary panels"
  - "phase 39 people and dictionary panels"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Phase 39: People and Dictionary panels

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, approved drawing of the operator |
| **Status** | In Progress |
| **Created** | 2026-12-27 |
| **Branch** | `layout-ppl` |
| **Parent Spec** | ../spec.md |
| **Phase** | 39 |
| **Predecessor** | 011-people-table-and-panel, 012-people-personal-details, 013-dictionary-words, 014-dictionary-review |
| **Successor** | None |
| **Handoff Criteria** | The two panels work in their eight drawn states, every function of both pages stands, and the speed cause is measured, repaired and guarded |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

**Scope Boundary**: The People page panel and the Dictionary page panel only. The Meetings and Calendar pages do not change. The speed lane also changes people-view.swift. Its sheet sizing change is kept working here and a merge of its later commits is expected.

**Dependencies**:
- Phase `001-shared-page-parts` is built. It gives the page bar, the detail pane and the tags
- Packet 144 gives the pane divider and the panel width store
- The Meetings lane (layout-mtg) makes the shared transparent close button. This phase uses the same name and form

**Deliverables**:
- Both panels resizable with the shared divider, remembered per page, closable by cross and Esc
- Edit, Save and Cancel at the head of both panels. Nothing pinned at the foot
- Full-width button rows in Details and in the word panel, with hover plates
- Own fields added and removed in the form, an Add field row at the end of each group, a question before a filled field goes, and an undo for the removal
- A Timeline in ISO weeks with search, period jumps and a month picker, loading through the store in one read
- The speed measurement on an invented library, the repair and its guard test
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The approved drawings show both panels pulled to a width of their own, with Edit at the head, rows that read as buttons, and a Timeline in weeks. The operator approved the drawings on 2026-12-27 and says the Add buttons react slowly.

### Problem Statement

Today both panels stand at the fluid width and cannot be pulled. Their main actions stand pinned at the foot. Details rows open the form only through a small Add on empty fields, and labels wrap. The Timeline is a plain paged list. A change of person re-reads and re-parses the same meeting notes twice, and the edit form rebuilds hundreds of menu actions on every pass.

### Purpose

One shared panel set serves Meetings, Calendar, People and Dictionary: the detail pane, its head with action and cross, and its divider. The pages keep every function and gain the drawn states.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Both panels pull with TranscriberPanelWidthDivider, remember one width per page, and close by cross and Esc
- The Dictionary opens with no panel. A click on a word opens it
- Edit at the head beside the cross. Save and Cancel there in edit mode. No foot action
- The shared transparent close button in the detail pane head
- Details rows and word rows as one button over the full panel width, with a hover plate
- Labels on one line at the least panel width and at 150 percent
- Own fields per person in the form. An Add field row ends each group in read and edit mode. A filled field asks before removal. An undo line stands until Save. An own field keeps the group it was added in, in one additive stored column
- The Timeline in ISO weeks with range and count, search with marked hits, This month, Last month, Last year and a month picker. A jump reads its range from the store in one query. An empty period says so
- The speed repair: one notes read per panel load and menu sections built once, measured on 60 people and 300 invented meetings

### What changes for the person
- The People panel foot goes. Edit and, in the form, Save and Cancel stand at the head
- The Dictionary panel foot Edit goes and the panel beside the list gains its cross
- A filled Details row opens the form on that field. Before, only an empty field offered Add
- The Timeline pager becomes weeks and jumps

### Out of Scope
- The Meetings and Calendar pages
- Changes to the speaker review, merge or voice functions

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/people-view.swift` | Modify | The panel width, its divider, the Timeline state and the head actions wiring |
| `app/native/sources/native-app/person-card-view.swift` | Modify | The week Timeline, its jumps and search, and the panel head |
| `app/native/sources/native-app/person-details-view.swift` | Modify | Full-width rows, one-line labels, own fields per group with ask and undo, cached menu sections |
| `app/native/sources/native-app/people-view-model.swift` | Modify | One notes read per panel load and the range read for a jump |
| `app/native/sources/native-app/dictionary-view.swift` | Modify | The panel width, its divider, the cross and Esc, and edit focus per row |
| `app/native/sources/native-app/dictionary-word-detail-view.swift` | Modify | Property rows, head actions and the word edit form |
| `app/native/sources/native-app/design-system/molecules/close-button.swift` | Create | The shared transparent close button, the twin of the Meetings lane part |
| `app/native/sources/native-app/design-system/organisms/detail-pane.swift` | Modify | The head cross is the shared close button |
| `app/native/sources/native-app/design-system/molecules/pane-divider.swift` | Modify | The people and dictionary panel width ids |
| `app/native/sources/transcriber-core/speaker-identity-store.swift` | Modify | One range read of a person's meeting notes for a Timeline jump |
| `app/native/sources/transcriber-core/person-details-store.swift` | Modify | One additive group column for own fields, read and written with the field |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:function-inventory -->
## 4. FUNCTIONS THAT STAY

### People page

| Function | Place after this phase |
|---|---|
| Search people and emails, scope, sort, unnamed voices, contact bars, counts, last met | The table, unchanged |
| Open and close the card by click, Return and the closeCard key | The panel state, unchanged |
| Rename by double click and by the head Edit on Card, Timeline and Voice | The table edit and the panel head |
| Card: email and source, talk time, together, open tasks with tick, recent meetings, note save and cancel | The Card tab, unchanged |
| Details: read all groups, edit all fields with their menus and calendar, refusals under fields, save by button and Command-Return, cancel by button and Esc, drafts kept with the leave question | The Details tab, with rows as buttons and actions at the head |
| Own fields: add in the form, remove in the form | The form, with an Add field row per group, a question for a filled field and an undo line |
| Timeline: meetings newest first, open a meeting | The Timeline tab in weeks, with jumps that load direct |
| Voice: play and stop samples, delete a sample, forget the voice | The Voice tab, unchanged |
| Merge, forget voice and samples, voice settings, calibration, speaker review with undo | The sheets and dialogs, unchanged |

### Dictionary page

| Function | Place after this phase |
|---|---|
| Search, category filters, sort, selection and marking, bulk actions, Add word | The list, unchanged |
| Inline cell edits with commit and escape | The list, unchanged |
| The word panel: heard forms with their facts, sentences with marked and struck lines, open a sentence meeting | The panel, with the forms as rows and the facts in them |
| Edit the word, its category, its heard forms with strength and tags, add and remove a form | The panel form, with Save and Cancel at the head |
| To review suggestions with accept and dismiss | The review page, unchanged |
| Import and export | The page panels, unchanged |
<!-- /ANCHOR:function-inventory -->

---

<!-- ANCHOR:requirements -->
## 5. REQUIREMENTS

### What the Drawing Shows
- People state 1: the Card tab with Edit at the head beside the cross, the panel pulled wide
- People state 2: Details rows as buttons over the panel width, each group ending in Add field, a filled own field with its trash on hover
- People state 3: a new own field typed in the Work group
- People state 4: the Timeline in weeks with This month marked and a month picker
- People state 5: Last year marked, the search holding Zorvane with hits marked
- Dictionary state 1: all words with no panel
- Dictionary state 2: the word panel with Details and Matching rows, the Heard as row hovered
- Dictionary state 3: the word in edit mode with Save and Cancel at the head

### P0 - Blockers (MUST complete)

| ID | Requirement | Check |
|---|---|---|
| REQ-001 | Both panels pull with the shared divider between a least and a most width, and the width is remembered per page in unzoomed points | `PeoplePanelWidthTests` and the picture run |
| REQ-002 | Both panels close by the cross and by Esc. The Dictionary opens with no panel and a click on a word opens it | `DictionaryPanelTests` and the picture run |
| REQ-003 | Edit stands at the head beside the cross. In edit mode Save and Cancel stand there. Nothing stands pinned at the foot of either panel | The picture run and `PeoplePanelHeadTests` |
| REQ-004 | In Details each row is one button over the full panel width with a hover plate. The same holds for the word panel rows | The picture run and `PersonDetailsViewTests` |
| REQ-005 | Labels stay on one line at the least panel width and at 150 percent | `PersonDetailsViewTests` |
| REQ-006 | Own fields are added and removed in the form, per person. Each group ends with Add field in read and edit mode. A filled field asks before removal. The removal shows an undo line until Save | `PersonDetailsViewTests` |
| REQ-007 | The Timeline stands in ISO weeks with their date ranges and counts. Search marks its hits. This month, Last month, Last year and a month picker jump by one store read of the range. An empty period says so | `PersonTimelineTests` and the picture run |
| REQ-008 | The speed cause is measured on 60 people and 300 invented meetings for an Add press and a change of person. The repair stands and a guard test bounds the work | `PeoplePanelSpeedTests` and the numbers in the report |
| REQ-009 | Every function in section 4 stands. Every transparent button and row has a visible hover state | The picture run and the suites named in section 4 |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Check |
|---|---|---|
| REQ-010 | The pages match the approved drawings in people-1 to people-5 and dictionary-1 to dictionary-3 at 100 percent, people-2 and dictionary-2 at 150 percent and at the smallest window | The picture run and the open beside each drawing |
| REQ-011 | The design system, the catalog and the playbook describe the pages as built. The checkers print violations=0 | `bash check.sh . 6` |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 6. SUCCESS CRITERIA

- **SC-001**: A person pulls either panel wider, quits and reopens the page, and finds the width standing
- **SC-002**: A click on any Details row opens the form on that field, and a click on a word row opens the word form on that field
- **SC-003**: A jump on the Timeline shows that period whole, in weeks, with no paging
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 7. RISKS & DEPENDENCIES

| Risk | Mitigation |
|---|---|
| A stored width strands a panel outside its limits | The width logic resolves a missing or outside value to the standard |
| A row button breaks the same place between read and edit | Both modes read the one label column and a test pins the places |
| A jump loads page by page through the view | The range read stands in the store, bounded by the period dates |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

None. No question of this phase is open.
<!-- /ANCHOR:questions -->
