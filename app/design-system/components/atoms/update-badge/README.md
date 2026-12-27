<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/atoms/update-badge.md -->
# Update badge

The one update badge of the app, beside the Settings row.

![Update badge gallery](update-badge.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `TranscriberUpdateBadge` |
| Code | [`update-badge.swift`](update-badge.swift) |
| Follows | The sidebar footer badge, with no glyph so the Settings label keeps one line |

## When to use it

### Use it for

- Beside the sidebar Settings label, with its action routed to the update's page.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Label | A single word in `metadata` on `onAccent` | No |

- The tag never gains a glyph.

## Variants

### State

| Value | Label | Use it for |
|---|---|---|
| `available` | `Update` | An app update to download, or a cleanup model update that waits |
| `ready` | `Ready` | An update that has downloaded and is ready to install |

### Destination

| Value | Use it for |
|---|---|
| `about` | An app update, opening About |
| `models` | A cleanup model update, opening Models |

## Sizes

| Size | Horizontal padding | Vertical padding | Use it for |
|---|---|---|---|
| `label` | 8 points | 4 points | The default size |
| `indicator` | 6 points | 4 points | Less room before the row label truncates |

## States

| State | What changes |
|---|---|
| Rest | The accent tag with its `onAccent` label |
| Hover | The quiet style adds its neutral fill when an action is set |
| Pressed | The quiet style deepens the fill to `stateOverlayPressed` |
| Focused | The shared ring draws after keyboard navigation when an action is set |

- Without an action it is static content with the same tag.
- It never shows a disabled state, because an update badge exists only while the update does.

## Behaviour

### Room and size

- The badge stays fixed to its content, so it never wraps or truncates.
- Never draw a second update badge in a screen.

### Status decision

- `Status` derives state, destination, label, accessible name, help and Settings route once. It reads the sparkle update status and the cleanup model update count.
- An app update wins over a cleanup model update. No update returns nil.
- The sidebar badge, its tooltip, the collapsed dot and the Settings page all read one decision.

## Keyboard and VoiceOver

### Keyboard

- With an action, Return or Space opens the destination.

### VoiceOver

- With an action, it is a button named `View available update`, `View ready update`, `View available model update` or `View ready model update`.
- Its help line names the same destination.
- Without an action, the tag is a single labelled element.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `state` | `TranscriberUpdateBadge.State` | - | The state the part draws. |
| `destination` | `TranscriberUpdateBadge.Destination` | `.about` | Where the update badge takes the reader. |
| `action` | `(() -> Void)?` | `nil` | Called when the action runs. |
| `label` | `String` | - | The label the caller supplies. |
| `symbol` | `String` | `"arrow.down"` | Taken for older callers and never drawn. |
| `size` | `TranscriberUpdateBadge.Size` | `.label` | The size step the part takes. |
| `accessibilityLabel` | `String` | - | The spoken name for the part. |
| `accessibilityValue` | `String` | `""` | The value VoiceOver reads for the badge. |
<!-- component-pages:properties:end -->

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

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Settings screen: `settings-page.swift`

### Parts

- [Sidebar](../../organisms/sidebar/README.md)
<!-- component-pages:where-used:end -->

## Notes for engineers

- `init(state:destination:action:)` takes no size. Its size is `legacySize ?? environmentSize`.
- Callers set `.environment(\.transcriberUpdateBadgeSize, .label)` or `.indicator`, as the Settings row does.
- Only the compatibility `init(label:symbol:size:accessibilityLabel:accessibilityValue:)` takes a size argument.
- The compatibility initializer ignores its `symbol` parameter.
