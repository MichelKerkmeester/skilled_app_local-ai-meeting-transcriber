# Field

The native text field chrome: a boxed form field, a bare search or filter field and a boxed search field, plus the matching multiline editor chrome. Tier 1, a single style applied with `.transcriberField(...)` or `.transcriberEditor(...)`. Follows Untitled UI's Inputs for the label, control and helper rhythm and React Aria's TextField for keeping the native input inside the styled chrome.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `Chrome` | `enum` | `boxed, bare, search` | How much chrome a field draws. A list screen's search bar and the action panel's filter are bare, as Raycast draws them: no fill and no edge, the bar's hairline is the boundary. A search field that sits in a page rather than a bar, such as the transcript's find field, is `search`: the boxed well and resting edge, with no focus ring, because a search field shows focus with its caret alone. | nested enum |
| `SetupMetrics` | `enum` | `fieldHeight, leadingSymbolSize, horizontalPadding, contentSpacing` | The approved onboarding name field: taller than the default so the 18 point leading glyph and 14 point value sit centred, with the shared focus ring drawn by the boxed chrome. | nested enum |
<!-- component-pages:properties:end -->

**Anatomy.** Slots are the optional leading symbol, the text surface and the trailing overlay. A boxed field draws a `backgroundRaised` fill at `cornerMedium`, a 1 point `borderStrong` edge at rest and a 2 point `accentText` focus ring while focused. The default field is 28 points high with 8 point horizontal padding and a 4 point symbol gap. `TranscriberFieldStyle.SetupMetrics` sizes the onboarding field, the `large` control size of 36 points, with an 18 point leading glyph, 12 point horizontal padding and 8 point content spacing, and the optional parameters pass those values without a page-local copy. The placeholder uses `textPlaceholder`, the value `textPrimary` and a resting attributed value the `restingText` hook for a shared search highlight.

**Variants and sizes.** Axis `chrome` has `boxed`, `bare` and `search`. Boxed is the raised form field, bare has no fill or edge and sits in a bar, search is the boxed well with a resting `borderStrong` edge and no focus ring. The editor chrome mirrors the boxed field around a `TextEditor`. `size` takes a `TranscriberControlSize` and defaults to `regular`, so a field stands exactly as high as the button beside it. `TranscriberFieldStyle.SetupMetrics` stores the 36 point field height, 18 point leading symbol, 12 point side padding and 8 point spacing so one shared style draws both the compact 28 point field and the 36 point onboarding field without a page-local copy.

**States.** Rest, focused, focused and invalid, invalid and disabled. A focused boxed field draws the shared 2 point `accentText` ring outside it, past a 2 point gap, and an invalid field draws a 1 point `destructiveText` edge, both appear together when focus and invalid coincide. A table cell keeps its ring inside. A disabled field or editor takes the disabled look of a button: a `surfacePrimary` fill, a hairline `listBorder` edge, the value, prompt and leading glyph in `textTertiary` and no focus ring. An invalid edge and a resting value's search highlight do not show on it, and a bare field, which has no face, only dims its words. A page under a panel is disabled and keeps its look. On a floating surface the field keeps actual size. The native field stays inside, so input methods, selection, dictation, paste and undo keep working.

## Tokens

<!-- component-pages:tokens:start -->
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
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `body` | `fontSize 14 px, fontWeight 400` | The body type role at 14 points with regular weight. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `controlHeight` | `28 px` | The height of a regular control. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Native AppKit text input owns typing, selection, IME, undo and paste. The style disables the system focus ring and draws its own on boxed fields, and names the field through `accessibilityLabel` or its placeholder. A helper or validation message sits beside the control and links to it through the shared validation state.

**Usage.**

- Use `.transcriberField` for every single-line form field and search field.
- Use `.transcriberField` with the `TranscriberFieldStyle.SetupMetrics` height, leading symbol size, horizontal padding and content spacing for the onboarding name field, which keeps the boxed focus ring.
- Use `.transcriberEditor` for multiline text areas.
- Never draw a native field with a local background and border recipe.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/molecules/form-parts.swift`: Form section header, Callout, Tag group, Popover title, Text area (design-system/molecules/form-section-header.md, design-system/molecules/callout.md, design-system/molecules/tag-group.md, design-system/molecules/popover-title.md, design-system/molecules/text-area.md), 1 mention.
- `app/native/sources/native-app/design-system/molecules/line-numbered-editor.swift`: Line-numbered editor (design-system/molecules/line-numbered-editor.md), 1 mention.
- `app/native/sources/native-app/design-system/molecules/search-bar.swift`: Search field, Search bar (design-system/molecules/search-field.md, design-system/molecules/search-bar.md), 7 mentions.
- `app/native/sources/native-app/design-system/organisms/date-field.swift`: Date field, Calendar (design-system/organisms/date-field.md, design-system/organisms/calendar.md), 3 mentions.
- `app/native/sources/native-app/design-system/organisms/editable-table.swift`: Editable table (design-system/organisms/editable-table.md), 1 mention.
- `app/native/sources/native-app/meeting-templates-view.swift`: Meeting templates screen, 1 mention.
- `app/native/sources/native-app/onboarding-view.swift`: Onboarding screen, 5 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Field gallery](../../../../../assets/screenshots/components/dark/field.png)

Swift: `.transcriberField(_:value:isFocused:isInvalid:leadingSymbol:trailingAligned:font:accessibilityLabel:chrome:restingText:leadingSymbolSize:leadingSymbolInk:contentSpacing:minHeight:horizontalPadding:shortPlaceholder:size:)` in `design-system/atoms/field-style.swift`.

## Source

- [`field-style.swift`](field-style.swift)
