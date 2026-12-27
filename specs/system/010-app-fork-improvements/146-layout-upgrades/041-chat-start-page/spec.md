---
title: "Feature Specification: Repair the Chat start page and its scope chooser"
description: "The Chat start page becomes one centred column of at most 720 points. The scope chooser stands inside the window, scrolls inside and searches meetings, folders and people."
trigger_phrases:
  - "chat start page"
  - "phase 41 chat start page"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Repair the Chat start page and its scope chooser

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | In Progress |
| **Created** | 2026-12-27 |
| **Branch** | `layout-chat` |
| **Parent Spec** | ../spec.md |
| **Phase** | 41 of 41 |
| **Predecessor** | 036-design-system-library |
| **Successor** | None |
| **Handoff Criteria** | The start page holds one centred column, the chooser fits every window size and every present chat function still stands |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 41** of the Build the approved page layouts specification.

**Scope Boundary**: The start page of Chat in the main window and the chooser that picks its scope. The conversation, the sources pane and the settings stay as they are. The chat panel beside a meeting shares the code and keeps its look unless the same fault stands there.

**Dependencies**:
- Phase `020-chat-page`: it built the Chat page with a list, a conversation and a source pane
- Phase `021-chat-beside-a-meeting`: it built the panel beside a meeting on the same parts
- The speed lane in the worktree `layout-speed`: its focus repair in `meeting-chat-view.swift` keeps working

**Deliverables**:
- One centred start column of at most 720 points with title, field, scope row, four suggestions and three last chats
- Chips on at most two lines with a +N chip
- An in-window chooser with search, the tabs Meetings, Folders and People, a count and Clear
- Pictures of the fault before the repair and of every drawn state after it
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The owner says the start page with in scope seems broken and out of balance. The order for this phase asks to repeat the fault first with an invented library of 300 meetings, 40 folders and 60 people, at 100 and 150 percent, narrow and wide, with none, three and forty things in scope, to write the cause in the report, and then to repair it to the drawing.

### Problem Statement

To be measured by the fault pictures of this phase.

### Purpose
A person opens Chat and sees one balanced column. Choosing the meetings, folders or people a question may read never leaves the window, however many things the library holds.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root before the repair.

```text
$ grep -n 'sheet(isPresented: $showScope)' app/native/sources/native-app/meeting-chat-view.swift
$ grep -n 'static let sheetWidth\|static let meetingListHeight' app/native/sources/native-app/meeting-chat-scope-picker.swift
$ grep -n 'messageColumnMaximumWidth' app/native/sources/native-app/chat-popover-metrics.swift
```

The scope picker is a sheet of a fixed width with a fixed list height. The scope chips stand inside the composer card on one line or in a sideways strip. The start page shows scope meeting cards and no last chats.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- The start column of the Chat page: title, message field with model and attach, scope row, four suggestions and three last chats, centred and at most 720 points wide
- Chosen things as chips on at most two lines, then +N, where +N and the scope row open the chooser
- The chooser inside the window: search, tabs Meetings, Folders and People, a selected count, Clear, and a list that scrolls inside and stays quick with 300 meetings
- Suggestions from the last meetings with no model wait, and plain starters with no meetings
- The same chooser repair where the same fault stands in the panel beside a meeting
- Tests for the chooser height inside a window, the chips with +N and the start page without meetings

### Out of Scope
- The conversation view, answers, steps and sources of a chat that has turns
- New model providers and any change to what is sent to a model
- A stored people filter in the scope. The chooser resolves a person, a folder or a meeting to the meetings it holds, as the stored scope already allows
- The chat window and its history sidebar, beyond the shared scope picker keeping its functions in a height that fits the window

### Decided mapping of the chooser tabs

The stored scope selects all meetings, one folder, or chosen meetings, with an optional date range. The chooser works on the meetings a choice holds: a checked meeting stands for itself, a checked folder for its meetings, and a checked person for the meetings that name them. An empty choice is all meetings. The date range keeps its chip and its picker in the settings and on the other surfaces.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/chat-page-view.swift` | Modify | The start suggestion and scope rules |
| `app/native/sources/native-app/meeting-chat-view.swift` | Modify | The start column, the scope row, the chooser host and the recent chats |
| `app/native/sources/native-app/meeting-chat-scope-picker.swift` | Modify | The in-window chooser and the sheet height rule |
| `app/native/sources/native-app/chat-popover-metrics.swift` | Modify | The start column width and the chooser height rule |
| `app/native/tests/transcriber-tests/chat-page-layout-tests.swift` | Modify | The three tests the order names |
| `app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift` | Modify | The fault pictures and the drawn states |
| `app/design-system/pages/chat/` | Modify | The page documents for the start page as built |
| `app/feature-catalog/meeting-chat/chat-scope.md` | Modify | The scope as built |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/meeting-chat-view.swift
app/native/sources/native-app/meeting-chat-scope-picker.swift
app/native/sources/native-app/chat-page-view.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-001 | The fault stands drawn on the old code with 300 meetings, 40 folders and 60 people, at 100 and 150 percent, narrow and wide, with none, three and forty things in scope, and the report names the cause | The fault pictures stand in the live folder and were opened |
| REQ-002 | The start page is one centred column of at most 720 points with the title, the message field with model and attach, the scope row, four suggestions and three last chats | The lane pictures `chat-1` to `chat-4` stand beside the drawings with no cut part |
| REQ-003 | Chosen things show as chips on at most two lines, then +N, and +N opens the chooser | `ChatPageLayoutTests` reports 0 issues for the chip plan with forty things |
| REQ-004 | The chooser stands inside the window at every size, scrolls inside its list, and has search, the tabs Meetings, Folders and People, a count and Clear. Its list stays quick with 300 meetings | `ChatPageLayoutTests` reports 0 issues for the chooser height inside a window, and the chooser picture stands in the smallest window |
| REQ-005 | Suggestions come from the last meetings and never wait for a model. With no meetings the page shows plain starters | `ChatPageLayoutTests` reports 0 issues for the start page without meetings |
| REQ-006 | Chat history, skills, settings, slash and @ stay as they are, with every present function listed in the report | The suites of the changed files keep their cases apart from the entries this spec moves |
| REQ-007 | The panel beside a meeting shares the code and keeps its look, and the speed lane focus repair keeps working | The panel pictures differ in no part the spec does not move, and the folded composer cases stand |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-008 | `bash check.sh . 6` in the lane folder prints no FAIL and violations=0, and one lane build draws every drawn state at 100 percent, the first at 150 percent and at the smallest window | The check output and the run result stand in the report |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: The start column reads as one balanced column at every window size and zoom
- **SC-002**: Forty chosen things never push the chooser or the chips out of the window
- **SC-003**: A library with no meetings still gives a page a person can start from
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | The chooser height rule misreads the window at a zoom step | High | One pure rule with tests at 100, 150 and 200 percent drawn widths |
| Risk | Resolving folders and people to meetings loses the folder scope the model holds | Medium | The mapping stands in this spec, and the sheet picker keeps the folder mode on the other surfaces |
| Risk | The shared panel beside a meeting changes its look by accident | Medium | The start column builds only for the page surface with no turns, and its pictures stand beside the panel pictures |
| Dependency | The speed lane change in `meeting-chat-view.swift` | High | Its folded composer and focus cases are read before the edit and kept whole |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: The chooser list with 300 meetings draws its rows from one filtered array and formats each date once per row, as the sheet list does today

### Security

- **NFR-S01**: No document names a real person, meeting or company. Examples use the invented names of the picture fixtures

### Reliability

- **NFR-R01**: Stored chats and scopes of today still decode. The stored scope does not change shape
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- No meetings at all: plain starters, an empty chooser list, and no scope cards
- Forty chosen meetings: two chip lines and a +N with the hidden count
- The smallest window at 150 percent: the chooser list gives way before its search, tabs or foot
- A folder with no meetings and a person in no meeting: shown, and checking them changes nothing
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 14/25 | One page state, one chooser and their tests |
| Risk | 12/25 | A shared view with the panel and the window beside a meeting |
| Research | 8/20 | The fault is drawn first and the present functions are listed |
| **Total** | **34/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None. The drawing and the order decide the column, the chips and the chooser.
<!-- /ANCHOR:questions -->
