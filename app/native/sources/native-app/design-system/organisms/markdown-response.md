# Markdown response

Native Markdown responses with headings, nested and task lists, quotes that hold any block, rules, code and GFM-style tables with aligned columns. Tier 1, a single organism.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `markdown` | `String` | - | The Markdown words to draw. | init |
| `inlineContent` | `((String) -> AttributedString)?` | `nil` | The inline content transform, when the caller sets one. | init |
<!-- component-pages:properties:end -->

**Anatomy.** A `blocks` slot rendering the parsed document: headings by level, paragraphs, list items with bullet, number or task marks, quotes with bars, rules, code in a `TranscriberMarkdownBox` and tables on one. Spacing, fonts, indents and quote bars come from the chat theme, and a layout cache keeps the last eight documents so an unchanged answer is not parsed again.

**Variants and sizes.** One size, set by the theme. `inlineContent` overrides inline attribution, so a host enforces its link policy or renders citations. Links otherwise follow the openURL environment, and the view loads no remote media.

**States.** One rest state per block. A streamed answer parses once per new piece of text, since each piece makes a new document.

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

**Keyboard and accessibility.** The whole answer is selectable text. Task marks are 11 point squares with a strong edge at every depth, done ones filled with a check. Bullets, tasks and one digit numbers share one mark column, so every item's text starts in one line, and a list that reaches two digits widens it for all its numbers. Task marks stay out of the tab order and read Done or Not done as static text. Bullet marks are hidden from VoiceOver. Ordered numbers remain readable.

**Usage.**

- Use `TranscriberMarkdownResponse` for every Markdown answer in chat and for host notes that share the rhythm.
- Pass `inlineContent` to strip or rewrite links, as `TranscriberReasoning` does.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/activity-list-components.swift`: Activity list components file, 1 mention.
- `app/native/sources/native-app/design-system/organisms/quill-answer-panel.swift`: Quill answer panel (design-system/organisms/quill-answer-panel.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/reasoning.swift`: Reasoning (design-system/organisms/reasoning.md), 1 mention.
- `app/native/sources/native-app/meeting-chat-response-view.swift`: Meeting chat response screen, 1 mention.
- `app/native/sources/native-app/notes-block-editor.swift`: Notes block editor file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Markdown response gallery](../../../../../assets/screenshots/components/dark/markdown-response.png)

Swift: `TranscriberMarkdownResponse(_:inlineContent:)` in `design-system/organisms/markdown-response.swift`.

## Source

- [`markdown-response.swift`](markdown-response.swift)
