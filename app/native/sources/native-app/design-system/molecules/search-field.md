# Search field

The bare search field behind a magnifying glass with a clear button and Escape handling. Tier 1, a single component. Follows Raycast's search field.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `placeholder` | `String` | - | The placeholder words shown in the empty field. | init |
| `text` | `Binding<String>` | - | The words the part shows or edits. | init |
| `isFocused` | `FocusState<Bool>.Binding` | - | Whether the field holds keyboard focus. | init |
| `accessibilityLabel` | `String?` | `nil` | The spoken name for the part. | init |
| `accessibilityIdentifier` | `String?` | `nil` | The identifier the part carries for checks and automation. | init |
| `onSubmit` | `(() -> Void)?` | `nil` | Called when the reader submits the search. | init |
| `onTab` | `(() -> Void)?` | `nil` | Called when the reader tabs out of the field. | init |
| `onEmptyEscape` | `(() -> Void)?` | `nil` | Runs in place of letting go of the caret when Escape reaches an empty field, for a field whose second Escape closes the panel or window it sits in. | init |
| `chrome` | `TranscriberFieldStyle.Chrome` | `.bare` | The field chrome the search field draws. | init |
| `font` | `TranscriberTextFont` | `.body` | The shared field's type role, carrying both its SwiftUI font and its AppKit face so the resting text and the editing field stay one point size at every zoom. | init |
| `size` | `TranscriberControlSize` | `.regular` | The height the field shares with the controls beside it. | init |
| `trailingText` | `String?` | `nil` | A short word before the clear button, such as "2 of 4" of a stepped search. | init |
| `shortPlaceholder` | `String?` | `nil` | The short form of the placeholder, drawn when the field is too narrow for the full words. | init |
| `leadingSymbolSize` | `CGFloat?` | `nil` | The leading symbol's size in unzoomed points, for a field whose glyphs sit a step smaller than the list bar's. Nil keeps the field chrome's size for its chrome. | init |
| `showsPlainClearButton` | `Bool` | `false` | True draws the clear button as a plain cross, for a floating panel. Every list field keeps the circled cross by default. | init |
| `keys` | `TranscriberSearchFieldKeys` | - | Picker keys the list answers, or nil for a plain field whose keys stay in the editor. | init |
<!-- component-pages:properties:end -->

**Anatomy.** A `transcriberField` with a magnifying glass, the query text and a clear button while text is present. `leadingSymbolSize` in unzoomed points sizes the magnifying glass for a floating panel, and `showsPlainClearButton` draws its clear button as a plain cross there. A bare field shows focus with its caret alone. A boxed field draws the raised fill, medium radius and shared focus ring in a sheet or popover.

**Variants and sizes.** No numeric variant axis. A `chrome` choice of `bare`, `boxed` or `search` fits a list bar, floating panel, sheet or picker. `search` is defined for a search field that sits in a page rather than a bar. It draws the boxed well and resting edge with no focus ring. The Settings page passes it for its one search field. The Meetings Desk and Cards page bar passes it too, so its field shows focus with its caret alone. The plain field takes `onSubmit`, `onTab` and `onEmptyEscape`, while the picker field takes only `keys`, so the plain callbacks cannot be passed where the picker branch would drop them. `size` takes a `TranscriberControlSize` and defaults to `regular`. `trailingText` is the short word before the clear button, such as the 2 of 4 find position. Only the plain field takes it. `shortPlaceholder` is the short placeholder drawn when the field is too narrow for the full words.

**States.** Rest, focused and filled. The clear button appears while the field holds text, brightens under the pointer and never takes focus. Escape clears first and releases the keyboard second. A boxed field strokes the shared 2 point `accentText` focus ring.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `glyphLarge` | `20 px` | A glyph in headers and sheet titles. |
| `TranscriberListComponentsMetrics.searchBarHeight` | `48` | The search line at the top of a list screen. It is a bar that reaches under the titlebar, not a row of the list, so it stands off the row heights. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Native text field semantics. The placeholder or label names the field. The clear button reads Clear search. Input method composition is respected before Escape and list keys. With `keys`, an AppKit-backed native field hands Up, Down, Return and Escape to the picker list only while no marked text is composing.

**Usage.**

- Use it inside `TranscriberSearchBar` or alone in a floating panel or sheet.
- Use `transcriberField` for a non-search field.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/chat-popover-chrome.swift`: Chat popover chrome file, 1 mention.
- `app/native/sources/native-app/chat-skills-manager-view.swift`: Chat skills manager screen, 1 mention.
- `app/native/sources/native-app/dictionary-view.swift`: Dictionary screen, 1 mention.
- `app/native/sources/native-app/folders-page.swift`: Folders screen, 1 mention.
- `app/native/sources/native-app/global-search-panel.swift`: Global search panel file, 1 mention.
- `app/native/sources/native-app/meeting-chat-scope-picker.swift`: Meeting chat scope picker file, 1 mention.
- `app/native/sources/native-app/meeting-chat-view.swift`: Meeting chat screen, 1 mention.
- `app/native/sources/native-app/meeting-speaker-assignment-view.swift`: Meeting speaker assignment screen, 1 mention.
- `app/native/sources/native-app/meeting-transcript-view.swift`: Meeting transcript screen, 1 mention.
- `app/native/sources/native-app/meetings-page-controls.swift`: Meetings page controls file, 1 mention.
- `app/native/sources/native-app/meetings-view.swift`: Meetings screen, 1 mention.
- `app/native/sources/native-app/people-view.swift`: People screen, 1 mention.
- `app/native/sources/native-app/settings-page.swift`: Settings screen, 1 mention.
- `app/native/sources/native-app/terminal-meeting-list.swift`: Terminal meeting list file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Search field gallery](../../../../../assets/screenshots/components/dark/search-field.png)

Swift: `TranscriberSearchField(_:text:isFocused:accessibilityLabel:accessibilityIdentifier:onSubmit:onTab:onEmptyEscape:chrome:font:size:trailingText:shortPlaceholder:leadingSymbolSize:showsPlainClearButton:)` for a plain field, `TranscriberSearchField(_:text:isFocused:accessibilityLabel:accessibilityIdentifier:keys:chrome:font:size:shortPlaceholder:leadingSymbolSize:showsPlainClearButton:)` for a picker field, and `TranscriberSearchFieldPickerCoordinator` in `design-system/molecules/search-bar.swift`.

## Source

- [`search-bar.swift`](search-bar.swift)
