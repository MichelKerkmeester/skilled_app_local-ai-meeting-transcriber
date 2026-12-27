# Decision row

A numbered decision in the meeting notes reading surface, with the decision text and an optional source-time link. Tier 1, a single molecule built from the time link atom. Follows Untitled UI's list item patterns and the React Aria list keyboard rules.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `index` | `String` | - | The decision number at the line start. | init |
| `text` | `String` | - | The words the part shows or edits. | init |
| `time` | `String?` | `nil` | The time words shown. | init |
| `highlightTerms` | `[String]` | `[]` | The words to highlight in the text. | init |
| `onSeek` | `(() -> Void)?` | `nil` | Called when the reader seeks to the decision. | init |
| `showsRule` | `Bool` | `true` | False for a plain list, whose rows stand without a hairline between them. | init |
<!-- component-pages:properties:end -->

**Anatomy.** A tertiary ordinal index in a fixed 22 point column with a 6 point gap, so the words start 28 points in as task words do, the decision text in primary ink and an optional trailing `TranscriberTimeLink` in the seek state. A one point list hairline closes the row. The row keeps a 40 point minimum height. The number or bullet stands on the first text line and the time link on the center line. Rows that follow one another in the notes meet at their hairline.

**Variants and sizes.** One size. The index is passed formatted as `01`, `02` and so on. `time` is optional, so a decision stored without a source time keeps its text and drops the pill. `highlightTerms` draws shared search highlight runs in the decision text.

**Plain list.** `showsRule: false` draws a bulleted list without hairlines or minimum height at the callout step, and the mark keeps its own width. The Meetings reading area uses it.

**States.** Rest, hover over the time link, focused on the time link and cited through its block. The row itself is static. The time link carries its own rest, hover, focused and active states, and activation seeks the source turn.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `MeetingPageMetrics.decisionIndexSize` | `12` | The font size of a decision row index. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `MeetingPageMetrics.decisionIndexWidth` | `22` | The width of a decision row index column. |
| `MeetingPageMetrics.decisionTextSize` | `14` | The font size of decision text. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `MeetingPageMetrics.decisionRowMinHeight` | `40` | The least height of a decision row. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The text is plain selectable text. The time link is the only focus stop and announces `Seek from 03:45` with its button trait. The ordinal is read as part of the row order by VoiceOver.

**Usage.**

- Use `TranscriberDecisionRow` for every item under the Decisions heading of the meeting notes reading surface.
- Pass `onSeek` so activation switches to the Transcript tab and seeks the turn.
- Do not number decisions with a private row or a plain list item.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/meeting-notes-view.swift`: Meeting notes screen, 1 mention.
- `app/native/sources/native-app/meetings-reading-view.swift`: Meetings reading screen, 1 mention.
- `app/native/sources/native-app/meetings-timeline-view.swift`: Meetings timeline screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Decision row gallery](../../../../../assets/screenshots/components/dark/decision-row.png)

Swift: `TranscriberDecisionRow` in `design-system/molecules/decision-row.swift`.

## Source

- [`decision-row.swift`](decision-row.swift)
