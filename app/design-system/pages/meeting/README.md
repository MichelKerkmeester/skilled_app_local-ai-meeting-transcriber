# Meeting

One meeting shows its notes, transcript, player and people.

![Meeting](./screenshots/04m-meeting-notes-1440.png)

| Fact | Value |
|---|---|
| Opens from | Meetings list, Return |
| Main code | [`meeting-detail-view.swift`](../../../native/sources/native-app/meeting-detail-view.swift) |
| Words | [`meeting-copy.swift`](../../../native/sources/native-app/meeting-copy.swift), [`meeting-people-copy.swift`](../../../native/sources/native-app/meeting-people-copy.swift), [`meeting-player-copy.swift`](../../../native/sources/native-app/meeting-player-copy.swift), [`notes-copy.swift`](../../../native/sources/native-app/notes-copy.swift) |

## What you can do

- Edit the title, folder, template and people, and mark the meeting Do not share.
- Write and format notes that save as you type.
- Tick action items and jump to a note section.
- Read, find, play and edit the transcript.
- Name a speaker or split one line from their voice.
- Play the recording, change speed and skip silence.
- Show a screen clip and keep it beside the meeting.
- Copy or export notes and ask the meeting chat.

## Layout

| Area | Holds | Built from |
|---|---|---|
| Action bar | Page title, saved status, Copy, Ask and Actions | [Action bar](../../components/organisms/action-bar/README.md) |
| Path bar | Back, forward and the path to the meeting | [Path bar](../../components/organisms/path-bar/README.md) |
| Header | Title, date, length, folder, people, Template, Export and the Do not share sign | [Page bar](../../components/molecules/page-bar/README.md) |
| Player card | Transport, waveform, speed, skip silence and lanes | [Recording bar](../../components/organisms/recording-bar/README.md) |
| Notes pane | Editable notes beside the outline and details rail | [Markdown block](../../components/organisms/markdown-block/README.md) |
| Transcript pane | Find bar, speaker turns and foot player | [Transcript turn](../../components/molecules/transcript-turn/README.md) |
| Details rail | People, facts, chapters and related meetings | [Context rail](../../components/organisms/context-rail/README.md) |
| Action panel | Meeting, recording, notes, organize and delete actions | [Action panel](../../components/organisms/action-panel/README.md) |

## Window width

| Width | What changes |
|---|---|
| Under 760 points | One pane shows Notes or Transcript, the outline folds and the rail hides. |
| Under 600 points high | The header tightens and the closed video line moves into the head. |
| Under 480 points | The transcript uses a compact speaker column and lanes show faces only. |
| Under 400 points of note width | The outline folds into an In this note menu. |
| Under 1040 points | A refused capture mode moves from the bar to a warning notice. |
| Live recording | The notices under the bar start on the title edge and end on the page gutter. |

## States

| State | What shows | Picture |
|---|---|---|
| Live recording | Recording bar, My notes and the live transcript. | [View](./screenshots/07m-meeting-recording-1440.png) |
| Paused | Paused state with Resume and the resting wave. | [View](./screenshots/09-meeting-recording-paused.png) |
| Processing | Progress banner, My notes and Back to meetings. | [View](./screenshots/10m-meeting-processing-1440.png) |
| Notes tab | Editable notes, outline and details rail. | [View](./screenshots/04m-meeting-notes-1440.png) |
| Transcript tab | Speaker turns, find bar and foot player. | [View](./screenshots/05m-meeting-transcript-1440.png) |
| Proof pane | Lines around a time link replace the details rail. | [View](./screenshots/04-notes-proof.png) |
| Transcript edit | A text editor replaces the transcript with Done. | [View](./screenshots/05-meeting-transcript.png) |
| Failed | Recovery notice with Re-transcribe and My notes. | - |
| No recording | Transcript rows and find stand without a player. | [View](./screenshots/05-transcript-no-recording.png) |
| Empty notes | No notes for this meeting with an Add notes action. | - |

## Rules

### Notes

- Notes save while you type and read Saved on this Mac when written.
- The AI notes and My notes switch picks the notes that copy and export follow.
- A task tick changes one bullet marker and leaves every other line as it was.
- Regenerate rewrites the notes and Restore previous notes puts the earlier copy back.
- Add to notes appends the playing line or find match as a quote.

### Transcript

- The speaker gutter keeps one column from 84 to 128 points wide.
- A speaker pick names every line of that voice or only this line.
- Find searches turns, counts matches and filters by speaker.
- Edit transcript saves after one second and at Done.
- Related meetings stand in the Related menu on the transcript tab line.

### Player

- Play, pause and the 15 second back and forward buttons share one player.
- The speed choices are 1×, 1.25×, 1.5× and 2×.
- Skip silence passes quiet runs of two seconds or more.
- A chosen lane plays only that speaker and says Playing only their name.
- Space plays or pauses unless a text field holds the keyboard.
- Starting audio pauses video and starting video pauses audio.

### People and related

- The header people count opens the people list and Edit people.
- The People sheet adds a name, a contact or a new contact and finds participants.
- Suggestions appear as compact rows with an evidence button and Add or dismiss.
- The app checks evidence before it suggests a name.
- The sheet always says that AI may send part of this meeting to the provider.
- A result message names partial coverage when the reviewed text was cut.
- Related meetings list shared people first and then the meeting folder.
- A related meeting shows its whole title, with the day, time and length under it.

### Notes beside the details

- The details rail holds people, facts, chapters and the recording.
- On a narrow page Details follows the note at the page's gap, however short the note is.
- An open menu of the note lies over the right column and its drag handle.
- A typed slash has no words to color, so the menu says Choose words first.

## Keyboard and VoiceOver

### Keyboard

- `Option-Command-1` and `Option-Command-2`: show Notes or Transcript.
- `Shift-Command-C`: copies the notes or the transcript.
- `Command-K`: opens the action panel.
- `Command-J`: opens the meeting chat.
- `Command-F`: moves to the transcript find field when a transcript stands.
- `Space`: plays or pauses the recording.
- `Command-R`: renames the meeting. `Control-Command-R`: regenerates the summary.
- `Command-T`: changes the template.

### VoiceOver

- The tabs read Notes or transcript.
- The people count reads how many people and that it opens the list.
- The keep audio control reads Kept or Not kept.
- The speaker picker reads Who is and the chosen speaker name.
- The waveform is named Recording waveform.
- A lane reads its speaker, turn count and Play only this speaker.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-words.md)
- A picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-a-picture.md)

## More about this page

- [Notes](notes.md)
- [Transcript](transcript.md)
- [Player](player.md)
