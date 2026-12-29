# Progress bar

A determinate progress bar for work with a known fraction done.

![Progress bar gallery](progress-bar.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberProgressBar` |
| Code | [`progress-bar.swift`](../../../../native/sources/native-app/design-system/molecules/progress-bar.swift) |
| Based on | [Untitled UI progress indicators](https://www.untitledui.com/react/components/progress-indicators) |
| Made for this app | 6 points and follows the zoom. |

## When to use it

### Use it for

- Work that runs while a fraction is known, such as a model download.

### Use something else

- A list loading with no known fraction: [`TranscriberSkeletonRows`](../skeleton-row/README.md).
- A waiting label: [`TranscriberShimmer`](../../atoms/shimmer/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Track | A `surfacePrimary` capsule filling the given width | No |
| Fill | A `tint` capsule whose width follows the fraction | No |

- The bar stands 6 points high at actual size and scales through `rem` unless the surface is zoom exempt.
- It takes the width it is given.
- A caller may pass another tint role, such as a warning or chart colour.

## States

- Rest only. The fill follows `fraction` at once, with no animation of its own.

## Behaviour

### Fraction

- A non-finite value reads as empty.

## Keyboard and VoiceOver

### Keyboard

- None. The bar is not a control.

### VoiceOver

- The bar is one accessibility element named by `label`.
- Its value is read as a whole percent of the clamped fraction.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `fraction` | `Double` | - | From 0 to 1. A value outside is held at the nearer end. |
| `tint` | `Color` | `TranscriberTheme.accent` | The fill colour of the progress bar. |
| `label` | `String` | `"Progress"` | What VoiceOver names the bar. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `accent` | `#E6E6E6` | Fills for selection marks, check boxes, progress and played bars. Never the resting face of a button. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Components screen: `design-system/components-screen.swift`
- Insights ranking screen: `insights-ranking-view.swift`
- Models screen: `models-view.swift`
- Onboarding screen: `onboarding-view.swift`
- Speaker backfill review screen: `speaker-backfill-review-view.swift`

### Parts

- [Notice](../notice/README.md)

### Other files

- Voice test card file: `voice-test-card.swift`
<!-- component-pages:where-used:end -->
