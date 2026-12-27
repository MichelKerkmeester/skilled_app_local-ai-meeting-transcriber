<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/molecules/sample-notes-preview.md -->
# Sample notes preview

A reading-type sample card naming an invented meeting, its date, people and sections.

![Sample notes preview gallery](sample-notes-preview.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberSampleNotesPreview` |
| Code | [`sample-notes-preview.swift`](sample-notes-preview.swift) |
| Follows | Untitled UI card and list patterns on the app's tokens |

## When to use it

### Use it for

- The Templates sample result.

### Use something else

- Plain card chrome: [`TranscriberCard`](../../organisms/card/README.md).
- One-line lists: [`TranscriberListRow`](../list-row/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Caption | "Sample meeting" in `caption` `textSecondary` | No |
| Sample switch | A tinted `TranscriberSegmentedControl` at the 28 point regular height | Yes |
| Title | The meeting title in `title2` | No |
| Date | A calendar glyph in `textTertiary` and a `metadata` date in `textSecondary` | Yes |
| Attendees | `TranscriberDecorativeAvatarStack` and the names line in `metadata` `textSecondary` | No |
| Note | A line in `callout` `textSecondary` above the sections | Yes |
| Sections | A heading in `headline` and its blocks in order | No |

### Blocks

| Block | Draws | Holds |
|---|---|---|
| Paragraph | A `callout` text in `textPrimary` that wraps | One paragraph |
| Decisions | A `metadata` tabular number and a `callout` decision | Numbered decisions |
| Action items | A square `NotesTickFace` check box, a `callout` task and `TranscriberTaskChips` for owner and due date | Action items |

- A section heading stands 8 points above its blocks and 20 above the next section.
- A section may be a heading alone. A section without a heading draws its blocks before the first.
- `SampleNotesContent` holds the title, date, attendees, sections and note.

### Frame

- A `listHairline` rule separates the header from the notes.
- The card sits on `backgroundRaised` at `cornerLarge` with `spacing24` padding and a `surfaceBorder` edge.
- One card fills its column.

## States

- Rest only. The card never edits and has no hover, selected or disabled state.
- The switch shows the chosen sample. Check boxes show checked and unchecked.

## Behaviour

### Sample switch

- With several samples the switch sits beside the caption or under it when they do not fit.
- When the card is narrower than the switch, one button per sample stacks and the chosen one is tinted.
- The caption and switch stay outside the notes element, keeping the switch reachable.

### Action items

- A task with an owner and no date keeps no date column, its owner chip hugging the name.
- The check box and chips stand on the first line, or halfway between the lines of a two-line task.
- A long task wraps.
- The chips sit right while 200 points remain for words, else under the task.
- Owner and date stack where they do not fit.
- A task with no owner or date draws words alone.

### Card content

- The Templates page fills the card from the template layout.
- With no layout it lists the instructions' headings.
- While the layout is invalid it says "Fix the layout to see its preview."
- In a narrow card the date stands over the people.

## Keyboard and VoiceOver

### Keyboard

- The sample switch takes the Segmented control's radio group keys.

### VoiceOver

- The notes combine into one element labelled `Sample notes: <title>`, with `notesHint` as hint.
- The decorative avatars, glyphs and check boxes are hidden.
- The reading order is caption, sample switch, title, date, attendees, note, sections.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `content` | `SampleNotesContent` | - | The sample note content to preview. |
| `choice` | `SampleNotesChoice?` | `nil` | The chosen sample note, when one stands. |
| `notesHint` | `String?` | `nil` | What VoiceOver adds after the notes, such as where the sample comes from. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 21 tokens</b></summary>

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

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Parts

- [Action item row](../action-item-row/README.md)
<!-- component-pages:where-used:end -->

## Notes for engineers

- A sample card never shows real meeting content.
