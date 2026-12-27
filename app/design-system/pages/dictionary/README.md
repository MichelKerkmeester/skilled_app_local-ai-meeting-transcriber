# Dictionary

Dictionary lists custom words, heard forms and corrections and reviews suggestions.

![Dictionary](./screenshots/17-dictionary.png)

| Fact | Value |
|---|---|
| Opens from | Sidebar, Command-4 |
| Main code | [`dictionary-view.swift`](../../../native/sources/native-app/dictionary-view.swift) |
| Words | [`dictionary-copy.swift`](../../../native/sources/native-app/dictionary-copy.swift) |

## What you can do

- Switch between All words and To review.
- Search words and heard forms and pick a category chip.
- Sort by Word, Category, Heard as or Corrections.
- Add a word or edit its spelling, category and heard forms.
- Set the match threshold and add tags.
- Mark several words for bulk delete, tag or match.
- Import and export the dictionary as JSON.
- Accept, decline or postpone a suggested correction.

## Layout

| Area | Holds | Built from |
|---|---|---|
| Action bar | Dictionary title, Add word or Save, Ask and Actions | [Action bar](../../components/organisms/action-bar/README.md) |
| Page bar | All words and To review switch, search and category chips | [Page bar](../../components/molecules/page-bar/README.md) |
| Word table | Word, Category, Heard as and Corrections columns | [Editable table](../../components/organisms/editable-table/README.md) |
| Detail pane | Word facts, Heard as chips, meeting sentences or edit form | [Detail pane](../../components/organisms/detail-pane/README.md) |
| New word row | Word, Write as, Match and Tags with duplicate check | [Editable table](../../components/organisms/editable-table/README.md) |
| Review pane | Queue of suggestions beside the sentence and decision | [Message](../../components/molecules/message/README.md) |
| Match panel | Percent field, 70 to 95 slider and three presets | [Slider](../../components/molecules/slider/README.md) |
| Tag picker | Existing tags, On this word and Add tag | [Tag group](../../components/molecules/tag-group/README.md) |

## Window width

| Width | What changes |
|---|---|
| Under 400 points beside the pane | The detail pane covers the list. |
| Less than 160 points for Heard as | Heard as leaves first, then Category, while Corrections stays. |
| Too little room in the page bar | The All words and To review switch moves to its own line. |
| Under 760 points | A table row stacks its cells. |
| Under 360 points beside the queue | The chosen suggestion fills the page with a pager. |

## States

| State | What shows | Picture |
|---|---|---|
| Empty | No custom words yet with Import dictionary. | [View](./screenshots/18-dictionary-empty.png) |
| Adding a word | New word row with hint and duplicate warning. | - |
| Editing a word | Word, Category and Heard as sections with Cancel and Save. | [View](./screenshots/17b-dictionary-editing.png) |
| Marked words | Bulk bar with Clear, Delete, Add tag and Set match. | [View](./screenshots/17d-dictionary-bulk.png) |
| Search | Matches tinted in Word and Heard as. | [View](./screenshots/17e-dictionary-search.png) |
| Tags open | Tags for the word with check marks and Add tag. | [View](./screenshots/17h-dictionary-tags.png) |
| Nothing found | No words match the query or filters with a clear action. | - |
| To review | Suggestions queue beside the sentence and decision. | - |
| List cut by the window | The last row stands whole over More below. | [View](./screenshots/17i-dictionary-cut.png) |

## Rules

### Words and forms

- A written word owns its heard forms and the corrections counted from meetings.
- A form counts when its replacement is not empty and differs from the word.
- Duplicate words compare trimmed and without case.
- Categories are None, Company, Person, Product and Term.
- The match threshold ranges from 70 to 95 percent with 85 as default.
- Presets are Strict 95, Default 85 and Loose 75.
- Tags ignore case and reuse an existing spelling.

### Editing

- The pane edits one word at a time and Save refuses an empty word or form.
- An inline edit commits on Return or Command-S and reverts on Escape.
- A new word stays plain when Write as stays blank.
- The threshold panel commits on Return or preset press.
- Marked words take one tag, one match preset or a delete.

### Bulk and files

- Command click marks a word and Shift click marks a run.
- Command-A marks all shown words when no field holds the keyboard.
- Import merges by word and keeps fields the file leaves out.
- Import clamps a threshold outside the range and says how many changed.
- Export writes a portable JSON array without app ids.
- Only one import or export runs at a time.

### Review

- Suggestions need the Dictionary suggestions switch and Accessibility trust.
- Near matches are a separate switch with no permission.
- Review can add the word and fix saved transcripts, decline or put it off until tomorrow.
- Undo takes back the last answer above the queue and over an empty queue. A transcript fix keeps its own Undo fix apart from it.
- An edit that cannot be saved stays open with its draft and reason. Clicks away, page switches and the actions panel stop at it.
### Fixed transcripts

- A fixed transcript keeps a backup and Undo restores it while the text still matches.
- A fix changes transcripts only, never summaries or notes.
- The queue returns a postponed suggestion tomorrow and resets the daily reviewed count at midnight.
- In the suggestion prompt the replacement word leads in primary semibold, with the observed word and arrow secondary.

## Keyboard and VoiceOver

### Keyboard

- `Command-4`: opens Dictionary.
- `Shift-Command-N`: adds a word.
- `Command-K`: opens the action panel.
- `Return`: edits the chosen word or commits a cell.
- `Space`: plays or pauses the review sentence.
- `Command-A`: marks all shown words when no field holds the keyboard.
- `Escape`: leaves a cell, clears marks, clears search or closes the covering pane.
- `Command-S`: saves the word being edited.

### VoiceOver

- The view switch reads Dictionary view and the count of each option.
- A row reads the word, its category, heard forms and corrections.
- The match cell reads its percent and band and steps one point.
- The bulk buttons name the number of words they change.
- The review sentence reads Heard, the word, the meeting title and its text.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/recipes/change-words.md)
- A picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/recipes/change-a-picture.md)
