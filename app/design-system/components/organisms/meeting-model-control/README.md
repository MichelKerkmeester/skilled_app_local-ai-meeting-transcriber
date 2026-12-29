# Meeting model control

The small control that names the transcription models of a meeting and opens the list that changes them.

![Meeting model control gallery](meeting-model-control.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `MeetingModelControl` |
| Code | [`meeting-model-control.swift`](../../../../native/sources/native-app/design-system/organisms/meeting-model-control.swift) |
| Based on | [Untitled UI select](https://www.untitledui.com/react/components/select) |
| Made for this app | Picks the live and final model of a meeting with cost, download and privacy words on each row. |

## When to use it

### Use it for

- Wherever a meeting is started, planned or recorded.
- Naming the models of a meeting and changing them from one list.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Glyph | A waveform glyph, or a cloud glyph once either model sends audio | No |
| Model names | The model names in the caption size | No |
| Caret | A 14 point caret (`glyphSmall`) | No |
| Model list | The search field, scope title, Final transcript and Live text rows, their model pages and the default actions | Yes |

- The chip has a hairline border.
- Its height is 22 points at `compact`, `wholeName` and `crowded` and 28 points at `full` and `fitting`.
- The list opens with a search field and a title naming the meeting it changes.
- The Final transcript and Live text rows show each current model on the right. Each opens a page with every model.
- Under them sit Make this the default and Use the default when they would change something.
- `prefix` puts a word such as Default or Next before the name.
- The tooltip names both models in every size.

## Variants

### Size

| Value | Names | Use it for |
|---|---|---|
| `full` | Both models where they fit, then the final model, then its name up to the version | A wide row |
| `compact` | One model, always | A card |
| `fitting` | The final model, dropping the prefix, then the words after its version, then cutting the name | A crowded row where the glyph alone is allowed |
| `wholeName` | The whole name, the name up to its version or the glyph. It never cuts | A bar where a cut name would say nothing |
| `crowded` | The final model in one shortened form, never the glyph alone | A row that has given up everything but its controls |

- A name with a word between its first word and its version is cut between words instead, such as "Voxtral… 3.1".
- Where that does not fit the glyph stands alone.
- `fitting` keeps only the glyph where not even 48 points of the name fit.

## States

- Rest, hover, focused, open and disabled come from the menu trigger.
- A disabled chip draws its name in the tertiary ink.

### Model row

- On a model row, the current model carries the radio mark.
- A hosted model carries the `Sends audio` badge, or a line with the same words in the narrower Re-transcribe panel.
- A model that cannot run names the reason and the one fixing action, `Download` or `Connect`.
- A running download shows its percentage.
- The line under a model leads with its company. So does the line under `Live text` and `Final transcript` on the first page.
- A size reads without the catalog tilde.
- A model row that waits for the connection says `Not connected` after the company.
- The first hosted choice opens a page that asks before any audio is sent.

## Keyboard and VoiceOver

### Keyboard

- The control follows the menu button pattern of the menu trigger.
- Return, Space or Down opens the list.
- Typing filters the list.
- Right opens a model page on its current model.
- Left or Escape goes back one level or closes.

### VoiceOver

- VoiceOver reads both models with their use, such as `Live text: Off. Final transcript: Parakeet Unified`.
- The badge and the reason are words, so nothing rests on a colour.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `itemID` | `String` | - | The id of the item the part stands for. |
| `final` | `MeetingFinalModel` | - | The final model choice behind the chip. |
| `live` | `MeetingLiveModel` | - | The live model choice behind the chip. |
| `sections` | `[TranscriberActionSection]` | - | The panel sections the menu shows. |
| `size` | `MeetingModelControl.Size` | `.full` | The size step the part takes. |
| `prefix` | `String?` | `nil` | A word before the names, such as "Default". |
| `onClose` | `(() -> Void)?` | `nil` | Called when the reader closes the part. |
| `onPresent` | `((UUID) -> Void)?` | `nil` | Runs with the presented request's id once the list is up, so the surface can tell its own menu from any other. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `MeetingModelControlMetrics.panelWidth` | `432` | Wide enough for a model name, its badge and its fixing action on one line, so the longest hosted name leaves the word Connect whole. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `MeetingModelControlMetrics.horizontalInset` | `TranscriberStep.space8` | The horizontal inset inside the meeting model chip. |
| `MeetingModelControlMetrics.maximumNameWidth` | `170` | The most width a model name takes in the meeting model chip. |
| `MeetingModelControlMetrics.minimumNameWidth` | `48` | The least of a cut name that still tells two models apart. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Folders screen: `folders-page.swift`
- Meeting detail screen: `meeting-detail-view.swift`
- Meetings screen: `meetings-view.swift`

### Other files

- Meeting model surfaces file: `meeting-model-surfaces.swift`
- Meetings today line file: `meetings-today-line.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Build its sections with `MeetingModelMenu`, so every place shows the same list.
- Say beside the control when a change takes effect, or that audio leaves the Mac.
- Use `label` of the model for its name in every list, control and note, so a sentence never names a hidden model.
- Never hide a model that cannot run. Keep it with its fixing action.
