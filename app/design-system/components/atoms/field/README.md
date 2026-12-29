# Field

The native text field chrome for boxed, bare and search fields, with a matching editor.

![Field gallery](field.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `TranscriberFieldStyle` |
| Code | [`field-style.swift`](../../../../native/sources/native-app/design-system/atoms/field-style.swift) |
| Based on | [Untitled UI inputs](https://www.untitledui.com/react/components/inputs), with React Aria TextField |
| Made for this app | Native AppKit input, so selection, input methods and dictation work. Ring only for keyboard users. |

## When to use it

### Use it for

- Every single line form field and search field, with `.transcriberField`.
- The onboarding name field, with `.transcriberField` and `SetupMetrics`.
- Multiline text areas, with `.transcriberEditor`.
- An AppKit-backed picker field, with `.transcriberPickerField`, which keeps the shared focus ring and clear button.
- A native field with a choice or calendar button inside its edge, with `.transcriberPickerField` and `trailingAccessory`.
- `transcriberMoveCursorToEnd` puts the cursor after the words of a field that took the keyboard from code.

### Use something else

- A control that opens a menu: [Trigger chrome](../trigger-chrome/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Leading symbol | A `TranscriberStoredIcon` glyph at `glyphSmall`, 14 points, or a caller size | Yes |
| Text | The placeholder, value or resting attributed value | No |

### Field face

- `trailingAligned` aligns the resting text to the trailing edge.
- The symbol gap is 4 points.
- On a floating surface the field keeps actual size.
- The editor chrome mirrors the boxed field around a `TextEditor`.

## Variants

### Chrome

| Value | Looks like | Use it for |
|---|---|---|
| `boxed` | `backgroundRaised` fill, `borderStrong` resting edge, `cornerMedium` and a focus ring | A form field |
| `bare` | No fill and no edge | A search bar or action panel filter |
| `search` | Boxed well, no focus ring | A search field in a page |

## Sizes

| Size | Height | Side padding |
|---|---|---|
| `compact` | 22 points | 8 points |
| `regular` | 28 points | 8 points, the default |
| `large` | 36 points | 12 points |

- A field stands exactly as high as the button beside it. The size defaults to `regular`.
- `SetupMetrics` adds an 18 point symbol and 8 point content spacing to the large field. It keeps the boxed focus ring.

## States

| State | What changes |
|---|---|
| Rest | A boxed or search face draws a 1 point `borderStrong` edge |
| Focused boxed | The shared 2 point `accentText` ring sits outside the field past a 2 point gap |
| Focused search or bare | Focus shows with the caret alone, with no ring |
| Invalid | A 1 point `destructiveText` edge marks a boxed or search field |
| Focused and invalid | The 2 point `accentText` ring and the 1 point `destructiveText` edge both show |
| Disabled | `surfacePrimary` fill, hairline `listBorder` edge, `textTertiary` value, prompt and leading glyph, no focus ring, no invalid edge or search highlight |

- A bare field has no face, so it only dims its words.
- A page under a panel is disabled and keeps its look.

## Keyboard and VoiceOver

### Keyboard

- Native AppKit text input stays inside the field, so typing, selection, IME, dictation, paste and undo keep working.

### VoiceOver

- The field is named through `accessibilityLabel` or its placeholder.
- The resting text is hidden from VoiceOver.
- A field error is read with the word Error before its message.
- A helper or validation message sits beside the control and links to it through the shared validation state.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `Chrome` | `enum` | `boxed, bare, search` | How much chrome a field draws. A list screen's search bar and the action panel's filter are bare, as Raycast draws them: no fill and no edge, the bar's hairline is the boundary. A search field that sits in a page rather than a bar, such as the transcript's find field, is `search`: the boxed well and resting edge, with no focus ring, because a search field shows focus with its caret alone. | nested enum |
| `SetupMetrics` | `enum` | `fieldHeight, leadingSymbolSize, horizontalPadding, contentSpacing` | The approved onboarding name field: taller than the default so the 18 point leading glyph and 14 point value sit centred, with the shared focus ring drawn by the boxed chrome. | nested enum |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 16 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `focusRingWidth` | `2 px` | The width of the shared keyboard focus ring. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textPlaceholder` | `#8C8D8D` | The prompt inside an empty field. It is the tertiary step, so an empty field reads clearly dimmer than a typed value, and it keeps 4.5:1 on the field fill because a placeholder is often the only label a field shows. It adds no fourth text gray. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `body` | `fontSize 13 px, fontWeight 400` | The body type role at 13 points with regular weight. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `controlHeight` | `28 px` | The height of a regular control. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting detail screen: `meeting-detail-view.swift`
- Meeting templates blocks screen: `meeting-templates-blocks-view.swift`
- Meeting templates screen: `meeting-templates-view.swift`
- Onboarding screen: `onboarding-view.swift`
- Shortcuts screen: `shortcuts-view.swift`

### Parts

- [Date field](../../organisms/date-field/README.md), [Calendar](../../organisms/calendar/README.md)
- [Editable table](../../organisms/editable-table/README.md)
- [Form section header](../../molecules/form-section-header/README.md), [Callout](../../molecules/callout/README.md), [Tag group](../../molecules/tag-group/README.md), [Popover title](../../molecules/popover-title/README.md), [Text area](../../molecules/text-area/README.md)
- [Line-numbered editor](../../molecules/line-numbered-editor/README.md)
- [Pane header](../../molecules/pane-header/README.md)
- [Search field](../../molecules/search-field/README.md), [Search bar](../../molecules/search-bar/README.md)
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberFieldValidation` holds the shared messages for playback speed and draft notes.
- `transcriberFieldFace` gives the same face to content that draws its own text, such as a menu trigger label.
- A control that opens a panel passes `showsForPointer: false` to ring for the keyboard alone.
- `transcriberField` supports `shortPlaceholder`, so a long placeholder shortens at a word boundary in a narrow field.
- `restingText` draws a resting attributed value with the shared search highlight.
- `SetupMetrics` passes the onboarding sizes to one shared style without a page-local copy.
- A table cell draws its own focus ring inside itself. That inside ring belongs to [Editable table](../../organisms/editable-table/README.md).
- Never draw a field with a local background and border recipe. Use `.transcriberField`.
