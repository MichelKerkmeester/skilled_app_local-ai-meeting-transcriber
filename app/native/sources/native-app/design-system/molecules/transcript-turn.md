# Transcript turn

One speaker turn of a saved or live transcript. The saved gutter holds each time as plain quiet text at its leading edge so the digits start on one line whatever their length, and every saved row keeps the play column, drawn or empty, so a line without a place to play keeps the same columns as its neighbours, while the live layout puts the avatar, name and time above an indented streaming message. Tier 1, a single molecule built from the avatar, the plain time and shared search highlight. Follows Untitled UI's avatar and list patterns and the React Aria list semantics.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `time` | `String?` | `nil` | The time words shown. | init |
| `speaker` | `String` | - | The speaker name shown for the turn. | init |
| `text` | `String` | - | The words the part shows or edits. | init |
| `avatarName` | `String?` | `nil` | The name behind the avatar, when drawn. | init |
| `layout` | `TranscriberTranscriptTurn.Layout` | `.gutter` | The layout form the part takes. | init |
| `highlightTerms` | `[String]` | `[]` | The words to highlight in the text. | init |
| `isActive` | `Bool` | `false` | Whether the part stands active. | init |
| `isCurrentMatch` | `Bool` | `false` | The match the find bar stands on, drawn apart from the playing row's raised plate. | init |
| `isCited` | `Bool` | `false` | Whether the turn stands cited. | init |
| `isPartial` | `Bool` | `false` | Whether the turn stands partial. | init |
| `timeVerb` | `TranscriberTimeLink.Verb` | `.play` | The verb beside the time link. | init |
| `timeAction` | `(() -> Void)?` | `nil` | Called when the time is tapped. | init |
| `timeLink` | `AnyView?` | `nil` | The time link view, when the caller supplies one. | init |
| `onPlay` | `(() -> Void)?` | `nil` | Plays this turn from its time, drawn as a glyph column before the time. The playing turn shows pause in the same column, so the row reads play, time, face, name and words. | init |
| `speakerTrigger` | `((AnyView) -> AnyView)?` | `nil` | Wraps the avatar and name in a control, such as the people picker trigger a page builds, so the turn stays a molecule and the page owns the panel. | init |
| `speakerHelp` | `String?` | `nil` | Explains the shown name, such as a live guess that is not final. | init |
| `speakerAccessibilityLabel` | `String?` | `nil` | The full speaker name VoiceOver reads while the row shows a shorter form, so a short name on screen never hides who is speaking from a listener. | init |
| `onAddToNotes` | `(() -> Void)?` | `nil` | Puts this turn in the notes. The button shows on hover and while the keyboard holds it. | init |
| `speakerColumnWidth` | `CGFloat?` | `nil` | The speaker column in plain points, measured by the caller for every shown name together. Nil keeps the layout's own column. | init |
<!-- component-pages:properties:end -->

**Anatomy.** A play column of one regular control on every saved row, a plain time gutter, a speaker column with a 20 point face and 12 point medium name, and the 13 point message at a 20 point line height. The column starts at 84 points. It grows to at most 128 points when the longest shown name does not fit beside the face. Every row shares the grown column. The words of every row then start on one line. A name wider than 128 points wraps whole in the column. Rows are 32 points high on one line with no hairline between them, and wrapped words hang below the first line under the words column. Time, avatar, name and the first line of the message share the centre of a 24 point first line box, and later lines hang below it. The live layout stacks a 24 point avatar, 13 point semibold name, 12 point time and a 32 point indented 14 point message.

**Variants and sizes.** One size. `layout` picks `gutter` for saved transcripts or `live` for recording and streaming turns. `speakerColumnWidth` carries the grown column in plain points. The page measures each distinct shown name once for a change of names or font or zoom. It hands the one width to every row. Nil keeps 84 points for `gutter`. `compactGutter` draws a 48 point time column and a 104 point speaker column for a transcript column under 480 points, so the centre line holds on a narrow page. The compact column grows under the same widest width of 128 points. `stacked` puts the speaker above the message and is only for a column under 288 points. `time`, `timeVerb` and `timeAction` feed the plain time when `timeLink` is nil, and the time then carries no glyph of its own beside the play column. `onPlay` draws the play glyph in the play column, which stands empty without it. `timeLink` optionally supplies the complete time view and takes precedence over the plain time. `highlightTerms` draws shared search highlights in the message. `isPartial` draws a small coral wave in the head, a coral ellipsis behind the last word and primary ink on a live turn. `speakerTrigger` wraps the avatar and name in a control the page builds, such as the meeting page's people picker trigger on the shared action panel with search and a New person row, so the turn itself stays a molecule. `speakerHelp` explains a name that is only a guess. `speakerAccessibilityLabel` carries the full speaker name VoiceOver reads while the row shows a shorter form. `onAddToNotes` adds a plus button at the end of the row on hover and keyboard focus.

**States.** Rest, active playing row, current match, cited row and partial live row. The playing row, the match the find bar stands on and a cited row share the selected surface. The playing row also draws its time and name in primary text and shows Pause. The words read in primary text on every saved row. The search match uses only the shared highlight treatment. Live partial turns show primary ink with the coral ellipsis.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `MeetingPageMetrics.transcriptCompactSpeakerColumnWidth` | `104` | The speaker column width of a compact transcript gutter. |
| `MeetingPageMetrics.transcriptSpeakerColumnWidth` | `84` | The width of the transcript speaker column. |
| `MeetingPageMetrics.transcriptSpeakerColumnMaximumWidth` | `128` | The widest the speaker column grows for the longest shown name. A name past this width wraps whole under the face. |
| `MeetingPageMetrics.liveMessageIndent` | `32` | The indent of a live transcript message under its head. |
| `MeetingPageMetrics.transcriptMessageSize` | `13` | The font size of transcript message text. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `MeetingPageMetrics.transcriptMessageLineSpacing` | `4` | The line spacing of transcript message text. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `MeetingPageMetrics.transcriptPlayColumnWidth` | `TranscriberControlSize.regular.height` | The play column of a saved row: one regular control, so its hit area matches the controls beside it. The glyph stays small inside it. |
| `MeetingPageMetrics.transcriptRowTrailingPadding` | `8` | The trailing padding of a transcript row. |
| `MeetingPageMetrics.transcriptRowVerticalPadding` | `4` | The vertical padding of a transcript row. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `surfaceSelected` | `#26221F` | The plate of a selected row. |
| `MeetingPageMetrics.transcriptFirstLineHeight` | `24` | The first line box of a saved row. Time, face, name and the first line of the words share its centre, and a wrapped second line hangs below it under the words. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `MeetingPageMetrics.transcriptTimeSize` | `11` | The font size of transcript time text. |
| `MeetingPageMetrics.transcriptPlayTimeGutterWidth` | `40` | The time gutter beside the play column. The plain time needs no glyph room, so the gutter holds the digits of a short time at the column the reader scans. |
| `MeetingPageMetrics.transcriptCompactTimeGutterWidth` | `48` | The time and speaker columns of the compact saved row on a narrow page. |
| `MeetingPageMetrics.transcriptTimeGutterWidth` | `40` | The width of the transcript time gutter. |
| `MeetingPageMetrics.transcriptSpeakerAvatarSize` | `20` | The size of a transcript speaker avatar. |
| `MeetingPageMetrics.transcriptSpeakerAvatarFontSize` | `8` | The font size of the initials in a transcript speaker avatar. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `MeetingPageMetrics.transcriptSpeakerNameSize` | `12` | The font size of a transcript speaker name. |
| `MeetingPageMetrics.liveRowGap` | `6` | The gap between live transcript head rows. |
| `MeetingPageMetrics.liveAvatarSize` | `24` | The size of a live transcript avatar. |
| `MeetingPageMetrics.liveAvatarFontSize` | `9` | The font size of the initials in a live transcript avatar. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `MeetingPageMetrics.liveNameSize` | `13` | The font size of a live transcript speaker name. |
| `MeetingPageMetrics.liveTimeSize` | `12` | The font size of a live transcript time. |
| `MeetingPageMetrics.liveMessageSize` | `14` | The font size of a live transcript message. |
| `MeetingPageMetrics.liveMessageLineSpacing` | `6` | The line spacing of a live transcript message. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The plain time is a button with a `Play from` label when the turn can play, and plain time otherwise. The play column carries the same label, and shows pause while its turn sounds. Message text stays selectable. With a speaker menu the avatar and name are one button named "Who is" and the speaker, opened by click, Return, Space or Down. VoiceOver reads the time, the full speaker name and message in order, which means every turn carries its own time and speaker.

**Usage.**

- Use `TranscriberTranscriptTurn` for saved transcript gutters, live recording transcript panes and transcript galleries.
- Pass `highlightTerms` from `TranscriberSearchHighlightLogic` so matches use the shared highlight.
- Do not build a private transcript bubble or a private time link.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/live-recording-transcript-pane.swift`: Live recording transcript pane file, 3 mentions.
- `app/native/sources/native-app/meeting-transcript-view.swift`: Meeting transcript screen, 6 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Transcript turn gallery](../../../../../assets/screenshots/components/dark/transcript-turn.png)

Swift: `TranscriberTranscriptTurn` in `design-system/molecules/transcript-turn.swift`.

## Source

- [`transcript-turn.swift`](transcript-turn.swift)
