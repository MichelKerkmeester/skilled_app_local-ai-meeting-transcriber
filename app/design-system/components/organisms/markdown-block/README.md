# Markdown block

The local Markdown parser that turns source lines into blocks.

| Fact | Value |
|---|---|
| Layer | Organism helper |
| Swift type | `TranscriberMarkdownBlock` |
| Code | [`markdown-block.swift`](../../../../native/sources/native-app/design-system/organisms/markdown-block.swift) |

## When to use it

- To parse Markdown in one pass over the lines, with no HTML execution or external resource loading.
- The [Markdown box](../markdown-box/README.md) and [Markdown response](../markdown-response/README.md) pages cover the blocks drawn from it.
- It draws nothing. Its words are handed back as written for the caller to style.

## What it holds

### Blocks

| Name | Use it for |
|---|---|
| `blank` | An empty line, kept so a renderer can space paragraphs as the source does. |
| `heading` | An ATX heading or a setext heading, with its level and text. |
| `paragraph` | A paragraph line. |
| `listItem` | A list item with depth, marker and text. |
| `quote` | A line of text inside a quote. |
| `rule` | A thematic break of three or more marks alone on a line. |
| `code` | Fenced code with its language and verbatim lines. |
| `table` | A table with header, alignments and rows. |

### Parts

| Name | Use it for |
|---|---|
| `TranscriberMarkdownListItem` | A list item with depth, marker and text. The marker is bullet, ordered or task. |
| `TranscriberMarkdownTable` | A table with header, alignment per column and rows padded or cut to the header. |
| `TranscriberMarkdownLocatedBlock` | A block with its source lines, quote depth and optional list depth. |

## Rules

- A line break in the source stays a line break, so a paragraph is one source line. Typed notes stay as they were typed and a caller can map a block back to its line.
- Inline text is handed back as written. The parser never executes HTML or loads an external resource.
- Quotes nest up to a fixed maximum. Past it, the markers stay in the text.
- An unclosed code fence runs to the end of the document.
- A box after a number stays text. Only a bullet's box ticks as a task.
- A table body line runs to a blank line or the start of another block. A body line without a pipe is a row of one cell.

## Change it safely

1. Change the parser rule in `markdown-block.swift`.
2. Run `bash scripts/app.sh look <page>` on a page with notes or answers and read the sheet.
3. Run `bash scripts/app.sh check-design`.
