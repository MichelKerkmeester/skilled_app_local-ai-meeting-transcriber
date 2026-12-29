# Decision row

A numbered decision in the meeting notes reading surface with an optional source time.

![Decision row gallery](decision-row.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberDecisionRow` |
| Code | [`decision-row.swift`](../../../../native/sources/native-app/design-system/molecules/decision-row.swift) |
| Follows | Untitled UI list item and React Aria list keyboard patterns |

## When to use it

### Use it for

- Every item under the Decisions heading of the meeting notes reading surface.
- Pass `onSeek` so activation switches to the Transcript tab and seeks the turn.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Index | A tabular ordinal at 12 points medium in `textTertiary`, in a fixed 22 point column | No |
| Text | One or more lines at 14 points in `textPrimary` | No |
| Time | A trailing `TranscriberTimeLink` in the seek state | Yes |

- The index column and its 6 point gap put the words 28 points in.
- The index is formatted `01`, `02` and so on.
- The number stands on the first line and the time link centres on the row.
- A one point `listHairline` closes the ruled row, where following rows meet.

## Variants

### Rule

| Value | Looks like | Use it for |
|---|---|---|
| `showsRule: true` | A ruled row with a 40 point minimum height and 6 points of vertical padding | A list under the Decisions heading |
| `showsRule: false` | A bulleted list with no hairlines or minimum height at the `callout`, 13 point step | A plain list, as the Meetings reading area uses |

## States

| State | What changes |
|---|---|
| Rest | The row is static with its index and text |
| Hover | The time link takes its hover state |
| Focused | The time link draws the shared focus ring |
| Active | The time link takes its active state |
| Cited | The block around the row shows its cited state |

## Behaviour

### Source time

- A decision without a source time keeps its text and drops the pill.
- The time link takes the `seek` verb.

## Keyboard and VoiceOver

### Keyboard

- The time link takes focus only when the row has one with `onSeek`.
- Activating the time link seeks the source turn.

### VoiceOver

- The text reads as plain text.
- The time link announces `Seek from <time>` with its button trait.
- The ordinal reads in the row order.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `index` | `String` | - | The decision number at the line start. |
| `text` | `String` | - | The words the part shows or edits. |
| `time` | `String?` | `nil` | The time words shown. |
| `highlightTerms` | `[String]` | `[]` | The words to highlight in the text. |
| `onSeek` | `(() -> Void)?` | `nil` | Called when the reader seeks to the decision. |
| `showsRule` | `Bool` | `true` | False for a plain list, whose rows stand without a hairline between them. |
| `isCompact` | `Bool` | `false` | True for a small preview, whose other words stand at the callout step. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `MeetingPageMetrics.decisionIndexSize` | `TranscriberStep.text16` | The font size of a decision row index. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `MeetingPageMetrics.decisionIndexWidth` | `22` | The width of a decision row index column. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `MeetingPageMetrics.decisionTextSize` | `TranscriberStep.text16` | The font size of decision text. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `MeetingPageMetrics.decisionRowMinHeight` | `40` | The least height of a decision row. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting notes screen: `meeting-notes-view.swift`
- Meetings reading screen: `meetings-reading-view.swift`
<!-- component-pages:where-used:end -->
