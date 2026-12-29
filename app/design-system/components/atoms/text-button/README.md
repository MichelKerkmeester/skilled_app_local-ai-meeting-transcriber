# Text button

A text-only secondary action beside a message.

![Text button gallery](text-button.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `TranscriberTextButton` |
| Code | [`text-button.swift`](../../../../native/sources/native-app/design-system/atoms/text-button.swift) |
| Based on | [Untitled UI buttons](https://www.untitledui.com/react/components/buttons), with the app's quiet button |
| Made for this app | Their link button without the underline, with a neutral hover plate that a dark page can show. |

## When to use it

### Use it for

- A small text action beside a message, such as Check again, Retry or Sign Out.
- A short verb phrase title.

### Use something else

- A bordered action: [Button](../button/README.md) with `kind: .secondary`.
- The main action: [Button](../button/README.md) with `kind: .primary`.
- An action that needs an icon or a set height: a quiet [Button](../button/README.md) with `.transcriber(.quiet)`.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Title | The title text with the caller's font and colour | No |

- The title has 8 points horizontal padding and a 28 point minimum height.
- The caller passes `font` from the type ramp and `color` from a semantic text role.
- A larger caller font can increase the minimum height.
- `fixedSize` and `lineLimit(1)` keep a long title on one line and let the control widen.

## States

| State | What changes |
|---|---|
| Rest | The title in the caller's colour on the quiet style's resting look |
| Hover | A neutral fill adds behind the title |
| Pressed | The neutral fill deepens to `stateOverlayPressed` |
| Focused | `transcriberFocusRing` draws after keyboard navigation. A mouse click leaves none |
| Disabled | The title takes `textTertiary` on the quiet style's plate and edge |

## Keyboard and VoiceOver

### Keyboard

- Native `Button` semantics: Space and Return activate.

### VoiceOver

- VoiceOver reads the title as a button label.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `title` | `String` | - | The title shown. |
| `font` | `Font?` | `nil` | Nil takes the medium caption, at actual size on a zoom exempt surface. |
| `color` | `Color` | `TranscriberTheme.textPrimary` | The colour the caller passes for the drawing. |
| `action` | `() -> Void` | - | Called when the action runs. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `controlHeight` | `28 px` | The height of a regular control. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting chat screen: `meeting-chat-view.swift`
- Settings screen: `settings-view.swift`

### Parts

- [Notice](../../molecules/notice/README.md)

### Other files

- Meeting audio warning notice file: `meeting-audio-warning-notice.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- The button uses the quiet button style.
