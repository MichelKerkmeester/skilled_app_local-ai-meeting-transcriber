# Meeting now overlay

The full-display Meeting now veil for a due calendar meeting. Tier 2, a behaviour model and a Root with named slots. Follows Untitled UI's Modals and React Aria's Dialog.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `candidate` | `MeetingNowCandidate` | - | The next meeting the overlay offers. | stored property |
| `defaultAction` | `MeetingJoinDefaultAction` | - | The default action for joining the meeting. | stored property |
| `captureMode` | `MeetingCaptureMode?` | - | The capture mode in use, when one stands. | stored property |
| `microphoneBlocked` | `Bool` | `false` | Whether the microphone stands blocked. | stored property |
| `previewOptions` | `Bool` | `false` | Whether the overlay previews its alternatives. | stored property |
| `previewKeyboardHint` | `Bool` | `false` | Draws the held-key explanation at rest, for a render that cannot press a key. | stored property |
| `onReview` | `() -> Void` | `{}` | Called when the reader reviews the request. | stored property |
| `captureModeNotice` | `String?` | `nil` | The notice words for the capture mode, when one stands. | stored property |
| `showsCaptureModeSwitch` | `Bool` | `MeetingNowCapabilities.hasCaptureModeSwitch` | Whether the overlay shows the capture mode switch. | stored property |
| `onAction` | `(MeetingJoinDefaultAction) -> Void` | - | Called with the joining action the reader picks. | stored property |
| `onSelectCaptureMode` | `(MeetingCaptureMode) -> Void` | - | Called with the capture mode the reader picks. | stored property |
| `onDismiss` | `() -> Void` | - | Called when the part is dismissed. | stored property |
| `onSnooze` | `() -> Void` | - | Called when the reader snoozes the meeting. | stored property |
| `drawsCardOnly` | `Bool` | `false` | Draws the card alone at actual size, without the veil, its key monitor or an AppKit view, for the theme preview picture. | stored property |
| `m` | `-` | `TranscriberMetrics.fixed` | The one scale of the card. The body sets it on the copy that may grow with the window. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** A borderless veil that covers the whole active display above every app and the menu bar, with the theme artwork as decoration around a 472 point raised card with a 28 point inset, a 20 point corner radius and 24 points of outer clearance. A blur theme shows the blurred desktop with Reduce transparency off and the sharp desktop through a 75 percent dark layer with it on. The second case draws no blur view, and a preview without a desktop keeps its opaque ground. The status holds the clock glyph and the countdown or elapsed label, the No meeting link badge when there is none and the time range. A card narrower than its 472 points stacks the countdown, the range and the badge. The full card's status keeps one layout from the countdown to the end of the event, chosen from the longest line the clock can show. When the badge does not fit beside the time on the full card, it takes its own line below, and then the time range does too. A card narrower than its 472 points, on a display that cannot hold it, always stacks the countdown, the time range and the badge on lines of their own. When another meeting is due at the same time, a line under the people names it with Also now and counts the rest. Below sit the 24 point medium title, platform row, attendee stack with names, divider, the Capture block with its label on its own line above the named switch and the source explanation, the microphone notice when access is off, and the action group with Join split at the left and Snooze 1 min and Dismiss with its Escape cap at the right. When one row does not fit, the primary spans its row and Snooze and Dismiss group below it.

**Variants and sizes.** The Capture block always precedes the action group, and its label never shares a line with the switch. The no-link variant adds the No meeting link badge and names In person on the Capture line with Microphone only. It keeps **Transcribe only** as the primary action, with **Snooze 1 min** and **Dismiss** still visible and no platform row or chevron menu. The blocked variant adds the warning notice with Review access, reads Nothing is recorded until access is on. under the switch and keeps Join only with no chevron. The card grows with the main window zoom as one where the display holds it, and keeps actual size where the display cannot hold it. The artwork behind it stays at actual size. On a display too narrow for one row of actions the primary spans its row and Snooze and Dismiss group below it. The card shrinks with 24 points of clearance on a display narrower than itself.

**States.** The status line reads Starts in 42 sec before start and Started 2 min ago after, in one line with announcements only when it moves between upcoming, the final seconds and started. In the last three seconds the clock glyph and line turn `warningText` and keep their words. A card with the microphone blocked looks for access each second, so the usual source line returns by itself once access is on. The Options state opens the action panel below the chevron with the two alternate actions.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `onAccent` | `#454647` | Text and glyphs drawn on an `accent` fill: Iron, or white when white contrasts more. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `opacityLight` | `0.2` | A light plain opacity step. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `accent` | `#E6E6E6` | Fills for primary actions and selection. |
| `shadow` | `#000000` | Full-strength black for shadow and scrim fills, drawn with the opacity roles. |
| `accentStateShade` | `#454647` | Hover and pressed shading over an accent fill. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `stateOverlayPressed` | `0.11` | A neutral overlay over a filled face while pressed. |
| `stateOverlayHover` | `0.06` | Shared neutral hover and pressed feedback steps for button fills, so every kind moves by the same two amounts. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `MeetingNowMetrics.optionsWidth` | `200` | The width of the alternatives panel on the Meeting now card. |
| `MeetingNowMetrics.optionsHang` | `46` | How far the alternatives panel hangs back over the Meeting now card. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `MeetingNowMetrics.cardWidth` | `472` | The width of the Meeting now card. |
| `MeetingNowMetrics.outerClearance` | `24` | The clearance the Meeting now card keeps from the display edge. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `MeetingNowMetrics.keyboardHintHeight` | `30` | The height of the keyboard hint capsule under the Meeting now card. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `MeetingNowMetrics.gap12` | `TranscriberStep.space12` | A 12 point gap on the Meeting now card. |
| `MeetingNowMetrics.inset` | `28` | The inset of the Meeting now card. |
| `MeetingNowMetrics.cornerRadius` | `TranscriberStep.corner20` | The corner radius of the Meeting now card. |
| `MeetingNowMetrics.gap8` | `TranscriberStep.space8` | An 8 point gap on the Meeting now card. |
| `MeetingNowMetrics.dividerBlockSpacing` | `TranscriberStep.space20` | The spacing around the divider block on the Meeting now card. |
| `MeetingNowMetrics.gap20` | `TranscriberStep.space20` | A 20 point gap on the Meeting now card. |
| `MeetingNowMetrics.statusRowHeight` | `18` | The height of the status row on the Meeting now card. |
| `body` | `fontSize 14 px, fontWeight 400` | The body type role at 14 points with regular weight. |
| `MeetingNowMetrics.badgeHeight` | `26` | The height of the no-link badge on the Meeting now card. |
| `title1` | `fontSize 24 px, fontWeight 500` | The title1 type role at 24 points with medium weight. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `MeetingNowMetrics.avatarOverlap` | `6` | How far attendee avatars overlap on the Meeting now card. |
| `MeetingNowMetrics.avatarSize` | `22` | The size of the attendee avatars on the Meeting now card. |
| `MeetingNowMetrics.avatarFontSize` | `8` | The font size of the attendee avatars on the Meeting now card. |
| `MeetingNowMetrics.peopleRowHeight` | `22` | The height of the people row on the Meeting now card. |
| `headline` | `fontSize 14 px, fontWeight 600` | The headline type role at 14 points with semibold weight. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** VoiceOver enters on the title only. Escape closes an open action panel first and otherwise dismisses only the veil. The veil takes the keyboard and the pointer together without activating the app, so nothing reaches the covered app and that app stays frontmost behind it. Every key but Escape stops at the veil until Tab enters the card, so a leftover Return or Space never joins or records. The first key it stops brings Press Tab to use the keyboard in a capsule 12 points under the card. VoiceOver hears it once, no button moves and Tab takes it away. When another app comes forward the veil takes the keyboard back and waits for Tab again, except from its own menu, an app alert or a macOS password prompt. A window on another display is not covered and keeps the keyboard, and so do the desktop and a search panel there. The veil steps aside for an app alert and returns when it closes. Every action is a visible native control.

**Usage.** Use `MeetingNowOverlay` inside `MeetingDisplayPanel` for the due-meeting veil. Use `TranscriberCallNotice` for call notices and `TranscriberMenuTrigger` alone for a menu trigger.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/overlay-theme-preview.swift`: Overlay theme preview file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Meeting now overlay gallery](../../../../../assets/screenshots/components/dark/meeting-now-overlay.png)

Swift: `MeetingNowOverlay(candidate:defaultAction:captureMode:microphoneBlocked:previewOptions:previewKeyboardHint:onReview:captureModeNotice:showsCaptureModeSwitch:onAction:onSelectCaptureMode:onDismiss:onSnooze:)` in `design-system/organisms/meeting-now-overlay.swift`.

## Source

- [`meeting-now-overlay.swift`](meeting-now-overlay.swift)
