# Disclosure

Progressive disclosure for tool activity, provider summaries or sources, without inventing state.

![Disclosure gallery](disclosure.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberDisclosure` |
| Code | [`disclosure.swift`](../../../../native/sources/native-app/design-system/molecules/disclosure.swift) |
| Based on | No Untitled UI part, Mac outline rows |
| Made for this app | Right opens and Left closes, as in Finder, beside Space and Return. Untitled UI has no open disclosure part. |

## When to use it

### Use it for

- Host-supplied progressive disclosure with no execution state of its own.

### Use something else

- A disclosure that carries a tool invocation: [Tool](../tool/README.md).
- A disclosure that carries a provider summary: [Reasoning](../../organisms/reasoning/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Trigger | An optional 14 point Phosphor icon and a 12 point medium title in muted ink | Icon yes, title no |
| Caret | A sign of the state, not a button. It turns up after the label or at the far edge, and down before it | No |
| Content | The caller's content below the trigger, with 8 points of top padding | No |

- The label and caret sit `spacing8` apart. The icon and title sit `spacing6` apart.
- The whole width of the row is one button. The label never is the only clickable part.
- The leading icon is hidden from VoiceOver.
- The content takes `callout`, 13 points and scales with zoom.

## Variants

### Row

| Value | Looks like | Use it for |
|---|---|---|
| `metric: nil` | A chat row at least 24 points high | A chat disclosure |
| `metric` supplied | The 28 point page row with a caller scale such as `{ rem($0) }` | A page row |
| `showsHoverPlate` | The shared hover plate over the full width of the trigger row. On unless a surface draws its own | Every fold |
| `caret` | After the label, at the far edge, before the label, or placed by the label with `TranscriberDisclosureCaret.mark` | A panel head, a tree, a row with a value at its end |
| `plateOutset` | The plate reaches past the label while the label keeps the line of the text around it | A head in a column of text |
| `rowInset` | The trigger stands in from both container edges, so the label and caret end on the text line the rows around them keep | A disclosure row in a settings form |

## States

| State | What changes |
|---|---|
| Collapsed | The caret points down and the content draws nothing |
| Expanded | The caret turns 180 degrees and the content appears below |
| Hover | The title and caret brighten to `textPrimary`, with the hover plate over the whole row |
| Focused | The trigger draws the shared focus ring inside its corner |

## Behaviour

### Starting state

- `initiallyExpanded` sets the starting state.

## Keyboard and VoiceOver

### Keyboard

- The trigger is a plain button with the hand, the shared focus ring, and Space and Return.
- Right opens a closed row and Left closes an open one.

### A row that does something else

A row that opens or selects keeps two targets. Its arrow gets at least 24 by 24 points, its own hover plate and a tooltip.

- Side nav folder and Meetings rows: the row opens the place.
- Folders table folder row and list row with a caret: the row selects.
- Model row with a details arrow: the row chooses the model.
- Date field, pager and pane head arrows: they move to the previous or next item.

### VoiceOver

- The trigger reads its title and announces `Expanded` or `Collapsed` as its value.
- The content reads after the trigger.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `title` | `String` | - | The title shown. |
| `icon` | `TranscriberPhosphorName?` | `nil` | The glyph the part draws. |
| `initiallyExpanded` | `Bool` | `false` | Whether the part starts expanded. |
| `metric` | `((CGFloat) -> CGFloat)?` | `nil` | A page passes its own scale, such as `{ rem($0) }`, and gets the 28 point page row. Nil keeps the chat theme's lengths and the row of a chat disclosure. |
| `content` | `() -> Content` | - | The content the caller supplies. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting chat citation screen: `meeting-chat-citation-view.swift`
- Meeting chat screen: `meeting-chat-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberDisclosureStyle` and `TranscriberDisclosureRow` own the trigger row and its state.
- A page without a `DisclosureGroup` places `TranscriberDisclosureRow` itself.
