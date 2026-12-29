# Meeting now overlay

The every-display Meeting now veil for a due calendar meeting.

![Meeting now overlay gallery](meeting-now-overlay.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `MeetingNowOverlay` |
| Code | [`meeting-now-overlay.swift`](../../../../native/sources/native-app/design-system/organisms/meeting-now-overlay.swift) |
| Based on | [Untitled UI modals](https://www.untitledui.com/react/components/modals), with React Aria Dialog |
| Made for this app | Covers the screen for a starting meeting. No key joins or records before Tab. |

## When to use it

### Use it for

- The due-meeting veil inside the `MeetingDisplayPanel` set that `VeilDisplays` owns.

### Use something else

- A call notice: [Call notice](../call-notice/README.md).
- A menu trigger alone: [Menu trigger](../menu-trigger/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Status | The meeting status line | No |
| Title | The event title in 24 point medium | No |
| Platform row | The video icon and `On <platform>` | Yes |
| Attendees | The attendee stack with names | Yes |
| Divider | A divider between the attendees and the Capture block | No |
| Capture | The Capture label, named switch, source explanation and microphone notice | Yes |
| Actions | The split primary action, Snooze 1 min, Dismiss with its Escape cap and the Options panel | No |

### Veil

- A borderless veil covers every display in `NSScreen.screens` above every app and the menu bar, with a mirrored display counted once.
- Every display shows the same background and the same full card with working buttons.
- The meeting can be answered on the display the person looks at.
- Decorative artwork surrounds a 472 point raised card with a 28 point inset, 20 point corner radius and 24 point outer clearance.
- Each display fits its own card. A portrait, wide, scaled or small display keeps the whole card inside its frame.
- A blur theme shows the blurred desktop with Reduce transparency off.
- With Reduce transparency on, the sharp desktop shows through a 75 percent dark layer with no blur view.
- A preview without a desktop keeps its opaque ground.

### Status

- The status line holds the clock glyph and countdown or elapsed label. It holds the No meeting link words, in gray without a box, when there is none and the time range.
- A narrower card stacks the countdown, time range and badge on their own lines.
- The full card picks one status layout for the whole event, from the longest line the clock can show.
- When the badge does not fit beside the time on the full card, it takes its own line below. If that still does not fit, the time range takes its own line too.

### Card

- The Capture block has its label on its own line above the named switch and source explanation.
- The primary action sits at the left, with Snooze 1 min and Dismiss at the right.
- When one row does not fit, the primary spans its row with Snooze and Dismiss grouped below.
- When another meeting is due at the same time, a line under the people names it with `Also now` and counts the rest.

## Variants

### Case

| Case | Shows | Use it for |
|---|---|---|
| No meeting link | The gray words, In person on the Capture line, Microphone only and Transcribe only as the primary action | An event without a join link |
| Microphone blocked | The warning notice `Microphone access is off.` with Review access, Nothing is recorded until access is on and Join only as the primary action | A card with blocked microphone |

- The no-link case has no platform row or chevron menu. It keeps Snooze 1 min and Dismiss.
- The blocked case has no alternate actions or chevron menu.

## Sizes

- Each display sizes its own card. It grows with the main window zoom above 100 percent where that display holds it and keeps actual size otherwise.
- On a display narrower than the card, it shrinks with 24 points of clearance on each side.
- A portrait, short or small display keeps the card and its clearance inside the display's frame.
- The artwork stays at actual size.

## States

- The status line reads `Starts in N min` or `Starts in N sec` before the start, `Starting now` in the first minute and `Started N min ago` after.
- In the last three seconds the clock glyph and line turn `warningText` and keep their words.
- A blocked card looks for access each second. The usual source line returns once access is on.
- Options opens the action panel below the chevron with its alternate actions.

## Behaviour

### Keyboard capture

- The panels share one state. A capture mode picked on one panel shows on all.
- Any action on any panel or Escape closes every panel at once.
- The veil takes keyboard and pointer together without activating the app. Nothing reaches a covered app and that app stays frontmost behind it.
- Exactly one panel holds the keyboard: the panel under the pointer at the start, then the panel that was clicked. The panels never take the key back from each other.
- When another app comes forward, the key panel takes the keyboard back and waits for Tab.
- It leaves the keyboard to its own open menu, a macOS password prompt and an app alert. It returns when the alert closes.

### Displays and cost

- A window, the desktop or a search panel on a display without a veil keeps the keyboard.
- A covered window is judged against every veil frame.
- A display that comes, goes, moves or changes size gets a panel, loses its panel or gets its new frame.
- When the key display goes, another panel of the set takes the keyboard.
- With no screens the set waits. It comes back with the first screen while the meeting is still due.
- Only the key panel runs the moving artwork.
- The others draw the same artwork still and start moving when they become key.
- The countdown runs on every panel from one clock, with one sound and one VoiceOver speaker for the set.

## Keyboard and VoiceOver

### Keyboard

- `Escape`: closes an open action panel first. Otherwise it dismisses only the veil.
- Escape is handled once by the panel that is key and closes the whole set.
- `Escape` and Dismiss share a dismiss-only result and never end an established recording.
- `Tab`: enters the card on the key panel. Before that every key but Escape stops at the veil, so a leftover Return or Space never joins or records.
- The first stopped key brings `Press Tab to use the keyboard` in a capsule 12 points under the card.
- No button moves when the capsule comes or goes. Tab takes it away.

### VoiceOver

- VoiceOver enters on the title of the key panel only.
- It announces the status line only when the status moves between upcoming, final seconds and started, once for the set.
- VoiceOver hears the keyboard hint capsule once.
- Every action is a visible native control.

## Properties

<!-- component-pages:properties:start -->
<details>
<summary><b>All 18 properties</b></summary>

| Property | Type | Default | Meaning |
|---|---|---|---|
| `candidate` | `MeetingNowCandidate` | - | The next meeting the overlay offers. |
| `defaultAction` | `MeetingJoinDefaultAction` | - | The default action for joining the meeting. |
| `captureMode` | `MeetingCaptureMode?` | - | The capture mode in use, when one stands. |
| `microphoneBlocked` | `Bool` | `false` | Whether the microphone stands blocked. |
| `previewOptions` | `Bool` | `false` | Whether the overlay previews its alternatives. |
| `previewKeyboardHint` | `Bool` | `false` | Draws the held-key explanation at rest, for a render that cannot press a key. |
| `animatesArtwork` | `Bool` | `true` | Whether this panel runs the moving artwork. Only the panel that holds the keyboard moves. |
| `announces` | `Bool` | `true` | Whether this card speaks for the set. Only the key panel moves VoiceOver and announces. |
| `playsSound` | `Bool` | `true` | Whether the card opens and closes the overlay sound. A set plays one sound from its owner. |
| `onReview` | `() -> Void` | `{}` | Called when the reader reviews the request. |
| `captureModeNotice` | `String?` | `nil` | The notice words for the capture mode, when one stands. |
| `showsCaptureModeSwitch` | `Bool` | `MeetingNowCapabilities.hasCaptureModeSwitch` | Whether the overlay shows the capture mode switch. |
| `onAction` | `(MeetingJoinDefaultAction) -> Void` | - | Called with the joining action the reader picks. |
| `onSelectCaptureMode` | `(MeetingCaptureMode) -> Void` | - | Called with the capture mode the reader picks. |
| `onDismiss` | `() -> Void` | - | Called when the part is dismissed. |
| `onSnooze` | `() -> Void` | - | Called when the reader snoozes the meeting. |
| `drawsCardOnly` | `Bool` | `false` | Draws the card alone at actual size, without the veil, its key monitor or an AppKit view, for the theme preview picture. |
| `m` | `-` | `TranscriberMetrics.fixed` | The one scale of the card. The body sets it on the copy that may grow with the window. |

</details>
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 44 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `opacityLight` | `0.2` | A light plain opacity step. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `stateOverlayPressed` | `0.11` | A neutral overlay over a filled face while pressed. |
| `stateOverlayHover` | `0.06` | Shared neutral hover and pressed feedback steps for button fills, so every kind moves by the same two amounts. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `MeetingNowMetrics.optionsHang` | `46` | How far the alternatives panel hangs back over the Meeting now card. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `MeetingNowMetrics.cardWidth` | `472` | The width of the Meeting now card. |
| `MeetingNowMetrics.outerClearance` | `24` | The clearance the Meeting now card keeps from the display edge. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `MeetingNowMetrics.keyboardHintHeight` | `30` | The height of the keyboard hint capsule under the Meeting now card. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `MeetingNowMetrics.gap12` | `TranscriberStep.space12` | A 12 point gap on the Meeting now card. |
| `MeetingNowMetrics.inset` | `28` | The inset of the Meeting now card. |
| `MeetingNowMetrics.cornerRadius` | `TranscriberStep.corner16` | The corner radius of the Meeting now card. |
| `MeetingNowMetrics.gap8` | `TranscriberStep.space8` | An 8 point gap on the Meeting now card. |
| `MeetingNowMetrics.dividerBlockSpacing` | `TranscriberStep.space20` | The spacing around the divider block on the Meeting now card. |
| `MeetingNowMetrics.gap20` | `TranscriberStep.space20` | A 20 point gap on the Meeting now card. |
| `MeetingNowMetrics.statusRowHeight` | `18` | The height of the status row on the Meeting now card. |
| `body` | `fontSize 13 px, fontWeight 400` | The body type role at 13 points with regular weight. |
| `title1` | `fontSize 20 px, fontWeight 500` | The title1 type role at 20 points with medium weight. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `MeetingNowMetrics.avatarOverlap` | `6` | How far attendee avatars overlap on the Meeting now card. |
| `MeetingNowMetrics.avatarSize` | `22` | The size of the attendee avatars on the Meeting now card. |
| `MeetingNowMetrics.avatarFontSize` | `8` | The font size of the attendee avatars on the Meeting now card. |
| `MeetingNowMetrics.peopleRowHeight` | `22` | The height of the people row on the Meeting now card. |
| `headline` | `fontSize 13 px, fontWeight 600` | The headline type role at 13 points with semibold weight. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Other files

- Overlay theme preview file: `overlay-theme-preview.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- The behaviour model is `MeetingNowLogic` in `meeting-now-overlay.swift`.
- `VeilDisplays` in `veil-displays.swift` owns one panel per display, the key panel, the shared clock, the sound session and the display observers. The controller asks it to show, hide and return its frames.
