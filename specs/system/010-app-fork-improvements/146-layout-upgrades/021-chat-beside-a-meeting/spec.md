---
title: "Feature Specification: Dock chat beside a meeting with a suggestion that waits in the note"
description: "Ask opens a chat column beside the meeting and a line taken from chat waits in the note until it is kept or discarded."
trigger_phrases:
  - "chat beside a meeting"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Dock chat beside a meeting with a suggestion that waits in the note

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | Planned |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 21 of 33 |
| **Predecessor** | 020-chat-page |
| **Successor** | 022-terminal-meeting-files |
| **Handoff Criteria** | The suggestion store and card work from the Chat page as well as from the column |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 21** of the Build the approved page layouts specification.

**Scope Boundary**: The meeting page and the pending suggestion. The Chat page itself is phase 020.

**Dependencies**:
- Phase 001-shared-page-parts
- This phase follows 004-meeting-notes-outline, which changes the same notes page
- This phase follows 020-chat-page, which gives the message, composer and source parts

**Deliverables**:
- A chat column beside the meeting page
- "Into a note" on an answer, on this column and on the Chat page
- A card in the note with Keep and Discard
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator wrote on 2026-12-25 about Chat: "I want all 3 features". One of the three is chat beside the meeting it is about. On 2026-12-26 the operator approved the drawing named "Untitled UI parts" without a note.

### Problem Statement
On a meeting page Ask opens a floating panel over the lower corner of the notes, and other entries open the separate window. The panel covers what is asked about. An answer can only be copied, so bringing a line into the note is manual and the note does not show where it came from.

### Purpose
A person asks about the open meeting with the note in view and decides for each line from chat whether it enters the note.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root.

```text
$ git log -1 --format=%h
52b693e8a

$ grep -n 'if documentOpen { return' app/native/sources/native-app/meetings-list-layout.swift
580:        if documentOpen { return (chatPanelOpen ? .panel : .collapsed, false) }

$ grep -n 'static let dockedConversationHeight' app/native/sources/native-app/meeting-chat-view.swift
18:    private static let dockedConversationHeight: CGFloat = 260

$ grep -n 'static let panelWidth' app/native/sources/native-app/chat-popover-metrics.swift
44:    static let panelWidth: CGFloat = 560

$ grep -rn 'Pending review\|From chat\|NoteSuggestion' app/native/sources/native-app app/native/sources/transcriber-core || echo 'no match'
no match

$ grep -n 'case .ask: controller.showMeetingChatWindow()\|case .chat: chrome?.toggleChatPanel()' app/native/sources/native-app/meeting-detail-view.swift
1926:                case .chat: chrome?.toggleChatPanel()
2051:        case .ask: controller.showMeetingChatWindow()
```

The panel is at most 560 points wide and its conversation 260 high. No pending line from chat exists anywhere. The meeting page has two ways into chat: the floating panel and the window.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Draw a column at the right of the meeting page with the head "Ask", "Open in Chat" and a close cross.
- Show in it the conversation of this meeting with the message parts of phase 020, the quoted source under the answer, two follow-up buttons and the composer with the chip "This meeting" and "1 meeting".
- Offer "Into a note" under an answer. It makes a pending suggestion and the button reads "Pending review".
- Show the suggestion in the note with "From chat", "Pending review", its text with the source time, "Keep" and "Discard".

### Out of Scope
- The Chat page. Phase 020 builds it.
- Suggestions the app makes without a press. The drawing shows a line that came from chat, not an automatic one.
- The chat panel on the Meetings, Dictations and People lists. It stays.
- The chat column during a live recording. The floating panel stays there.
- The suggestion card of the notes writing skills, which is another feature and stays.

### What changes for the person
- Ask and Command-J on a stored meeting open a column beside the note instead of a floating panel over it.
- The menu entry "Ask about this meeting" still opens the window.
- While the column is open in a window without room for both, the meeting rail folds away and returns on close.
- "Open in Chat" leads to the Chat page with this conversation.

### Where every function of today lives

| Function today | Place in the new layout |
|---|---|
| Floating chat panel on a meeting page | The column. It returns as the floating panel only when the window has no room for a column |
| Chat header: history, new chat, find, settings, skills, model | History and new chat on the Chat page through "Open in Chat". Model and Shortcuts in the composer. Find with Command-F. Settings with Option-Command-I as a sheet over the column |
| Attach files, @ meetings, scope chips | Composer of the column, as on the page |
| Ask about a block or a transcript line | Opens the column with the quote chip |
| Menu entry "Ask about this meeting" | Still opens the window |
| Meeting rail: chapters and facts | Beside the column when there is room, folded otherwise |
| Copy notes, Actions | Page bar, unchanged |
| Export of an answer | Context menu of the answer |

### Sizes

The drawing is a 1120 point frame. The build uses these roles and steps, never the drawn number.

| Part | Role or step |
|---|---|
| Column width, drawn 359 | `TranscriberFluidLength.sidePanel`, 284 to 344 |
| Head and tool buttons | Control height regular, 28 |
| Message text, card text, times | Callout 13, callout 13, metadata 11 |
| Card padding, gap between parts | `spacing16`, `spacing12` |
| Card corner, button corner | Field 8, button 6 |
| Note column beside it | The present meeting page column |

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/chat-docked-column.swift` | Create | The column |
| `app/native/sources/native-app/chat-note-suggestion.swift` | Create | The card, its states and the Keep and Discard logic |
| `app/native/sources/native-app/meeting-detail-view.swift` | Modify | Hosts the column, shows the card in the notes, routes Ask |
| `app/native/sources/native-app/meeting-page-models.swift` | Modify | Width rules of note, rail and column |
| `app/native/sources/native-app/meetings-list-layout.swift` | Modify | No floating panel on a meeting that has room for the column |
| `app/native/sources/native-app/meeting-chat-view.swift` | Modify | "Into a note" and "Pending review" under an answer |
| `app/native/sources/native-app/meeting-chat-client.swift` | Modify | An optional kind in the answer schema |
| `app/native/sources/native-app/meeting-chat-native-harness.swift` | Modify | The same field in the native tool schema |
| `app/native/sources/native-app/meeting-chat-coordinator.swift` | Modify | Make, keep and discard a suggestion |
| `app/native/sources/transcriber-core/meeting-chat-models.swift` | Modify | A turn holds an optional suggestion with its meeting and state |
| `app/native/sources/transcriber-core/meeting-chat-store.swift` | Modify | Read pending suggestions of a meeting |
| `app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift` | Create | Widths, routes and the suggestion states |
| `app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift` | Modify | Pictures of the states |
| `app/native/tests/transcriber-tests/performance-budget-tests.swift` | Modify | Budget of the meeting page with the column |
| `app/database-schema.md` | Modify | The optional field of a chat turn |
| `app/design-system/README.md` | Modify | The column and the card |
| `app/changelog/v0.1.1.0.md` | Modify | Release note |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/meeting-detail-view.swift
app/native/sources/native-app/meeting-page-models.swift
app/native/sources/native-app/meetings-list-layout.swift
app/native/sources/native-app/meeting-chat-view.swift
app/native/sources/native-app/meeting-chat-client.swift
app/native/sources/native-app/meeting-chat-native-harness.swift
app/native/sources/native-app/meeting-chat-coordinator.swift
app/native/sources/transcriber-core/meeting-chat-models.swift
app/native/sources/transcriber-core/meeting-chat-store.swift
app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift
app/native/tests/transcriber-tests/performance-budget-tests.swift
app/database-schema.md
app/design-system/README.md
app/changelog/v0.1.1.0.md
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables. A check that names a suite this phase creates runs once that suite exists.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | Ask and Command-J on a stored meeting open a column at the right of the page. Command-J again, the cross and Escape close it. The note stays visible and editable beside it. The menu entry "Ask about this meeting" still opens the window. | swift test --package-path app/native --filter ChatBesideMeetingTests passes the route cases |
| REQ-002 | The column shows from top to bottom: "Ask", "Open in Chat", the cross, the conversation with name and time on each message, the quoted source with speaker, time and a play button, "Copy" and "Try again", two follow-up buttons and the composer with the chip "This meeting". | swift test --package-path app/native --filter ChatBesideMeetingTests passes the order cases |
| REQ-003 | A meeting with no conversation shows the composer and the two buttons "Write a follow-up" and "Open questions". A press puts a question in the field and sends nothing. | swift test --package-path app/native --filter ChatBesideMeetingTests passes the empty cases |
| REQ-004 | "Into a note" makes one pending suggestion for this meeting with the answer text and its source time. The button then reads "Pending review". The note is not changed. | swift test --package-path app/native --filter ChatBesideMeetingTests passes the create cases |
| REQ-005 | The note shows the card below its text: "From chat", "Pending review", the line with its time, "Keep" and "Discard". A kind such as "Risk" stands before the line only when the answer has one. The card is not part of the note text, so export, copy and search never include it. | swift test --package-path app/native --filter ChatBesideMeetingTests passes the card cases |
| REQ-006 | "Keep" appends the line with its time to My notes, the person's own notes of the meeting, once and removes the card. "Discard" removes the card and changes no note. A failed save keeps the card and says so. Keep can be undone with Command-Z when the notes editor is open. | swift test --package-path app/native --filter ChatBesideMeetingTests passes the keep and discard cases |
| REQ-007 | A pending suggestion survives closing the column, leaving the page and a restart. Deleting its chat or its meeting removes it. | swift test --package-path app/native --filter ChatBesideMeetingTests passes the storage cases |
| REQ-008 | The page follows the window width. It uses rem tokens, the size ladder and `TranscriberFluidLength.sidePanel` for the column and holds from the smallest window to 1920 points at 100, 150 and 200 percent. The rail folds first. When the note would fall under the present narrow page width of 760 unzoomed points, Ask opens the floating panel of today and the column is not drawn. | swift test --package-path app/native --filter ChatBesideMeetingTests sweeps the widths and zoom steps |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-009 | "Open in Chat" opens the Chat page with the same conversation and its draft. | swift test --package-path app/native --filter ChatBesideMeetingTests passes the handover cases |
| REQ-010 | "Into a note" also works on the Chat page. With one source meeting it uses that meeting. With several it offers a menu of them. With none it is not shown. | swift test --package-path app/native --filter ChatBesideMeetingTests passes the meeting choice cases |
| REQ-011 | Several pending suggestions of one meeting stack in the order they were made. Long lines wrap and are never cut. | swift test --package-path app/native --filter ChatBesideMeetingTests passes the many cases |
| REQ-012 | During a live recording Ask behaves as today. | swift test --package-path app/native --filter ChatBesideMeetingTests passes the live case |
| REQ-013 | Keyboard: Command-J opens the column with the caret in the field. Tab reaches the head, the thread, the composer and the card. Escape stops a running answer first and then closes the column. | swift test --package-path app/native --filter ChatBesideMeetingTests passes the keyboard cases |
| REQ-014 | VoiceOver: The column is a group named "Ask". The card reads "Suggestion from chat, pending review" with its line. Keep and Discard name the line they act on. | swift test --package-path app/native --filter ChatBesideMeetingTests passes the accessibility cases |
| REQ-015 | Reduce Motion: the column appears and leaves without a slide and the card does not fade. | swift test --package-path app/native --filter ChatBesideMeetingTests passes the Reduce Motion case |
| REQ-016 | No search, scroll or resize step on the chat beside a meeting is slower than before. The numbers before and after stand in `implementation-summary.md`. | swift test --package-path app/native --filter PerformanceBudgetTests passes and prints the numbers |
| REQ-017 | The picture run draws these states: column with an answer, empty column, card pending, several cards, narrow window with the floating panel. | TRANSCRIBER_SCREENSHOT_RENDER=1 TRANSCRIBER_SCREENSHOT_ROOT=<folder outside the tree> swift test --package-path app/native --filter ScreenshotReferenceRenderTests writes one picture per state |
| REQ-018 | Documents and changelog describe the chat beside a meeting as built: the design system README, the database schema, the meeting chat feature catalog, its playbook and the changelog. | python3 scripts/checks/convention_check.py app prints `violations=0` and every named document is read against the app |
| REQ-019 | Blocks the phase: the built page matches its approved drawings `chat-4` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 021` prints `RESULT: PASSED` |
| REQ-020 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: A question is asked while the note stays readable.
- **SC-002**: No line enters a note without Keep.
- **SC-003**: A pending line is still there the next day.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | Keep writes to the note while the person types in it | High | Append through the open editor, as a mark is added today, and test with a draft that is not yet saved |
| Risk | Three columns leave too little room for the note | Medium | The rail folds first, then the floating panel is used |
| Risk | Phase 004 changes the notes page at the same time | Medium | Build after it |
| Dependency | Phase 020 parts | High | Do not copy the message views, wait for them |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: Opening the column runs no transcript build again.
- **NFR-P02**: Typing in the column runs no body of the note.

### Security

- **NFR-S01**: A suggestion is stored in the database on this Mac and sent nowhere.
- **NFR-S02**: Private mode keeps suggestions in the temporary chat database, as it does chats.

### Reliability

- **NFR-R01**: A stored turn without a suggestion decodes as before.
- **NFR-R02**: Keep twice appends once.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- The source of the answer changes after the suggestion was made: the card keeps its words and Open shows the present change notice.
- The meeting has no recording: the line has no time and no play button.
- A retried answer removes its own pending suggestion.
- The window shrinks while the column is open: the conversation moves to the floating panel with its draft.
- The person discards, then presses Into a note again: a new pending suggestion is made.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 17/25 | A column, a card, a store field and two surfaces |
| Risk | 18/25 | Writes to a person's notes |
| Research | 8/20 | Editor append and width rules |
| **Total** | **43/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None.

### Decisions of the planner

- Keep writes to My notes, the person's own notes of the meeting. Reason: a regenerated summary can then not remove the line.
- A kind such as Risk stands before the line only when the answer has one. Reason: the app must not invent a label the answer did not give.
- The app never suggests a line by itself. Reason: only a press of "Into a note" shows that the person wants it.
- A live recording keeps what it has today. Reason: the recording page is already full and its floating panel works.
- The menu entry "Ask about this meeting" can still open the window. Reason: the window stays reachable from the meeting.
<!-- /ANCHOR:questions -->

---
