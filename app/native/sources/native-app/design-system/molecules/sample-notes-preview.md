# Sample notes preview

The reading-type sample notes card of the Templates sample result: a raised card that names an invented sample meeting, its date, attendee avatars and names, then the template's sections in its own order: paragraphs, numbered Decisions and checkbox Action items with owners and dates. Tier 1, a single component. Follows the Untitled UI card and list patterns on the app's own tokens.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `content` | `SampleNotesContent` | - | The sample note content to preview. | stored property |
| `choice` | `SampleNotesChoice?` | `nil` | The chosen sample note, when one stands. | stored property |
| `notesHint` | `String?` | `nil` | What VoiceOver adds after the notes, such as where the sample comes from. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots in drawing order: the `caption` "Sample meeting" in `textSecondary`, so the invented meeting never reads as a real one, the optional `sample switch` beside it (a tinted `TranscriberSegmentedControl` at the 28 point control height, under the caption when the two do not fit side by side, and as one button per sample under each other when the card is narrower than the switch), the `title` in `title2`, the optional `date` with its calendar glyph, the `attendees` avatar stack drawn by the shared `TranscriberDecorativeAvatarStack` reading part with the attendee names line, both under the date in a narrow card, a hairline rule, the optional `note` in `textSecondary`, then each `section` with its heading in `headline`, 8 to its blocks and 20 to the next section. A block is a paragraph, the numbered `decisions`, or the `action items` rows with the square check box, the task and the shared `TranscriberTaskChips` for owner and due date. A long task wraps. The box and the chips stand on its first line, or halfway between its lines when it takes exactly two. The chips stand at the right, under it when fewer than 200 points are left for the words, and owner over date where the two do not fit beside each other. A section may be a heading alone. It sits on `backgroundRaised` at `cornerLarge` with a `surfaceBorder` edge.

**Variants and sizes.** No variant axis. Content comes from `SampleNotesContent`: the title, optional date, attendee list, the ordered sections and an optional note. The Templates page fills it from the open template's layout, lists the instructions' headings when there is no layout and says "Fix the layout to see its preview." while the layout is invalid. One card width fills its column; type follows the app reading scale.

**States.** The card rests; the sample switch shows the chosen sample. Action item check boxes show checked and unchecked states, and the card never edits. There is no hover, selected or disabled state on the card itself.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `spacing24` | `24 px` | A gap or inset of 24 points on the shared spacing scale. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `cornerLarge` | `16 px` | The corner of a card. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `spacing20` | `20 px` | A gap or inset of 20 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `title2` | `fontSize 20 px, fontWeight 500` | The title2 type role at 20 points with medium weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `headline` | `fontSize 14 px, fontWeight 600` | The headline type role at 14 points with semibold weight. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The sample switch takes the Segmented control's radio group keys and stays outside the notes, which are one combined accessibility element labelled "Sample notes: title" with the optional `notesHint` as its hint. The decorative avatars and glyphs are hidden, and the reading order is caption, sample switch, title, date, attendees, the note and the sections in order.

**Usage.**

- Use `TranscriberSampleNotesPreview` for the Templates sample result to show sample notes in reading type.
- Use `TranscriberCard` for plain card chrome and `TranscriberListRow` for one-line lists.
- Never show real meeting content in a sample card.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/molecules/action-item-row.swift`: Action item row (design-system/molecules/action-item-row.md), 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Sample notes preview gallery](../../../../../assets/screenshots/components/dark/sample-notes-preview.png)

Swift: `TranscriberSampleNotesPreview(content:choice:notesHint:)`, `SampleNotesChoice`, `SampleNotesContent`, `SampleNotesSection` and `SampleNotesBlock` in `design-system/molecules/sample-notes-preview.swift`.

## Source

- [`sample-notes-preview.swift`](sample-notes-preview.swift)
