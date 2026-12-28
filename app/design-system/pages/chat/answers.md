# Answers, sources and note suggestions

The question this guide answers: what shows under a chat answer, how citations open and how an answer becomes a note.

## In short

- A finished answer carries numbered source marks and opens its sources in a pane or popover.
- The actions under the newest answer are Copy and Try again, then up to two follow-ups.
- Into a note appears when an answer cites a meeting.
- Quill answers live in the notch with Copy, New conversation and Follow up.

## Steps and answer actions

### Steps

- While a streamed answer runs, `ChatStepListView` shows the steps the app really ran.
- A done step shows a green check in a ring. The running step is white with its spinner.
- Steps join with a thin line. Done steps use secondary ink.
- Counts come from the turn's coverage: meetings searched and meetings read.
- Finished steps fold into a Research disclosure after the answer.
- Older answers show no steps.

### Answer actions

- Under the newest finished answer stand Copy and Try again through `ChatAnswerActionsView`.
- Up to two follow-up questions stand through `ChatFollowUpsView` when the model returned them.
- Try again asks first when the turn holds an edited draft.
- Export stands in the answer's context menu and in page Actions.
- A stopped or failed answer keeps Try again. An older finished answer shows neither.

## Sources and citations

### Sources pane

- A finished answer carries numbered plate marks in citation order on the Chat page.
- A mark takes the selected plate only when its source is chosen. The plate shows the bare number without brackets.
- The answer stands framed in the callout role under its Transcriber name row, day divider and assistant mark.
- The panel and window keep their plain answer with no name rows.
- Pressing a mark or card chooses that source in `ChatSourcePane`.
- The Sources pane lists one card per source meeting with its number, date, time, length, speaker and quoted passage.
- A source from notes or a title, or a meeting with no recording, shows no time and no Play.
- The passage offers Play from its place in the recording and Open in the meeting.

### Streaming sources

- While an answer streams, the pane lists the meetings its tool results have really read.
- Until any source is read, the pane shows the line that source numbers appear when the answer is ready.
- `@` attaches a single meeting through the mention menu. It narrows the scope to attached meetings and clears date filters.

### Citation popover

- The answer text carries one card per cited meeting with its number in its plate.
- Pressing a mark opens its citation popover, with source kind, meeting title, date, excerpt and Open in meeting.
- A changed source shows `This source changed since the answer was written.`
- A missing source shows `This source is no longer available.`
- A renamed speaker reaches the shown excerpt on the next display.

## Into a note

### The pending card

- Under a finished answer on the page and in the column stands Into a note when the answer cites a meeting.
- One cited meeting takes the press itself. Several open the shared Menu panel with one row per meeting.
- After the press the button reads `Pending review` as a quiet pill with the file glyph.
- The press stores one pending suggestion on the turn with the answer words and the chosen meeting's first source time.
- A meeting note shows pending lines under the editor in `ChatNoteSuggestionCard`.
- The card reads From chat and Pending review, with the line and its time, then Keep and Discard.
- A kind the answer named stands bold before the line. The card stands outside the note text.

### Keep and Discard

- Keep appends the line to My notes once and removes the card.
- It joins the words the editor holds, unsaved words included.
- A failed save keeps the card and says so.
- Discard removes the card and changes no note.
- A pending line survives a restart. Deleting its chat, meeting or answer removes it.

## Quill conversation answers

### Panel

- A Quill answer is content-sized and uses the existing feather asset.
- The panel width and origin match the visible notch bar, with 16 point padding.
- The question and answer gap is 10 points. The footer sits 26 points below and is separated by 12 points.
- Height stays between 96 and 420 points. Longer answers scroll.
- Question text uses 12 point helper typography. The answer uses 14 point body with the shared Markdown renderer.

### Actions

- Copy confirms success and Follow up starts hands-free capture.
- The shortcut keeps hold and release semantics.
- Dismiss clears active context and New conversation starts fresh.
- Background recognition shows no partial text while recording.

## Related

- [Chat](../chat/README.md)
- [Surfaces and the meeting column](./surfaces.md)
- [Composer and meeting scope](./composer.md)
