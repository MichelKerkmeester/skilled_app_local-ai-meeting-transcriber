# Line-numbered editor

The one line-numbered text editor of the app: a trailing-aligned gutter of line numbers beside a native monospaced text editor, with an optional error line band so an invalid line is named and jumped to without losing the draft. Tier 1, a single component. Follows the Untitled UI code input and React Aria TextField patterns on the app's own tokens.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `text` | `Binding<String>` | - | The words the part shows or edits. | stored property |
| `isEditable` | `Bool` | `true` | False draws the text as selectable read-only content, as a starter's layout reads. | stored property |
| `highlightedLine` | `Int?` | `nil` | The one-based line the error band marks, when the content is invalid. | stored property |
| `minHeight` | `CGFloat` | `0` | The least height in points. | stored property |
| `placeholder` | `String?` | `nil` | The placeholder words shown in the empty field. | stored property |
| `accessibilityLabel` | `String` | `"Line-numbered editor"` | The spoken name for the part. | stored property |
| `focusRequest` | `Int` | `0` | Incremented by the owner to put the keyboard in the editor, as Go to error does. | stored property |
| `documentID` | `String?` | `nil` | Names the document the text belongs to, so undo never crosses into another one. | stored property |
| `placeholderInks` | `((String) -> [TranscriberEditorInkRun])?` | `nil` | The marked runs of the text. With it the fixed words are drawn softer than the runs. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots in drawing order: the `gutter` of right-aligned line numbers in `textTertiary`, the native `text` view in the monospaced face on `textPrimary`, or, when the owner names the placeholders, the fixed words in `textSecondary`, known placeholders in `textPrimary` and unknown or unclosed ones in `destructiveText`, and the optional `error marker` band in `destructiveText` at `destructiveTintRest` behind the marked line, over the full width of the well and all rows of a line that wraps, with its gutter number in `destructiveText`. A `listHairline` rule separates the gutter from the text, and every gutter number is set in the same monospaced face at the editor's line pitch, the font's line height plus the 5 point line spacing. A long line wraps. Its number stays on the first row and the next number stands beside the next line, because the gutter, the band and the well take the line heights the text view measured. The well is as high as its text. The text view stands in it without a scroll view, so nothing can move the text away from its numbers, and the wheel goes on to the page. The editor sits in a `backgroundDeep` well and draws the edge of a boxed field, `borderStrong` at rest and `destructiveText` while an error remains, with the shared focus ring outside it while it holds the caret after a key, not after a click. The read-only copy keeps `surfaceBorder`.

**Variants and sizes.** No variant axis. `isEditable` false draws the same gutter and text as selectable read-only lines that wrap the same way, as a starter's layout shows as text. `placeholderInks` marks the runs and `documentID` names the document, so undo never crosses into another one. The marks are temporary layout attributes, which leave the text, undo and input methods alone. `highlightedLine` marks one one-based line, `minHeight` gives the well a floor, and `placeholder` shows the empty layout hint while the field is empty. One text size in the monospaced face on the 13 point type step.

**States.** Rest, focused, typing and invalid. Focus reached by the keyboard is the shared 2 point `accentText` ring with its 2 point gap, so an error edge stays in sight under it, after a click the caret alone shows it, typing keeps native selection, undo, dictation and input methods, and invalid marks the one offending line and edge. Disabled is not a state of this component.

## Tokens

<!-- component-pages:tokens:start -->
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
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The native text editor keeps the text-area WAI-ARIA pattern: typing edits, arrows move the caret, Tab moves onward, and Escape stays with the owner. The gutter is hidden from VoiceOver, which reads the editor's accessibility label, the text and the invalid state from the notice that names the line and token. `TranscriberLineNumberedEditorLogic` maps character offsets to one-based line numbers and line text.

**Usage.**

- Use `TranscriberLineNumberedEditor` for the Templates Output layout shown as text and any multi-line source that needs line references.
- Use `TranscriberTextAreaChrome` for a plain multi-line field without line numbers.
- Use `TranscriberNotice` above it for the error message and its repair action.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/meeting-templates-view.swift`: Meeting templates screen, 5 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Line-numbered editor gallery](../../../../../assets/screenshots/components/dark/line-numbered-editor.png)

Swift: `TranscriberLineNumberedEditor(text:isEditable:highlightedLine:minHeight:placeholder:accessibilityLabel:focusRequest:documentID:placeholderInks:)`, `TranscriberEditorInkRun` and `TranscriberLineNumberedEditorLogic` in `design-system/molecules/line-numbered-editor.swift`.

## Source

- [`line-numbered-editor.swift`](line-numbered-editor.swift)
