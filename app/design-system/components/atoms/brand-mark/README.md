# Brand mark

The wave of the logo beside the app name.

![Brand mark gallery](brand-mark.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `TranscriberBrandMark` |
| Code | [`brand-mark.swift`](../../../../native/sources/native-app/design-system/atoms/brand-mark.swift) |
| Based on | No Untitled UI part, the brand artwork |
| Made for this app | The logo. |

## When to use it

### Use it for

- The mark beside the name Transcriber: sidebar header, setup rail and first start page.

### Use something else

- A recording or live sign: the parts of the [Recording bar](../../organisms/recording-bar/README.md).
- The menu bar mark: it is cut from the app icon.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Bars | Four rounded bars of 56, 88, 112 and 64 units, 16 wide and 8 apart | No |
| Third bar | The tallest bar, in coral | No |

- The other bars take the primary text ink.
- The numbers are those of [`generate_brand.py`](../../../scripts/generate_brand.py). Change both together.

## Sizes

| Height | Where |
|---|---|
| `glyphMedium`, 16 points | Sidebar header |
| `glyphLarge`, 20 points | First start page |
| 28 points | Setup rail |

## States

- Rest only. The mark never moves and never reports a state.

## Keyboard and VoiceOver

- None. It is hidden from VoiceOver, because the name stands beside it.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `height` | `CGFloat` | - | The height of the tallest bar, already scaled by its host. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `recordingFill` | `#FF6363` | Labelled stop/record buttons: coral, the one live color, with dark ink so the label reads. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Onboarding screen: `onboarding-view.swift`

### Parts

- [Setup steps](../../molecules/setup-steps/README.md)
- [Sidebar](../../organisms/sidebar/README.md)
<!-- component-pages:where-used:end -->
