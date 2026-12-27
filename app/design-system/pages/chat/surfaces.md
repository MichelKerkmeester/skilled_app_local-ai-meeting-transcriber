# Surfaces and the meeting column

The question this guide answers: which surfaces host one chat and how each one is laid out.

## In short

- The page, the window, the floating panel and the meeting column share one coordinator.
- They draw the same conversation, steps, sources and composer.
- One chat shows on every surface at once. No surface asks the model twice.

## Panel and window

### Shared frame

- One frame keeps the outer panel card with its lift, hairline and 560 point standard width.
- The panel narrows to the visible content column less a 16 point gutter on each side.
- The composer draws no field fill or edge of its own inside the panel, since the card is the field.
- The header is 44 points high: history or the sidebar toggle, New chat, the title, find and the Skills and Settings group.
- Icon controls are 32 point squares at `cornerMedium`. They are unfilled at rest with a hover fill and a selected fill while pressed.
- Only the Skills and Settings group sits on the soft chip plate.
- The title line shows the chat title over separate model and scope buttons. The model line keeps its width and the scope truncates first, with a dot between the two.

### Window specifics

- The chat window is a non-modal separate window at one remembered frame.
- Its sidebar carries search, day groups and the same item actions and keys.
- Its narrow action bar names the count and Actions only.
- With no saved chat the pane shows one plain line while the sidebar draws the full empty state.
- The terminal face takes the whole window without the sidebar.
- Find in chat opens from the header search button, Shift-Command-F or Edit Find while the window has the keyboard.

## Chat page

- The page's first row is the action bar with the chat glyph and Chat, New chat with `Shift-Command-O`, then Actions.
- Open in window stands in Actions. The window is also reachable from a meeting's Ask and the Ask button of Settings, Models and Shortcuts.
- The list column is the history sidebar in page form with framed search and a wide New chat button.
- It groups chats by day. Each list row shows its title and time on one line.
- The message count stands in its tooltip and VoiceOver label.
- The page's right pane has Sources and Settings tabs. Settings hosts the chat settings inspector.
- The pane stands on the page ground with one line at its leading edge.

## The column beside a meeting

### Head and room

- A finished meeting carries the same conversation at its trailing edge, drawn by `ChatDockedColumnView` over `MeetingChatView`.
- Its head reads Ask, then Open in Chat and a close cross.
- Open in Chat opens the Chat page on the same conversation with its draft kept.
- Ask and Command-J open the column where the room keeps the note column at its least width.
- The rail folds first while the column stands without room for both and returns on close.
- Below that room Ask opens the floating panel and draws no column.
- The rail's menu entry Ask about this meeting still opens the separate window.
- A live meeting keeps the window key and its panel button.

### Composer and placeholder

- The thread and composer share 12 point edges. The one meeting chip reads This meeting with its count.
- The docked placeholder reads `Ask about this meeting…`.

### Quoted source and empty conversation

- Under the newest answer the referenced passage stands in `ChatDockedQuoteView` with its speaker and time.
- Its Play button plays from that place, Pause on a second press and Play resumes from there.
- A meeting with no conversation shows `Write a follow-up` and `Open questions` over the composer.

## Related

- [Chat](../chat/README.md)
- [Composer and meeting scope](./composer.md)
- [Answers, sources and note suggestions](./answers.md)
