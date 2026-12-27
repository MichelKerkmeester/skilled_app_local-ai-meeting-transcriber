# Time link

The one source-time control of the meeting page, a time pill with an optional play or waveform glyph that seeks a transcript turn or the saved recording. Tier 1, a single component. Follows the Untitled UI button reference named in the approved design notes, on the app's own neutral surface roles.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `time` | `String` | - | The time words shown. | init |
| `verb` | `TranscriberTimeLink.Verb` | `.play` | The verb beside the time. | init |
| `isActive` | `Bool` | `false` | Whether the part stands active. | init |
| `showsGlyph` | `Bool` | `true` | Whether the glyph stands drawn. | init |
| `isChip` | `Bool` | `false` | A compact notes chip: 22 points high with a small play glyph and 12 point time. | init |
| `action` | `(() -> Void)?` | `nil` | Called when the action runs. | init |
<!-- component-pages:properties:end -->

**Anatomy.** A `time` string, an optional leading glyph and a pill surface. `TranscriberTimeLinkLogic` builds the spoken label and tooltip, `Play from 08:24` or `Seek from 08:24`, so the reader hears what pressing the time does. A transcript time plays in place, while a decision, chapter or note time seeks its source turn.

**Variants and sizes.** The pill has one size. `isChip` draws the compact notes chip instead: 22 points high per `NotesEditorMetrics.chipHeight`, with the small state glyph and 12 point time of the NotesEditorMetrics timestamp sizes, as the note time tokens and the action-item row use. `verb` picks `play` or `seek` for the label. `showsGlyph` hides the glyph for a plain time. `isActive` marks the time of the turn being played. When `showsGlyph` is true and `action` is non-nil, `isActive` selects the waveform glyph. Otherwise that glyph is play. With `showsGlyph` false or `action` nil, no glyph is drawn. Active text and glyph use `textPrimary`. The pill takes the shared 12 point medium type, 6 by 3 point padding and the 6 point small corner.

**States.** Rest, hover, focused and active. A time without an action draws as plain time and keeps no focus stop. The active state lifts the text and glyph to primary ink while the rest state uses secondary ink. Keyboard navigation draws the shared `transcriberFocusRing`, and a mouse click leaves none.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `NotesEditorMetrics.timestampChipCorner` | `6` | The corner radius of a timestamp chip. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `NotesEditorMetrics.timestampChipGlyphSize` | `10` | The size of a timestamp chip glyph. |
| `MeetingPageMetrics.timeLinkGlyphSize` | `10` | The size of a time link glyph. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `NotesEditorMetrics.timestampChipFontSize` | `12` | The font size of a timestamp chip label. |
| `MeetingPageMetrics.timeLinkFontSize` | `12` | The font size of a time link. |
| `NotesEditorMetrics.timestampChipPaddingX` | `6` | The horizontal padding of a timestamp chip. |
| `MeetingPageMetrics.timeLinkPaddingX` | `6` | The horizontal padding of a time link. |
| `MeetingPageMetrics.timeLinkPaddingY` | `3` | The vertical padding of a time link. |
| `NotesEditorMetrics.chipHeight` | `22` | The height of a task owner or due chip in the notes editor. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** A Button with a spoken label that names the time and its verb. Return and Space activate it, and VoiceOver reads the label as a button. The glyph is decorative and hidden from VoiceOver.

**Usage.**

- Use `TranscriberTimeLink` for every source time on the meeting page: transcript gutters, decisions, chapters and note time tokens.
- Pass `action` nil when a transcript line has no saved recording to play.
- Do not build a private time button or copy the pill.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/molecules/action-item-row.swift`: Action item row (design-system/molecules/action-item-row.md), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/decision-row.swift`: Decision row (design-system/molecules/decision-row.md), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/transcript-turn.swift`: Transcript turn (design-system/molecules/transcript-turn.md), 2 mentions.
- `app/native/sources/native-app/meeting-notes-view.swift`: Meeting notes screen, 1 mention.
- `app/native/sources/native-app/notes-block-decorations.swift`: Notes block decorations file, 1 mention.
- `app/native/sources/native-app/notes-block-editor.swift`: Notes block editor file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Time link gallery](../../../../../assets/screenshots/components/dark/time-link.png)

Swift: `TranscriberTimeLink` and `TranscriberTimeLinkLogic` in `design-system/atoms/time-link.swift`.

## Source

- [`time-link.swift`](time-link.swift)
