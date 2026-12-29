# Drop area

The place where files are dropped, with a button that does the same without dragging.

![Drop area gallery](drop-area.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberDropArea` |
| Code | [`drop-area.swift`](../../../../native/sources/native-app/design-system/molecules/drop-area.swift) |
| Based on | [Untitled UI file uploaders](https://www.untitledui.com/react/components/file-uploaders) |
| Made for this app | A dashed place with its own button that takes files from Finder, so nothing needs a drag. |

## When to use it

### Use it for

- A sheet that takes files, where dragging and choosing both work.

### Use something else

- One file path in a setting: a path field with a Choose button.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Prompt | What to drop, and the release while a file is held over the area | No |
| Button | Opens the file chooser. A click anywhere on the empty area opens it too | Yes |
| Hint | Where the files come from | No |
| Error | Why a file cannot be taken | Yes |
| Files | Chosen files, each with its size and a cross | Yes |

## States

| State | What changes |
|---|---|
| Rest | A dashed edge |
| Held over | A solid edge, a raised fill and the release words |
| Wrong file | A dashed edge in the error role and the reason under the hint |
| Filled | The prompt and hint give way to one row for each file, and a click on the area does nothing |
| Disabled | Fades and takes no drop |

`TranscriberPageDropOutline` in the same file is the white outline over a whole page while files are held over it. It names the place they go to and takes no click.

## Keyboard and VoiceOver

### Keyboard

- Tab reaches the button. Nothing needs a drag.

### VoiceOver

- The area is named by its prompt and holds its button.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `model` | `TranscriberDropAreaModel` | - | The model that holds the part's state and rules. |
| `files` | `[TranscriberDropAreaFile]` | `[]` | - |
| `onRemove` | `(Int) -> Void` | `{ _ in }` | Called when the reader removes the item. |
| `onChoose` | `() -> Void` | - | - |
| `onDrop` | `([URL]) -> Void` | - | - |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 19 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `focusRingWidth` | `2 px` | The width of the shared keyboard focus ring. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `headline` | `fontSize 13 px, fontWeight 600` | The headline type role at 13 points with semibold weight. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Components screen: `design-system/components-screen.swift`
- Import meetings screen: `import-meetings-view.swift`
<!-- component-pages:where-used:end -->
