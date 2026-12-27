<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/molecules/line-numbered-editor.md -->
# Line-numbered editor

The one line-numbered text editor of the app, with a gutter, a monospaced text view and an optional error line band.

![Line-numbered editor gallery](line-numbered-editor.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberLineNumberedEditor` |
| Code | [`line-numbered-editor.swift`](line-numbered-editor.swift) |
| Follows | Untitled UI's code input and React Aria TextField patterns on the app's own tokens |

## When to use it

### Use it for

- The Templates Output layout shown as text.
- Any multi-line source that needs line references.
- The read-only starter layout shown as selectable text.
- A [Notice](../notice/README.md) above the editor for the error message and its repair action.

### Use something else

- A plain multi-line field without line numbers: [Text area](../text-area/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Gutter | Right-aligned line numbers at 13 points in `textTertiary` | No |
| Text | The native text view in the monospaced face at 13 points | No |
| Error band | A tinted band in `destructiveText` at `destructiveTintRest` behind the marked line | Yes |

### Gutter

- Gutter numbers use tabular digits at the editor line pitch.
- Line pitch is the font line height plus 5 points.
- Gutter width is 20 points or the last number's digits.
- A `listHairline` rule separates the gutter from the text.
- A long line wraps, its number on the first row and later numbers aligned to their lines.
- The gutter, error band and well take the line heights the text view measured.

### Well

- Padding is 12 points at the sides and vertically.
- The well is `backgroundDeep` at `cornerMedium`.
- The well is as high as its text.
- The text view is not a scroll view, so the wheel scrolls the page and text stays at its numbers.

### Error band

- The error band spans the well width and covers all rows of a wrapped line.
- The marked line's gutter number draws in `destructiveText`.

## Variants

### Inks

| Value | Looks like | Use it for |
|---|---|---|
| `placeholderInks: nil` | All text in `textPrimary` | Plain line-numbered text |
| `placeholderInks` set | Fixed words in `textSecondary`, known placeholders in `textPrimary`, unknown or unclosed in `destructiveText` | A layout with placeholders |

### Editing

| Value | Looks like | Use it for |
|---|---|---|
| `isEditable: true` | Editable text with gutter, focus ring and boxed edge | Editing a source |
| `isEditable: false` | Selectable read-only lines with the same gutter and wrapping | A starter layout shown as text |

## States

| State | What changes |
|---|---|
| Rest | The editable edge is `borderStrong` |
| Read-only | The edge keeps `surfaceBorder` |
| Focused | The shared 2 point `accentText` ring stands outside the well with its 2 point gap |
| Typing | The native text view keeps selection, undo, dictation and input methods |
| Invalid | The marked line, its gutter number and editable edge turn `destructiveText` |

- The ring shows after a key, not a click, with an error edge under it.
- Disabled is not a state of this component.

## Behaviour

### Marked runs

- `placeholderInks` marks runs through temporary layout attributes that leave text, undo and input methods alone.

### Documents and undo

- A new document starts with an empty history.

### Placeholder

- The hint is 13 points in `textTertiary` with 4 leading.

## Keyboard and VoiceOver

### Keyboard

- The native text editor keeps the text-area WAI-ARIA pattern.
- Typing edits, arrows move the caret, Tab moves onward and Escape stays with the owner.

### VoiceOver

- The gutter is hidden from VoiceOver.
- VoiceOver reads the accessibility label and text. The read-only copy reads them as one element.
- The invalid state comes from the notice that names the line and token.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `text` | `Binding<String>` | - | The words the part shows or edits. |
| `isEditable` | `Bool` | `true` | False draws the text as selectable read-only content, as a starter's layout reads. |
| `highlightedLine` | `Int?` | `nil` | The one-based line the error band marks, when the content is invalid. |
| `minHeight` | `CGFloat` | `0` | The least height in points. |
| `placeholder` | `String?` | `nil` | The placeholder words shown in the empty field. |
| `accessibilityLabel` | `String` | `"Line-numbered editor"` | The spoken name for the part. |
| `focusRequest` | `Int` | `0` | Incremented by the owner to put the keyboard in the editor, as Go to error does. |
| `documentID` | `String?` | `nil` | Names the document the text belongs to, so undo never crosses into another one. |
| `placeholderInks` | `((String) -> [TranscriberEditorInkRun])?` | `nil` | The marked runs of the text. With it the fixed words are drawn softer than the runs. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 13 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `backgroundDeep` | `#0B0908` | The window behind the columns and the recessed wells set into a page. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `destructiveTintRest` | `0.1` | Red-tint opacities for destructive control rest, hover and pressed states. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting templates screen: `meeting-templates-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberEditorInkRun` holds one marked range and its ink.
- `TranscriberLineNumberedEditorLogic` maps character offsets to one-based line numbers and line text.
- The error band lifts by half the extra line spacing to centre on words.
- The native view is an `NSTextView` subclass.
