<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/molecules/tool.md -->
# Tool

A native disclosure card for a real tool invocation.

![Tool gallery](tool.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberTool` |
| Code | [`tool.swift`](tool.swift) |
| Follows | Own design |

## When to use it

### Use it for

- A real tool invocation in a chat answer.
- A state taken from the execution layer, never inferred from output text.
- Input and output passed only after redacting and truncating them.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Trigger | A 14 point wrench glyph, the 12 point medium title and the state indicator | No |
| State | `TranscriberExecutionIndicator` with its 11 point label | No |
| Input | Selectable monospaced 12 point text in `textPrimary` | Yes |
| Output | Selectable monospaced 12 point text in `textPrimary` | Yes |
| Error | Selectable monospaced 12 point text in `destructiveText` | Yes |

- The expanded card stands on the theme surface with `cornerMedium` and a hairline border.
- The trigger combines title and state into one element.
- Empty sections draw nothing.

## Variants

### State

| Value | Label | Indicator | Ink |
|---|---|---|---|
| `pending` | Pending | `circle` | Muted |
| `running` | Running | `clock` | `accent` |
| `completed` | Completed | `checkCircle` | Muted |
| `failed` | Failed | `xCircle` | `destructiveText` |
| `cancelled` | Cancelled | `xCircle` | Muted |

## States

- Collapsed and expanded. The trigger shows the current state.
- The state axis changes only the trigger indicator, its label and its ink.

## Keyboard and VoiceOver

### Keyboard

- The trigger is the disclosure button of the native disclosure group.

### VoiceOver

- The trigger reads its title and state label as one element.
- Each section title and its selectable text read in order. Empty sections are absent.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `title` | `String` | - | The title shown. |
| `state` | `TranscriberToolState` | - | The state the part draws. |
| `input` | `String?` | `nil` | The tool input words, when one stands. |
| `output` | `String?` | `nil` | The tool output words, when one stands. |
| `error` | `String?` | `nil` | The error words, when the tool failed. |
| `initiallyExpanded` | `Bool` | `false` | Whether the part starts expanded. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting chat screen: `meeting-chat-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- The host owns execution, redaction and truncation of potentially sensitive or large input and output.
- Keep the view identity stable so manual expansion survives updates.
