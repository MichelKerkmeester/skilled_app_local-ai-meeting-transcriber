# Drop outline

The faint fill and accent outline of the one row that takes a drop. Tier 1, a single component.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `mark` | `TranscriberDragMark` | - | The drag mark that says whether the row takes the drop. | stored property |
| `radius` | `CGFloat` | `TranscriberTheme.cornerSelection` | The corner radius in points. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** One slot, `outline`: a fill of `accentSubtle` with an edge of the focus ring width in `accentText`, in the corner of the row under it. The words of the target stand in the row itself.

**Variants and sizes.** It takes the size and corner of its row. There is no variant axis.

**States.** It draws only while the row's mark says the row takes the drop. A row that refuses draws nothing here and says why in words. A new folder order draws the list row's drop line instead.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `calloutSemibold` | `fontSize 13 px, fontWeight 600` | The calloutSemibold type role at 13 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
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
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** None, it is decoration. The app speaks the target, such as "Move to Personal".

**Usage.**

- Read the mark of the row's own target, so a drag redraws that row alone.
- Never light two rows. The drag holds one target.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 1 mention.
- `app/native/sources/native-app/design-system/organisms/folder-tree-row.swift`: Folder tree row (design-system/organisms/folder-tree-row.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/sidebar-view.swift`: Sidebar (design-system/organisms/sidebar.md), 1 mention.
- `app/native/sources/native-app/meetings-view.swift`: Meetings screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Drop outline gallery](../../../../../assets/screenshots/components/dark/drop-outline.png)

Swift: `TranscriberDropOutline(mark:radius:)` with `TranscriberDragMark` in `drag-feedback.swift`.

## Source

- [`drag-feedback.swift`](drag-feedback.swift)
