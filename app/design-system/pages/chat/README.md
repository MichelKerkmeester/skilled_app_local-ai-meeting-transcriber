# Chat

The Chat page answers questions about saved meetings and shares one conversation across its surfaces.

![Chat](./screenshots/19-chat-window.png)

| Fact | Value |
|---|---|
| Opens from | Sidebar Chat row, meeting Ask button, `Command-J` |
| Main code | [`chat-page-view.swift`](../../../native/sources/native-app/chat-page-view.swift) |
| Conversation | [`meeting-chat-view.swift`](../../../native/sources/native-app/meeting-chat-view.swift) |
| Layout | [`chat-popover-chrome.swift`](../../../native/sources/native-app/chat-popover-chrome.swift) |
| Words | [`chat-copy.swift`](../../../native/sources/native-app/chat-copy.swift) |

## What you can do

- Ask a question about saved meetings and follow up.
- Choose the meeting scope from chips or the scope picker.
- Attach files or meetings with `@` and choose a skill with `/`.
- Pick a prepared question, the model and the chat settings.
- Watch the steps an answer ran and read its cited sources.
- Open a cited passage in its meeting, or copy or try an answer again.
- Turn an answer into a note for a cited meeting.
- Open the chat window or the column beside a meeting.

## Layout

| Area | Holds |
|---|---|
| Page bar | Chat glyph, New chat, Chats, Sources and Actions |
| List column | Search chats, New chat button and day groups of saved chats |
| Conversation | Question pills, answers, steps, actions and follow-ups |
| Right pane | Sources tab with cited meetings and Settings tab |
| Composer card | Scope chips, field, Send and a tool row with model, Attach and Shortcuts |

- The conversation column caps at 752 points. The list and right pane take the shared fluid side lengths.
- The chat window keeps its own history sidebar, header and composer.
- The floating panel is at most 560 points wide and sits above the action bar.
- A meeting's column takes 284 to 344 points at the trailing edge.

## Window width

| Width | What changes |
|---|---|
| Under 904 content points | The right pane folds into a Sources button and opens over the conversation |
| Under 620 content points | The chat list folds into a Chats button |
| Under 988 window points | Chat settings overlays the conversation instead of docking |
| Under 560 window points | The window history gives way and recent chats stand in a menu |

## States

| State | What shows |
|---|---|
| Empty chat | `What do you want to know?`, four prepared questions and scope cards |
| Empty window | Empty chat title and guide, with one plain line in the history |
| Streaming | The answer fades at its newest line, with Stop in place of Send and live steps |
| Pending | A phase label such as `Finding meeting context` or `Writing answer` |
| No provider | `Connect your meeting AI provider in Settings. Your question is saved here.` and Open Settings |
| No saved chats | `No chats yet` in the window sidebar or the page invitation |
| No chart match | `No matching chats` with a short hint |
| Find in chat | Matched words tinted, turn count and next match |

## Rules

- One chat shows on every surface at once and no surface asks the model twice.
- Sending saves the turn first. While an answer streams, Escape stops it.
- An answer that is stopped, failed or still pending never reads as finished.
- An older finished answer shows no steps, no actions and no follow-ups.
- Steps come only from tool activities the app really ran.
- Attach originals stay in place. The selected provider receives images and only the document pages requested.
- With on-device Gemma, document text is read locally.
- A chat title is set from the first question. A manual rename is never overwritten.

## Keyboard and VoiceOver

- `Command-Return`: sends. Return starts a new line or chooses an open `/` or `@` row.
- Escape: stops a streaming answer, closes find, or closes the window when idle.
- `Shift-Command-F` or `Command-F` on the page: Find in chat.
- `Command-K`: Actions. `Command-J`: the separate chat window.
- `Option-Command-M`: opens the model picker. `Option-Command-I`: chat settings.
- `Shift-Command-O`: New chat on the Chat page.
- VoiceOver reads the answer text, each step with its state, each source mark and the source cards.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/recipes/change-words.md)
- Picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/recipes/change-a-picture.md)

## More about this page

- [Surfaces and the meeting column](./surfaces.md)
- [Composer and meeting scope](./composer.md)
- [Skills menu and described lists](./skills.md)
- [Answers, sources and note suggestions](./answers.md)
