# Tool

A native disclosure card for a real tool invocation. Tier 1, a single molecule. The host owns execution, redaction and truncation of potentially sensitive or large input and output.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `title` | `String` | - | The title shown. | init |
| `state` | `TranscriberToolState` | - | The state the part draws. | init |
| `input` | `String?` | `nil` | The tool input words, when one stands. | init |
| `output` | `String?` | `nil` | The tool output words, when one stands. | init |
| `error` | `String?` | `nil` | The error words, when the tool failed. | init |
| `initiallyExpanded` | `Bool` | `false` | Whether the part starts expanded. | init |
<!-- component-pages:properties:end -->

**Anatomy.** A `trigger` slot with a 14 point wrench glyph, the title in 12 point medium and a `state` slot pairing `TranscriberExecutionIndicator` with its 11 point label. The expanded card, on the theme surface with an 8 point corner radius and a hairline border, holds `input` and `output` slots drawn as monospaced selectable 12 point sections in `textPrimary` and an `error` slot drawn the same way in `destructiveText`.

**Variants and sizes.** One axis, `state`, with five values: `pending`, `running`, `completed`, `failed` and `cancelled`, labelled Pending, Running, Completed, Failed and Cancelled. `TranscriberExecutionIndicator` draws `circle` for pending and `clock` for running. It draws `checkCircle` for completed and `xCircle` for failed and cancelled. Empty sections draw nothing.

**States.** Collapsed and expanded across the five state values. The running clock uses the accent ink. Failed uses `destructiveText`. Pending, completed and cancelled use the muted ink.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The trigger combines title and state into one element. Each section is selectable text. Keep the view identity stable so manual expansion survives updates.

**Usage.**

- Use `TranscriberTool` for a real tool invocation in a chat answer.
- Redact and truncate input and output before passing them, and take the state from the execution layer, never inferred from text.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/meeting-chat-view.swift`: Meeting chat screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Tool gallery](../../../../../assets/screenshots/components/dark/tool.png)

Swift: `TranscriberTool(title:state:input:output:error:initiallyExpanded:)` in `design-system/molecules/tool.swift`.

## Source

- [`tool.swift`](tool.swift)
