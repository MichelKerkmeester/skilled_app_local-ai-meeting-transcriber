<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/organisms/markdown-response.md -->
# Markdown response

Native Markdown for answers with headings, lists, quotes, rules, code and aligned tables.

![Markdown response gallery](markdown-response.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `TranscriberMarkdownResponse` |
| Code | [`markdown-response.swift`](markdown-response.swift) |
| Follows | Own design |

## When to use it

### Use it for

- Every Markdown answer in chat and for host notes that share its rhythm.
- `inlineContent` when a host must strip or rewrite links, as `TranscriberReasoning` does.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| `blocks` | The parsed document: headings, paragraphs, list items, quotes, rules, code and tables | No |

### Blocks

- Headings draw by level and paragraphs draw as prose.
- List items take a bullet, a number or a task mark.
- Quotes take bars and may hold any block, including code and tables.
- Code and tables sit in a `TranscriberMarkdownBox`, with table columns aligned by the delimiter row.
- Spacing, fonts, indents and quote bars come from the chat theme.
- A layout cache keeps the last eight documents, so an unchanged answer is not parsed again.
- One size, set by the theme.

### Lists

- One mark column holds bullets, tasks and one digit numbers, so every item's text starts in one line.
- A list that reaches two digits widens that column for all its numbers.
- Task marks are 11 point squares with a strong edge at every depth. Done ones are filled with a check.

## States

- One rest state per block.
- A streamed answer parses once per new piece of text, because each piece makes a new document.

## Behaviour

### Links

- `inlineContent` overrides inline attribution, so a host can enforce its link policy or render citations.
- Without it, links follow the `openURL` environment and the view loads no remote media.

## Keyboard and VoiceOver

### Keyboard

- The whole answer is selectable text.

### VoiceOver

- Task marks stay out of the tab order and read Done or Not done as static text.
- Bullet marks are hidden from VoiceOver.
- Ordered numbers remain readable.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `markdown` | `String` | - | The Markdown words to draw. |
| `inlineContent` | `((String) -> AttributedString)?` | `nil` | The inline content transform, when the caller sets one. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `accent` | `#E6E6E6` | Fills for primary actions and selection. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `onAccent` | `#454647` | Text and glyphs drawn on an `accent` fill: Iron, or white when white contrasts more. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting chat response screen: `meeting-chat-response-view.swift`

### Parts

- [Quill answer panel](../quill-answer-panel/README.md)
- [Reasoning](../reasoning/README.md)

### Other files

- Activity list components file: `activity-list-components.swift`
- Notes block editor file: `notes-block-editor.swift`
<!-- component-pages:where-used:end -->
