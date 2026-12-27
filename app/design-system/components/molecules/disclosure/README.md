# Disclosure

Progressive disclosure for tool activity, provider summaries or sources, without inventing state.

![Disclosure gallery](disclosure.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberDisclosure` |
| Code | [`disclosure.swift`](../../../../native/sources/native-app/design-system/molecules/disclosure.swift) |
| Follows | Own design |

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
| Caret | A trailing caret that points down closed and turns 180 degrees open | No |
| Content | The caller's content below the trigger, with 8 points of top padding | No |

- The label and caret sit `spacing8` apart. The icon and title sit `spacing6` apart.
- The leading icon is hidden from VoiceOver.
- The content takes `callout`, 13 points and scales with zoom.

## Variants

### Row

| Value | Looks like | Use it for |
|---|---|---|
| `metric: nil` | A chat row at least 24 points high | A chat disclosure |
| `metric` supplied | The 28 point page row with a caller scale such as `{ rem($0) }` | A page row |
| `showsHoverPlate` | The shared hover plate over the full width of the trigger row | A settings row that opens something |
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

- The trigger is a plain button with the shared focus ring, operable with Space and Return.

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
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting chat citation screen: `meeting-chat-citation-view.swift`
- Meeting chat screen: `meeting-chat-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberDisclosureStyle` and `TranscriberDisclosureRow` own the trigger row and its hover and focus state. A style value cannot hold state.
