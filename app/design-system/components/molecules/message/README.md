# Message

A message layout with a restrained surface for the user and flat content for the assistant.

![Message gallery](message.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberMessage` |
| Code | [`message.swift`](../../../../native/sources/native-app/design-system/molecules/message.swift) |
| Based on | [Untitled UI messaging](https://www.untitledui.com/react/components/messaging) |
| Made for this app | The frame of a chat message. |

## When to use it

### Use it for

- A user or assistant message whose content the host supplies.
- Markdown content: put [`TranscriberMarkdownResponse`](../../organisms/markdown-response/README.md) in the `content` slot.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Content | The content the caller supplies | No |

- Padding and corners follow the chat theme's metric, so they zoom with the host.

## Variants

### Role

| Value | Looks like | Use it for |
|---|---|---|
| `user` | Content on `theme.surface` with `corner14`, 14 point side and 10 point vertical padding, trailing behind a 24 point leading spacer | The user's message |
| `assistant` | Flat content, leading-aligned at full width | The assistant's message |

## States

- Rest only. The host supplies any streaming or error look inside the content slot.

## Keyboard and VoiceOver

### Keyboard

- None of its own. The host content keeps its keys.

### VoiceOver

- The message is one accessibility container that holds the content's own elements.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `role` | `TranscriberMessageRole` | - | Whether the message stands as the user or the assistant. |
| `content` | `() -> Content` | - | The content the caller supplies. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
No token roles were found in the component file.
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
- No caller outside its own file.
<!-- component-pages:where-used:end -->

## Notes for engineers

- Content, Markdown parsing, identity labels and message actions belong to the host.
- Meeting chat uses `ChatMessageView` for its user and assistant turns.
