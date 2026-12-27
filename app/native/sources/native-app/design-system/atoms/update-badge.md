# Update badge

The one update badge of the app: a compact text tag that sits beside the sidebar Settings row. Tier 1, a single component. Follows the sidebar footer's proposed badge, which drops the glyph so the Settings label keeps one line and pressing the badge opens the destination its update lives in.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `state` | `TranscriberUpdateBadge.State` | - | The state the part draws. | init |
| `destination` | `TranscriberUpdateBadge.Destination` | `.about` | Where the update badge takes the reader. | init |
| `action` | `(() -> Void)?` | `nil` | Called when the action runs. | init |
| `label` | `String` | - | The label the caller supplies. | init |
| `symbol` | `String` | `"arrow.down"` | The glyph the part draws. | init |
| `size` | `TranscriberUpdateBadge.Size` | `.label` | The size step the part takes. | init |
| `accessibilityLabel` | `String` | - | The spoken name for the part. | init |
| `accessibilityValue` | `String` | `""` | The value VoiceOver reads for the badge. | init |
<!-- component-pages:properties:end -->

**Anatomy.** One `label` slot, a single word in `TranscriberTheme.onAccent` at 11 point medium inside a 6 point rounded tag (`cornerSmall`) filled with `TranscriberTheme.accent`, padded 8 points horizontally and 4 points vertically. The tag carries no glyph.

**Variants and sizes.** Three axes: `size` with `label` and `indicator`, `state` with `available` reading `Update` and `ready` reading `Ready`, and `destination` with `about` for an app update and `models` for a cleanup model update. The indicator size trims the horizontal padding from `spacing8` to `spacing6` so the row can give the badge less room before its label truncates. The modern `init(state:destination:action:)` takes no size argument. Its size is `legacySize ?? environmentSize`, so current callers set `.environment(\.transcriberUpdateBadgeSize, .label)` or `.environment(\.transcriberUpdateBadgeSize, .indicator)` as the Settings row does. Only the compatibility `init(label:symbol:size:accessibilityLabel:accessibilityValue:)` takes a size argument. The badge stays fixed to its content so it never wraps or truncates. `TranscriberUpdateBadge.Status` derives the state, destination, label, accessible name, help and Settings route once from the sparkle update status and the cleanup model update count, so the sidebar badge, its tooltip, the collapsed dot and the Settings page all read one decision.

**States.** Rest, hover, pressed and focused through the shared quiet button style when an action is set. A badge without an action draws the same 6 point rounded tag as static content. It never shows a disabled state, because an update badge exists only while the update does.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `onAccent` | `#454647` | Text and glyphs drawn on an `accent` fill: Iron, or white when white contrasts more. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `accent` | `#E6E6E6` | Fills for primary actions and selection. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** With an action, the badge is a button named `View available update` or `View ready update` for the About destination and `View available model update` or `View ready model update` for the Models destination, and Return or Space opens that destination. Its help line names the same destination. Without an action, the tag is a single labelled element.

**Usage.**

- Use `TranscriberUpdateBadge` beside the sidebar Settings label.
- Set `destination` to `about` for an app update and `models` for a cleanup model update, and route its action to the same page.
- Never add a glyph to the compact badge and never draw a second update badge in a screen.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/organisms/sidebar-view.swift`: Sidebar (design-system/organisms/sidebar.md), 4 mentions.
- `app/native/sources/native-app/settings-page.swift`: Settings screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Update badge gallery](../../../../../assets/screenshots/components/dark/update-badge.png)

Swift: `TranscriberUpdateBadge(state:destination:action:)` in `design-system/atoms/update-badge.swift`.

## Source

- [`update-badge.swift`](update-badge.swift)
