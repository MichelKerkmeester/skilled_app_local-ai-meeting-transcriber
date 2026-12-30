# Call notice

The floating card for the call countdown, Undo, signal loss and the meeting prompt.

![Call notice gallery](call-notice.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `TranscriberCallNotice` |
| Code | [`call-notice.swift`](../../../../native/sources/native-app/design-system/organisms/call-notice.swift) |
| Based on | [Untitled UI's public alerts page](https://www.untitledui.com/react/components/alerts) (public page, not in the open library), React Aria and Radix dialogs |
| Made for this app | A floating notice that never takes the keyboard and counts down to recording. |

## When to use it

### Use it for

- Every floating call notice: countdown, Undo, signal loss or transcript inactivity and the meeting prompt.

### Use something else

- In-window notices and the action-bar toast: [Notice](../../molecules/notice/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Card | A raised card at `cardWidth` with `cornerRadius` and a hairline edge | No |
| Title | A line at `titleSize` medium | No |
| State word and message | A line at `messageSize` that opens with the coloured state word | No |
| Actions | Buttons at `largeControlHeight` with `cornerSmall`, centred on the same line | Yes |
| Close control | An x over the top right corner that takes no room | Yes |
| Timed strip | A `stripHeight` strip along the bottom of the countdown | Yes |

- The card is one low row with words at left and actions at right.
- The split button is one face with one hairline between its halves, which are square where they meet.
- Only the countdown has the timed strip. Only a notice other than the countdown carries the close control.
- The card draws no icon of its own. A platform icon can stand in the prompt's primary button.
- Words that do not fit wrap. Actions stand under the words only when the row has no room.
- A long meeting name in a prompt is cut at its end and kept in its help.
- The card stays at actual size when the main window zooms.

## Variants

### Kind

| Value | Looks like | Use it for |
|---|---|---|
| `countdown` | "Recording stops in 10 seconds" over "Call ended · still recording", with Stop now and Keep recording | The call-end countdown |
| `undo` | "Meeting stopped" over "Undo resumes this meeting.", with the remaining time and Undo | After the meeting stops |
| `advisory` | "Meeting signal lost" over "Recording continues even if this notice closes.", with Stop recording | Signal loss or transcript inactivity |
| `prompt` | The meeting name over its state and time, with a neutral split button and platform icon | A meeting that starts or was detected |

- The prompt time reads like "now · 1:40 PM to 2:00 PM". State words are "now", "in 2 min" or "started 3 min ago".
- The prompt button says "Join Google Meet" for a plain join, or the armed action such as "Join & transcribe". A chevron opens the other ways and Record as.
- The inactivity form asks "Is the meeting still happening?" over "Recording · no speech for a while". It offers Stop recording and Keep recording.
- Keep recording draws last at the right in every notice that has it. It is the countdown's primary safe default.

## States

| State | What changes |
|---|---|
| State word tone | `recording` when live or starting, `textTertiary` before the start and `warningText` when the call may be over or ended. |
| Final countdown | The last three seconds turn the title and strip to `warningText`. The last second reads "1 second". |
| Close control | Shows while the pointer is over the card or the keyboard is in it. |
| Undo time held | While the pointer holds the Undo notice open, its remaining time stands still. |

## Keyboard and VoiceOver

### Keyboard

- Each action is a native button.
- The countdown never takes focus.

### VoiceOver

- No widget pattern. The title is a header and the close control reads Close notice, still available while out of sight.
- The countdown has no close control. It announces each second.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `model` | `TranscriberCallNoticeModel` | - | The model that holds the part's state and rules. |
| `onPrimary` | `(() -> Void)?` | `nil` | Called when the primary action runs. |
| `onSecondary` | `(() -> Void)?` | `nil` | Called when the secondary action runs. |
| `onDismiss` | `(() -> Void)?` | `nil` | Called when the part is dismissed. |
| `image` | `NSImage?` | `nil` | The meeting platform's own icon, drawn in the primary button. |
| `tintsImage` | `Bool` | `false` | Whether the glyph image takes a tint. |
| `splitSections` | `[TranscriberActionSection]` | `[]` | The other ways to answer. With any, the primary action is a split button. |
| `splitSymbol` | `String?` | `nil` | The glyph of the split action, when one stands. |
| `splitMenuTitle` | `String` | `""` | The title of the split action menu. |
| `splitHelp` | `String?` | `nil` | The help words for the split action. |
| `onBody` | `(() -> Void)?` | `nil` | Runs on a click on the words, for a prompt that opens from its body. |
| `pointerIsOver` | `Bool` | `false` | True while the host sees the pointer over its panel. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 23 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `recording` | `#FF6363` | Live state, recording dots, waveforms and badges. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `TranscriberCallNoticeMetrics.sideInset` | `TranscriberMetrics.fixed.spacing20` | The side inset of a call notice. |
| `TranscriberCallNoticeMetrics.verticalInset` | `TranscriberMetrics.fixed.spacing16` | The vertical inset of a call notice. |
| `TranscriberCallNoticeMetrics.cardWidth` | `544` | The width of a call notice card. |
| `TranscriberCallNoticeMetrics.cornerRadius` | `TranscriberMetrics.fixed.cornerFloatingPanel` | The corner radius of a call notice card. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `TranscriberCallNoticeMetrics.stripHeight` | `3` | The height of the call notice countdown strip. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `TranscriberCallNoticeMetrics.minimumWordsWidth` | `160` | The least the words take beside the buttons. With less left for them, the buttons stand under the words. |
| `largeControlHeight` | `36 px` | The height of a large control. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `TranscriberCallNoticeMetrics.titleSize` | `TranscriberStep.text13` | The font size of a call notice title. |
| `TranscriberCallNoticeMetrics.messageSize` | `TranscriberStep.text13` | The font size of a call notice message. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `TranscriberCallNoticeMetrics.closeSize` | `18` | The size of the call notice close button. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Other files

- Meeting notification controller file: `meeting-notification-controller.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Do not draw another AppKit notice card by hand.
