# Time link

The source-time control of the meeting page.

![Time link gallery](time-link.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `TranscriberTimeLink` |
| Code | [`time-link.swift`](../../../../native/sources/native-app/design-system/atoms/time-link.swift) |
| Based on | [Untitled UI buttons](https://www.untitledui.com/react/components/buttons) |
| Made for this app | A time that plays the recording from there. |

## When to use it

### Use it for

- Every source time on the meeting page: transcript gutters, decisions, chapters and note time tokens.
- A transcript line with no saved recording: pass `action` nil.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Time | The time words shown | No |
| Glyph | A leading play or waveform glyph | Yes |
| Surface | The `surfacePrimary` pill fill behind the time when an action exists | Yes |

- The play glyph uses the `state` weight, the active waveform `line`, and the time medium weight with `monospacedDigit()`.

## Variants

### Verb

| Value | Label and tooltip | Use it for |
|---|---|---|
| `play` | `Play from [time]`, the default | A transcript time that plays in place |
| `seek` | `Seek from [time]` | A decision, chapter or note time that seeks its source turn |

## Sizes

| Form | Height | Type | Glyph | Padding |
|---|---|---|---|---|
| Pill | Automatic from its type and padding | 12 points medium | 10 points | 6 by 3 points |
| Chip (`isChip`) | 22 points | 12 points medium | 10 points | 6 by 0 points |

## States

| State | What changes |
|---|---|
| Rest | `textRow` time and glyph |
| Hover | A neutral fill |
| Pressed | `stateOverlayPressed` deepens it |
| Focused | `transcriberFocusRing` draws after keyboard navigation only |
| Active | The playing turn's time. Text and glyph lift to `textPrimary` and a drawn glyph becomes a waveform |

## Behaviour

### Glyph and action

- With `showsGlyph` true and an action, `isActive` shows the waveform glyph, otherwise play. No glyph is drawn when `showsGlyph` is false or `action` is nil.
- Without an action it draws plain, with no fill and no focus stop.

## Keyboard and VoiceOver

### Keyboard

- With an action it is a `Button`. Return and Space activate it.

### VoiceOver

- The spoken label names the time and verb (`Play from 08:24`), and the tooltip carries the same words.
- VoiceOver reads it as a button when an action exists, and as its time label alone when not.
- The glyph is decorative and hidden from VoiceOver.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `time` | `String` | - | The time words shown. |
| `verb` | `TranscriberTimeLink.Verb` | `.play` | The verb beside the time. |
| `isActive` | `Bool` | `false` | Whether the part stands active. |
| `showsGlyph` | `Bool` | `true` | Whether the glyph stands drawn. |
| `isChip` | `Bool` | `false` | A compact notes chip: 22 points high with a small play glyph and 12 point time. |
| `action` | `(() -> Void)?` | `nil` | Called when the action runs. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 14 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `NotesEditorMetrics.timestampChipCorner` | `TranscriberStep.corner6` | The corner radius of a timestamp chip. |
| `cornerLink` | `4 px` | The corner of a text button and a time link. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `NotesEditorMetrics.timestampChipGlyphSize` | `10` | The size of a timestamp chip glyph. |
| `MeetingPageMetrics.timeLinkGlyphSize` | `10` | The size of a time link glyph. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `NotesEditorMetrics.timestampChipFontSize` | `TranscriberStep.text13` | The font size of a timestamp chip label. |
| `MeetingPageMetrics.timeLinkFontSize` | `TranscriberStep.text13` | The font size of a time link. |
| `NotesEditorMetrics.timestampChipPaddingX` | `TranscriberStep.space6` | The horizontal padding of a timestamp chip. |
| `MeetingPageMetrics.timeLinkPaddingX` | `TranscriberStep.space6` | The horizontal padding of a time link. |
| `MeetingPageMetrics.timeLinkPaddingY` | `TranscriberStep.space3` | The vertical padding of a time link. |
| `NotesEditorMetrics.chipHeight` | `22` | The height of a task owner or due chip in the notes editor. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting notes screen: `meeting-notes-view.swift`

### Parts

- [Action item row](../../molecules/action-item-row/README.md)
- [Decision row](../../molecules/decision-row/README.md)
- [Transcript turn](../../molecules/transcript-turn/README.md)

### Other files

- Notes block decorations file: `notes-block-decorations.swift`
- Notes block editor file: `notes-block-editor.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- The time link uses `.transcriber(.quiet, shape: .rounded(corner), extendsHitArea: true)`.
- `TranscriberTimeLinkLogic` builds the spoken label and tooltip.
- The chip corner is a plain metric needing `rem`.
- Never build a private time button or copy the pill.
