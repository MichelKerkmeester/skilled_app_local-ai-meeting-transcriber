# Progress bar

A determinate progress bar for work with a known fraction done. Tier 1, a single component.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `fraction` | `Double` | - | From 0 to 1. A value outside is held at the nearer end. | stored property |
| `tint` | `Color` | `TranscriberTheme.accent` | The fill colour of the progress bar. | stored property |
| `label` | `String` | `"Progress"` | What VoiceOver names the bar. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Two slots: the `track`, a `surfacePrimary` capsule, and the `fill`, a capsule in the `tint` colour whose width follows the fraction. The bar stands 6 points high and takes the width it is given.

**Variants and sizes.** No variant axis. `fraction` runs from 0 to 1, and a value outside that range is held at the nearer end, with a non-finite value reading as empty. `tint` defaults to `accent`, and a caller may pass another role, such as a warning or chart colour.

**States.** Rest only. The fill follows `fraction` at once, with no animation of its own.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `accent` | `#E6E6E6` | Fills for primary actions and selection. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The bar is one accessibility element with its `label` and its value as a whole percent, so VoiceOver hears how far the work has come.

**Usage.**

- Use it while work runs and a fraction is known, such as a model download.
- Use `TranscriberSkeletonRows` while a list loads with no known fraction, and `TranscriberShimmer` for a waiting label.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 1 mention.
- `app/native/sources/native-app/design-system/molecules/notice.swift`: Notice (design-system/molecules/notice.md), 1 mention.
- `app/native/sources/native-app/insights-ranking-view.swift`: Insights ranking screen, 1 mention.
- `app/native/sources/native-app/models-view.swift`: Models screen, 1 mention.
- `app/native/sources/native-app/onboarding-view.swift`: Onboarding screen, 2 mentions.
- `app/native/sources/native-app/settings-view.swift`: Settings screen, 1 mention.
- `app/native/sources/native-app/speaker-backfill-review-view.swift`: Speaker backfill review screen, 1 mention.
- `app/native/sources/native-app/voice-test-card.swift`: Voice test card file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Progress bar gallery](../../../../../assets/screenshots/components/dark/progress-bar.png)

Swift: `TranscriberProgressBar(fraction:tint:label:)` in `progress-bar.swift`.

## Source

- [`progress-bar.swift`](progress-bar.swift)
