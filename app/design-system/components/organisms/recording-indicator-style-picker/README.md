# Recording indicator style picker

The Settings picker that chooses the floating recording indicator style in three radio rows.

![Recording indicator style picker gallery](recording-indicator-style-picker.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `RecordingIndicatorStylePicker` |
| Code | [`recording-indicator-picker.swift`](../../../../native/sources/native-app/design-system/organisms/recording-indicator-picker.swift) |
| Based on | [Untitled UI radio buttons](https://www.untitledui.com/react/components/radio-buttons), with React Aria RadioGroup |
| Made for this app | Three styles with a preview of each, at rest and recording. |

## When to use it

### Use it for

- The recording indicator style in Settings.

### Use something else

- A compact inline choice: [Segmented control](../../molecules/segmented-control/README.md).
- Do not lay the styles in an adaptive grid with a spare slot.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Title | The "Recording indicator" heading, left out by `showsTitle` where the page carries it | Yes |
| Header row | Style, At rest and Recording over their columns | No |
| Row | A flat full-width selectable row with a hairline between rows | No |
| Radio | A 16 point radio in `accentText` when selected, or a plain circle in `textLabel` | No |
| Name and description | Style name in 14 point semibold and description in 12 point regular | No |
| Previews | Two inert 150 by 124 point dark fields, At rest and Recording | No |

- The radio alone marks the selected row. `accent` is accepted but unused for drawing.
- The name takes the flexible left and the previews stand at the trailing edge, so nothing wraps beside them.
- The Notch previews draw the menu bar strip with the camera housing against the top edge.
- Recording hangs the 136 by 30 listening bar directly below the housing.

## Variants

### Style

| Value | Description | Previews |
|---|---|---|
| `classic` | A compact floating capsule. | Both previews |
| `minimal` | A quiet bar until you start recording. | Both previews |
| `notch` | Activity around your camera notch. | The notch previews |

- Classic and Minimal keep both previews even where they match while recording.

### Layout

| Layout | What changes |
|---|---|
| Columns | The header shows Style, At rest and Recording. Each row keeps its name left and previews right |
| Stacked | The header leaves out Style. Each row puts its previews under its name |

- The picker follows the window zoom like the page.

## States

| State | What changes |
|---|---|
| Rest | No fill and no border. The radio is a plain circle |
| Hover | A `textPrimary` overlay at `stateOverlayHover` fills the row |
| Selected | The selected trait and the filled radio mark show |
| Focused | A separate 2 point `accentText` ring shows outside the row. A mouse click leaves none |

- The preview fields use dark token roles with white and recording role controls and are inert.

## Keyboard and VoiceOver

### Keyboard

- A radio group: Space selects the focused row.
- The arrows choose the next or the last style and take the keyboard along.

### VoiceOver

- The filled radio mark carries selection beside the trait.
- VoiceOver reads the style name, Selected or Not selected and the description as the hint.
- The previews are hidden from VoiceOver. The state labels appear once in the shared header row.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `selection` | `RecordingIndicatorStyle` | - | The recording indicator style in use. |
| `accent` | `Color` | `TranscriberTheme.accent` | The accent colour the part draws with. |
| `showsTitle` | `Bool` | `true` | False where the page already carries the same heading over the picker. |
| `onSelect` | `(RecordingIndicatorStyle) -> Void` | - | Called when the reader chooses. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 41 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `accent` | `#E6E6E6` | Fills for selection marks, check boxes, progress and played bars. Never the resting face of a button. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `title3` | `fontSize 16 px, fontWeight 500` | The title3 type role at 16 points with medium weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `RecordingIndicatorStyleMetrics.previewSpacing` | `TranscriberStep.space12` | The spacing in a style preview field. |
| `RecordingIndicatorStyleMetrics.previewFieldSize` | `CGSize(width: 150, height: 124)` | The size of a style preview field. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `stateOverlayHover` | `0.06` | Shared neutral hover and pressed feedback steps for button fills, so every kind moves by the same two amounts. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `RecordingIndicatorStyleMetrics.rowTitleFontSize` | `TranscriberStep.text13` | The font size of a style row title. |
| `RecordingIndicatorStyleMetrics.rowDetailFontSize` | `TranscriberStep.text13` | The font size of a style row detail line. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `surfaceMark` | `#454647` | Initials, an icon square and a label on a Mist fill. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `RecordingIndicatorStyleMetrics.capsuleWidth` | `52` | The width of the at-rest preview capsule. |
| `RecordingIndicatorStyleMetrics.capsuleHeight` | `24` | The height of the at-rest preview capsule. |
| `RecordingIndicatorStyleMetrics.quietBarHeight` | `5` | The height of the quiet bar in the recording preview. |
| `opacityStrong` | `0.6` | A strong plain opacity step. |
| `RecordingIndicatorStyleMetrics.quietBarWidth` | `64` | The width of the quiet bar in the recording preview. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `recording` | `#FF6363` | Live state, recording dots, waveforms and badges. |
| `RecordingIndicatorStyleMetrics.recordingCapsuleWidth` | `112` | The width of the recording preview capsule. |
| `RecordingIndicatorStyleMetrics.recordingCapsuleHeight` | `26` | The height of the recording preview capsule. |
| `RecordingIndicatorStyleMetrics.notchRadius` | `TranscriberStep.corner6` | The corner radius of the notch bar in the preview. |
| `RecordingIndicatorStyleMetrics.housingSize` | `CGSize(width: 64, height: 19)` | The size of the camera housing in the preview field. |
| `RecordingIndicatorStyleMetrics.listeningFontSize` | `TranscriberStep.text11` | The font size of the listening words in the preview. |
| `RecordingIndicatorStyleMetrics.notchBarSize` | `CGSize(width: 136, height: 30)` | The bar that hangs directly below the housing while recording. |
| `opacitySubtle` | `0.1` | A subtle plain opacity step. |
| `RecordingIndicatorStyleMetrics.menuBarHeight` | `22` | The Mac's menu bar strip and the camera housing in it, both flush with the top edge. |
| `hardwareBlack` | `#000000` | The camera housing black the notch surfaces continue. |
| `RecordingIndicatorStyleMetrics.barSpacing` | `TranscriberStep.space3` | The spacing between waveform bars in the recording preview. |
| `RecordingIndicatorStyleMetrics.barHeights` | `[6, 11, 15, 11, 6]` | The heights of the waveform bars in the recording preview. |
| `RecordingIndicatorStyleMetrics.barWidth` | `3` | The width of a waveform bar in the recording preview. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Settings screen: `settings-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Models and drawing: `RecordingIndicatorStyleLogic`, `RecordingIndicatorStyleMetrics`, `RecordingIndicatorStyleRow` and `RecordingIndicatorPreview`.
