<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/molecules/activity-row.md -->
# Activity row

A row that shows an explicit execution state supplied by the host.

![Activity row gallery](activity-row.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberActivityRow` |
| Code | [`activity-row.swift`](activity-row.swift) |
| Follows | Own design |

## When to use it

### Use it for

- One explicit activity state in a list.
- A state that the execution layer supplies. Never infer it from output text.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Indicator | The shared execution state glyph in a 16 point frame | No |
| Title | One line at 12 points medium | No |
| Detail | Wrapped text at 12 points in muted ink | Yes |

- The row aligns its parts to the top with `spacing8` between the indicator and the words.
- The title and detail stack with `spacing3` between them.
- A detail line that is empty draws nothing.
- The indicator uses the shared `TranscriberExecutionIndicator`.

## Variants

### State

| Value | Looks like | Use it for |
|---|---|---|
| `pending` | A muted circle | Work that has not started |
| `running` | An accent clock | Work in progress |
| `completed` | A muted check circle | Work that finished |
| `failed` | A red x circle | Work that failed |

## States

- Rest only. The state value only changes the indicator.

## Keyboard and VoiceOver

### Keyboard

- None. The row is not a control.

### VoiceOver

- One combined element reads the title and detail with the state as its value.
- The state value reads Pending, Running, Completed or Failed.
- The indicator is hidden.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `title` | `String` | - | The title shown. |
| `detail` | `String?` | `nil` | The detail words under the main words. |
| `state` | `TranscriberActivityState` | - | The state the part draws. |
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

- `TranscriberExecutionIndicator` lives in `tool.swift`.
