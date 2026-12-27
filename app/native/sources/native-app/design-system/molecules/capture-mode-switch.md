# Capture mode switch

The one control that picks how a meeting listens, Live meeting or In person. Tier 1, a single component. Follows React Aria's ToggleButtonGroup and Ark UI's Segment Group, with the Untitled UI toggles as the visual reference.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `mode` | `MeetingCaptureMode` | - | The capture mode in use. | stored property |
| `size` | `MeetingCaptureModeSwitch.Size` | `.compact` | The size step the part takes. | stored property |
| `style` | `MeetingCaptureModeSwitch.Style` | `.icon` | The style step the part takes. | stored property |
| `modes` | `[MeetingCaptureMode]` | `MeetingCaptureModeControl.order` | The modes the control offers. A no-link event offers In person alone, never a silent flip of a hidden Live meeting segment. | stored property |
| `notice` | `String?` | `nil` | The notice words shown under the switch, when one stands. | stored property |
| `standsAlone` | `Bool` | `true` | False where a named switch shares its line with another control. | stored property |
| `onSelect` | `(MeetingCaptureMode) -> Void` | - | Called when the reader chooses. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** A track holding one segment per available mode, each segment a glyph and, in the named style, a visible label. The selected segment sits on the tinted plate with its selection outline. The track has a 1 point `surfaceBorder` edge on `surfacePrimary`. Live meeting draws `person.2.wave.2`, two people with sound arcs. In person draws `person.2`, the same two people without arcs. Each segment draws one symbol at every size, so the two stay apart at 14 points.

**Variants and sizes.** One axis, `style`, with `icon` and `named`, and one axis, `size`, with `mini` and `compact`. The track with its 2 point inset stands at a control height, so each segment is that height less 4. The `icon` style draws the glyph pair in segments of 20 by 18 points in mini and 26 by 18 in compact, a track 22 high, and takes a press over 24. The `named` style draws the labels "Live meeting" and "In person" in fixed segments of 132 and 112 points. Its track is 30 points high alone in its row, with segments of 26, and 28 with `standsAlone: false`, beside another control, with segments of 24. A no-link event offers the In person segment alone.

**States.** Rest, hover, pressed, focused and selected come from `TranscriberButtonStyle`. A disabled control draws its glyphs in `textTertiary`. The selected mode reads in `accentText` and every other mode in `textSecondary`.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `MeetingCaptureModeSwitchMetrics.inset` | `TranscriberStep.space2` | The track inset of the capture mode switch. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `MeetingCaptureModeSwitchMetrics.iconMiniSegment` | `CGSize(width: 20, height: TranscriberControlSize.compact.height - 2 * inset)` | Both icon forms stand with their track at the dense control height. The mini form is only narrower, so a narrow card keeps room for its start time. |
| `MeetingCaptureModeSwitchMetrics.iconCompactSegment` | `CGSize(width: 26, height: TranscriberControlSize.compact.height - 2 * inset)` | The segment size of the compact icon capture mode switch. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `MeetingCaptureModeSwitchMetrics.namedSpacing` | `TranscriberStep.space6` | The gap between the named capture mode segments. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `MeetingCaptureModeSwitchMetrics.minimumHitHeight` | `24` | The least height of the area that takes a click, however low the segment is drawn. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Two radio-like buttons. Return or Space activates the focused segment, and the selected segment carries the selected trait. VoiceOver reads the control label Capture mode, its value as the mode label and each segment by its visible label. The tooltip names the consequence and the Command-L switch.

**Usage.**

- Use `MeetingCaptureModeSwitch` wherever a meeting's listening mode is chosen: Today cards, the floating transcript and the Meeting now overlay.
- Use the `named` style in the Meeting now overlay so the source decision is never left to an icon alone.
- Do not build an icon-only mode selector for the overlay.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/organisms/meeting-now-overlay.swift`: Meeting now overlay (design-system/organisms/meeting-now-overlay.md), 1 mention.
- `app/native/sources/native-app/floating-meeting-transcript-panel.swift`: Floating meeting transcript panel file, 1 mention.
- `app/native/sources/native-app/overlay-artwork/compositions.swift`: Compositions file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Capture mode switch gallery](../../../../../assets/screenshots/components/dark/capture-mode-switch.png)

Swift: `MeetingCaptureModeSwitch(mode:size:style:modes:notice:standsAlone:onSelect:)` in `design-system/molecules/capture-mode-switch.swift`. Models: `MeetingCaptureModeControl` in `design-system/molecules/capture-mode-switch.swift`.

## Source

- [`capture-mode-switch.swift`](capture-mode-switch.swift)
