# Stats line

The shared figures line of the meetings area, with the Privacy switch and its explanation.

![Stats line gallery](stats-line.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberStatsLine` |
| Code | [`stats-line.swift`](../../../../native/sources/native-app/design-system/molecules/stats-line.swift) |
| Based on | No Untitled UI part, the Notice and Switch parts |
| Made for this app | Figures of the library and the privacy switch. |

## When to use it

### Use it for

- The activity feed figures line, through `TranscriberStatsLine`.
- `TranscriberPrivacyControl` on the activity feed, or in the Meetings and Folders page bars while Privacy is on.
- `TranscriberPrivacyNote` under the activity feed's line while Privacy is on. The Meetings list keeps the switch alone.
- `TranscriberPrivacyLogic.explanation` as the one warning beside the switch.
- Never rely on a native tooltip alone for the explanation.

### Use something else

- Never build a private copy of the switch or explanation.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Figures | Quiet buttons of values and labels | Yes |
| Privacy label | Privacy with an `eyeSlash` glyph | No |
| Privacy switch | A compact switch labelled Privacy mode | No |
| Privacy explanation | A 12 point overlay naming what Privacy does not stop | Yes |
| Privacy note | The persistent note under the line | Yes |

- `TranscriberStatsLine` draws figures as one row of quiet buttons, each a medium `textPrimary` value with its `textTertiary` label.
- `TranscriberPrivacyControl` draws the Privacy label and `eyeSlash` glyph beside the switch. With `showsTitle` off it keeps the glyph and switch for a narrow row.
- `TranscriberPrivacyNote` draws the note under the activity feed's line while Privacy is on.
- `TranscriberPrivacyLogic` holds the note, the explanation and the announcement. The note names what stays on this Mac.
- The line uses 12 point `caption` with tabular digits and the 26 by 15 compact switch.

## States

| State | What changes |
|---|---|
| Rest | Figures are quiet buttons and the switch shows off or on |
| Hover | The explanation appears before toggling, even while Privacy is off |
| Focused | The explanation appears while the last input is keyboard |
| Privacy on | The note stays under the line or bar |
| Privacy off | The note hides and the switch stays off |
| Toggle | VoiceOver announces the change through `AccessibilityNotification.Announcement` |

- Figures rest, hover and press through the shared quiet button style. The switch fill follows the shared switch style.
- Motion is none.

## Behaviour

### Explanation placement

- The explanation is 300 points wide. It hangs 4 points below the control from its trailing edge, so it stays inside the window and longer text grows down.
- On a line at the pane's leading edge, `explanationGrowsFromLeading` hangs the panel from the control's leading edge so it grows right.
- A screen raises the figures line or page bar above the list, so the list never covers the explanation.

## Keyboard and VoiceOver

### Keyboard

- The figures are buttons that open their Insights section. The switch keeps its native keys.

### VoiceOver

- Each figure is a button labelled with its value and label, with `stat.help` as its hint and tooltip.
- The switch reads Privacy mode and announces each change.
- The explanation is hidden from assistive technology. The switch carries the sentence as help and the note reads in order.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `stats` | `[ActivityStat]` | - | The activity figures the line lays out. |
| `leadingPeriod` | `String?` | `nil` | The leading period words, when one stands. |
| `onSelect` | `(InsightsSection) -> Void` | - | Called when the reader chooses. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 15 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `TranscriberStatsMetrics.explanationWidth` | `300` | The width of the explanation panel under the Privacy control. Its height follows the text, so nothing may place the panel by a fixed distance to its bottom edge. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Activity feed screen: `activity-feed-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- The activity feed passes `ActivityStatsLogic.stats` from `appState.dictationStats` and `appState.meetingStats`, with meetings per `MeetingsListLogic.showsMeetingsFigure`.
