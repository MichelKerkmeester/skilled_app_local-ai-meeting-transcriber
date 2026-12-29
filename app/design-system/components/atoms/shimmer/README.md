# Shimmer

A readable status label with a subtle highlight sweep.

![Shimmer gallery](shimmer.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `TranscriberShimmer` |
| Code | [`shimmer.swift`](../../../../native/sources/native-app/design-system/atoms/shimmer.swift) |
| Based on | [Untitled UI loading indicators](https://www.untitledui.com/react/components/loading-indicators) |
| Made for this app | One clock for every waiting text. |

## When to use it

### Use it for

- A waiting label such as the Thinking… trigger of [Reasoning](../../organisms/reasoning/README.md).
- A skeleton that holds the place of a card, a row or a button, with `TranscriberShimmerBlock`.

### Use something else

- A progress indicator: never. Supply real state through `TranscriberActivityRow` or `TranscriberTool`.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Label | Verbatim text drawn in the enclosing ink | No |

- A masked gradient sweep of `shimmerSweep` covers 65 percent of the text width every 1.4 seconds.
- There is one size, set by the enclosing font.
- It owns no timer and reports no progress beyond the host's supplied text.

## States

| State | What changes |
|---|---|
| Sweeping | The masked gradient sweeps across the text |
| Reduce Motion | The animated layer is removed and the baseline text stays readable |

- Both forms read the shared `TranscriberMotion.setting`, so a render host that forces it stills them.
- `transcriberReducedMotion` answers for one part of a picture.

## Behaviour

### Skeleton block

- The block takes a corner radius, fills the frame it is given and draws on `surfaceSelected`.
- A slow diagonal light covers 45 percent of its width every 1.4 seconds, leaning 18 degrees.
- Reduce Motion keeps the plain shape.

## Keyboard and VoiceOver

### Keyboard

- None. The shimmer takes no focus and its sweep takes no hits.

### VoiceOver

- VoiceOver reads the baseline text once.
- The sweep is hidden from accessibility.
- The skeleton block is hidden from accessibility, so the host announces the loading once.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `text` | `String` | - | The words the part shows or edits. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting chat screen: `meeting-chat-view.swift`

### Parts

- [Action bar](../../organisms/action-bar/README.md)
- [Reasoning](../../organisms/reasoning/README.md)

### Other files

- Calendar integration views file: `calendar-integration-views.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- The block default corner radius is `cornerMedium`, 8 points.
- The sweep band is `primary` at 0.38 opacity and the block band is `textPrimary` at 0.07 opacity.
