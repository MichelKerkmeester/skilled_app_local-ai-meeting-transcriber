# Stats line

The shared Stats line family of the meetings area: the quiet figures line and the Privacy switch with its explanation and persistent note. Tier 1. Follows the app's existing Notice and Switch references, keeping the gray line of the activity feed and Dictations. The Meetings list has no figures line, so its Privacy switch stands in the search row. It lands `TranscriberStatsLine`, `TranscriberPrivacyControl`, `TranscriberPrivacyNote` and the pure `TranscriberPrivacyLogic` wording in `design-system/molecules/stats-line.swift`.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `stats` | `[ActivityStat]` | - | The activity figures the line lays out. | stored property |
| `leadingPeriod` | `String?` | `nil` | The leading period words, when one stands. | stored property |
| `onSelect` | `(InsightsSection) -> Void` | - | Called when the reader chooses. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** `TranscriberStatsLine` draws the figures as one row of quiet buttons, each a value in `textPrimary` at medium weight followed by its label in `textTertiary`. `TranscriberPrivacyControl` draws the `Privacy` label with its eye-slash glyph beside the Privacy switch. With `showsTitle` off it keeps the glyph and the switch, for a narrow row. `TranscriberPrivacyNote` draws the persistent explanation under the line or row of the switch while Privacy is on. `TranscriberPrivacyLogic` holds the explanation sentence and the change announcement VoiceOver hears.

**Variants and sizes.** No variant axis. The line uses the 12 point caption face with tabular digits and the 26 by 15 compact switch. The explanation overlay is 300 points wide, and hangs 4 points below the control from its trailing edge, so it stays inside the window and a longer text only grows down. On a line that starts at the pane's leading edge, such as the Meetings search row, `explanationGrowsFromLeading` hangs the panel from the control's leading edge instead, so it grows right. A screen raises the figures line, or the search row that holds the switch, above the list under it, so the list never covers the explanation.

**States.** The figures links rest, hover and press through the shared quiet button style. The Privacy switch has off and on states, the switch fill follows the shared switch style, and the explanation appears on hover, or on focus while `TranscriberFocusModality.shared.lastInput` is `.keyboard`, before toggling, even while Privacy is off. While Privacy is on the persistent note stays under the line. Motion is none.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `TranscriberStatsMetrics.explanationWidth` | `300` | The width of the explanation panel under the Privacy control. Its height follows the text, so nothing may place the panel by a fixed distance to its bottom edge. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Each figure is a button with its value and label as its accessibility label and its Insights section as its hint. The Privacy switch keeps its native toggle role, reads `Privacy mode`, and announces the change through `AccessibilityNotification.Announcement` when toggled. The explanation overlay is hidden from assistive technology because the switch carries the same sentence as its help and the persistent note reads in order.

**Usage.**

- Use `TranscriberStatsLine` for the figures line on the activity feed and Dictations. The activity feed passes `ActivityStatsLogic.stats` using `appState.dictationStats`. Dictations passes `dictationHeaderStats`, which uses `appState.filteredDictationStats`, prepends the filtered dictation count and drops the day-streak element, retaining only the words and pace elements from the filtered call with `showsMeetings` false.
- Use `TranscriberPrivacyControl` with `TranscriberPrivacyNote` on the figures line or in the Meetings search row, never a private copy of the switch or the explanation.
- Keep `TranscriberPrivacyLogic.explanation` as the one warning that names Cotypist before toggling.
- Never hide the Privacy explanation behind a native tooltip.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/activity-feed-view.swift`: Activity feed screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Stats line gallery](../../../../../assets/screenshots/components/dark/stats-line.png)

Swift: `TranscriberStatsLine`, `TranscriberPrivacyControl`, `TranscriberPrivacyNote` and `TranscriberPrivacyLogic` in `design-system/molecules/stats-line.swift`.

## Source

- [`stats-line.swift`](stats-line.swift)
