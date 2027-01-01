# People

People lists every stored voice and person and edits their details.

![People](./screenshots/12-people.png)

| Fact | Value |
|---|---|
| Opens from | Sidebar, Command-3 |
| Main code | [`people-view.swift`](../../../native/sources/native-app/people-view.swift) |
| Words | [`people-copy.swift`](../../../native/sources/native-app/people-copy.swift) |

## What you can do

- Search people and filter Everyone, Named voices or Unnamed voices.
- Sort by any column and read the table sections.
- Rename a person or edit their email in place.
- Play a voice sample or stop it.
- Open a person's card, details, timeline and voice tabs.
- Tick open tasks and add notes on the card.
- Edit typed details such as work, contact and languages.
- Merge duplicates or forget a voice and its samples.

## Layout

| Area | Holds | Built from |
|---|---|---|
| Action bar | People totals, Open card or Name voice, Ask and Actions | [Action bar](../../components/organisms/action-bar/README.md) |
| Page bar | Search field over the whole width, then the scope chip | [Page bar](../../components/molecules/page-bar/README.md) |
| Table header | Seven sortable columns from Name to Voice | [Editable table](../../components/organisms/editable-table/README.md) |
| Unnamed group | Needs a name rows pinned above the People group | [Avatar](../../components/atoms/avatar/README.md) |
| Person table | Named rows with face, email, source, contact bar and voice | [Editable table](../../components/organisms/editable-table/README.md) |
| Detail panel | Card, Details, Timeline and Voice tabs | [Detail pane](../../components/organisms/detail-pane/README.md) |
| Voice settings sheet | Older meeting review, calibration and Forget all voices | [Notice](../../components/molecules/notice/README.md) |
| Action panel | Row actions and People screen actions | [Action panel](../../components/organisms/action-panel/README.md) |

## Window width

| Width | What changes |
|---|---|
| Under 400 points beside the panel | The detail panel covers the table. |
| Narrower table | Contact, Source, Email, Last met and Meetings leave in that order. |
| Too little room for an email | Email leaves and a long address draws empty rather than cut. |
| No room for the search row | The scope chip moves to a second line. |

## States

| State | What shows | Picture |
|---|---|---|
| Empty | No people yet with Import audio and Review unnamed speakers. | [View](./screenshots/13-people-empty.png) |
| First read failed | Voices could not be loaded with Try again. | - |
| No search match | No people match the query with Clear search or Show everyone. | - |
| Editing name or email | Inline field well, error line and Save in the bar. | [View](./screenshots/12c-people-editing.png) |
| Detail panel | Card tab with talk time, tasks and recent meetings. | [View](./screenshots/r1440-people-1.png) |
| Details edit | One row opened in place with Cancel and Save under it, or the whole plain form with Save and Cancel at the head. | [View](./screenshots/r1440-people-3.png) |
| Details row opened | One press on a row: the input with its ring and hint, the label quiet beside it, Cancel and Save under it. | [View](./screenshots/people-details-open.png) |
| Details at 150 percent | The Details panel at 150 percent zoom with the Slack name row hovered and its trash. | [View](./screenshots/r1440-people-2-150.png) |
| Details at the smallest window | The Details panel covering the smallest window. | [View](./screenshots/r520-people-2.png) |
| Leaving changed words | Leave this draft? above the panel tabs with Keep editing and Discard changes. | - |
| Note not saved | The note field stays open with the typed words and the reason under it. | - |
| Table cut by the window | The last row stands whole over More below. | - |
| Unnamed voices | Needs a name group with the Play a sample hint. | [View](./screenshots/12f-people-voices.png) |
| Merge | Merge confirmation with carried and not carried fields. | - |

## Rules

### Table

- The unnamed group always stands above the named people.
- Last met sorts newest first by default and the sort is remembered.
- Each search word must match one field of a named or unnamed row.
- The detail panel hides the Email column while it stands. The Voice column stands beside it.
- A Contacts-owned name cannot change here and opens a message.

### Editing

- Name and email edit in place, one cell at a time.
- A manual email wins over a contact or calendar address and reads Manual.
- An empty name, taken name or invalid email is refused with a reason.
- Typed details stay on this Mac and never leave in models or exports.
- Pressing a Details row opens that row alone and Edit opens the whole form. Both save with Save or Command-Return and the page bar holds no second Save beside the panel.

### Unsaved words

- Moving to another person or closing the panel asks before a changed Details form or note is lost.
- Escape and Return answer the question with Keep editing.
- Leaving the page keeps the changed words with their person and brings both back on return.
- The form and the note are stored only by Save. A note field closes once the store has its words.

### Voice and merge

- Space plays the selected row's newest sample unless the search holds text.
- Merge needs a shared contact or email and names every field not carried.
- Forget voice removes samples and automatic names but keeps transcripts.
- Delete a sample removes one sample and rebuilds automatic names.
- A person with typed details and no voice stays listed as No voice yet.

## Keyboard and VoiceOver

### Keyboard

- `Command-3`: opens People.
- `Up` and `Down`: move the selection.
- `Return`: opens or closes the card of a person.
- `Space`: plays or stops the selected voice.
- `Command-R`: renames a person.
- `Command-Shift-M`: opens Merge with.
- `Control-X`: forgets the voice.
- `Command-S`: saves an inline name or email edit.

### VoiceOver

- A row reads its name, email, source, meetings, last met and voice.
- An unnamed row reads not named yet, its meeting and its date.
- The contact bar reads how many meetings in the last 30 days.
- The detail tabs read Views of and the person name.
- A refusal posts its reason as an announcement.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-words.md)
- A picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-a-picture.md)
