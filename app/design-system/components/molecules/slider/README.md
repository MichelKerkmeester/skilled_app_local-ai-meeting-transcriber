# Slider

A slider with a track, fill, marks and thumb, in a step form and a continuous range form.

![Slider gallery](slider.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberSlider` |
| Code | [`slider.swift`](../../../../native/sources/native-app/design-system/molecules/slider.swift) |
| Based on | [Untitled UI sliders](https://www.untitledui.com/react/components/sliders), with React Aria Slider and Mantine marks |
| Made for this app | Preset marks and a thumb that snaps, a click anywhere picks. |

## When to use it

### Use it for

- The Dictionary threshold slider.

### Use something else

- A small set of named steps: `TranscriberSteppedSlider`.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Track | The rail the value moves along | No |
| Fill | The `textLabel` run from the first step to the thumb | No |
| Marks | A step tick or a named preset mark | Yes |
| Thumb | The `textPrimary` handle at the current value | No |

- Named marks sit at their values.
- Every step-form mark is a 2 by 8 point `Capsule` tick on the 4 point track, 2 points proud above and below.
- Step marks at or before the current index use `textLabel`. Later marks use `textTertiary`.
- With no current index all marks use `textTertiary`. The thumb is hollow `backgroundBase` with a 2 point `borderStrong` ring at the middle step.
- Range marks are 4 point dots in `textLabel` up to the clamped fraction and `textTertiary` beyond it.
- The 14 point thumb is `textPrimary` with a `borderStrong` hairline ring. Its shared focus ring is `accentText`.
- Dots of 4 and 8 points in `textTertiary` at the two ends show the range.

## Sizes

- The step-form track is 96 points wide by default.
- The range-form track takes the caller's width, 228 points by default.
- The empty part of the track draws `borderStrong`, so the track shows on a raised panel.

## States

| State | What changes |
|---|---|
| Rest | The `textLabel` fill runs to the `textPrimary` thumb |
| Dragged | The thumb follows the pointer and the value snaps to the nearest step |
| Focused | Keyboard navigation draws the shared `transcriberFocusRing` on the thumb. A mouse drag leaves none |
| Unset | Step form only: a hollow `backgroundBase` thumb with a 2 point `borderStrong` ring at the middle step |
| Disabled | The whole slider fades to `disabledGraphic` |

## Keyboard and VoiceOver

### Keyboard

- Native slider semantics with the adjustable action.
- Left and Down step down and Right and Up step up. Home and End jump to the ends.
- A drag or click anywhere on the track picks the nearest step or value.
- No shortcut of its own, because Command-Plus and Command-Minus zoom the window.
- It takes the keyboard only from a person, by Tab or by pressing the track. A window that opens or a view that leaves never gives it the keyboard.

### VoiceOver

- VoiceOver reads the label and the current value text.
- A continuous slider offers no discrete titles. A stepped slider does.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `values` | `[Value]` | - | The values along the track. | init |
| `selection` | `Binding<Value>` | - | The chosen value, held by the caller. | init |
| `label` | `String` | - | What VoiceOver names the control. | init |
| `valueLabel` | `(Value) -> String` | - | The spoken label for a slider value, by value. | init |
| `trackWidth` | `CGFloat` | `96` | The track's width in points at 100 percent zoom. | init |
| `onFocusChange` | `((Bool) -> Void)?` | `nil` | Told when the track takes or gives up the keyboard focus, so a page can leave the arrow keys to the slider while it holds them. A slider that leaves the screen gives it up too, so a page never keeps waiting on a control it no longer shows. | init |
| `value` | `Binding<Double>` | - | The slider value, held by the caller. | extension init |
| `in` | `ClosedRange<Double>` | - | The range the slider moves in. | extension init |
| `marks` | `[TranscriberSliderMark]` | `[]` | The marks along the track. | extension init |
| `step` | `Double` | `0.01` | The size of one step along the track. | extension init |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `compactControlHeight` | `22 px` | The height of a compact control. |
| `TranscriberSliderMetrics.thumbSide` | `14` | The side of a slider thumb. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Dictionary screen: `dictionary-view.swift`
<!-- component-pages:where-used:end -->
