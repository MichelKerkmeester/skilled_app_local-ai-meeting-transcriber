# Search bar

The top search line of a list screen, with a bare field, optional count and trailing accessory.

![Search bar gallery](search-bar.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberSearchBar` |
| Code | [`search-bar.swift`](../../../../native/sources/native-app/design-system/molecules/search-bar.swift) |
| Based on | [Untitled UI inputs](https://www.untitledui.com/react/components/inputs), with Raycast search bar |
| Made for this app | The page's search with list keys and a spoken count of matches. |

## When to use it

### Use it for

- The top of Dictations, the activity feed and the global search panel.
- A Settings section page drawn on its own, through `SettingsPageLayout.pageSearchRow`.

### Use something else

- A search row with scope chips on Meetings, or a field alone in a floating panel or sheet: [`TranscriberSearchField`](../search-field/README.md).
- People, Dictionary and Models use [`TranscriberSearchField`](../search-field/README.md). Models reads the Settings page's one field through `SettingsPageSearch` with only its scope chip.
- A form field that is not a search: `.transcriberField` in [Field](../../atoms/field/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Field | A bare `TranscriberSearchField` behind a magnifying glass | No |
| Count | Match total in `caption` `textLabel`, tabular digits | Yes |
| Accessory | Any trailing view, such as a scope chip, filter or view switch | Yes |

- The bar is a 48 point line with a `listHairline` foot.
- The global search panel passes a 56 point height.
- The field, count and accessory stand `spacing10` apart.
- The bar reaches under the titlebar and its empty parts move the window.
- `TranscriberSearchBar` wraps the line.

### Field chrome

- `bare`: no fill and no edge, the bar's hairline is its boundary.
- `search`: the boxed well with a resting `borderStrong` edge and no focus ring.
- `boxed`: the raised well with the shared `accentText` focus ring.

## States

| State | What changes |
|---|---|
| Rest | No ring and no border |
| Focused | A bare field shows only the caret |
| Empty | Placeholder shows, clear button hides |
| Filled | Clear button appears at the trailing edge |

## Behaviour

### Clear button

- It shows while the field holds text, spaces included.
- Its cross is plain, and `isSearching` shows a spinner before it.
- It brightens under the pointer and never takes focus.
- Clearing returns an empty query and keeps the caret.

### Escape

- Escape empties a filled field and keeps the caret.
- A second Escape on an empty field gives the keyboard back to the list, or calls `onEmptyEscape` when supplied.

## Keyboard and VoiceOver

### Keyboard

- Typing filters, Return submits and Tab moves on where asked.
- Escape clears, then releases the keyboard.
- Native text field keys keep composition before Escape and list keys.

### VoiceOver

- Native text field semantics apply.
- The field uses `accessibilityLabel`, or the placeholder when nil.
- The clear button reads "Clear search".

## Properties

<!-- component-pages:properties:start -->
<details>
<summary><b>All 14 properties</b></summary>

| Property | Type | Default | Meaning |
|---|---|---|---|
| `placeholder` | `String` | - | The placeholder words shown in the empty field. |
| `text` | `Binding<String>` | - | The words the part shows or edits. |
| `isFocused` | `FocusState<Bool>.Binding` | - | Whether the field holds keyboard focus. |
| `count` | `String?` | `nil` | The count shown beside the part, when one stands. |
| `accessibilityLabel` | `String?` | `nil` | The spoken name for the part. |
| `accessibilityIdentifier` | `String?` | `nil` | The identifier the part carries for checks and automation. |
| `dragsWindow` | `Bool` | `true` | Whether a drag on the bar moves the window. |
| `height` | `CGFloat` | `TranscriberListComponentsMetrics.searchBarHeight` | The line's height in unzoomed points, for a floating panel whose search line is taller. |
| `onSubmit` | `(() -> Void)?` | `nil` | Called when the reader submits the search. |
| `onTab` | `(() -> Void)?` | `nil` | Called when the reader tabs out of the field. |
| `chrome` | `TranscriberFieldStyle.Chrome` | `.bare` | The chrome of the field. A list bar is bare and the bar's hairline is its boundary; a page whose field stands in the page, as the Dictations feed draws it, takes the shared search form with its well and resting edge. |
| `leadingSymbolSize` | `CGFloat?` | `nil` | The field's leading symbol size in unzoomed points, passed to the field. |
| `isSearching` | `Bool` | `false` | True while a search is running, passed to the field. |
| `accessory` | `() -> Accessory` | - | The trailing accessory the caller supplies. |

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

- Activity feed screen: `activity-feed-view.swift`
- Dictations screen: `dictations-view.swift`

### Other files

- Global search panel file: `global-search-panel.swift`
- Settings section list file: `settings-section-list.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberSearchField` draws the field alone: [Search field](../search-field/README.md).
- `transcriberListSearchBar` adds side padding, height, hairline and drag area.
