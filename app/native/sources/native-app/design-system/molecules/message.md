# Message

A message layout: a restrained surface for the user and flat assistant content. Tier 1, a single molecule. Content, Markdown parsing, identity labels and message actions belong to the host.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `role` | `TranscriberMessageRole` | - | Whether the message stands as the user or the assistant. | init |
| `content` | `() -> Content` | - | The content the caller supplies. | init |
<!-- component-pages:properties:end -->

**Anatomy.** One `content` slot. The user role draws the content on the theme surface with 14 point horizontal and 10 point vertical padding and a 14 point corner radius, trailing-aligned behind a 24 point minimum leading spacer. The assistant role draws the content flat, leading-aligned and full width.

**Variants and sizes.** One axis, `role`, with two values: `user` and `assistant`. Padding and corners follow the chat theme's metric, so they zoom with the host.

**States.** One rest state. The host supplies any streaming or error look inside the content slot.

## Tokens

<!-- component-pages:tokens:start -->
No token roles were found in the component file.
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** One accessibility container that holds the content's own elements.

**Usage.**

- No production screen uses `TranscriberMessage` today. Meeting chat draws `ChatMessageView` for user and assistant turns.
- Put Markdown through `TranscriberMarkdownResponse` inside the content slot, not beside it.

## Where it is used

<!-- component-pages:where-used:start -->
- No caller outside its own file.
<!-- component-pages:where-used:end -->

## Gallery

![Message gallery](../../../../../assets/screenshots/components/dark/message.png)

Swift: `TranscriberMessage(role:content:)` in `design-system/molecules/message.swift`.

## Source

- [`message.swift`](message.swift)
