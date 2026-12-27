<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/organisms/markdown-box.md -->
# Markdown box

A code block or a table on a raised surface with one hairline edge.

![Markdown box gallery](markdown-box.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `TranscriberMarkdownBox` |
| Code | [`markdown-layout.swift`](markdown-layout.swift) |
| Follows | Own design |

## When to use it

### Use it for

- A code block or a table inside a [Markdown response](../markdown-response/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| `content` | The code block or table the caller supplies | No |

- Wider content scrolls sideways inside the box with no scroll bar.
- A fade at the trailing edge shows that more is there.
- The surface and the edge sit outside the scroll view, so the rounded edge stays whole while content moves.
- Room as wide as the fade follows the content, so the last column clears the fade at the scroll end.
- `fillsWidth` spans the full width for a code block or hugs its content for a table.
- The theme supplies the surface, edge, edge width, corner radius and fade width.

## States

- Fitting: the box draws its content as it is.
- Overflowing: the box draws its content in the sideways scroller under the trailing fade.

## Keyboard and VoiceOver

### Keyboard

- No keys of its own.

### VoiceOver

- The content keeps its own accessibility.
- The fade overlay never takes hits.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `surface` | `Color` | - | The surface colour the part draws on. |
| `edge` | `Color` | - | The box edge colour. |
| `edgeWidth` | `CGFloat` | `1` | The box edge width in points. |
| `cornerRadius` | `CGFloat` | - | The radius of the box corners. |
| `fadeWidth` | `CGFloat` | `24` | The width of the fade at the trailing edge. |
| `fillsWidth` | `Bool` | - | Whether the box spans the full width. |
| `content` | `() -> Content` | - | The content the caller supplies. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting notes screen: `meeting-notes-view.swift`

### Parts

- [Markdown response](../markdown-response/README.md)
<!-- component-pages:where-used:end -->

## Notes for engineers

- Do not rebuild the surface and scroller in a page.
