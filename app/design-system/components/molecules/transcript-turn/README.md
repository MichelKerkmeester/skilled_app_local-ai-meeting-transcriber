# Transcript turn

One speaker turn of a saved or live transcript.

![Transcript turn gallery](transcript-turn.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberTranscriptTurn` |
| Code | [`transcript-turn.swift`](../../../../native/sources/native-app/design-system/molecules/transcript-turn.swift) |
| Based on | [Untitled UI avatars](https://www.untitledui.com/react/components/avatars), with React Aria list |
| Made for this app | A spoken turn with time, speaker menu and play. |

## When to use it

### Use it for

- Saved transcript gutters, live recording transcript panes and transcript galleries.
- Pass `highlightTerms` from `TranscriberSearchHighlightLogic` for the shared highlight.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Play column | A play or pause glyph in a regular control width | Yes, the column stays empty |
| Time | Plain time in the time gutter | Yes |
| Speaker | A 20 point avatar and 12 point medium name saved. A 24 point avatar and 13 point semibold name live | No |
| Message | 13 point text at a 20 point line height saved, 14 point text live | No |
| Partial indicator | A `glyphSmall` waveform and a coral ellipsis | Yes |

- Every saved row has a play column, drawn or empty, so columns stay aligned.
- The speaker column starts at 84 points. It grows to at most 128 points when the longest shown name does not fit beside the face.
- Every row shares the grown column, so the words start on one line. A name wider than 128 points wraps whole in the column.
- Saved rows are 32 points high on one line with no hairline. Wrapped words hang under the first line in the words column.
- Time, avatar, name and the first message line share the centre of a 24 point first line box. Later lines hang below it.
- The play column is one regular control wide. The time gutter is 40 points, or 48 points in `compactGutter` without a play column.

### Layout forms

| Layout | Looks like | Use it for |
|---|---|---|
| `gutter` | Three columns with a 40 point gutter | A wide saved transcript |
| `compactGutter` | A 104 point speaker column. The time gutter is 48 points without a play column | A saved transcript column under 480 points |
| `stacked` | The speaker above the message | A saved transcript column under 288 points |
| `live` | 24 point avatar, 13 point semibold name, 12 point time and 32 point indented 14 point message | Recording and streaming turns |

## States

| State | What changes |
|---|---|
| Rest | Time reads `textTertiary`, name `textPrimary` and message `textRow` |
| Active | Time and name read `textPrimary`. The play glyph shows pause |
| Partial live | The message reads `textPrimary`, with a coral ellipsis and head waveform |
| Current match | The message gains the selected trait |

- Active, current match and cited rows share the `surfaceSelected` plate.
- Live rest messages read `textRow`.

## Behaviour

### Columns

- `speakerColumnWidth` carries the grown speaker column in plain points.
- The page measures each distinct shown name once for a change of names, font or zoom. It hands one width to every row.
- A supplied `speakerColumnWidth` is clamped between the layout's base column and 128 points.

### Time and play

- Without `timeLink`, `time` feeds the plain time. `timeAction` makes it a quiet Play-from-the-time button.
- `timeVerb` chooses the spoken verb, Play or Seek.
- `timeLink` replaces the plain time and takes precedence.
- `onPlay` draws the play glyph in the play column. That column stands empty without it.

### Search and partial turns

- `highlightTerms` draws shared search highlights in saved and live messages.
- `isPartial` adds a coral waveform in the live head and a coral ellipsis behind the last word.

### Speaker menu and help

- `speakerTrigger` wraps the avatar and name in a page-built control, such as the meeting page's people picker trigger. The turn stays a molecule.
- `speakerHelp` sets a live name tooltip, such as a guess that is not final.

### Add to notes

- `onAddToNotes` shows a plus button at a saved row's trailing top on hover or focus.
- The button stays in Tab order while hidden.

## Keyboard and VoiceOver

### Keyboard

- A turn that can play makes the plain time a button labelled Play from the time. Otherwise it is plain text.
- The play column carries the same label and shows pause while it sounds.
- With a speaker menu the avatar and name are one button that opens on click, Return, Space or Down.

### VoiceOver

- VoiceOver reads the time, the full speaker name and the message in order. Every turn carries its own time and speaker.
- `speakerAccessibilityLabel` gives a saved row the full name for VoiceOver.
- The add-to-notes button reads Add to notes.
- A partial live message ends with still speaking.

## Properties

<!-- component-pages:properties:start -->
<details>
<summary><b>All 19 properties</b></summary>

| Property | Type | Default | Meaning |
|---|---|---|---|
| `time` | `String?` | `nil` | The time words shown. |
| `speaker` | `String` | - | The speaker name shown for the turn. |
| `text` | `String` | - | The words the part shows or edits. |
| `avatarName` | `String?` | `nil` | The name behind the avatar, when drawn. |
| `layout` | `TranscriberTranscriptTurn.Layout` | `.gutter` | The layout form the part takes. |
| `highlightTerms` | `[String]` | `[]` | The words to highlight in the text. |
| `isActive` | `Bool` | `false` | Whether the part stands active. |
| `isCurrentMatch` | `Bool` | `false` | The match the find bar stands on, drawn apart from the playing row's raised plate. |
| `isCited` | `Bool` | `false` | Whether the turn stands cited. |
| `isPartial` | `Bool` | `false` | Whether the turn stands partial. |
| `timeVerb` | `TranscriberTimeLink.Verb` | `.play` | The verb beside the time link. |
| `timeAction` | `(() -> Void)?` | `nil` | Called when the time is tapped. |
| `timeLink` | `AnyView?` | `nil` | The time link view, when the caller supplies one. |
| `onPlay` | `(() -> Void)?` | `nil` | Plays this turn from its time, drawn as a glyph column before the time. The playing turn shows pause in the same column, so the row reads play, time, face, name and words. |
| `speakerTrigger` | `((AnyView) -> AnyView)?` | `nil` | Wraps the avatar and name in a control, such as the people picker trigger a page builds, so the turn stays a molecule and the page owns the panel. |
| `speakerHelp` | `String?` | `nil` | Explains the shown name, such as a live guess that is not final. |
| `speakerAccessibilityLabel` | `String?` | `nil` | The full speaker name VoiceOver reads while the row shows a shorter form, so a short name on screen never hides who is speaking from a listener. |
| `onAddToNotes` | `(() -> Void)?` | `nil` | Puts this turn in the notes. The button shows on hover and while the keyboard holds it. |
| `speakerColumnWidth` | `CGFloat?` | `nil` | The speaker column in plain points, measured by the caller for every shown name together. Nil keeps the layout's own column. |

</details>
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 35 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `MeetingPageMetrics.transcriptCompactSpeakerColumnWidth` | `104` | The speaker column width of a compact transcript gutter. |
| `MeetingPageMetrics.transcriptSpeakerColumnWidth` | `84` | The width of the transcript speaker column. |
| `MeetingPageMetrics.transcriptSpeakerColumnMaximumWidth` | `128` | The widest the speaker column grows for the longest shown name. A name past this width wraps whole under the face. |
| `MeetingPageMetrics.liveMessageIndent` | `32` | The indent of a live transcript message under its head. |
| `MeetingPageMetrics.transcriptMessageSize` | `TranscriberStep.text13` | The font size of transcript message text. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `MeetingPageMetrics.transcriptMessageLineSpacing` | `TranscriberStep.space4` | The line spacing of transcript message text. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `MeetingPageMetrics.transcriptPlayColumnWidth` | `TranscriberControlSize.regular.height` | The play column of a saved row: one regular control, so its hit area matches the controls beside it. The glyph stays small inside it. |
| `MeetingPageMetrics.transcriptRowTrailingPadding` | `TranscriberStep.space8` | The trailing padding of a transcript row. |
| `MeetingPageMetrics.transcriptRowVerticalPadding` | `TranscriberStep.space4` | The vertical padding of a transcript row. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `MeetingPageMetrics.transcriptFirstLineHeight` | `24` | The first line box of a saved row. Time, face, name and the first line of the words share its centre, and a wrapped second line hangs below it under the words. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `MeetingPageMetrics.transcriptTimeSize` | `TranscriberStep.text11` | The font size of transcript time text. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `MeetingPageMetrics.transcriptPlayTimeGutterWidth` | `40` | The time gutter beside the play column. The plain time needs no glyph room, so the gutter holds the digits of a short time at the column the reader scans. |
| `MeetingPageMetrics.transcriptCompactTimeGutterWidth` | `48` | The time and speaker columns of the compact saved row on a narrow page. |
| `MeetingPageMetrics.transcriptTimeGutterWidth` | `40` | The width of the transcript time gutter. |
| `MeetingPageMetrics.transcriptSpeakerAvatarSize` | `TranscriberStep.text20` | The size of a transcript speaker avatar. |
| `MeetingPageMetrics.transcriptSpeakerAvatarFontSize` | `8` | The font size of the initials in a transcript speaker avatar. |
| `MeetingPageMetrics.transcriptSpeakerNameSize` | `TranscriberStep.text13` | The font size of a transcript speaker name. |
| `MeetingPageMetrics.liveRowGap` | `TranscriberStep.space6` | The gap between live transcript head rows. |
| `MeetingPageMetrics.liveAvatarSize` | `24` | The size of a live transcript avatar. |
| `MeetingPageMetrics.liveAvatarFontSize` | `9` | The font size of the initials in a live transcript avatar. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `MeetingPageMetrics.liveNameSize` | `TranscriberStep.text13` | The font size of a live transcript speaker name. |
| `MeetingPageMetrics.liveTimeSize` | `TranscriberStep.text13` | The font size of a live transcript time. |
| `MeetingPageMetrics.liveMessageSize` | `TranscriberStep.text13` | The font size of a live transcript message. |
| `MeetingPageMetrics.liveMessageLineSpacing` | `TranscriberStep.space6` | The line spacing of a live transcript message. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting transcript screen: `meeting-transcript-view.swift`

### Other files

- Live recording transcript pane file: `live-recording-transcript-pane.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Never build a private transcript bubble or a private time link.
