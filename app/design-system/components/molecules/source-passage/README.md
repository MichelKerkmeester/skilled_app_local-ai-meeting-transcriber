<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/molecules/source-passage.md -->
# Source passage

A passage within a source group, with its citation number, metadata, preview and open action.

![Source passage gallery](source-passage.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberSourcePassage` |
| Code | [`source-passage.swift`](source-passage.swift) |
| Follows | Own design |

## When to use it

### Use it for

- Every passage in a chat citations group.
- Pass the action that opens the source. The component never builds a URL itself.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| `number` | The original citation number in a monospaced 11 point plate | No |
| `metadata` | Muted 11 point medium metadata words | No |
| `preview` | 12 point ink limited to three lines | No |
| Open glyph | A trailing 12 point `arrowUpRight` | No |

- The number plate is at least 22 points on the theme surface with a 4 point corner and a hairline edge.
- The row spaces parts `spacing10` and pads `spacing8`.
- Metadata stacks over the preview with 4 points between them.
- One size. The caller supplies the original citation number, so numbering stays stable across groups.

## States

| State | What changes |
|---|---|
| Rest | The number plate, metadata and preview show |
| Hover | The quiet button plate reaches 8 points past the text |
| Pressed | The quiet button pressed feedback shows |
| Focused | The shared focus ring shows |

## Keyboard and VoiceOver

### Keyboard

- One button opens the passage.

### VoiceOver

- One combined button announces the number, metadata and preview, with the hint Open source passage.
- The trailing glyph is hidden.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `number` | `Int` | - | The passage number shown in the plate. |
| `metadata` | `String` | - | The metadata words under the preview. |
| `preview` | `String` | - | The preview the caller supplies, when one stands. |
| `action` | `() -> Void` | - | Called when the action runs. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting chat citation screen: `meeting-chat-citation-view.swift`
<!-- component-pages:where-used:end -->
