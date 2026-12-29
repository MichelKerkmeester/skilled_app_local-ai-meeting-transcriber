# Drop outline

The faint fill and accent outline of the one row that takes a drop.

![Drop outline gallery](drop-outline.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberDropOutline` |
| Code | [`drag-feedback.swift`](../../../../native/sources/native-app/design-system/molecules/drag-feedback.swift) |
| Based on | No Untitled UI part |
| Made for this app | Names the place a drop goes to, and draws nothing where it is refused. |

## When to use it

### Use it for

- The row that takes a drop, with its own target mark so a drag redraws that row alone.

### Use something else

- A new folder order: the drop line of a [List row](../list-row/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Outline | An `accentSubtle` fill with a `focusRingWidth` edge in `accentText` | No |

- The outline takes the corner and size of the row under it.
- The words of the target stand in the row itself.
- The outline is decoration and takes no hit testing.

## States

| State | What changes |
|---|---|
| Takes drop | The outline draws the fill and accent edge |
| Refuses drop | The outline draws nothing and the row says why in words |

## Behaviour

### One target

- The drag holds one target. Never light two rows.

## Keyboard and VoiceOver

### Keyboard

- None. It takes no input.

### VoiceOver

- The app speaks the target, such as `Move to Personal`.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `mark` | `TranscriberDragMark` | - | The drag mark that says whether the row takes the drop. |
| `radius` | `CGFloat` | `TranscriberTheme.cornerSelection` | The corner radius in points. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 18 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `calloutSemibold` | `fontSize 13 px, fontWeight 600` | The calloutSemibold type role at 13 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `cornerSelection` | `8 px` | The corner of a selection plate in a list row. |
| `accentSubtle` | `#E6E6E6 at 0.15` | An accent tint at rest behind controls and selection. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `focusRingWidth` | `2 px` | The width of the shared keyboard focus ring. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Components screen: `design-system/components-screen.swift`
- Folders screen: `folders-page.swift`

### Parts

- [Folder tree row](../../organisms/folder-tree-row/README.md)
- [Sidebar](../../organisms/sidebar/README.md)
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberDropOutline` reads `TranscriberDragMark.light` and draws only for the `takes` light.
- `TranscriberDragMark` and the drop light types live in `drag-feedback.swift` beside [Drag plate](../drag-plate/README.md).
