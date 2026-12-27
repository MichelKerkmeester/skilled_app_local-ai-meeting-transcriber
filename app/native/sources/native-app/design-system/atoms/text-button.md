# Text button

A text-only secondary action with a 28 point minimum height. Tier 1, a single component. Follows Untitled UI's link style button and the app's quiet button.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `title` | `String` | - | The title shown. | init |
| `font` | `Font?` | `nil` | Nil takes the medium caption, at actual size on a zoom exempt surface. | init |
| `color` | `Color` | `TranscriberTheme.textSecondary` | The colour the caller passes for the drawing. | init |
| `action` | `() -> Void` | - | Called when the action runs. | init |
<!-- component-pages:properties:end -->

**Anatomy.** One slot, the title text, with a foreground colour and font role passed by the caller. Inline padding and a minimum height of 28 points keep the clickable area larger than the glyphs.

**Variants and sizes.** No variant axis. The caller passes `font` from the type ramp and `color` from a semantic text role. The default is `captionMedium()` in `textSecondary`. The minimum height is the 28 point regular control height. A larger caller-supplied font can increase the button height beyond that minimum. `fixedSize` and `lineLimit(1)` keep a long title on one line and let the control widen.

**States.** Rest, hover, pressed, focused and disabled through the underlying quiet button style. Hover and press add a neutral fill. Keyboard navigation draws the shared `transcriberFocusRing`, and a mouse click leaves none. Disabled draws the title in `textTertiary`.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `controlHeight` | `28 px` | The height of a regular control. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Native `Button` semantics with Space and Return activation. VoiceOver reads the title as a button label. The control stays on one line and widens for a long title.

**Usage.**

- Use it for a small text action beside a message, such as Check again, Retry or Sign Out.
- Use `TranscriberButtonStyle(kind: .secondary)` for a bordered action and `TranscriberButtonStyle(kind: .primary)` for the main action.
- Keep the title to a short verb phrase.
- Use a quiet `Button` with `.transcriber(.quiet)` when the action needs an icon or a set height.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/molecules/notice.swift`: Notice (design-system/molecules/notice.md), 1 mention.
- `app/native/sources/native-app/meeting-chat-view.swift`: Meeting chat screen, 6 mentions.
- `app/native/sources/native-app/settings-view.swift`: Settings screen, 3 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Text button gallery](../../../../../assets/screenshots/components/dark/text-button.png)

Swift: `TranscriberTextButton(_:font:color:action:)` in `design-system/atoms/text-button.swift`.

## Source

- [`text-button.swift`](text-button.swift)
