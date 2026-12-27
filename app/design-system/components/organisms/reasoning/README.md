<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/organisms/reasoning.md -->
# Reasoning

A disclosure that shows only the provider-visible reasoning summary the host supplies.

![Reasoning gallery](reasoning.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `TranscriberReasoning` |
| Code | [`reasoning.swift`](reasoning.swift) |
| Follows | Own design |

## When to use it

### Use it for

- A provider-visible reasoning summary in a chat answer.

### Use something else

- Nothing else: never synthesize a summary, request hidden chain of thought or start a timer of your own.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Trigger | A 16 point brain glyph, a state label and a monospaced duration | Duration yes |
| Summary | The host's summary as Markdown in muted 12 point ink with links stripped, selectable and wrapping | No |

- The trigger parts sit `spacing8` apart. The duration stands right aligned in a fixed 48 point column.
- The brain glyph is hidden from VoiceOver.

## Variants

### State

| Value | Label |
|---|---|
| `waiting` | Thinking… |
| `streaming` | Thinking… |
| `completed` | Reasoning |

## States

| State | What changes |
|---|---|
| Collapsed | The summary hides |
| Expanded | The summary shows with 10 points above it |
| Waiting or streaming | The label draws through `TranscriberShimmer` |
| Completed | The label draws plain |

- Manual expansion survives text and state updates with a stable view identity.

## Behaviour

### Duration

- `elapsedSeconds` is optional and host-supplied.
- It draws a duration such as 01:34, as `mm:ss` under an hour and `h:mm:ss` above it.
- The value is capped at one year against erroneous values.

### Rules

- The part never synthesizes reasoning, requests hidden chain of thought or starts a timer.

## Keyboard and VoiceOver

### Keyboard

- The trigger opens and closes the summary.

### VoiceOver

- The trigger combines its label and duration into one element.
- The duration announces "Elapsed 01:34".
- The summary is selectable text, with its links stripped because reasoning is not a source of executable links.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `summary` | `String` | - | The summary the part draws. |
| `state` | `TranscriberReasoningState` | - | The state the part draws. |
| `elapsedSeconds` | `TimeInterval?` | `nil` | The elapsed seconds behind the reasoning time, when one stands. |
| `initiallyExpanded` | `Bool` | `false` | Whether the part starts expanded. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
No token roles were found in the component file.
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting chat screen: `meeting-chat-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberReasoningState` carries `waiting`, `streaming` and `completed`.
- `TranscriberMarkdownResponse` draws the summary with inline content only.
- `TranscriberDisclosureStyle` draws the trigger row.
