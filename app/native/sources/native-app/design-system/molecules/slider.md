# Slider

A continuous slider with a track, fill, marks and thumb. Tier 1, a single component. Follows React Aria's Slider and Untitled UI's Slider, with Mantine's Slider for marks at the preset points.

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

**Anatomy.** Slots: track, fill, marks and thumb. `TranscriberRangeSliderTrack` draws them in the range form and `TranscriberSliderTrack` draws them in the step form. The thumb sits at the current value and optional named marks sit at their values. Every `TranscriberSliderTrack` mark is a 2 by 8 point `Capsule` tick centred on the 4 point track, standing 2 points above and below it. Marks at or before the current index use `textSecondary`. Later marks use `textTertiary`. All marks use `textTertiary` when the index is nil, and then the thumb is hollow `backgroundBase` with a 2 point `borderStrong` ring at the middle step. Round 4 point preset marks in the range form use `textSecondary` at or before the clamped fraction and `textTertiary` beyond it. The 14 point thumb is `textPrimary` with a `borderStrong` hairline ring, and the shared focus ring on it is `accentText`. Dots of 4 and 8 points in `textTertiary` at the two ends show the range.

**Variants and sizes.** No variant axis. Values set the range and step, marks name optional presets, and the selection binding holds the current value. One thickness and thumb size from the slider tokens. The step form track is 96 points wide by default, and the range form takes the caller's width, 228 points by default. The empty part of the track draws `borderStrong` and a mark not yet passed `textTertiary`, so the track shows on a raised panel.

**States.** Rest, dragged and focused. Dragging moves the thumb, keyboard navigation draws the shared `transcriberFocusRing` on the thumb and a mouse drag leaves none.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `TranscriberSliderMetrics.lowDotSide` | `4` | The dots at the two ends of a track, small for the low end and large for the high one. |
| `compactControlHeight` | `22 px` | The height of a compact control. |
| `TranscriberSliderMetrics.highDotSide` | `8` | The side of the large end dot of a slider track. |
| `TranscriberSliderMetrics.thumbSide` | `14` | The side of a slider thumb. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Native slider semantics with the adjustable action. Left and Down step down, Right and Up step up, Home and End jump to the ends, and a drag or click anywhere on the track picks the nearest step or value. VoiceOver reads the label and the current value text. A continuous slider offers no discrete titles, a stepped slider does. The app gives it no keyboard shortcut of its own, because Command-Plus and Command-Minus zoom the window.

**Usage.**

- Use it for the Dictionary threshold slider.
- Use `TranscriberSteppedSlider` for a small set of named steps.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/dictionary-view.swift`: Dictionary screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Slider gallery](../../../../../assets/screenshots/components/dark/slider.png)

Swift: `TranscriberSlider(...)` and `TranscriberRangeSliderTrack` in `slider.swift`, sharing `TranscriberSliderTrack` in `stepped-slider.swift` with `TranscriberSteppedSlider`.

## Source

- [`slider.swift`](slider.swift)
