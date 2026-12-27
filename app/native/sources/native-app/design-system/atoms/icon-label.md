# Icon label

A glyph and a title set as one label from a shared control size. Tier 1, a single component. Follows Untitled UI's `iconLeading` slot pattern and SwiftUI's `LabelStyle` contract.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `size` | `TranscriberIconButtonStyle.Size` | `.regular` | The size step the part takes. | stored property, also .transcriberIconLabel(...) |
| `spacing` | `CGFloat?` | `nil` | The spacing beside the glyph, when the caller names one. | stored property, also .transcriberIconLabel(...) |
| `showsTitle` | `Bool` | `true` | Whether the label words stand beside the glyph. | stored property, also .transcriberIconLabel(...) |
<!-- component-pages:properties:end -->

**Anatomy.** Two slots in drawing order: the `icon` glyph in a fixed square frame and the `title` text beside it. The spacing defaults to `spacing6` and can be overridden.

**Variants and sizes.** `size` takes `compact`, `regular` or `large`, which sets the glyph frame to the `glyphSmall`, `glyphMedium` or `glyphLarge` role. `size` also sets the title type: caption medium at `compact` and `regular`, callout medium at `large`, so the words grow with the zoom as the glyph does. `showsTitle` hides the title while keeping the glyph slot for an icon-only label.

**States.** No states of its own. The enclosing `Button` or row paints hover, pressed, focused, selected and disabled ink through its own component.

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

**Keyboard and accessibility.** It draws no control, so it has no key contract. VoiceOver reads the title and skips the decorative glyph. When the glyph is the only carrier of meaning, the enclosing control carries the label.

**Usage.**

- Use it inside a `Button`, a menu trigger or a settings row where a glyph sits beside a title.
- Use `.labelStyle(.transcriberIconLabel(size:))` rather than per-site glyph frames.
- Use `TranscriberIconButtonStyle` for an icon-only action.

## Where it is used

<!-- component-pages:where-used:start -->
- No caller outside its own file.
- Set through `.transcriberIconLabel(...)` in its own file.
<!-- component-pages:where-used:end -->

## Gallery

![Icon label gallery](../../../../../assets/screenshots/components/dark/icon-label.png)

Swift: `TranscriberIconLabelStyle(size:spacing:showsTitle:)` in `design-system/atoms/icon-button.swift`.

## Source

- [`icon-button.swift`](icon-button.swift)
