# Controls

How the app's shared controls draw their face and answer pointer and keyboard input.

## In short

- Draw a button's face with `TranscriberButtonStyle` and keep its geometry in the label.
- Show custom focus rings only after keyboard navigation.
- Draw a disabled control once, flat, with no extra opacity.
- Keep a hit target of at least 24 points.
- Use the shared parts for every menu, picker and field.

## Control feedback

- Custom buttons use `TranscriberButtonStyle` with `.transcriber(kind)`.

### Button kinds

| Kind | Face | Label ink |
|---|---|---|
| `primary` | `surfaceSelected` fill with a `borderStrong` edge | `textPrimary` |
| `recording` | `recordingFill` fill | `onRecordingFill` |
| `secondary` | `surfacePrimary` fill with a `surfaceBorder` edge | `textPrimary` |
| `raised` | `backgroundRaised` fill with a `surfaceBorder` edge | `textPrimary` |
| `tinted` | `accent` tint | `accentText` |
| `destructive` | No fill at rest, with a red tint on hover and press | `destructiveText` |
| `destructiveTinted` | A red tint at rest | `destructiveText` |
| `quiet` | No resting chrome, with a neutral fill on hover and press | The label's own ink |

- `.raised` is the field-like launcher surface and the solid fallback for glass controls.
- A `Button` with a destructive role takes the destructive treatment unless it already names a destructive kind.
- The style owns fill, border, foreground and a full-shape hit area.
- The caller keeps the label's padding, height, width and typography.
- Hover and keyboard focus raise one flat color step and press a second.

### Focus and selection

- Quiet controls show hover and press as neutral fills, never outlines.
- A custom button draws its ring only after keyboard navigation, never on a mouse click.
- `TranscriberFocusModality` tracks the last pointer press and keyboard navigation key, so a click clears every ring.
- Tab, an arrow, Home, End, Space or Return shows rings again.
- A fresh launch starts in pointer modality.
- Typing in a text field or editor leaves the modality there. Tab still moves focus out of a field or a multi-line editor.
- Selection never changes a label's font weight. It changes the ink or fill, and a selected row or chip adds an outline.

### Ink and state

- Raw `accent` is a fill only. Accent-hued glyphs use `accentText`, and state text uses `successText`, `warningText` or `destructiveText`.
- `UIPolishConventionTests` scans main window views for these rules.

### Disabled controls

- Disabled controls render once, flat, as `surfacePrimary` with a `textTertiary` label.
- Do not add opacity on top.
- A quiet disabled control draws no plate and only its `textTertiary` label.
- A disabled shape without a gray of its own takes `disabledGraphic`, 0.45, once.

### System styles

- No main window button uses a system style such as `.borderedProminent` or `.bordered`.
- AppKit draws a white label on the accent whatever its lightness, which fails contrast on most accent choices.
- Sheets and dialogs take `.transcriber(.primary)` for their one main action and `.transcriber(.secondary)` for the others.
- A delete question is the app's own dialog, `.transcriberDeleteDialog`, 420 points wide. It says what goes and what stays, Return or Escape cancels and Command-Delete deletes.

### Depth

Resting depth is restrained and physical, built from solid 1pt shape edges (`TranscriberControlDepth`), never gradients, blur, shadow filters or offscreen compositing.

| Depth | Kinds | Treatment |
|---|---|---|
| Lifted | `.recording` | A black lower lip (26%, 40% with Increase Contrast) and a 1pt inset rim (10%, 20% with Increase Contrast) in the hover shade. |
| Edge | `.primary`, `.secondary`, `.raised` | A 1pt white highlight along the top edge (10%, 16% with Increase Contrast). No lip. |
| Rim | `.tinted` | A quieter accent rim (14%, 26% with Increase Contrast). No lip. |
| Flat | `.quiet`, `.destructive`, `.destructiveTinted`, `compresses: false`, pressed and disabled | Existing fills and borders. A quiet control reserves its ring for keyboard focus. |

- The lip is the face's lower 1pt edge, exposed by drawing a second copy of the opaque face 1pt shorter.
- The face under the label keeps its exact color, so label and fill contrast stays the same.
- Edges sit at the shape border inside the label's own padding, never behind text, and do not hit-test.
- The layer structure is fixed per button.
- Only edge opacities change with state, color scheme and Increase Contrast, with no per-render contrast math.

### Press motion

- Mouse-down removes the lip and rim and shows the pressed color on the same frame.
- Release restores them with the same 0.12s color fade.
- `TranscriberMotion` lives in [motion.swift](../../native/sources/native-app/design-system/tokens/motion.swift).
- The drawn control compresses to `TranscriberMotion.pressedScale`, 0.98, in 0.06s and releases in 0.14s.
- The compression is `TranscriberPressCompression`, applied before `contentShape`, so layout and the full unscaled hit region do not move.
- The action never waits for the animation.
- Reduce Motion removes the scale and the fades but keeps the instant color and depth change.
- There are no blur shadows, springs or offsets.

### Reduced motion and rows

- Full-width list rows with `compresses: false` and sidebar navigation stay flat and acknowledge a press with an immediate fill.
- The 0.12s color fade, navigation and row-hover animations go through `TranscriberMotion`.
- Repeating motion such as a sync spinner, an onboarding preparation bar or a title marquee becomes static under Reduce Motion.
- Native focus rings, keyboard shortcuts and button semantics are unchanged.

### Hit targets

- A control's hit region reaches at least 24 points high through `TranscriberHitFloor`.
- A compact 22 point icon button takes clicks one point above and below.
- `TranscriberTextButton` is the shared text-only action, with a 28 point minimum height.
- Use 32 points where a row or footer allows, such as the chat footer, Insights refresh and meeting header controls.
- Put the padding inside the Button label, so the label's actual bounds are the drawn control and its hit region.

### Neighbouring targets

- Align a padded text action by those actual bounds, through the column spacing or alignment.
- Never pull a text action outward with negative outer padding, which makes targets overlap their neighbours.
- Adjacent targets' actual bounds must not overlap.
- A row's primary target and its trailing actions are separate buttons. Margins inside a row belong to one of them rather than being dead.

### Shared widgets

- Every menu, pop-up button, pull-down, chip, context menu, picker list, status panel and date field is a custom design system component.
- The Menu panel family holds `TranscriberActionPanel`, its floating host `TranscriberMenuPanelHost`, `TranscriberMenuPanelWindow` and the custom panel surface.
- `TranscriberPopUpButton`, `TranscriberMenuButton`, `TranscriberMenuTrigger` and `TranscriberDateField` draw the other dropdowns and pickers.
- Some dropdowns stay native: the macOS menu bar menus, the system text editing menu, the save and open panels and `NSAlert`. The share and contact pickers also stay native.
- `NativeDropdownGuardTests` scans the app target and fails a new native dropdown outside that allowlist.
- Native switches keep system rendering.

### Row actions

- Rows that host drag and drop or context menus remain gestures and show hover and selected fills.
- They show no mouse-down fill, because that would need a zero-distance gesture that competes with drag sources and scrolling.
- Rows with neither, such as a Search row, are buttons.
- A primary button that shares a row with other actions reports its press so the row draws one shared fill.
- Hover-revealed row actions also appear while one of them has keyboard focus, and carry labels.
- Rows that host drag, context menus or nested buttons use `transcriberRowActivation` for the button and selected traits.
- That modifier gives Space and Return activation under full keyboard navigation.

### Composer slots

- Send and Stop share one 32pt slot in the chat composer.
- Sign-in progress occupies the button's frame.

### Async actions

- Asynchronous actions show their state at click time and refuse repeats.
- Copy actions show a short visible confirmation.
- Renames, deletes, model updates, imports, exports and the Insights refresh show local progress and disable the conflicting controls.
- Refreshing the same range keeps the previous content visible.
- Failures stay next to the control that caused them.
- Use adaptive foreground attributes for native text inputs, including preset insertion and restored drafts.
- A replacement into an empty `NSTextStorage` must carry font and foreground color explicitly.
- Keep undo and redo behavior.

### Page column

- Pages sit in one column through `transcriberPage()`. It adds the page inset and the page top and caps the column at `pageMaxWidth`, 960 points, centered.
- Wide list, table, chart and activity pages use `transcriberPageColumn()`, capped at `pageWideMaxWidth`, 1240 points.
- Chat keeps its 752 point message column.
- A meeting's header, notes and transcript share the `pageMaxWidth` column, so their left edges line up.
- The notes and transcript keep the 720 point reading measure from that left edge rather than centering in the column.
- Day headings in activity lists are leading.

### Main window text

- Main window text is 11 points or larger.
- Text takes its tone from the theme ramp, `textPrimary`, `textSecondary` or `textTertiary`, never the system `.secondary`.
- Glyphs may be smaller than 11 points.
- `UIPolishConventionTests` checks these text rules.

### Fields

- Text fields use `transcriberField` over an untitled plain native field.
- A boxed field has a `backgroundRaised` fill, `cornerMedium`, a 28 point height and a `borderStrong` edge.
- While focused it draws a 2 point `accentText` ring, and an invalid field draws a `destructiveText` edge.
- The style draws the placeholder in `textPlaceholder` and the resting value in `textPrimary` at the field's one font.
- It shows the native text only while the field edits.

### Native field text

- A plain native field draws its title in the value's color, so an empty field reads as filled.
- AppKit draws a resting field's text in a heavier face of the bundled font.
- `textPlaceholder` reads 5.46:1 on the field fill, against 18.17 for the value. It meets 4.5:1 because a placeholder is often the only label a field shows.
- `borderStrong` is the border role for field and checkbox edges and reaches 3:1 on page and card surfaces.
- `surfaceBorder` stays for dividers and cards.

### Status, chips and cards

- `TranscriberBadge` is the one badge, 20 points high with 8 point sides and no edge. It draws its label in 11 point medium text in the tone's text role, in a 6 point `cornerSmall` tag.
- A badge with a status tone sits on a tint of its hue. A neutral badge sits on white at 11 percent.
- A warning or failure notice in a panel stands without a box. An information or neutral notice keeps its box.

### Chips and cards

- A filter chip is `TranscriberChoiceChip`: a capsule 22 points high with a `surfaceBorder` edge.
- A chosen chip fills `surfaceSelected`, shows `textPrimary` and takes a `borderStrong` edge.
- An unchosen chip shows `textSecondary` and takes `backgroundHover` under the pointer.
- A card is a `TranscriberCard` with a `backgroundRaised` fill and a `surfaceBorder` hairline.
- The raised card uses `cornerLarge` and the inset card uses `cornerMedium`.
- Cards default to 16 points of padding.

### Spacing and opacities

- Spacing sits on the scale 2, 4, 6, 8, 12, 16, 20, 24 and 32 points, `spacing2` to `spacing32`.
- Opacities come from one set: `opacityFaint` 0.05, `opacitySubtle` 0.10, `opacityLight` 0.20, `opacityMedium` 0.40, `opacityStrong` 0.60 and `opacityHeavy` 0.80.
- The accent and destructive tints keep their own roles.
- A data scale such as the Insights heatmap keeps its own ramp.

## More control guides

| Topic | Guide |
|---|---|
| Menus | [Menus](controls/menus.md) |
| Editable tables | [Editable tables](controls/editable-tables.md) |
| Guided forms | [Guided forms](controls/guided-forms.md) |
| Pickers, steps and side panels | [Pickers, steps and side panels](controls/pickers.md) |

## Related

- [Visual language](visual-language.md)
- [Sizes and zoom](sizes-and-zoom.md)
- [Badge](../components/atoms/badge/README.md)
- [Button](../components/atoms/button/README.md)
