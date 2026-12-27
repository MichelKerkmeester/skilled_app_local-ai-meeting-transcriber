# Recording indicator style picker

The Settings picker that chooses the floating recording indicator style. Tier 2, a behaviour model and a Root with named slots. Follows Untitled UI's Toggles and React Aria's ToggleButtonGroup, with React Aria's Dialog for the radio group semantics.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `selection` | `RecordingIndicatorStyle` | - | The recording indicator style in use. | stored property |
| `accent` | `Color` | `TranscriberTheme.accent` | The accent colour the part draws with. | stored property |
| `showsTitle` | `Bool` | `true` | False where the page already carries the same heading over the picker. | stored property |
| `onSelect` | `(RecordingIndicatorStyle) -> Void` | - | Called when the reader chooses. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** The Recording indicator title, which a page with its own heading leaves out through `showsTitle`, one shared header row with Style, At rest and Recording, each over its column, then three full-width selectable rows of 166 points with a 12 point radius. In the stacked layout the header row leaves out Style and keeps only At rest and Recording over the previews. Each row holds a radio, the style name in 14 point semibold and its description in 12 point regular on the left, and two inert 150 by 124 point dark preview fields on the right. The selected row carries the 2 point defaultAccent inset border. `accent` is accepted but currently unused for drawing. The selected border uses `defaultAccent`. The selected radio and keyboard focus use `accentText`. The previews use their fixed theme roles. The Notch previews draw the menu bar strip with the camera housing against the top edge, and Recording hangs the 136 by 30 listening bar directly below it.

**Variants and sizes.** Three rows: Classic with "A compact floating capsule.", Minimal with "A quiet bar until you start recording." and Notch with "Activity around your camera notch.". Classic and Minimal keep both previews even where they match while recording. The picker follows the window zoom like the page around it. On a page too narrow for the columns each row puts its previews under its name.

**States.** The selected row carries the selected trait, the radio mark and the inset border. Keyboard navigation draws a separate 2 point accentText ring outside the row so focus and selection never look the same, and a mouse click leaves none. The preview fields use dark token roles with white and recording role controls and are inert.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `accent` | `#E6E6E6` | Fills for primary actions and selection. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `title3` | `fontSize 18 px, fontWeight 500` | The title3 type role at 18 points with medium weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `RecordingIndicatorStyleMetrics.labelColumnWidth` | `160` | The width of the style label column in the picker. |
| `RecordingIndicatorStyleMetrics.previewSpacing` | `TranscriberStep.space12` | The spacing in a style preview field. |
| `RecordingIndicatorStyleMetrics.previewFieldSize` | `CGSize(width: 150, height: 124)` | The size of a style preview field. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `RecordingIndicatorStyleMetrics.rowRadius` | `TranscriberStep.corner12` | The corner radius of a style picker row. |
| `RecordingIndicatorStyleMetrics.rowHeight` | `166` | The height of a style picker row. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `stateOverlayHover` | `0.06` | Shared neutral hover and pressed feedback steps for button fills, so every kind moves by the same two amounts. |
| `defaultAccent` | `#E6E6E6` | The neutral Mist fill of primary actions and selection. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `RecordingIndicatorStyleMetrics.selectedBorderWidth` | `2` | The border width of the selected style row. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `RecordingIndicatorStyleMetrics.rowTitleFontSize` | `TranscriberStep.text14` | The font size of a style row title. |
| `RecordingIndicatorStyleMetrics.rowDetailFontSize` | `TranscriberStep.text12` | The font size of a style row detail line. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `surfaceMark` | `#454647` | Initials, an icon square and a label on a Mist fill. |
| `surfaceSelected` | `#26221F` | The plate of a selected row. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `RecordingIndicatorStyleMetrics.capsuleWidth` | `52` | The width of the at-rest preview capsule. |
| `RecordingIndicatorStyleMetrics.capsuleHeight` | `24` | The height of the at-rest preview capsule. |
| `RecordingIndicatorStyleMetrics.quietBarHeight` | `5` | The height of the quiet bar in the recording preview. |
| `opacityStrong` | `0.6` | A strong plain opacity step. |
| `RecordingIndicatorStyleMetrics.quietBarWidth` | `64` | The width of the quiet bar in the recording preview. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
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
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** A radio group: Space selects the focused row and the radio mark plus the inset border carry selection beside the trait. VoiceOver reads the style name, Selected or Not selected and the description as the hint. The previews are hidden from VoiceOver and the state labels appear once in the shared header row.

**Usage.**

- Use `RecordingIndicatorStylePicker` in Settings for the recording indicator style.
- Use `TranscriberSegmentedControl` for a compact inline choice.
- Do not lay the styles in an adaptive grid with a spare slot.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/settings-view.swift`: Settings screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Recording indicator style picker gallery](../../../../../assets/screenshots/components/dark/recording-indicator-style-picker.png)

Swift: `RecordingIndicatorStylePicker(selection:accent:showsTitle:onSelect:)` in `design-system/organisms/recording-indicator-picker.swift`. Model: `RecordingIndicatorStyleLogic` in `design-system/organisms/recording-indicator-picker.swift`.

## Source

- [`recording-indicator-picker.swift`](recording-indicator-picker.swift)
