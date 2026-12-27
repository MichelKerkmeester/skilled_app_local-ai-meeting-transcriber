<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/atoms/icon-label.md -->
# Icon label

A glyph and a title set as one label from a shared control size.

![Icon label gallery](icon-label.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `TranscriberIconLabelStyle` |
| Code | [`icon-button.swift`](icon-button.swift) |
| Follows | Untitled UI `iconLeading` slot pattern and the SwiftUI `LabelStyle` contract |

## When to use it

### Use it for

- Inside a `Button`, a menu trigger or a settings row where a glyph sits beside a title.

### Use something else

- An icon-only action: [Icon button](../icon-button/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Icon | A glyph in a fixed square frame sized from the control size | No |
| Title | The title text beside the icon | Yes, `showsTitle` hides it and keeps the glyph slot |

- The spacing defaults to `spacing6`. A caller can override it.

## Sizes

| Size | Glyph frame | Title type |
|---|---|---|
| `compact` | `glyphSmall`, 14 points | `captionMedium`, 12 points medium |
| `regular` | `glyphMedium`, 16 points | `captionMedium`, 12 points medium |
| `large` | `glyphLarge`, 20 points | `calloutMedium`, 13 points medium |

- The title type grows with the zoom as the glyph does.

## States

- No states of its own. The enclosing `Button` or row paints hover, pressed, focused, selected and disabled ink through its own component.

## Keyboard and VoiceOver

### Keyboard

- It draws no control, so it has no key contract.

### VoiceOver

- VoiceOver reads the title and skips the decorative glyph.
- When the glyph is the only carrier of meaning, the enclosing control carries the label.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `size` | `TranscriberIconButtonStyle.Size` | `.regular` | The size step the part takes. | stored property, also .transcriberIconLabel(...) |
| `spacing` | `CGFloat?` | `nil` | The spacing beside the glyph, when the caller names one. | stored property, also .transcriberIconLabel(...) |
| `showsTitle` | `Bool` | `true` | Whether the label words stand beside the glyph. | stored property, also .transcriberIconLabel(...) |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `stateOverlayPressed` | `0.11` | A neutral overlay over a filled face while pressed. |
| `stateOverlayHover` | `0.06` | Shared neutral hover and pressed feedback steps for button fills, so every kind moves by the same two amounts. |
| `onAccent` | `#454647` | Text and glyphs drawn on an `accent` fill: Iron, or white when white contrasts more. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `accent` | `#E6E6E6` | Fills for primary actions and selection. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `accentStateShade` | `#454647` | Hover and pressed shading over an accent fill. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
- No caller outside its own file.
- Set through `.transcriberIconLabel(...)` in its own file.
<!-- component-pages:where-used:end -->

## Notes for engineers

- Use `.labelStyle(.transcriberIconLabel(size:))` rather than per-site glyph frames.
