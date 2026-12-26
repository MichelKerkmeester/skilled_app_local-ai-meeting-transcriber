---
title: "Feature Specification: Make Chat a page with scope, steps and numbered sources"
description: "Chat becomes a page of the main window with a chat list, visible scope, steps while it answers and numbered sources with quote and time."
trigger_phrases:
  - "chat page"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Make Chat a page with scope, steps and numbered sources

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 20 of 33 |
| **Predecessor** | 019-insights-fluid-layout |
| **Successor** | 021-chat-beside-a-meeting |
| **Handoff Criteria** | The message, composer and source parts can be drawn by another surface at its own width |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 20** of the Build the approved page layouts specification.

**Scope Boundary**: The Chat page in the main window. The chat beside a meeting and the suggestion in a note belong to phase 021.

**Dependencies**:
- Phase 001-shared-page-parts for the page bar and the shared page parts
- Phase 019 and earlier set no rule this page needs beyond the fluid scale

**Deliverables**:
- A Chat page with a chat list, a conversation and a source pane
- A composer with scope chips, a meeting count, the model, Attach and Shortcuts
- Steps while an answer is written, numbered sources and the answer actions
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator wrote on 2026-12-25 about Chat: "I want all 3 features". On 2026-12-26: "Godd but used components and design could be better check untitled ui design system or otger open source design systems". Later that day the operator approved the drawing named "Untitled UI parts" without a note.

### Problem Statement
Chat is not a page. The sidebar row opens a floating window over the app, and the main window keeps drawing Meetings. In that window the scope hides in a sheet and an inspector, sources are a folded list under the answer and a source opens in a popover.

### Purpose
A person asks about a chosen set of meetings on a page, watches what the app reads and checks each statement against its quote and time.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root.

```text
$ git log -1 --format=%h
52b693e8a

$ grep -n -A1 'case .meetingChat:' app/native/sources/native-app/dashboard-root-view.swift
898:            case .meetingChat:
899-                MeetingsView(appState: appState, controller: controller, chrome: meetingsChrome)

$ grep -n 'showMeetingChatWindow(mode: .chat, sidebar: true)' app/native/sources/native-app/controller.swift
7423:        showMeetingChatWindow(mode: .chat, sidebar: true)

$ grep -n 'static let sidebarWidth\|static let conversationMinimumWidth\|static let inspectorWidth' app/native/sources/native-app/chat-popover-metrics.swift
18:    static let sidebarWidth: CGFloat = 268
19:    static let conversationMinimumWidth: CGFloat = 420
20:    static let inspectorWidth: CGFloat = 300

$ grep -n 'timestamp = String\|timestamp = nil\|kind == .transcript, let match' app/native/sources/transcriber-core/meeting-chat-passages.swift
72:                if kind == .transcript, let match = line.range(of: #"^\[\d{2}:\d{2}:\d{2}\]"#, options: .regularExpression) {
73:                    timestamp = String(line[match].dropFirst().dropLast())
74:                } else { timestamp = nil }

$ grep -rniE 'followUpQuestions|suggestedQuestions' app/native/sources/native-app/meeting-chat-*.swift app/native/sources/transcriber-core/meeting-chat-*.swift || echo 'no match'
no match

$ grep -rn 'TranscriberShortcut("n", .command)' app/native/sources/native-app
app/native/sources/native-app/design-system/molecules/creation-actions.swift:16:    static let newMeetingShortcut = TranscriberShortcut("n", .command)
```

Answers carry sources with times today, but only for transcript lines. The time is the `[HH:mm:ss]` stamp of the line, which is a clock time or counts from zero, so a place in the recording needs `TranscriptPlayback.place(ofSourceTime:in:)`. Sources from notes and titles have no time. No follow-up suggestion exists. Command-N already starts a meeting.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Draw Chat as a page of the main window in place of the floating window that the sidebar row opens.
- Left column: a search field, New chat and the chats grouped by day with title and time.
- New chat state: the question "What do you want to know?", the composer, four suggestions and the meetings in scope.
- Composer: scope chips with a remove cross, a plus, the meeting count, the field, Send or Stop, the model, Attach and Shortcuts.
- Answering state: a step list, the text as it arrives and Stop.
- Finished state: numbered marks in the answer, a source pane with Sources and Settings, Copy, Into a note, Try again and up to two follow-up suggestions.

### Out of Scope
- The chat beside a meeting and the suggestion in a note. Phase 021 builds them.
- Into a note. The button belongs to this page but phase 021 builds what it does, so it appears with that phase.
- A person filter in the scope. The store has no such filter and the drawing shows none.
- New model providers, new search logic and changes to what is sent to a model.
- Hand set panel widths. Packet `144-resizable-panels` owns them.

### What changes for the person
- The sidebar Chat row opens a page in the main window instead of a window over the app.
- The floating window stays and is reached from Actions with "Open in window" and from the places that open it today.
- The list of sources under an answer moves into the source pane.
- A source opens in the pane instead of a popover.
- Export of an answer moves from a button under the answer to its context menu and Actions.
- The "3 research steps" disclosure becomes a step list that folds away after the answer.
- Chat settings open as a tab of the right pane instead of an inspector.
- The message count leaves the chat rows and stands in the row tooltip and the VoiceOver label.
- The skills button of the header becomes "Shortcuts" in the composer.
- The find button of the header goes. Command-F and Actions open find in chat.
- New chat gets Shift-Command-O. Command-N keeps starting a meeting.
- A new chat starts with the scope used last instead of no meetings.

### Where every function of today lives

| Function today | Place in the new layout |
|---|---|
| Scope: all meetings, one folder, chosen meetings, date range | Chips in the composer. The plus opens the present Meeting context sheet. The cross removes one limit |
| Typing @ to attach a meeting | Unchanged in the field. Attached meetings are chips in the scope row |
| "Can search all meetings" note | Beside the chips, as today |
| Plus menu: attach, choose meetings, @, prepare a question, skills | Attach, the scope plus and Shortcuts |
| Typing / for skills, skills list, new skill, import, manage | Shortcuts opens the same menu. Typing / is unchanged |
| Prepared questions | The four suggestions of a new chat and Shortcuts |
| Attached files, previews, the privacy sentence about files | Above the field in the composer, as today |
| Quoted words from a meeting | Chip above the field, as today |
| Model picker with thinking level and creativity | Model button at the lower left of the composer |
| Chat settings inspector: model, thinking, creativity, instructions, search library, reset, save as default | Settings tab of the right pane, Option-Command-I |
| History: search, new chat, day groups, rename, delete, context menu, arrow keys, action panel | Left column. Actions moves to the page bar |
| Find in chat | Command-F on the page and Actions |
| Research steps and reasoning summary | Step list while answering, folded rows after it |
| Copy question, copy answer | On the question on hover. Copy under the answer |
| Export as PDF or Markdown, edited draft copy and export | Context menu of the answer and Actions |
| Try again after a stop or failure | Under the answer, as today |
| Document coverage lines, warnings and repair buttons | Under the answer and above the field, as today |
| Composer on lists opened with Command-J | Unchanged floating panel |

### Sizes

The drawing is a 1120 point frame. The build uses these roles and steps, never the drawn number.

| Part | Role or step |
|---|---|
| Chat list column, drawn 196 | `TranscriberFluidLength.sideColumn`, 200 to 268 |
| Source pane, drawn 272 | `TranscriberFluidLength.sidePanel`, 284 to 344 |
| New chat column and thread, drawn 600 | The shared reading column, at most the present maximum of the chat column |
| Search, New chat, composer tools, answer actions, Stop | Control height regular, 28 |
| Suggestion buttons | Control height large, 36 |
| Chat rows | Menu row height, 32 |
| Meeting cards and source cards | Two line row height, 44, with card padding `spacing12` |
| Gap between cards, gap between sections | `spacing12`, `spacing24` |
| Question heading, "In this scope", messages, times | Page title 24, headline 14, callout 13, metadata 11 |
| Face of the assistant, drawn 32 | `TranscriberAvatarSize` 24 |
| Composer corner, card corner, button corner | Panel 12, field 8, button 6 |

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/chat-page-view.swift` | Create | The page: list column, conversation and right pane |
| `app/native/sources/native-app/chat-source-pane.swift` | Create | Source cards, the chosen quote, Play and Open |
| `app/native/sources/native-app/meeting-chat-view.swift` | Modify | Conversation and composer take the new parts and can be hosted by the page |
| `app/native/sources/native-app/chat-popover-chrome.swift` | Modify | History column and composer bar |
| `app/native/sources/native-app/chat-popover-metrics.swift` | Modify | Fold rules of the page |
| `app/native/sources/native-app/chat-settings-inspector.swift` | Modify | Draws inside the Settings tab |
| `app/native/sources/native-app/chat-index-layout.swift` | Modify | Day titles and row meta line |
| `app/native/sources/transcriber-core/meeting-chat-store.swift` | Modify | A source choice reads the meeting length |
| `app/native/sources/native-app/dashboard-root-view.swift` | Modify | The `.meetingChat` page draws Chat |
| `app/native/sources/native-app/models.swift` | Modify | The scope used last is stored |
| `app/native/sources/native-app/controller.swift` | Modify | The sidebar entry opens the page and Find reaches its find field |
| `app/native/sources/native-app/meeting-chat-citation-view.swift` | Modify | Numbered marks select a source in the pane |
| `app/native/sources/native-app/meeting-chat-coordinator.swift` | Modify | Steps as data, newest answer retry, follow-ups |
| `app/native/sources/native-app/meeting-chat-client.swift` | Modify | Up to two follow-ups in the answer schema |
| `app/native/sources/native-app/meeting-chat-native-harness.swift` | Modify | The same field in the native tool schema |
| `app/native/sources/transcriber-core/meeting-chat-models.swift` | Modify | A turn stores its follow-ups and its step list and a source choice carries the meeting length |
| `app/native/tests/transcriber-tests/chat-page-layout-tests.swift` | Create | Columns, states, fold rules, sources and keys |
| `app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift` | Modify | Pictures of the states |
| `app/native/tests/transcriber-tests/performance-budget-tests.swift` | Modify | Budget of the chat list search, the thread scroll and a resize step |
| `app/design-system/README.md` | Modify | The Chat page |
| `app/changelog/v0.1.1.0.md` | Modify | Release note |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/meeting-chat-view.swift
app/native/sources/native-app/chat-popover-chrome.swift
app/native/sources/native-app/chat-popover-metrics.swift
app/native/sources/native-app/chat-settings-inspector.swift
app/native/sources/native-app/chat-index-layout.swift
app/native/sources/transcriber-core/meeting-chat-store.swift
app/native/sources/native-app/dashboard-root-view.swift
app/native/sources/native-app/models.swift
app/native/sources/native-app/controller.swift
app/native/sources/native-app/meeting-chat-citation-view.swift
app/native/sources/native-app/meeting-chat-coordinator.swift
app/native/sources/native-app/meeting-chat-client.swift
app/native/sources/native-app/meeting-chat-native-harness.swift
app/native/sources/transcriber-core/meeting-chat-models.swift
app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift
app/native/tests/transcriber-tests/performance-budget-tests.swift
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
| REQ-001 | The sidebar Chat row opens a page in the main window with three parts from left to right: the chat list, the conversation and the right pane. The page bar reads "Chat" with "New chat" and its key Shift-Command-O, then "Actions". Command-N still starts a meeting. | swift test --package-path app/native --filter ChatPageLayoutTests passes the column order cases |
| REQ-002 | The chat list shows a "Search chats" field, "New chat" and the chats under "Today", "Yesterday" and one heading per earlier day, newest first, with title and time. The open chat is filled. No match and no chats each have their own words. | swift test --package-path app/native --filter ChatPageLayoutTests passes the list cases |
| REQ-003 | A new chat starts with the scope used last. Before any scope was used it is all meetings of the last 30 days. A range of the last 30 days is remembered as such and moves with the day. A draft made from a meeting or a folder keeps that scope. | swift test --package-path app/native --filter ChatPageLayoutTests passes the starting scope cases |
| REQ-004 | A new chat shows from top to bottom: "What do you want to know?", the composer, four suggestions in two columns and "In this scope" with up to four meeting cards in two columns. Each card shows title, date, time and length. Further meetings read as a count with "Show all", which lists every one. | swift test --package-path app/native --filter ChatPageLayoutTests passes the new chat cases |
| REQ-005 | The suggestions are the four prepared questions of today. A press puts the question in the field and sends nothing. | swift test --package-path app/native --filter ChatPageLayoutTests passes the suggestion cases |
| REQ-006 | The composer shows one chip per limit of the scope, the plus and the meeting count the scope matches. A cross removes its limit and the count follows. Removing the folder chip widens to all saved meetings and an "All saved meetings" chip says so. Removing the last chosen meeting leaves the empty scope of today. | swift test --package-path app/native --filter ChatPageLayoutTests passes the scope cases |
| REQ-007 | While an answer is written a step list shows each step the app really ran, in order, with a check for done and a spinner for the running one. The counts in a step come from the coverage and tool results of that turn. The text grows below it and Send becomes "Stop". Stop and Escape end the request. | swift test --package-path app/native --filter ChatPageLayoutTests passes the answering cases |
| REQ-008 | A finished answer carries numbered marks in the order of its citations. The Sources tab lists one card per source meeting with date, time in the recording and its numbers. The first source is chosen. The pane shows its meeting, date, time, length, speaker and quoted words with "Play" and "Open". | swift test --package-path app/native --filter ChatPageLayoutTests passes the source cases |
| REQ-009 | The time of a source is the place in the recording computed by `TranscriptPlayback.place(ofSourceTime:in:)`. A source from notes or a title, or a meeting with no recording, shows no time and no Play. | swift test --package-path app/native --filter ChatPageLayoutTests passes the time cases |
| REQ-010 | Pressing a mark or a card chooses that source. "Open" opens the meeting at the quoted passage. "Play" plays the recording from that place without leaving Chat. A changed or deleted source says so as today. | swift test --package-path app/native --filter ChatPageLayoutTests passes the source action cases |
| REQ-011 | Under the newest finished answer stand "Copy" and "Try again". "Into a note" joins them when phase 021 is built. It goes to the meeting of the only source and with several sources a menu asks which one. Try again replaces the answer, so it asks first when the turn holds an edited draft. Older finished answers offer no Try again. A stopped or failed answer keeps its Try again. | swift test --package-path app/native --filter ChatPageLayoutTests passes the action cases |
| REQ-012 | The page follows the window width. It uses rem tokens, the size ladder and `TranscriberFluidLength` for page lengths and holds from the smallest window to 1920 points at 100, 150 and 200 percent. Below 904 unzoomed points of content the right pane folds into a "Sources" button and opens over the conversation. Below 620 the chat list folds into a history button. Suggestions and meeting cards stack in one column when two no longer fit. Attach and Shortcuts keep their glyph and drop their word when tight. | swift test --package-path app/native --filter ChatPageLayoutTests sweeps the widths and zoom steps |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-013 | A finished answer shows up to two follow-up questions that the model returned with it. A press puts one in the field. An answer without them shows none. | swift test --package-path app/native --filter ChatPageLayoutTests passes the follow-up cases |
| REQ-014 | Every row of "Where every function of today lives" works on the page. | swift test --package-path app/native --filter ChatPageLayoutTests and swift test --package-path app/native --filter ChatPopoverLayoutTests pass |
| REQ-015 | The model button shows the name of the model the chat uses. A chat row shows title and time and names its message count in the tooltip and the VoiceOver label. | swift test --package-path app/native --filter ChatPageLayoutTests passes the label cases |
| REQ-016 | Long meeting titles, chat titles, model names and folder names end in an ellipsis on one line with the full text as a tooltip. Many chips wrap and many sources scroll. | swift test --package-path app/native --filter ChatPageLayoutTests passes the long content cases |
| REQ-017 | The floating window and the composer panel on lists keep working, and the same chat shows on both without a second request. | swift test --package-path app/native --filter ChatPageLayoutTests and swift test --package-path app/native --filter ChatPopoverLayoutTests pass |
| REQ-018 | Keyboard: Tab walks the list, the thread, the composer and the right pane in reading order. Arrow keys move in the list and between source cards. Shift-Command-O starts a new chat, Command-Return sends, Escape stops, Command-F finds in chat and Option-Command-I opens Settings. | swift test --package-path app/native --filter ChatPageLayoutTests passes the keyboard cases |
| REQ-019 | VoiceOver: Chips read their limit and "remove". Steps read their state. A mark reads "Source 1" and its meeting. A source card reads title, date, time and "selected". Send and Stop have spoken names. The model button reads the model in use. A chat row reads its title, time and message count. | swift test --package-path app/native --filter ChatPageLayoutTests passes the accessibility cases |
| REQ-020 | Reduce Motion: the spinner, the streaming fade and the pane opening do not animate. | swift test --package-path app/native --filter ChatPageLayoutTests passes the Reduce Motion case |
| REQ-021 | No search, scroll or resize step on the Chat page is slower than before. The numbers before and after stand in `implementation-summary.md`. | swift test --package-path app/native --filter PerformanceBudgetTests passes and prints the numbers |
| REQ-022 | The picture run draws these states: new chat, answering, finished with the first source, narrow window with the pane folded, no chats and an error. | TRANSCRIBER_SCREENSHOT_RENDER=1 TRANSCRIBER_SCREENSHOT_ROOT=<folder outside the tree> swift test --package-path app/native --filter ScreenshotReferenceRenderTests writes one picture per state |
| REQ-023 | Documents and changelog describe the Chat page as built: the design system README, the meeting chat feature catalog, its playbook and the changelog. | python3 scripts/checks/convention_check.py app prints `violations=0` and every named document is read against the app |
| REQ-024 | Blocks the phase: the built page matches its approved drawings `chat-1`, `chat-2`, `chat-3` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 020` prints `RESULT: PASSED` |
| REQ-025 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Chat is used from the sidebar without a window opening.
- **SC-002**: Every statement with a source can be checked against its words and, where audio exists, heard.
- **SC-003**: Every function of the old window is found in the table above.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | The conversation view is over two thousand lines and serves the window and the panel too | High | Split the parts first without a change in behavior and run the chat suites after the split |
| Risk | A model ignores or breaks the follow-up field | Medium | The field is optional and an answer is never refused for it |
| Risk | The drawing shows Command-N on New chat, which starts a meeting | Low | New chat shows and takes Shift-Command-O |
| Risk | A remembered scope surprises a person who expects none | Medium | The chips name it before anything is sent |
| Risk | A long thread scrolls slower with marks and a pane | Medium | Rows stay lazy and the budget is measured before and after |
| Dependency | Phase 001-shared-page-parts | High | Start the split of the conversation parts while it is built |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: Typing in the field runs no body of the list or the source pane.
- **NFR-P02**: Choosing a source lays out the pane alone.

### Security

- **NFR-S01**: Chats, quotes and files stay in the database on this Mac. What goes to a model is what goes today, plus one optional field in the answer format.
- **NFR-S02**: Private mode behaves as today.

### Reliability

- **NFR-R01**: A stored turn without follow-ups or steps decodes as before.
- **NFR-R02**: A deleted source meeting never shows a quote.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- No saved meetings: the cards are replaced by the present empty words and sending behaves as today.
- A scope of zero meetings: the count reads "0 meetings", no cards are drawn and sending behaves as today.
- A date range that is not the last 30 days shows its dates in the chip.
- One meeting cited by several passages shows one card with several numbers.
- A stopped or failed answer keeps its steps and offers Try again.
- Switching chats during an answer leaves the request running and the steps on its own chat.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 21/25 | A page, a pane and a split of a large view |
| Risk | 17/25 | Behavior of a much used surface |
| Research | 10/20 | Follow-up field and playback in a pane |
| **Total** | **48/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None.

### Decisions of the planner

- Command-N stays with Start meeting everywhere and New chat gets Shift-Command-O. Reason: one key must not start a recording on one page and a chat on another, and no menu or page shortcut of the app uses the letter O.
- A new chat starts with the scope used last and the first one with all meetings of the last 30 days. Reason: a person usually asks about the same set again and a first question needs meetings to read.
- The floating window stays. Reason: the drawing does not show its removal.
- The suggestions stay the four prepared questions. Reason: the app cannot promise questions about meetings it has not read.
- Play plays inside Chat. Reason: a quote can be checked without losing the conversation.
- "Into a note" goes to the meeting of the only source and with several sources a menu asks which one. Reason: the app must not guess where a line belongs.
- The message count leaves the rows and stands in the row tooltip and VoiceOver label. Reason: the rows follow the drawing and the count is not lost.
- The model button names the model in use. Reason: the drawn name was sample text.
<!-- /ANCHOR:questions -->

---
