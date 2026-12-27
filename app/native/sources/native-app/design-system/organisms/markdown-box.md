# Markdown box

A code block or a table on a raised surface with one hairline edge. Tier 1, a single organism. Wider content scrolls sideways inside the box with no scroll bar, and a fade at the trailing edge shows that more is there.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `surface` | `Color` | - | The surface colour the part draws on. | init |
| `edge` | `Color` | - | The box edge colour. | init |
| `edgeWidth` | `CGFloat` | `1` | The box edge width in points. | init |
| `cornerRadius` | `CGFloat` | - | The radius of the box corners. | init |
| `fadeWidth` | `CGFloat` | `24` | The width of the fade at the trailing edge. | init |
| `fillsWidth` | `Bool` | - | Whether the box spans the full width. | init |
| `content` | `() -> Content` | - | The content the caller supplies. | init |
<!-- component-pages:properties:end -->

**Anatomy.** One `content` slot, drawn once as it fits and once inside the scroller. The surface and the edge sit outside the scroll view, so the rounded edge stays whole while the content moves, and room as wide as the fade follows the content so the last column clears the fade at the scroll end.

**Variants and sizes.** One size set by the theme. `fillsWidth` chooses a box that spans the full width, as a code block does, or hugs its content, as a table does. `surface`, `edge`, `edgeWidth`, `cornerRadius` and `fadeWidth` take the theme's values.

**States.** Fitting, drawn as it is, and overflowing, drawn in the sideways scroller under the trailing fade.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The content keeps its own accessibility, and the fade overlay never takes hits.

**Usage.**

- Use `TranscriberMarkdownBox` for code blocks and tables inside `TranscriberMarkdownResponse`.
- Do not rebuild the surface and scroller in a page.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/organisms/markdown-response.swift`: Markdown response (design-system/organisms/markdown-response.md), 2 mentions.
- `app/native/sources/native-app/meeting-notes-view.swift`: Meeting notes screen, 2 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Markdown box gallery](../../../../../assets/screenshots/components/dark/markdown-box.png)

Swift: `TranscriberMarkdownBox(surface:edge:edgeWidth:cornerRadius:fadeWidth:fillsWidth:content:)` in `design-system/organisms/markdown-layout.swift`.

## Source

- [`markdown-layout.swift`](markdown-layout.swift)
