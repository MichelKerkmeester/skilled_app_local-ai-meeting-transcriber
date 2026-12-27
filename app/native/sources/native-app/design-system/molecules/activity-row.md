# Activity row

A row that displays an explicit execution state supplied by the host. Tier 1, a single molecule.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `title` | `String` | - | The title shown. | init |
| `detail` | `String?` | `nil` | The detail words under the main words. | init |
| `state` | `TranscriberActivityState` | - | The state the part draws. | init |
<!-- component-pages:properties:end -->

**Anatomy.** An `indicator` slot holding the shared 16 point state dot, a `title` slot in 12 point medium, and an optional `detail` slot in muted 12 point ink that wraps.

**Variants and sizes.** One axis, `state`, with four values: `pending`, `running`, `completed` and `failed`. One size.

**States.** The four state values draw through the shared `TranscriberExecutionIndicator`: a muted circle for pending, an accent clock for running, a muted check circle for completed and a red x circle for failed.

## Tokens

<!-- component-pages:tokens:start -->
No token roles were found in the component file.
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** One combined accessibility element reads the title and detail with the state as its value, such as Running. The indicator is hidden.

**Usage.**

- Use `TranscriberActivityRow` for one explicit activity state in a list.
- Never infer the state from output text. The execution layer supplies it.

## Where it is used

<!-- component-pages:where-used:start -->
- No caller outside its own file.
<!-- component-pages:where-used:end -->

## Gallery

![Activity row gallery](../../../../../assets/screenshots/components/dark/activity-row.png)

Swift: `TranscriberActivityRow(title:detail:state:)` in `design-system/molecules/activity-row.swift`.

## Source

- [`activity-row.swift`](activity-row.swift)
