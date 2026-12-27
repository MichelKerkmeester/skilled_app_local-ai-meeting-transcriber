# Starting bar

The state row of a meeting that is asked for and records nothing yet. It stands where the recording bar comes, says what the start waits for and offers Cancel. Tier 1, a single component.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `message` | `String` | - | The message words shown. | stored property |
| `isShort` | `Bool` | `false` | A short page's lower row, the same as the recording bar's, so nothing jumps when recording starts. | stored property |
| `onCancel` | `() -> Void` | - | Called when the reader cancels. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots in drawing order: a spinner, the starting title, the `message` that says what the start waits for, and a Cancel button in the secondary style. The row stands in the page gutter on `backgroundBase` over a bottom hairline. It has no coral, no timer and no waveform, because each of those tells that sound is being recorded.

**Variants and sizes.** No variant axis. `isShort` takes the short recording bar height for a short page's lower row, so nothing jumps when recording starts.

**States.** Shown while a meeting starts, and removed when recording begins or the start is cancelled.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `MeetingPageMetrics.recordingBarGap` | `12` | The gap between recording bar parts. |
| `MeetingPageMetrics.recordingLabelSize` | `14` | The font size of the recording bar title label. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `MeetingPageMetrics.recordingModeSize` | `13` | The font size of the recording bar mode line. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `MeetingPageMetrics.recordingControlSize` | `.compact` | The step of every control of the bar. Their hit areas stay as high as a regular control. |
| `MeetingPageMetrics.recordingBarShortHeight` | `36` | The height of the recording bar on a short page. |
| `MeetingPageMetrics.recordingBarHeight` | `44` | The height of the recording bar. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The bar contains its children for VoiceOver. The spinner is hidden, because the title and message already say the start is waiting.

**Usage.**

- Use it in the recording bar's place while a meeting starts.
- Never use the recording bar with a zero timer in its place.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 1 mention.
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Starting bar gallery](../../../../../assets/screenshots/components/dark/starting-bar.png)

Swift: `TranscriberStartingBar(message:isShort:onCancel:)` in `starting-bar.swift`.

## Source

- [`starting-bar.swift`](starting-bar.swift)
