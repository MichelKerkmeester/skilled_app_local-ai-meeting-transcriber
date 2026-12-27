# Stepped slider

A slider that picks one of a small list of named steps, with an optional unset state. Tier 1, a single component. Follows Untitled UI's Slider and React Aria's Slider marks.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `label` | `String` | - | The label the caller supplies. | stored property |
| `steps` | `[Step]` | - | The steps the slider offers, with a title each. | stored property |
| `selection` | `Binding<Value?>` | - | The chosen value, held by the caller. | stored property |
| `unsetTitle` | `String` | `"Default"` | What the value reads while nothing is chosen, such as "Provider default". | stored property |
| `disabledReason` | `String?` | `nil` | Why the slider is off; a non-nil reason disables it and shows under the track. | stored property |
| `showsHeading` | `Bool` | `true` | False in a form row, whose own label and value stand beside the track. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots: label, current value, track, marks and thumb. With the heading shown, the label and its value stand on one line in the form section header. Each mark is a named step on the track. Every `TranscriberSliderTrack` mark is a 2 by 8 point `Capsule` tick centred on the 4 point track, standing 2 points above and below it. Marks at or before the current index use `textSecondary`. Later marks use `textTertiary`. All marks use `textTertiary` when the index is nil. The first and last step titles sit under the track in `metadata` ink, and a disabled reason shows under them when the slider cannot move.

**Variants and sizes.** No variant axis. Steps carry a value and title, `unsetTitle` names the default state, and `disabledReason` disables the control with its explanation. One width from the form column. The empty part of the track draws `borderStrong` and a mark not yet passed `textTertiary`, so the track shows on a raised panel. In the chat inspector, Provider default and Custom are separate segmented options. Provider default makes `chatCreativity` nil and hides the slider, leaving the provider's own sampling. Custom makes it non-nil and reveals the slider.

**States.** Rest, dragged, focused, disabled and unset. Dragging moves the thumb and selects a step. Keyboard navigation draws the accent focus ring on the thumb, and a mouse drag leaves none. Arrow keys step. A nil selection draws the hollow thumb at the middle step with `unsetTitle`. Disabled dims the track at the shared disabled opacity, takes no keyboard focus or drag, and reads Off with its reason.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `spacing24` | `24 px` | A gap or inset of 24 points on the shared spacing scale. |
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `TranscriberSteppedSliderMetrics.thumbSide` | `14` | The side of a stepped slider thumb. |
| `TranscriberSteppedSliderMetrics.markWidth` | `2` | The tick at each step, wider and taller than the track so it stands proud of it. |
| `TranscriberSteppedSliderMetrics.markHeight` | `8` | The height of a stepped slider tick mark. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `TranscriberSteppedSliderMetrics.unsetRingWidth` | `2` | The edge of the hollow thumb an unset step shows. |
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Native slider semantics with the adjustable action. Left and Right move between steps. VoiceOver reads the label and the current step title. When the slider cannot move it reads Off with the disabled reason. The marks are hidden from assistive technology.

**Usage.**

- Use it for a small ordered choice such as model capability or creativity.
- Use `TranscriberSlider` for a continuous value.
- Use `TranscriberSwitchStyle` for an on or off setting.

`showsHeading: false` draws the track alone for a form row whose label and value stand beside it.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/chat-settings-inspector.swift`: Chat settings inspector file, 1 mention.
- `app/native/sources/native-app/design-system/organisms/setting-control.swift`: Setting control (design-system/organisms/setting-control.md), 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Stepped slider gallery](../../../../../assets/screenshots/components/dark/stepped-slider.png)

Swift: `TranscriberSteppedSlider(label:steps:selection:unsetTitle:disabledReason:showsHeading:)` in `stepped-slider.swift`.

## Source

- [`stepped-slider.swift`](stepped-slider.swift)
