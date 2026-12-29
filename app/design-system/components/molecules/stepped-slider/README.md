# Stepped slider

A slider that picks one of a small set of named steps, with an optional unset state.

![Stepped slider gallery](stepped-slider.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberSteppedSlider` |
| Code | [`stepped-slider.swift`](../../../../native/sources/native-app/design-system/molecules/stepped-slider.swift) |
| Based on | [Untitled UI sliders](https://www.untitledui.com/react/components/sliders), with React Aria Slider marks |
| Made for this app | Named steps that a click anywhere picks. An unset state has its own thumb. |

## When to use it

### Use it for

- A small ordered choice such as model capability or creativity.

### Use something else

- A continuous value: `TranscriberSlider`.
- An on or off setting: `TranscriberSwitchStyle`.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Label | The step label with its current value | No |
| Value | The current step title, or `unsetTitle` while unset | No |
| Track | A 4 point `borderStrong` capsule with `textRow` fill | No |
| Marks | A 2 by 8 point tick per step, centred on the track | No |
| Thumb | A 14 point `textPrimary` circle with a `borderStrong` hairline ring | No |
| Unset state | A hollow `backgroundBase` thumb with a 2 point `borderStrong` ring | Yes |

- With the heading shown, label and value stand in the form section header line.
- Marks at or before the current index use `textTertiary`, so each tick stands out on the filled part of the track. Later marks use `textRow`, so each tick stands out on the empty part.
- All marks use `textRow` when the index is nil.
- The first and last titles sit under the track in `metadata` ink.
- A disabled reason shows under the track when the slider cannot move.
- One width from the form column.
- The empty track draws `borderStrong`, so it shows on a raised panel.

## States

| State | What changes |
|---|---|
| Rest | The `textRow` fill runs to the `textPrimary` thumb |
| Dragged | The thumb follows the pointer and selects a step |
| Focused | Keyboard navigation draws the accent focus ring on the thumb. A mouse drag leaves none |
| Disabled | The track dims at `disabledGraphic`, takes no keyboard focus or drag, and reads Off with its reason |
| Unset | A nil selection draws the hollow mid thumb and reads `unsetTitle` |

## Behaviour

### Chat inspector

- In the chat inspector Provider default and Custom are separate segmented options.
- Provider default makes `chatCreativity` nil and hides the slider, leaving the provider's own sampling.
- Custom makes it non-nil and reveals the slider.

## Keyboard and VoiceOver

### Keyboard

- Native slider semantics with the adjustable action.
- Left and Down step back and Right and Up step forward. Home and End jump to the ends.
- A drag or click anywhere picks the nearest step.
- It takes the keyboard only from a person, by Tab or by pressing the track. A window that opens or a view that leaves never gives it the keyboard.

### VoiceOver

- VoiceOver reads the label and the current step title.
- When the slider cannot move it reads Off with the disabled reason.
- The heading, step titles and marks are hidden from assistive technology.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `label` | `String` | - | The label the caller supplies. |
| `steps` | `[Step]` | - | The steps the slider offers, with a title each. |
| `selection` | `Binding<Value?>` | - | The chosen value, held by the caller. |
| `unsetTitle` | `String` | `"Default"` | What the value reads while nothing is chosen, such as "Provider default". |
| `disabledReason` | `String?` | `nil` | Why the slider is off; a non-nil reason disables it and shows under the track. |
| `showsHeading` | `Bool` | `true` | False in a form row, whose own label and value stand beside the track. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 16 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing24` | `24 px` | A gap or inset of 24 points on the shared spacing scale. |
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `TranscriberSteppedSliderMetrics.thumbSide` | `14` | The side of a stepped slider thumb. |
| `TranscriberSteppedSliderMetrics.markWidth` | `2` | The tick at each step, wider and taller than the track so it stands proud of it. |
| `TranscriberSteppedSliderMetrics.markHeight` | `8` | The height of a stepped slider tick mark. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `TranscriberSteppedSliderMetrics.unsetRingWidth` | `2` | The edge of the hollow thumb an unset step shows. |
| `hairline` | `1 px` | A one point rule at every zoom. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Parts

- [Setting control](../../organisms/setting-control/README.md)

### Other files

- Chat settings inspector file: `chat-settings-inspector.swift`
<!-- component-pages:where-used:end -->
