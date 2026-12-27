# Search bar

The one search bar of the Dictations list, the activity feed, the Settings section pages and the global search panel. The Meetings, People, Dictionary and Models pages build their search rows from `TranscriberSearchField` instead, the Models page through the Settings page's one field. Tier 1, a single component. Follows Raycast's search bar with a bare field, optional count and trailing accessories.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `placeholder` | `String` | - | The placeholder words shown in the empty field. | init |
| `text` | `Binding<String>` | - | The words the part shows or edits. | init |
| `isFocused` | `FocusState<Bool>.Binding` | - | Whether the field holds keyboard focus. | init |
| `count` | `String?` | `nil` | The count shown beside the part, when one stands. | init |
| `accessibilityLabel` | `String?` | `nil` | The spoken name for the part. | init |
| `accessibilityIdentifier` | `String?` | `nil` | The identifier the part carries for checks and automation. | init |
| `dragsWindow` | `Bool` | `true` | Whether a drag on the bar moves the window. | init |
| `height` | `CGFloat` | `TranscriberListComponentsMetrics.searchBarHeight` | The line's height in unzoomed points, for a floating panel whose search line is taller. | init |
| `onSubmit` | `(() -> Void)?` | `nil` | Called when the reader submits the search. | init |
| `onTab` | `(() -> Void)?` | `nil` | Called when the reader tabs out of the field. | init |
| `chrome` | `TranscriberFieldStyle.Chrome` | `.bare` | The chrome of the field. A list bar is bare and the bar's hairline is its boundary; a page whose field stands in the page, as the Dictations feed draws it, takes the shared search form with its well and resting edge. | init |
| `leadingSymbolSize` | `CGFloat?` | `nil` | The field's leading symbol size in unzoomed points, passed to the field. | init |
| `showsPlainClearButton` | `Bool` | `false` | True draws the field's clear button as a plain cross, passed to the field. | init |
| `accessory` | `() -> Accessory` | - | The trailing accessory the caller supplies. | init |
<!-- component-pages:properties:end -->

**Anatomy.** A horizontal 48 point bar (56 points in the global search panel, which passes `height`) with a bare `TranscriberSearchField` behind a magnifying glass, an optional gray match total and an accessory slot for scope chips, filters or a view switch. A hairline closes the bottom edge. `TranscriberSearchBar` wraps the bar. `TranscriberSearchField` draws the field alone.

**Variants and sizes.** No variant axis. `count` adds the total, `height` sets a taller line for a floating panel, `leadingSymbolSize` and `showsPlainClearButton` pass the panel glyph sizes to the field, `dragsWindow` lets the empty parts move a window in the dashboard, `onSubmit` and `onTab` customize keys, and `chrome` gives the field the shared search form with its well and resting edge instead of the bare list bar form. The accessory is any view. `TranscriberSearchField` handles Escape by clearing first and releasing the keyboard second.

**States.** Rest, focused, empty and filled. Focus shows only the caret, with no ring and no border. A clear button appears at the trailing edge while the field holds text. Escape clears the query first, then gives the keyboard back.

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

**Keyboard and accessibility.** Native text field semantics. The field uses the supplied `accessibilityLabel`, or the placeholder when that label is nil. `accessibilityIdentifier` sets its accessibility identifier. The clear button reads Clear search. Typing filters the list, Return submits, Tab moves on where the screen asks, Escape follows the clear then release rule. Input method composition is respected before list keys.

**Usage.**

- Use `TranscriberSearchBar` at the top of Dictations, the activity feed and the global search panel. A Settings section page drawn on its own draws it through `SettingsPageLayout.pageSearchRow`.
- The Meetings page builds its search row from `TranscriberSearchField` with its chip rows. Models reads the Settings page's one search field, a `TranscriberSearchField`, through `SettingsPageSearch` and `SettingsPageLayout`, showing only its scope chip.
- Use `TranscriberSearchField` alone inside a floating panel or sheet.
- Use `transcriberField` for a form field that is not a search.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/activity-feed-view.swift`: Activity feed screen, 1 mention.
- `app/native/sources/native-app/dictations-view.swift`: Dictations screen, 1 mention.
- `app/native/sources/native-app/global-search-panel.swift`: Global search panel file, 1 mention.
- `app/native/sources/native-app/settings-section-list.swift`: Settings section list file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Search bar gallery](../../../../../assets/screenshots/components/dark/search-bar.png)

Swift: `TranscriberSearchBar(_:text:isFocused:count:accessibilityLabel:accessibilityIdentifier:dragsWindow:height:onSubmit:onTab:leadingSymbolSize:showsPlainClearButton:accessory:)` and `TranscriberSearchField(...)` in `design-system/molecules/search-bar.swift`.

## Source

- [`search-bar.swift`](search-bar.swift)
