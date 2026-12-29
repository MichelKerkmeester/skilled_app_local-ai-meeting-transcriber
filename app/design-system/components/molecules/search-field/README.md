# Search field

The bare search field behind a magnifying glass, with a clear button and Escape handling.

![Search field gallery](search-field.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberSearchField` |
| Code | [`search-bar.swift`](../../../../native/sources/native-app/design-system/molecules/search-bar.swift) |
| Based on | [Untitled UI inputs](https://www.untitledui.com/react/components/inputs), with Raycast search field |
| Made for this app | Escape clears, then gives the keyboard back. An input method keeps its keys. |

## When to use it

### Use it for

- A search field inside `TranscriberSearchBar`, a floating panel or a sheet.
- A plain field with submit, tab or empty-Escape callbacks.
- A picker field with `keys`, where Up, Down, Return and Escape drive the list.
- A page field with `chrome: .search`, such as Settings, People or Meetings.

### Use something else

- A non-search field: use `transcriberField`.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Leading glyph | A magnifying glass in the tinted ink | No |
| Query | The typed query text | No |
| Trailing text | A short word before the clear button, such as `2 of 4` | Yes |
| Clear button | A circled cross, or a plain cross on a floating panel | Yes |

- `trailingText` uses `caption` in `textTertiary` with tabular digits.
- `leadingSymbolSize` sets the glyph size in unzoomed points. Nil keeps the chrome size.
- The clear button is a plain cross that takes a small plate under the pointer.
- `isSearching` shows a spinner before the cross.

### Chrome

| Chrome | Look |
|---|---|
| `bare` | No fill or edge. The bar's hairline is the boundary and the caret shows focus |
| `boxed` | Raised fill, `cornerMedium`, `borderStrong` edge and the 2 point `accentText` focus ring |
| `search` | Raised boxed well and resting edge, with no focus ring |

## States

| State | What changes |
|---|---|
| Rest | Placeholder ink shows while the field holds no text |
| Focused | The caret shows. Only a boxed field adds its ring |
| Filled | Clear button appears at the trailing edge. A faced field holds it inside the face. A bare field stands it beside the field |
| Clear hover | The clear button brightens from `textLabel` to `textPrimary` |

## Behaviour

### Clear button

- The clear button shows only while the field holds text, spaces included.
- Pressing it empties the text and keeps the caret in the field.

### Short placeholder

- When the full placeholder does not fit, `shortPlaceholder` uses its first word and an ellipsis.
- A one-word placeholder keeps its own text.

## Keyboard and VoiceOver

### Keyboard

- `Escape` clears the text first. On an empty field it releases the keyboard, or runs `onEmptyEscape`.
- `Tab` runs `onTab` for a plain field that keeps the keyboard in its panel.
- With `keys`, Up, Down, Return and Escape drive the picker list.
- An input method keeps its own keys while marked text composes.

### VoiceOver

- Native text field semantics. The placeholder or `accessibilityLabel` names the field.
- The clear button reads `Clear search` and never takes focus.

## Properties

<!-- component-pages:properties:start -->
<details>
<summary><b>All 16 properties</b></summary>

| Property | Type | Default | Meaning |
|---|---|---|---|
| `placeholder` | `String` | - | The placeholder words shown in the empty field. |
| `text` | `Binding<String>` | - | The words the part shows or edits. |
| `isFocused` | `FocusState<Bool>.Binding` | - | Whether the field holds keyboard focus. |
| `accessibilityLabel` | `String?` | `nil` | The spoken name for the part. |
| `accessibilityIdentifier` | `String?` | `nil` | The identifier the part carries for checks and automation. |
| `onSubmit` | `(() -> Void)?` | `nil` | Called when the reader submits the search. |
| `onTab` | `(() -> Void)?` | `nil` | Called when the reader tabs out of the field. |
| `onEmptyEscape` | `(() -> Void)?` | `nil` | Runs in place of letting go of the caret when Escape reaches an empty field, for a field whose second Escape closes the panel or window it sits in. |
| `chrome` | `TranscriberFieldStyle.Chrome` | `.bare` | The field chrome the search field draws. |
| `font` | `TranscriberTextFont` | `.body` | The shared field's type role, carrying both its SwiftUI font and its AppKit face so the resting text and the editing field stay one point size at every zoom. |
| `size` | `TranscriberControlSize` | `.regular` | The height the field shares with the controls beside it. |
| `trailingText` | `String?` | `nil` | A short word before the clear button, such as "2 of 4" of a stepped search. |
| `shortPlaceholder` | `String?` | `nil` | The short form of the placeholder, drawn when the field is too narrow for the full words. |
| `leadingSymbolSize` | `CGFloat?` | `nil` | The leading symbol's size in unzoomed points, for a field whose glyphs sit a step smaller than the list bar's. Nil keeps the field chrome's size for its chrome. |
| `isSearching` | `Bool` | `false` | True while a search of the field's words is running, which shows as a spinner. |
| `keys` | `TranscriberSearchFieldKeys` | - | Picker keys the list answers, or nil for a plain field whose keys stay in the editor. |

</details>
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `glyphLarge` | `20 px` | A glyph in headers and sheet titles. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `TranscriberListComponentsMetrics.searchBarHeight` | `48` | The search line at the top of a list screen. It is a bar that reaches under the titlebar, not a row of the list, so it stands off the row heights. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Calendar screen column screen: `calendar-screen-column-view.swift`
- Chat skills manager screen: `chat-skills-manager-view.swift`
- Dictionary screen: `dictionary-view.swift`
- Folders screen: `folders-page.swift`
- Meeting chat screen: `meeting-chat-view.swift`
- Meeting speaker assignment screen: `meeting-speaker-assignment-view.swift`
- Meeting transcript screen: `meeting-transcript-view.swift`
- Meetings screen: `meetings-view.swift`
- People screen: `people-view.swift`
- Person card screen: `person-card-view.swift`
- Settings screen: `settings-page.swift`

### Other files

- Chat popover chrome file: `chat-popover-chrome.swift`
- Global search panel file: `global-search-panel.swift`
- Insights card editing file: `insights-card-editing.swift`
- Meeting chat scope picker file: `meeting-chat-scope-picker.swift`
- Terminal meeting list file: `terminal-meeting-list.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- The plain and picker forms have separate initialisers. A picker takes `keys` in place of the three callbacks.
