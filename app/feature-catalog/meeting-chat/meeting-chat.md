---
title: "Chat about meetings"
description: "The Chat page answers questions about saved meetings with a model that reads the conversations in the chosen scope."
trigger_phrases:
  - "chat about meetings"
  - "ask a question about saved meetings"
  - "meeting chat composer"
  - "chat screen"
version: 1.0.0.0
---

# Chat about meetings

## 1. OVERVIEW

The Chat page answers questions about saved meetings with a model that reads the conversations in the chosen scope, and the separate chat window draws the same conversation beside the library.

A user opens the page with "Chat" in the sidebar. Its page bar carries New chat with Shift-Command-O and Actions, where Open in window reaches the separate chat window. On a finished meeting the Ask button and Command-J open the column beside the note where the window has room, and the floating panel where it has not. The menu entry Ask about this meeting still opens the separate window. The page holds the chat list, the conversation and a right pane with Sources and Settings. The floating Ask panel in the lower corner of the page draws the same compact Raycast-style surface: a 44 point header, a gray question pill on plain streaming text, and a 44 point composer that grows to six lines behind a plus menu. The window's sidebar carries the chat history, search, day groups and item actions.

---

## 2. HOW IT WORKS

The user types a question in the composer and presses Command-Return or the square send button, whose tooltip names `⌘↵` and `↵`. Return starts a new line unless an open / or @ list has a match. While such a list has a match, Return chooses the highlighted row and Send is dimmed. Escape stops an answer while it streams, and closes the window when idle. Find in chat opens from the header search button, from Shift-Command-F, which belongs to no menu item, or from "Find" in the Edit menu and its Command-F while the chat window has the keyboard. The coordinator refuses a question that runs past its length limit with "Keep your question within 2,000 characters."

`MeetingChatCoordinator.send` saves the turn and starts the answer. While the answer runs, the newest line of the streaming answer fades at its foot, and `MeetingChatWaitingLabel` shows the phase text such as "Finding meeting context". For the phases "Contacting meeting AI", "Writing answer" and "Preparing answer" it shows a changing phrase from `MeetingChatWaitingStatus` instead. A real tool phase keeps its own label. The square send button turns into Stop for the length of the request. Reduce Motion removes the fade. When the conversation continues below the visible edge, its foot fades under a line that reads 'More below'. Both leave once the end is in view.

The plus is a 24 point button that opens the app's Menu panel with Attach files, Choose meetings, @ Attach a meeting, and Prepare a question and Skills as pages. The composer row is centred on one line: the plus, the placeholder, the caret and Send share one centre line, the placeholder takes the editor's own text inset, and the docked composer has the page fill, so list rows never scroll under it. The two-line header title carries the chat title over the model chip with its thinking level. The active scope is named by the Meeting context field in the Chat settings inspector and by the meeting chips above the composer. The model chip and the chat settings panel are described in [chat-model-picker.md](chat-model-picker.md). The book icon beside the settings button opens the skills menu, and the skills menu, the "/" list and the Manage skills sheet are described in [chat-skills.md](chat-skills.md). `ChatWindowController` opens one non-modal chat window above Skilled Transcriber only, at one remembered frame, and the sidebar Terminal row opens the same window in terminal mode. The floating window drags from any point that is not an interactive control through the shared window drag strip behind its content, so typing, text selection, controls and links keep their own mouse events while the remembered frame persists.

On the page the composer stacks scope chips over the field over a tool row with the model in use, Attach and Shortcuts. While an answer streams a step list shows the steps it really ran, and the steps fold away after it. A finished answer carries numbered source marks that choose their source in the right pane, Copy and Try again under the newest answer, and up to two follow-up questions when the model returned them. Command-F finds in the open chat on the page.

Beside a finished meeting the column at the right edge hosts the same conversation at the side panel width. Its head reads Ask and carries Open in Chat and the close cross. Open in Chat opens the Chat page on the same conversation with its draft kept. The column draws the named messages, the framed answer, the quoted source under the newest answer with its speaker and Play, the answer actions and the page composer with the chip This meeting. A meeting with no conversation shows the two prompts Write a follow-up and Open questions over the composer. A press puts the prompt in the field and sends nothing. The meeting rail folds away while the column stands without room for both, and returns on close. Where the note column would fall under its least width, Ask opens the floating panel instead and no column is drawn. During a live recording Ask keeps the paths it has today.

Under a finished answer on the page and in the column stands Into a note when the answer cites a meeting. One cited meeting takes the press itself. Several cited meetings open a menu of them first. An answer that cites none shows no button. The press stores one pending suggestion on the turn with the answer words and its first source time of the chosen meeting. The button then reads Pending review. Nothing enters a note before Keep. The meeting note shows each pending line below the editor as a card that reads From chat and Pending review, with the line and its time, Keep and Discard. A kind the answer named for itself, such as Risk, stands bold before the line. The card stands outside the note text, so copy, export and search never include it. Keep appends the line with its time to My notes once and removes the card. It joins the words the editor holds, unsaved words included, and a failed save keeps the card with a sentence that says so. Discard removes the card and changes no note. A pending line survives a restart. Deleting its chat removes it. Deleting its meeting hides it. Retrying its answer removes it.

A finished answer appears in a `MeetingChatAnswerView` under its gray question pill. `MeetingChatView` marks a change of scope between turns with the turn label or with "Meeting context changed". An answer that stopped before its own end is never shown as a finished one. When it reached the length limit, a chat without native tool calls asks once more for a shorter answer and then says so. A stop by a content filter or a refusal gets its own message. An answer that the provider broke off asks the person to retry. When no meeting AI provider is connected, the view shows "Connect your meeting AI provider in Settings. Your question is saved here."

The floating chat panel has the panel corner of 12 and stands 16 over the foot of the page. Its conversation and lists give way to the height of its window. Closing the floating chat panel with Escape returns the keyboard to the page under it. The folded composer keeps the draft, its selection and undo history, and switching to Terminal gives the keyboard back too. A streaming answer still takes Escape to stop its answer. A Terminal setup page that does not fit closes its gaps first, then rests on whole parts over More below.

The history column has a draggable trailing edge between 180 and 400 points on the Chat page and in the chat window. The chat settings panel has a draggable leading edge between 240 and 480 points while it stands docked beside the conversation. The Chat page pane has the same limits while it stands beside the conversation. The floating panel itself has a draggable leading edge between 400 and 720 points. Each pull previews both sides and the release stores the width in unzoomed points. A double click forgets the stored width and the fluid width returns. A wider history still gives way where the conversation would lose its minimum width.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meeting-chat-view.swift` | Handler | line 40: MeetingChatView draws the shared header, the turns and the composer |
| `native/sources/native-app/chat-popover-chrome.swift` | Handler | `ChatHeaderBar`, `ChatMessageView`, `ChatComposerBar` and `ChatHistorySidebar` draw both surfaces |
| `native/sources/native-app/chat-popover-metrics.swift` | Shared | `ChatPopoverMetrics` holds the 44 point header, the composer growth cap and the pill limit |
| `native/sources/native-app/chat-window-controller.swift` | Handler | `ChatWindowController` opens the separate non-modal chat window at its remembered frame |
| `native/sources/native-app/meeting-chat-coordinator.swift` | Shared | `send` reserves the turn and drives the answer |
| `native/sources/native-app/meeting-chat-response-view.swift` | Shared | `MeetingChatAnswerView` renders the answer text |
| `native/sources/native-app/dashboard-root-view.swift` | Handler | Draws the floating panel card over the action bar of the list screens |
| `native/sources/native-app/chat-docked-column.swift` | Handler | Draws the column beside a meeting with its head and the quoted source, and holds the placement rules |
| `native/sources/native-app/chat-note-suggestion.swift` | Handler | Draws the Into a note button, the Pending review pill and the card that waits in the note |
| `native/sources/transcriber-core/meeting-chat-models.swift` | Shared | Holds the turn, the answer and the question length rule |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-chat-presentation-tests.swift` | Automated test | Calls `MeetingChatView.attributedAnswer` and `MeetingChatMentionQuery.find` |
| `native/tests/transcriber-tests/meeting-chat-client-tests.swift` | Automated test | Checks that a cut answer is refused for every provider without native tool calls and gets one shorter try |
| `native/tests/transcriber-tests/chat-popover-layout-tests.swift` | Automated test | Covers the popover metrics, growth cap, streaming fade, keys, window frame and page retirement |
| `native/tests/transcriber-tests/chat-beside-meeting-tests.swift` | Automated test | Covers the column routes and widths, the suggestion states on a store of its own and the kept line words |

---

## 4. SOURCE METADATA

- Group: Meeting chat
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `meeting-chat/meeting-chat.md`
- Origin: upstream

Related references:
- [chat-scope.md](chat-scope.md) - Sets which meetings a conversation can search
- [chat-citations.md](chat-citations.md) - Shows the sources behind each answer
