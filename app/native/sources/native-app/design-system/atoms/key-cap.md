# Key cap

A drawn key that names a keyboard shortcut. Tier 1, a single component with three styles. Follows Raycast's key cap and Untitled UI's keyboard shortcut convention.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `glyph` | `String` | - | The glyph the part draws. | init |
| `name` | `String?` | `nil` | The name shown. | init |
| `width` | `CGFloat?` | `nil` | The preview cap's width in unzoomed points, scaled with `rem()` alongside the height. | init |
| `fixedWidth` | `CGFloat?` | `nil` | The inline cap's fixed box width in unzoomed points, so caps in a column stand at one width. Nil sizes the cap to its glyph, so a long key name stands in one wide cap. | init |
| `style` | `TranscriberKeyCap.Style` | `.inline` | The style step the part takes. | init |
| `isPressed` | `Bool` | `false` | Whether the key cap stands pressed. | init |
| `size` | `TranscriberKeyCap.Size` | `.inline` | The size step the part takes. | init |
| `isChosen` | `Bool` | `false` | A preview cap that stands for the chosen key while no key is held: an accent edge, no fill. | init |
<!-- component-pages:properties:end -->

**Anatomy.** Slots are the `glyph` string, an optional `name` line under the glyph and an optional preview `width`. The inline cap sets the glyph in Inter 11 medium in `textPrimary` on `surfacePrimary` with the inset top highlight, a 4 point radius and an edge of `surfaceBorder` while enabled and `listBorder` when disabled. The chip cap sets the glyph in Inter 12 in `textPrimary` on `surfacePrimary` with a `surfaceBorder` hairline, 3 by 6 point padding and a 6 point radius. The preview cap is 56 points high with an 8 point radius, a 3 point bottom lip, an Inter 18 medium glyph over an Inter 11 medium name aligned top trailing, and takes a per-key width in unzoomed points that the view scales through `rem` alongside its height.

**Variants and sizes.** Axes `style` has `inline`, `preview` and `chip`, and `size` has `inline` and `prompt`. The inline cap is the compact metadata size used in bars and menus. With `fixedWidth` in unzoomed points it takes that box width, so the caps of a shortcut stand in straight columns on the Shortcuts page. Without it the cap sizes to its glyph, so a long key name such as Right Option stands in one wide cap. The chip cap is the onboarding shortcut chip. The preview cap is the enlarged keyboard teaching cap, widths such as 76, 188, 76, 64 and 60 unzoomed points are passed per key. The prompt size is the taller raised cap with a two point lip, a `cornerSmall` radius and `callout` text, which sets a configured binding such as Right Option inside the hold-and-speak gesture sentence. `TranscriberShortcutHint` wraps the inline cap for a `TranscriberShortcut` model, reads the shortcut text once to VoiceOver and can space the glyphs for onboarding quick-reference caps.

**States.** Rest, chosen and pressed for the preview style. A chosen cap (`isChosen`) keeps its resting fill and takes a one point `accent` edge. A resting cap uses `surfacePrimary` fill, `surfaceBorder` edge and `textSecondary` glyph and name, with a lip of `surfaceBorder` while enabled and `listBorder` when disabled. A pressed cap uses `accent` fill and edge, `listAsh` lip and `onAccent` glyph and name. Inline and chip caps are static, not controls.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing5` | `5 px` | A gap or inset of 5 points on the shared spacing scale. |
| `cornerTiny` | `4 px` | A tiny corner for a small mark. |
| `onAccent` | `#454647` | Text and glyphs drawn on an `accent` fill: Iron, or white when white contrasts more. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `accent` | `#E6E6E6` | Fills for primary actions and selection. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** No widget pattern, static content. `TranscriberKeyCap` lets its glyph be read as text, while `TranscriberShortcutHint` hides the glyph children and reads the full shortcut label once. The cap never handles the key it names, the panel or monitor does.

**Usage.**

- Use `TranscriberShortcutHint` when the shortcut is a `TranscriberShortcut`.
- Use `TranscriberKeyCap` with `style: .chip` for a chip cap such as a held dictation shortcut.
- Use `TranscriberKeyCap` with `fixedWidth: 24` for one single-glyph cap in a shortcut column, and no fixed width for a long key name.
- Use `TranscriberKeyCap` with `style: .preview` for the onboarding keyboard preview and pass `isPressed` from the live key state.
- Use `TranscriberKeyCap` with `size: .prompt` for the raised binding cap inside a hold-and-speak sentence.
- Use a text hint without a cap for an inline sentence, not a fake cap.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/molecules/creation-actions.swift`: Creation actions (design-system/molecules/creation-actions.md), 1 mention.
- `app/native/sources/native-app/design-system/molecules/list-row.swift`: Selection plate, List row (design-system/molecules/selection-plate.md, design-system/molecules/list-row.md), 2 mentions.
- `app/native/sources/native-app/design-system/organisms/meeting-now-overlay.swift`: Meeting now overlay (design-system/organisms/meeting-now-overlay.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/side-panel.swift`: Side panel (design-system/organisms/side-panel.md), 1 mention.
- `app/native/sources/native-app/dictations-view.swift`: Dictations screen, 1 mention.
- `app/native/sources/native-app/meeting-chat-view.swift`: Meeting chat screen, 2 mentions.
- `app/native/sources/native-app/meeting-recording-player-view.swift`: Meeting recording player screen, 1 mention.
- `app/native/sources/native-app/meetings-today-overview.swift`: Meetings today overview file, 1 mention.
- `app/native/sources/native-app/onboarding-view.swift`: Onboarding screen, 5 mentions.
- `app/native/sources/native-app/recording-confirmation.swift`: Recording confirmation file, 1 mention.
- `app/native/sources/native-app/settings-page.swift`: Settings screen, 3 mentions.
- `app/native/sources/native-app/shortcuts-view.swift`: Shortcuts screen, 3 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Key cap gallery](../../../../../assets/screenshots/components/dark/key-cap.png)

Swift: `TranscriberKeyCap(glyph:name:width:fixedWidth:style:isPressed:size:isChosen:)` and `TranscriberShortcutHint(shortcut:style:spaced:)` in `design-system/atoms/key-cap.swift`.

## Source

- [`key-cap.swift`](key-cap.swift)
