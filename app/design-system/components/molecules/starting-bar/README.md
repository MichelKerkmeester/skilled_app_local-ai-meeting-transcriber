# Starting bar

The state row of a meeting that is asked for and records nothing yet.

![Starting bar gallery](starting-bar.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberStartingBar` |
| Code | [`starting-bar.swift`](../../../../native/sources/native-app/design-system/molecules/starting-bar.swift) |
| Based on | [Untitled UI loading indicators](https://www.untitledui.com/react/components/loading-indicators) |
| Made for this app | Says that a meeting starts and offers Cancel. |

## When to use it

### Use it for

- The recording bar's place while a meeting starts.

### Use something else

- Never use the recording bar with a zero timer in its place.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Spinner | A progress spinner in the leading slot | No |
| Status | The starting title, 14 points semibold in `textPrimary` | No |
| Message | The words that say what the start waits for, 13 points medium in `textRow` | No |
| Cancel | A secondary button labelled Cancel | No |

- The status reads Starting.
- The row stands in the page gutter on `backgroundBase` over a bottom `listHairline`.
- The row is 44 points high. `isShort` takes the 36 point short row, so nothing jumps when recording starts.
- The Cancel button is compact and secondary, with the help `Cancel this start`.
- It has no coral, no timer and no waveform, because each of those tells that sound is being recorded.

## States

- Shown while a meeting starts. Removed when recording begins or the start is cancelled.

## Keyboard and VoiceOver

### Keyboard

- The Cancel button keeps its button role and keys.

### VoiceOver

- The bar contains its children for VoiceOver.
- The spinner is hidden, because the title and message already say the start is waiting.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `message` | `String` | - | The message words shown. |
| `isShort` | `Bool` | `false` | A short page's lower row, the same as the recording bar's, so nothing jumps when recording starts. |
| `onCancel` | `() -> Void` | - | Called when the reader cancels. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `MeetingPageMetrics.recordingBarGap` | `TranscriberStep.space12` | The gap between recording bar parts. |
| `MeetingPageMetrics.recordingLabelSize` | `TranscriberStep.text13` | The font size of the recording bar title label. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `MeetingPageMetrics.recordingModeSize` | `TranscriberStep.text13` | The font size of the recording bar mode line. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `MeetingPageMetrics.recordingControlSize` | `.compact` | The step of every control of the bar. Their hit areas stay as high as a regular control. |
| `MeetingPageMetrics.recordingBarShortHeight` | `36` | The height of the recording bar on a short page. |
| `MeetingPageMetrics.recordingBarHeight` | `44` | The height of the recording bar. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Components screen: `design-system/components-screen.swift`
- Meeting detail screen: `meeting-detail-view.swift`
<!-- component-pages:where-used:end -->
