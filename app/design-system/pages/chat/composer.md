# Composer and meeting scope

The question this guide answers: how the chat composer works and how a conversation chooses its meetings.

## In short

- Every surface keeps one native editor mounted, so drafts, selection and undo survive.
- The composer is one 44 point row that grows to six lines and then scrolls inside 144 points.
- The scope decides which saved meetings a conversation can search.
- Attachments keep their originals in place.

## The composer

### Row and growth

- At rest the composer is one 44 point row around the native editor.
- Focus, a nonempty draft, a running answer or an open list expands it to six lines.
- Each extra line adds one line of editor space. Past six lines it scrolls inside 144 points.
- The plus and Send are 24 point squares. They sit level with the last line of a grown draft.
- The placeholder takes the editor's own text inset, so it sits on the caret line.
- The composer takes no focus ring. The caret marks focus.
- The placeholder shortens before it clips.

### Placeholders

- The window and panel read `Ask a question…`.
- A new page chat reads `Ask about these meetings…`. A chat with turns reads `Ask a follow-up…`.
- The docked meeting column reads `Ask about this meeting…`.

### Menu and actions

- The plus opens the Menu panel with Attach files, Choose meetings, `@` Attach a meeting, Prepare a question and Skills as pages.
- The hint line is gone. The send tooltip names `⌘↵` and `↵`.
- Send and Stop share one 32 point slot. Stop rests on the selected surface plate with its square and word.
- While a `/` or `@` list has a match, Return chooses its row and Send dims.
- Command-Return sends. Return starts a new line when no list has a match.
- A question longer than 2,000 characters is refused with `Keep your question within 2,000 characters.`

## The page composer card

- Once a chat has turns, the page draws one framed card.
- Inside it stand the scope chips over the field over a tool row.
- The scope row holds one removable chip per limit, the scope plus, a rule and the matching count.
- Chips are words alone without a glyph. Removing the folder widens to all saved meetings.
- Removing the last chosen meeting leaves the empty scope.
- The tool row holds the model in use, Attach and Shortcuts. Each trims its word first, then keeps its glyph, before the model name ends in an ellipsis.
- The window and panel host the same card, with only their chips over the field. Their model and scope stay in the header and the plus menu.

### The start page

- A new chat stands in one column of at most 720 points, centred in the page with room over and under it. A column taller than the page scrolls from the top.
- The column holds the title, the field, the scope row, four suggestions and the three last chats.
- The field card is one surface with no rule over its tool row. The field row is taller than the conversation field.
- Its tool row holds the attach plus and the model in use at the left, and Shortcuts and Send at the right.
### Scope and suggestions

- The scope row trigger reads `In scope` with the choice state.
- Chosen things stand as chips on at most two lines, then a +N chip. Both open the chooser.
- Suggestion cards show a short question over the meeting title. A press fills the field with the full question naming that meeting.
- Cards in one row share one height.
- With no meetings, no suggestion stands. Record a meeting first stands with a Start meeting button, and the field reads Ask a question.
- No suggestion sends or waits for a model.

## Meeting scope

### The start chooser

- The start page chooser stands inside the window under the scope row.
- It has search, the Meetings, Folders and People tabs with plain counts, one checkbox per thing, the selected count and Clear.
- Rows stand at the control height with room over and under. The list, the tabs, the search field and the foot share one inset.
- No separator stands between rows. A checked row takes the selected plate and a row under the pointer takes the hover plate.
- Its list scrolls inside the height the window leaves.
- A checked meeting stands for itself. A checked folder or person stands for the meetings it holds.
- An empty choice is all meetings. Toggles write at once, with no Apply step.

### The sheet picker

- The scope sheet picker is titled `Meeting context`. It offers All saved meetings, Folder and Specific meetings.
- Settings and the other surfaces keep the sheet, and its list height follows the window.
- Folder mode lists folders and says the folder alone is searched without subfolders.
- Specific mode lists meetings with a Find field and one checkbox per meeting, plus Clear selection.
- The Date range switch adds From and Through date pickers limited to saved history through today.
- Apply stays disabled while Folder mode has no folder. Cancel closes without a change.

### Starting scope and inspector

- A new chat starts with the scope used last under `chatLastScope`.
- Before any scope was used it is all saved meetings of the last 30 days. That range moves with the day.
- The inspector holds the Search saved meetings switch under Meeting context, with the help `This chat can search your entire meeting library, including unattached meetings.`
- A single meeting row shows a waveform beside the Meeting context label. Several chips scroll sideways.

## Attachments and privacy

- Attach originals stay in place. The selected provider receives images and only document pages requested through tools.
- On-device Gemma reads document text locally.
- The attachment note keeps the shared 12 point helper size.
- The chat settings inspector holds Meeting context, Search saved meetings, Model, Thinking, Creativity, Instructions and the privacy callout.
- Instructions save a moment after typing pauses. Reset restores defaults.
- Use for new chats saves the chat's settings as the default.

## Related

- [Chat](../chat/README.md)
- [Surfaces and the meeting column](./surfaces.md)
- [Skills menu and described lists](./skills.md)
