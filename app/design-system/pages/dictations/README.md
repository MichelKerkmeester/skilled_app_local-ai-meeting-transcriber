# Dictations

Dictations lists every dictation as a feed and recovers failed recordings.

![Dictations](./screenshots/15-dictations-feed.png)

| Fact | Value |
|---|---|
| Opens from | Sidebar, Command-5 |
| Main code | [`dictations-view.swift`](../../../native/sources/native-app/dictations-view.swift) |
| Words | [`dictations-copy.swift`](../../../native/sources/native-app/dictations-copy.swift) |

## What you can do

- Search dictations and filter by app, date range and source.
- Copy a dictation or paste it into the app in front.
- Play kept sound and stop it.
- Improve writing, show the original or undo the change.
- Make a note in a folder from a dictation.
- Show details and the computer-use trace.
- Delete a dictation with confirmation.
- Recover, retry or discard a failed recording.

## Layout

| Area | Holds | Built from |
|---|---|---|
| Action bar | Dictations title, count, Copy, Paste, Show details, Ask and Actions | [Action bar](../../components/organisms/action-bar/README.md) |
| Setup notice | Format words per app tip or sync card with Set up | [Notice](../../components/molecules/notice/README.md) |
| Search row | Search field, app scope, date range and source chips | [Search bar](../../components/molecules/search-bar/README.md) |
| Day groups | Day heading with dictation and word counts | [Section header](../../components/molecules/section-header/README.md) |
| Feed row | Time, app, full text, word count, Play and Copy columns | [List row](../../components/molecules/list-row/README.md) |
| Failed section | Recordings to recover with Retry locally and Discard | [Notice](../../components/molecules/notice/README.md) |
| Suggestion card | Pending or proposed writing improvement under the row | [Card](../../components/organisms/card/README.md) |
| Action panel | Row actions and Dictations commands | [Action panel](../../components/organisms/action-panel/README.md) |

## Window width

| Width | What changes |
|---|---|
| Below 820 points | The word count column hides. |
| Below 680 points | Time and app move above the text. |
| Below 560 points | Play and Copy take their own row under the text. |

## States

| State | What shows | Picture |
|---|---|---|
| Empty | Dictate into any text field with the gesture row and Change shortcut. | [View](./screenshots/16-dictations-empty.png) |
| Feed | Day groups with full dictation rows. | [View](./screenshots/15-dictations-feed.png) |
| Search | Matches highlighted and the total in the search bar. | [View](./screenshots/15d-dictations-search-counts.png) |
| No match | No dictations match with Clear search. | - |
| Filter miss | No dictations match these filters with Clear filters. | - |
| Setup notice | Format words per app tip with Set up and close. | [View](./screenshots/15c-dictations-sync-notice.png) |
| Action panel | Row actions then Dictations commands. | [View](./screenshots/15b-dictations-action-panel.png) |
| Failed recording | Recordings to recover with reason, transcript and player. | - |
| Missing permission | Microphone access is off with Open Microphone settings. | - |

## Rules

### Feed

- The feed groups dictations by day with a count and word figure per day.
- Return or Command-C copies the shown text of the chosen row.
- A dictation with kept sound shows Play and plays one sound at a time.
- Show details opens the full text and any computer-use trace.
- Delete asks first and removes the dictation and its kept sound.
- Leaving the page stops a playing dictation.

### Paste and notes

- Paste into the app in front works with Command-Return.
- Paste falls back to the clipboard when no other app takes the front.
- Improve writing asks before a hosted model receives the text.
- Accepting an improvement shows Show original and Undo.
- Into a note adds the dictation to a folder as a note.
- A second note asks for confirmation before it runs.

### Failed recordings

- A failed recording stands in Recordings to recover above the feed.
- Retry needs a local transcription model and shows progress with Cancel.
- Cancel keeps the recording, and Discard asks before removing it.
- Show recording in Finder reveals the recovered audio file.
- Retry stays off while a recovery, import or meeting job runs.

### Setup

- Format words per app adjusts case and final period only and never changes tone.
- Closing the setup tip quiets the slot for the session, while Setup stays in Actions.
- A failed iCloud sync shows a notice with Try again and takes priority.

## Keyboard and VoiceOver

### Keyboard

- `Command-5`: opens Dictations.
- `Command-C`: copies the chosen dictation.
- `Command-Return`: pastes into the app in front.
- `Command-Y`: shows or hides details.
- `Command-J`: opens the Ask chat.
- `Command-K`: opens the action panel.
- `Control-X`: deletes the chosen dictation.
- `Return`: copies the chosen dictation or adds the review item.

### VoiceOver

- A feed row reads its time, app, full text, word count and duration.
- Play reads Play sound or Stop sound, and Copy reads Copy.
- The empty gesture row reads the whole hold or press instruction.
- The failed row caret reads its day and Expanded or Collapsed.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-words.md)
- A picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-a-picture.md)
