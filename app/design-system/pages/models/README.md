# Models

The Models page sets the model for each job and lists every model the app can use.

![Models](./screenshots/31-models-dictation.png)

| Fact | Value |
|---|---|
| Opens from | Settings, Models section |
| Main code | [`models-view.swift`](../../../native/sources/native-app/models-view.swift) |
| Layout | [`models-list-layout.swift`](../../../native/sources/native-app/models-list-layout.swift) |
| Words | [`models-copy.swift`](../../../native/sources/native-app/models-copy.swift) |

## What you can do

- Set the model for Meetings, Dictation, Summaries and Live captions.
- Search settings and models or filter by category.
- Download, pause, update, delete or connect a model.
- Open a model row to see its size, state, language and precision.
- Compare two downloaded models on one minute of a saved recording.
- Use a comparison model or keep the change unapplied.

## Layout

| Area | Holds |
|---|---|
| Page bar | `Settings / Models`, counts, Find, Ask and Actions |
| Section list | Settings sections and the search field |
| Job cards | Meetings, Dictation, Summaries and Live captions |
| Model list | Category chip, grouped rows and model pane |

- The page stands in the same centred 784 point form column as the other settings pages. Their gray capital headings and hairlines between rows and under each group come with it.
- The pane shows the model's facts, notices and actions. Its description leaves whole under the More above cue, with the pane header.
- A narrow page moves the details under the list.
- Each row names its maker and shows setting chips.
- A model name never breaks inside a word. Its chips stand under the name where they do not fit beside it.

## States

| State | What shows |
|---|---|
| Downloading | A percent on the row and a progress bar |
| Paused | `Paused` in amber, with Resume on Return |
| Update | `Update` in blue and the update notice |
| Active | `Active` in green on the model in use |
| Not downloaded | `Not downloaded` and a Download button |
| Unavailable | `Unavailable` or `Not supported` with a reason |
| Missing models | The pane names what is missing |
| Compare stopped | Both columns stopped with `Run again` |

## Rules

- Use changes one job only. The pane line says what the switch changes.
- A speed or accuracy bar needs runs or a published record.
- A comparison stores nothing and runs one pass at a time.
- Every delete and update asks first.
- While a download runs, dependent fields dim and Pause stays on Return.
- Speech models leave memory after thirty minutes without use.
- Availability scans at launch, on opening Models and after changes.

## Keyboard and VoiceOver

- `Return`: runs the model's main action. `Command-Return`: sets the active model.
- `Control-X`: deletes after confirmation. `Command-K`: opens Actions.
- Left and Right arrows move between the panels.
- VoiceOver reads each row as one element with its facts.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-words.md)
- Picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-a-picture.md)
