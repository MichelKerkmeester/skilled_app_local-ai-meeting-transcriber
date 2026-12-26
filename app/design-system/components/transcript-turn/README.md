#### Transcript turn

One speaker turn of a saved or live transcript. The saved gutter holds each time as plain quiet text at its leading edge so the digits start on one line whatever their length, and every saved row keeps the play column, drawn or empty, so a line without a place to play keeps the same columns as its neighbours, while the live layout puts the avatar, name and time above an indented streaming message. Tier 1, a single molecule built from the avatar, the plain time and shared search highlight. Follows Untitled UI's avatar and list patterns and the React Aria list semantics.

**Anatomy.** A play column of one regular control on every saved row, a plain time gutter, a fixed 84 point speaker column with a 20 point face and 12 point medium name, and the 13 point message at a 20 point line height. Rows are 32 points high on one line with no hairline between them, and wrapped words hang below the first line under the words column. Time, avatar, name and the first line of the message share the centre of a 24 point first line box, and later lines hang below it. The live layout stacks a 24 point avatar, 13 point semibold name, 12 point time and a 32 point indented 14 point message.

**Variants and sizes.** One size. `layout` picks `gutter` for saved transcripts or `live` for recording and streaming turns. `compactGutter` draws a 48 point time column and a 104 point speaker column for a transcript column under 480 points, so the centre line holds on a narrow page. `stacked` puts the speaker above the message and is only for a column under 288 points. `time`, `timeVerb` and `timeAction` feed the plain time when `timeLink` is nil, and the time then carries no glyph of its own beside the play column. `onPlay` draws the play glyph in the play column, which stands empty without it. `timeLink` optionally supplies the complete time view and takes precedence over the plain time. `highlightTerms` draws shared search highlights in the message. `isPartial` draws a small coral wave in the head, a coral ellipsis behind the last word and primary ink on a live turn. `speakerTrigger` wraps the avatar and name in a control the page builds, such as the meeting page's people picker trigger on the shared action panel with search and a New person row, so the turn itself stays a molecule. `speakerHelp` explains a name that is only a guess. `speakerAccessibilityLabel` carries the full speaker name VoiceOver reads while the row shows a shorter form. `onAddToNotes` adds a plus button at the end of the row on hover and keyboard focus.

**States.** Rest, active playing row, current match, cited row and partial live row. The playing row, the match the find bar stands on and a cited row share the selected surface. The playing row also draws its time and name in primary text and shows Pause. The words read in primary text on every saved row. The search match uses only the shared highlight treatment. Live partial turns show primary ink with the coral ellipsis.

**Keyboard and accessibility.** The plain time is a button with a `Play from` label when the turn can play, and plain time otherwise. The play column carries the same label, and shows pause while its turn sounds. Message text stays selectable. With a speaker menu the avatar and name are one button named "Who is" and the speaker, opened by click, Return, Space or Down. VoiceOver reads the time, the full speaker name and message in order, which means every turn carries its own time and speaker.

**Usage.**

- Use `TranscriberTranscriptTurn` for saved transcript gutters, live recording transcript panes and transcript galleries.
- Pass `highlightTerms` from the shared term extractor so matches use the shared highlight.
- Do not build a private transcript bubble or a private time link.

Swift: `TranscriberTranscriptTurn` in `design-system/molecules/transcript-turn.swift`.

---

## Gallery

![Transcript turn gallery](../../../assets/screenshots/components/dark/transcript-turn.png)

## Source

- [`transcript-turn.swift`](../../../native/sources/native-app/design-system/molecules/transcript-turn.swift)
