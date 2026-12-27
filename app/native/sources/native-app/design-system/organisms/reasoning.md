# Reasoning

A disclosure that displays only provider-visible reasoning summaries supplied by the host. Tier 1, a single organism, because it embeds the Markdown response organism. It never synthesizes reasoning, requests hidden chain of thought or runs a timer.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `summary` | `String` | - | The summary the part draws. | init |
| `state` | `TranscriberReasoningState` | - | The state the part draws. | init |
| `elapsedSeconds` | `TimeInterval?` | `nil` | The elapsed seconds behind the reasoning time, when one stands. | init |
| `initiallyExpanded` | `Bool` | `false` | Whether the part starts expanded. | init |
<!-- component-pages:properties:end -->

**Anatomy.** A `trigger` slot with a 16 point brain glyph, a state label and an optional monospaced `duration`, and a `summary` slot that renders the host's summary as Markdown in muted 12 point ink with links stripped, selectable and wrapping.

**Variants and sizes.** One axis, `state`, with three values: `waiting`, `streaming` and `completed`. The label reads Thinking… while waiting or streaming and Reasoning when completed. `elapsedSeconds` is optional and host-supplied, drawn as a duration such as 01:34, mm:ss under an hour and h:mm:ss above it, capped at one year against erroneous values.

**States.** Collapsed and expanded across the three state values. Waiting and streaming draw the label through `TranscriberShimmer`, completed draws it plain, and manual expansion survives text and state updates with a stable view identity.

## Tokens

<!-- component-pages:tokens:start -->
No token roles were found in the component file.
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The trigger combines its label and duration into one element, and the duration announces Elapsed 01:34. The summary is selectable text and its links are stripped, because reasoning is explanatory content and not a source of executable links.

**Usage.**

- Use `TranscriberReasoning` for a provider-visible reasoning summary in a chat answer.
- Never synthesize a summary, request hidden chain of thought or start a timer of your own.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/meeting-chat-view.swift`: Meeting chat screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Reasoning gallery](../../../../../assets/screenshots/components/dark/reasoning.png)

Swift: `TranscriberReasoning(summary:state:elapsedSeconds:initiallyExpanded:)` in `design-system/organisms/reasoning.swift`.

## Source

- [`reasoning.swift`](reasoning.swift)
