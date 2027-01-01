---
title: "Skilled Transcriber app: Meeting chat, chat"
description: "Feature catalog for the meeting chat category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "chat about meetings"
  - "ask a question about saved meetings"
  - "meeting chat composer"
  - "chat screen"
  - "chat scope"
  - "meeting context picker"
  - "choose meetings for a chat"
  - "date range for chat search"
  - "chat quick actions"
  - "prepare a question"
  - "weekly recap question"
  - "draft follow-up prompt"
  - "chat sessions"
  - "reopen a chat"
  - "rename a chat"
  - "delete a chat"
---

# Skilled Transcriber app: Meeting chat, chat

[All features](feature-catalog.md) · [Chat about meetings](#chat-about-meetings) · [Chat scope](#chat-scope) · [Chat quick actions](#chat-quick-actions) · [Chat sessions](#chat-sessions)

---

## Chat about meetings

Use the Chat page to ask a question about your saved meetings and read an answer a model builds from the conversations in the chosen scope. The same conversation runs on the Chat page, in a separate chat window, in the floating Ask panel and in a column beside a finished meeting.

### How it works

#### The page, the window and the floating panel

- A user opens the page with "Chat" in the sidebar. Its page bar carries New chat with Shift-Command-O and Actions, where Open in window reaches the separate chat window.
- The page holds the chat list, the conversation and a right pane with Sources and Settings.
- The separate chat window draws the same conversation beside the library. Its sidebar carries the chat history, search, day groups and item actions.
- `ChatWindowController` opens one non-modal chat window above Skilled Transcriber only, at one remembered frame, and the sidebar Terminal row opens the same window in terminal mode.
- The floating window drags from any point that is not an interactive control through the shared window drag strip behind its content, so typing, text selection, controls and links keep their own mouse events while the remembered frame persists.
- The floating Ask panel in the lower corner of the page draws the same compact Raycast-style surface: a 44 point header, a gray question pill on plain streaming text, and a 44 point composer that grows to six lines behind a plus menu.
- The floating chat panel has the panel corner of 12 and stands 16 over the foot of the page. Its conversation and lists give way to the height of its window.
- Closing the floating chat panel with Escape returns the keyboard to the page under it. The folded composer keeps the draft, its selection and undo history, and switching to Terminal gives the keyboard back too. A streaming answer still takes Escape to stop its answer.
- A Terminal setup page that does not fit closes its gaps first, then rests on whole parts over More below.

#### Asking a question

- The user types a question in the composer and presses Command-Return or the square send button, whose tooltip names `⌘↵` and `↵`.
- Return starts a new line unless an open / or @ list has a match. While such a list has a match, Return chooses the highlighted row and Send is dimmed.
- Escape stops an answer while it streams, and closes the window when idle.
- Find in chat opens from the header search button, from Shift-Command-F, which belongs to no menu item, or from "Find" in the Edit menu and its Command-F while the chat window has the keyboard. Command-F finds in the open chat on the page.
- `MeetingChatCoordinator.send` saves the turn and starts the answer.

#### While the answer streams

- While the answer runs, the newest line of the streaming answer fades at its foot, and `MeetingChatWaitingLabel` shows the phase text such as "Finding meeting context".
- For the phases "Contacting meeting AI", "Writing answer" and "Preparing answer" it shows a changing phrase from `MeetingChatWaitingStatus` instead. A real tool phase keeps its own label.
- The square send button turns into Stop for the length of the request. Reduce Motion removes the fade.
- When the conversation continues below the visible edge, its foot fades under a line that reads 'More below'. Both leave once the end is in view.
- On the page, while an answer streams a step list shows the steps it really ran, and the steps fold away after it.

#### The composer and the plus menu

- The plus is a 24 point button that opens the app's Menu panel with Attach files, Choose meetings, @ Attach a meeting, and Prepare a question and Skills as pages.
- The composer row is centred on one line: the plus, the placeholder, the caret and Send share one centre line, the placeholder takes the editor's own text inset, and the docked composer has the page fill, so list rows never scroll under it.
- On the page the composer stacks scope chips over the field over a tool row with the model in use, Attach and Shortcuts.
- The two-line header title carries the chat title over the model chip with its thinking level.
- The active scope is named by the Meeting context field in the Chat settings inspector and by the meeting chips above the composer.
- The model chip and the chat settings panel are described in [Chat model choice](features--meeting-chat-answers.md#chat-model-choice).
- The book icon beside the settings button opens the skills menu, and the skills menu, the "/" list and the Manage skills sheet are described in [Chat skills](features--meeting-chat-answers.md#chat-skills).

#### A finished answer

- A finished answer appears in a `MeetingChatAnswerView` under its gray question pill.
- A finished answer carries numbered source marks that choose their source in the right pane, Copy and Try again under the newest answer, and up to two follow-up questions when the model returned them.
- `MeetingChatView` marks a change of scope between turns with the turn label or with "Meeting context changed".

#### The column beside a meeting

- On a finished meeting the Ask button and Command-J open the column beside the note where the window has room, and the floating panel where it has not. The menu entry Ask about this meeting still opens the separate window.
- Beside a finished meeting the column at the right edge hosts the same conversation at the side panel width. Its head reads Ask and carries Open in Chat and the close cross.
- Open in Chat opens the Chat page on the same conversation with its draft kept.
- The column draws the named messages, the framed answer, the quoted source under the newest answer with its speaker and Play, the answer actions and the page composer with the chip This meeting.
- A meeting with no conversation shows the two prompts Write a follow-up and Open questions over the composer. A press puts the prompt in the field and sends nothing.
- The meeting rail folds away while the column stands without room for both, and returns on close.
- Where the note column would fall under its least width, Ask opens the floating panel instead and no column is drawn. During a live recording Ask keeps the paths it has today.

#### Into a note

- Under a finished answer on the page and in the column stands Into a note when the answer cites a meeting.
- One cited meeting takes the press itself. Several cited meetings open a menu of them first. An answer that cites none shows no button.
- The press stores one pending suggestion on the turn with the answer words and its first source time of the chosen meeting. The button then reads Pending review. Nothing enters a note before Keep.
- The meeting note shows each pending line below the editor as a card that reads From chat and Pending review, with the line and its time, Keep and Discard. A kind the answer named for itself, such as Risk, stands bold before the line.
- The card stands outside the note text, so copy, export and search never include it.
- Keep appends the line with its time to My notes once and removes the card. It joins the words the editor holds, unsaved words included, and a failed save keeps the card with a sentence that says so.
- Discard removes the card and changes no note.
- A pending line survives a restart. Deleting its chat removes it. Deleting its meeting hides it. Retrying its answer removes it.

#### Panel widths

- The history column has a draggable trailing edge between 180 and 400 points on the Chat page and in the chat window.
- The chat settings panel has a draggable leading edge between 240 and 480 points while it stands docked beside the conversation. The Chat page pane has the same limits while it stands beside the conversation.
- The floating panel itself has a draggable leading edge between 400 and 720 points.
- Each pull previews both sides and the release stores the width in unzoomed points. A double click forgets the stored width and the fluid width returns.
- A wider history still gives way where the conversation would lose its minimum width.

### Limits

- The coordinator refuses a question that runs past its length limit with "Keep your question within 2,000 characters."
- An answer that stopped before its own end is never shown as a finished one.
- When an answer reached the length limit, a chat without native tool calls asks once more for a shorter answer and then says so.
- A stop by a content filter or a refusal gets its own message.
- An answer that the provider broke off asks the person to retry.
- When no meeting AI provider is connected, the view shows "Connect your meeting AI provider in Settings. Your question is saved here."

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-chat-view.swift` | Code | line 68: MeetingChatView draws the shared header, the turns and the composer |
| `native/sources/native-app/chat-popover-chrome.swift` | Code | `ChatHeaderBar`, `ChatMessageView`, `ChatComposerBar` and `ChatHistorySidebar` draw both surfaces |
| `native/sources/native-app/chat-popover-metrics.swift` | Code | `ChatPopoverMetrics` holds the 44 point header, the composer growth cap and the pill limit |
| `native/sources/native-app/chat-window-controller.swift` | Code | `ChatWindowController` opens the separate non-modal chat window at its remembered frame |
| `native/sources/native-app/meeting-chat-coordinator.swift` | Code | `send` reserves the turn and drives the answer |
| `native/sources/native-app/meeting-chat-response-view.swift` | Code | `MeetingChatAnswerView` renders the answer text |
| `native/sources/native-app/dashboard-root-view.swift` | Code | Draws the floating panel card over the action bar of the list screens |
| `native/sources/native-app/chat-docked-column.swift` | Code | Draws the column beside a meeting with its head and the quoted source, and holds the placement rules |
| `native/sources/native-app/chat-note-suggestion.swift` | Code | Draws the Into a note button, the Pending review pill and the card that waits in the note |
| `native/sources/transcriber-core/meeting-chat-models.swift` | Code | Holds the turn, the answer and the question length rule |
| `native/tests/transcriber-tests/meeting-chat-presentation-tests.swift` | Test | Calls `MeetingChatView.attributedAnswer` and `MeetingChatMentionQuery.find` |
| `native/tests/transcriber-tests/meeting-chat-client-tests.swift` | Test | Checks that a cut answer is refused for every provider without native tool calls and gets one shorter try |
| `native/tests/transcriber-tests/chat-popover-layout-tests.swift` | Test | Covers the popover metrics, growth cap, streaming fade, keys, window frame and page retirement |
| `native/tests/transcriber-tests/chat-beside-meeting-tests.swift` | Test | Covers the column routes and widths, the suggestion states on a store of its own and the kept line words |

Origin: upstream

### Related

- [Chat scope](#chat-scope) - Sets which meetings a conversation can search
- [Chat citations](features--meeting-chat-answers.md#chat-citations) - Shows the sources behind each answer

---

## Chat scope

Use the scope picker to choose which saved meetings a chat searches and over which dates. You reach it from the Meeting context picker in the chat settings inspector or from Choose meetings in the composer plus menu, and the sheet itself is titled "Meeting context".

### How it works

#### The Meeting context sheet

- The inspector places the Search saved meetings switch directly beneath the Meeting context picker with the explanation "This chat can search your entire meeting library, including unattached meetings." That permission sits apart from the sources an answer actually uses.
- When that switch is on, the composer shows a search glyph with "Can search all meetings" beside the full meeting chip.
- A single selected meeting draws a waveform beside the inspector's Meeting context label. Multiple meeting chips scroll sideways, fading under a trailing caret while more chips follow.
- A segmented control offers "All saved meetings", "Folder" and "Specific meetings".
- Folder mode lists the folders of the library and adds a note that the folder alone is searched and its subfolders are excluded.
- Specific mode lists meetings with a "Find meetings by title" field, the shared `TranscriberSearchField` with its clear button, and a checkbox per meeting, and it offers "Clear selection" once a meeting is ticked.

#### Dates and applying the scope

- The "Date range" switch adds the "From" and "Through" date pickers, limited by `MeetingChatScopePolicy.dateBounds` to the days from the earliest listed meeting through today.
- A date typed past the other one moves that one along, whether the caret leaves the field or Apply is pressed first.
- Applying calls `MeetingChatCoordinator.setScope` on a saved chat and the coordinator's `setDraftScope` on a new draft, so a draft keeps the chosen scope without a saved chat until its first question registers one. The chat page's settings tab and the chat window sheet share that rule.
- The inspector reports the scope through `scopeLabel`, as "All saved meetings", as the folder name followed by "This folder only", as the title of a single selected meeting or as a count of selected meetings.
- The `@` menu adds a single meeting through `addMeetingToScope` and drops the date limits.
- An unused draft follows the meeting or folder on screen through `MeetingChatScopePolicy.suggestedScope`.

#### The start page chooser

- On a new chat's start page the scope stands under the field in its own row: a trigger that reads "In scope" with "All meetings" and its count, or the selected count, and the chosen things as chips.
- The chips wrap on at most two lines and fold the rest into a +N chip, and both the trigger and the +N chip open an in-window chooser.
- The chooser has a search field, the Meetings, Folders and People tabs with plain counts, one shared checkbox per thing, the selected count and Clear.
- Its rows stand at the control height on the search field inset, with no separators and a hover plate under the pointer. Its height is what the window leaves under the scope row, and only its list scrolls.
- A checked folder or person stands for the meetings it holds, because the stored scope selects all meetings, one folder or chosen meetings.
- Toggles write at once through `setDraftScope` on a draft or `setScope` on a saved chat, and dates stand as they are.

#### Scope chips once a chat has turns

- Once a chat has turns, the Chat page scope stands as chips over the field, one per limit through `ChatPageScopeLogic`: the folder name, or one chip per chosen meeting, or "All saved meetings", then "Last 30 days" or the fixed dates.
- The plus opens the same Meeting context sheet, whose list height and width now follow the window, and the count beside the chips is the number of meetings the scope matches.
- A chip's cross removes only its limit: removing the folder widens to all saved meetings, removing the dates clears them, and removing the last chosen meeting leaves the empty scope.
- Every scope the person chose in the composer is remembered in the settings as `chatLastScope`, and a new chat starts with it.
- Before any scope was used it is all meetings of the last 30 days, and a remembered last 30 days range moves with the day. A draft made from a meeting or a folder keeps that scope.

### Limits

- "Apply" stays disabled while folder mode has no folder.
- A date that cannot be read keeps the sheet open with a line that says so.
- `MeetingChatScopePolicy.validDates` rejects a range that reaches past today.
- "Cancel" closes the sheet without a change.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-chat-scope-picker.swift` | Code | line 8: MeetingChatScopePicker collects the selection and the date range, line 170: MeetingChatScopeChooser is the start page in-window chooser |
| `native/sources/native-app/meeting-chat-view.swift` | Code | line 68: MeetingChatView hosts the start column and its scope row and chooser |
| `native/sources/native-app/meeting-chat-coordinator.swift` | Code | `setScope` and `addMeetingToScope` store the scope on the conversation |
| `native/sources/native-app/meeting-chat-scope-policy.swift` | Code | `suggestedScope`, `validDates` and `dateBounds` bound the choice |
| `native/sources/transcriber-core/meeting-chat-models.swift` | Code | line 7: MeetingChatSelection and line 13: MeetingChatScope carry the value |
| `native/tests/transcriber-tests/meeting-chat-navigation-tests.swift` | Test | Checks `MeetingChatScopePolicy.suggestedScope`, the rejected future range and `MeetingChatScopePresentation.dateLabel` |

Origin: upstream

### Related

- [Chat about meetings](#chat-about-meetings) - Asks and answers questions about saved meetings
- [Chat passage retrieval](features--meeting-chat-answers.md#chat-passage-retrieval) - Finds the passages a question reads

---

## Chat quick actions

Use the quick actions to fill the composer with a prepared question for next steps, decisions, a follow-up email or a weekly recap, so you can review and edit it before sending. You find them on the "Prepare a question" page of the composer's plus menu.

### How it works

- The menu lists the actions by label: "My next steps", "Decisions", "Draft follow-up" and "Weekly recap".
- Selecting one calls `prepare` with the current scope and the configured user name.
- `applyPreparedPrompt` applies the prompt scope and writes the prepared text into the composer. The view then moves focus to the composer.
- "My next steps" needs a name. When the configured name is empty, the app shows the alert "Whose next steps?" with a "Participant name" field and a "Prepare question" button. The prepared question then names the entered participant and asks for assigned next steps with owners and deadlines.
- "Weekly recap" narrows the current date filter to the last seven days and names the start and end dates in the question.
- A new chat also shows four first questions. They stand in one row only where each column has 160 points, else in two rows of two, else in one column of four rows.
- On the Chat page the same four prepared questions stand as suggestion buttons under the heading and the composer, read as the question each one puts in the field, in adaptive columns that stack to one when two no longer fit.

### Limits

- The app does not send the question. A press prepares the question and sends nothing.
- When the current date filter does not overlap the last seven days, Weekly recap prepares the question 'The selected date range does not overlap the past seven days. Adjust the date filter to prepare a weekly recap.' with an empty range (endDateExclusive equals startDate).
- Applying that question is refused with 'Choose a valid date range ending today or earlier.', and the composer keeps its draft.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-chat-quick-action.swift` | Code | line 14: MeetingChatQuickAction declares the prepared prompts and their labels |
| `native/sources/native-app/meeting-chat-view.swift` | Code | line 2579: prepare fills the composer from the selected action |
| `native/sources/native-app/meeting-chat-coordinator.swift` | Code | line 854: applyPreparedPrompt applies the prompt scope and text to the composer |
| `native/tests/transcriber-tests/meeting-chat-exporter-tests.swift` | Test | Checks that "Draft follow-up" sets `isDraft` and that "My next steps" asks for a participant name |
| `native/tests/transcriber-tests/meeting-chat-review-tests.swift` | Test | Checks that a delayed weekly recap prompt does not overwrite a newer chat selection |

Origin: upstream

### Related

- [Chat about meetings](#chat-about-meetings) - Asks and answers questions about saved meetings
- [Chat scope](#chat-scope) - Sets which meetings a conversation can search

---

## Chat sessions

Use the session list to reopen an earlier conversation, rename it or delete it. You meet sessions in the list column of the Chat page, in the chat window's sidebar and in the floating panel's "Conversations" popover. Each saved chat keeps its title, its meeting scope and its turns.

### How it works

#### How a session starts and gets its title

- The first send from an untitled composer creates a session through `createSession` with the title "New chat".
- The store records the meetings of a meeting selection and links an anchor meeting when the scope names a single meeting.
- The first turn then sets the automatic title from the first 64 characters of the question's first non-empty line.
- When an answer completes without insufficient evidence, the app asks the model for a 3 to 7 word title of at most 80 characters and saves it once, replacing the provisional automatic title unless the chat was renamed or the scope changed.

#### The session lists

- The Chat page's list column lists saved sessions the same way, with a "Search chats" field and a wide New chat button over the day groups.
- Each row shows its title and time, and names its message count from `MeetingChatStore.messageCounts` in its tooltip and VoiceOver label.
- Below 620 unzoomed points of content the list folds into a history button in the page bar.
- The chat window's sidebar lists saved sessions with a "Search chats…" field as one-line rows grouped by day (Today, Yesterday, then each earlier day), each with its message count from `MeetingChatStore.messageCounts` and its time.
- The search keeps the chats whose titles hold every word (`ChatIndexLogic`).
- Up and down move the selection, Return opens the chat, and Command-K lists Open chat, Rename (Command-R) and Delete chat (Control-X, after a confirmation).
- Selecting one calls `selectChat`, which shows the conversation while the turns load on the worker.
- The row menu offers "Rename…" and "Delete chat…". Rename stores a manual title, and Delete removes the session and clears its drafts.
- The header "New chat" button clears the selection and starts an untitled composer. The floating panel's clock button opens the same conversations in a popover.

#### The store methods

- `sessions` returns the stored sessions ordered by the last update.
- The `sessions` method with a meeting identifier also returns a chat anchored to or scoped to a meeting or one whose answers used that meeting as evidence.
- `updateSession` moves the context start forward when the scope changes.

### Limits

- A manual rename is never overwritten.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-core/meeting-chat-store.swift` | Code | line 13: MeetingChatStore creates, lists, updates and deletes chat sessions |
| `native/sources/native-app/meeting-chat-coordinator.swift` | Code | line 757: selectChat switches to a session and reloads its turns |
| `native/sources/native-app/chat-popover-chrome.swift` | Code | Draws the window sidebar list under its day group headings and its "Rename…" and "Delete chat…" actions |
| `native/sources/native-app/chat-index-layout.swift` | Code | `ChatIndexLogic` groups the sessions by day (Today, Yesterday, then each earlier day) and keeps the chats whose titles hold every search word |
| `native/tests/transcriber-tests/meeting-chat-store-tests.swift` | Test | Checks that a session, its turn and an edited draft round trip through the store |

Origin: upstream

### Related

- [Chat scope](#chat-scope) - Sets which meetings a conversation can search
- [Chat about meetings](#chat-about-meetings) - Asks and answers questions about saved meetings
