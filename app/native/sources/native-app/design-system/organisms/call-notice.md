# Call notice

The floating call notice card for the call-end countdown, the post-stop Undo notice, the advisory signal-lost notice and the meeting prompt. Tier 2, a behaviour model and a Root with named slots. Follows Untitled UI's Alerts and React Aria's Dialog, and Radix's Alert Dialog for the advisory close and its consequence.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `model` | `TranscriberCallNoticeModel` | - | The model that holds the part's state and rules. | stored property |
| `onPrimary` | `(() -> Void)?` | `nil` | Called when the primary action runs. | stored property |
| `onSecondary` | `(() -> Void)?` | `nil` | Called when the secondary action runs. | stored property |
| `onDismiss` | `(() -> Void)?` | `nil` | Called when the part is dismissed. | stored property |
| `image` | `NSImage?` | `nil` | The meeting platform's own icon, drawn in the primary button. | stored property |
| `tintsImage` | `Bool` | `false` | Whether the glyph image takes a tint. | stored property |
| `splitSections` | `[TranscriberActionSection]` | `[]` | The other ways to answer. With any, the primary action is a split button. | stored property |
| `splitSymbol` | `String?` | `nil` | The glyph of the split action, when one stands. | stored property |
| `splitMenuTitle` | `String` | `""` | The title of the split action menu. | stored property |
| `splitHelp` | `String?` | `nil` | The help words for the split action. | stored property |
| `onBody` | `(() -> Void)?` | `nil` | Runs on a click on the words, for a prompt that opens from its body. | stored property |
| `pointerIsOver` | `Bool` | `false` | True while the host sees the pointer over its panel. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** One low row on a raised card with a 16 point corner and a hairline edge. At the left stand two short lines: a 14 point medium title and a 13 point quieter line that opens with a coloured state word. At the right, centred on the same line, stand the actions at 36 points with the 6 point button corner. The split button is one face with one hairline between its halves, which are square where they meet. The close control lies over the top right corner and takes no room. Only the countdown has the 3 point timed strip. The card draws no icon of its own.

**Variants and sizes.** One axis, `kind`, with `countdown`, `undo`, `advisory` and `prompt`, all 512 points wide and one height for the same number of lines. The meeting prompt shows the meeting's name over its state and time, such as "now · 1:40 PM to 2:00 PM", with the state "now", "in 2 min" or "started 3 min ago". Its button is the neutral split button with the platform's own icon: "Join Google Meet" for a plain join, or the armed action such as "Join & transcribe", and a chevron for the other ways and Record as. The countdown shows "Recording stops in 10 seconds" over "Call ended · still recording" with Stop now and Keep recording. The advisory shows "Meeting signal lost" over "Recording continues even if this notice closes." with Stop recording. The inactivity form asks "Is the meeting still happening?" over "Recording · no speech for a while" with Stop recording and Keep recording. The undo notice shows "Meeting stopped" over "Undo resumes this meeting." with the remaining time and Undo. Keep recording is drawn last at the right in every notice that has it and is the countdown's filled, safe default.

**States.** The state word takes `recording` while a meeting or recording is on or starts, `textSecondary` before the start and `warningText` for an ended call. The final three countdown seconds turn the title and the strip to `warningText` and read "1 second" singular. The close control shows while the pointer is over the card or the keyboard is in it. While the pointer holds the Undo notice open, its remaining time stands still. Words that do not fit wrap, and the actions stand under them only when the row has no room. A long meeting name in the prompt is cut at its end and kept in the help.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `recording` | `#FF6363` | Live state, recording dots, waveforms and badges. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `TranscriberCallNoticeMetrics.sideInset` | `TranscriberMetrics.fixed.spacing20` | The side inset of a call notice. |
| `TranscriberCallNoticeMetrics.verticalInset` | `TranscriberMetrics.fixed.spacing16` | The vertical inset of a call notice. |
| `TranscriberCallNoticeMetrics.cardWidth` | `512` | The width of a call notice card. |
| `TranscriberCallNoticeMetrics.cornerRadius` | `TranscriberMetrics.fixed.cornerLarge` | The corner radius of a call notice card. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `info` | `#56C2FF` | Agent activity on screen and an available update. |
| `TranscriberCallNoticeMetrics.stripHeight` | `3` | The height of the call notice countdown strip. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `TranscriberCallNoticeMetrics.minimumWordsWidth` | `160` | The least the words take beside the buttons. With less left for them, the buttons stand under the words. |
| `largeControlHeight` | `36 px` | The height of a large control. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `TranscriberCallNoticeMetrics.titleSize` | `TranscriberStep.text14` | The font size of a call notice title. |
| `TranscriberCallNoticeMetrics.messageSize` | `TranscriberStep.text13` | The font size of a call notice message. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `TranscriberCallNoticeMetrics.promptMenuWidth` | `220` | The width of the call notice prompt menu. |
| `TranscriberCallNoticeMetrics.closeSize` | `18` | The size of the call notice close button. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** No widget pattern. The title is a header, each action is a native button and the close control reads Close notice. It is always there for VoiceOver and the keyboard, also while out of sight. The countdown has none, announces each second and never takes focus. The card stays at actual size when the main window zooms.

**Usage.**

- Use `TranscriberCallNotice` for every floating call notice: countdown, Undo, signal loss or transcript inactivity and the meeting prompt.
- Use `TranscriberNotice` for in-window notices and the action-bar toast.
- Do not draw another AppKit notice card by hand.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/meeting-notification-controller.swift`: Meeting notification controller file, 6 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Call notice gallery](../../../../../assets/screenshots/components/dark/call-notice.png)

Swift: `TranscriberCallNotice(model:onPrimary:onSecondary:onDismiss:image:tintsImage:splitSections:splitSymbol:splitMenuTitle:splitHelp:onBody:pointerIsOver:)` in `design-system/organisms/call-notice.swift`. Models: `TranscriberCallNoticeLogic`, `TranscriberCallNoticeMetrics` and `TranscriberCallNoticeModel` in `design-system/organisms/call-notice.swift`.

## Source

- [`call-notice.swift`](call-notice.swift)
