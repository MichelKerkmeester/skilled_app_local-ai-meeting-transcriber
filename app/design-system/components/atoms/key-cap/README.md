# Key cap

A drawn key that names a keyboard shortcut in three styles.

![Key cap gallery](key-cap.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `TranscriberKeyCap` |
| Code | [`key-cap.swift`](../../../../native/sources/native-app/design-system/atoms/key-cap.swift) |
| Based on | [Untitled UI dropdowns](https://www.untitledui.com/react/components/dropdowns), with Raycast key cap |
| Made for this app | Gray caps with the Mac key symbols, also a pressed and a chosen form for recording a shortcut. |

## When to use it

### Use it for

- A shortcut to show inside a button label or a help line.
- A single raw key label, with `TranscriberKeyCap`.
- A chip cap such as a held dictation shortcut, with `style: .chip`.
- The onboarding keyboard preview, with `style: .preview` and `isPressed` from the live key state.
- The raised binding cap inside a hold-and-speak sentence, with `size: .prompt`.
- One single-glyph cap in a shortcut column, with `fixedWidth: 24`.

### Use something else

- A shortcut that is a `TranscriberShortcut`: [Shortcut hint](../shortcut-hint/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Glyph | The key label or symbol text | No |
| Name | A name line under the glyph on a preview cap | Yes |
| Width | A preview cap width in unzoomed points | Yes |

### Inline cap

- The minimum box is 18 by 17 points.

### Chip cap

- The glyph is 12 point type. The minimum height is 24 points.

### Preview cap

- It sets an 18 point medium glyph over an 11 point medium name, aligned top trailing.
- The pads are 5 points on top and 8 points at the sides, with a 76 point default width.

## Variants

### Style

| Value | Looks like | Use it for |
|---|---|---|
| `inline` | The compact Raycast cap with `surfacePrimary` fill, `cornerTiny`, inset highlight and `surfaceBorder` edge | Bars, menus and shortcut hints, the default |
| `preview` | A 56 point teaching cap with an 8 point radius, a 3 point bottom lip, a glyph over an optional name | The onboarding keyboard preview |
| `chip` | A `surfacePrimary` chip with `cornerSmall`, 6 by 3 padding and a hairline edge | An onboarding shortcut chip or held dictation shortcut |

## Sizes

| Size | Height | Type | Look |
|---|---|---|---|
| `inline` | The style height | The style type | The style's own cap |
| `prompt` | 28 points | `callout`, 13 points regular | A raised cap with a 2 point lip, `cornerSmall`, `surfaceBorder` hairline edge and `textSecondary` ink |

- The prompt size ignores the style.

## States

| State | What changes |
|---|---|
| Rest | A preview cap uses `surfacePrimary` fill, `surfaceBorder` edge and lip, and `textSecondary` glyph and name |
| Chosen | A preview cap keeps its resting fill and takes a 1 point `accent` edge |
| Pressed | A preview cap uses `accent` fill and edge, a `textLabel` lip and `onAccent` ink |
| Disabled | Inline, chip and prompt caps use `textTertiary` ink and a `listBorder` edge. Preview keeps its ink and swaps edge and lip to `listBorder` |

- Inline and chip caps are static, not controls, and `isPressed` applies to the preview style.

## Keyboard and VoiceOver

### Keyboard

- The cap never handles the key it names. The panel or monitor does.

### VoiceOver

- No widget pattern. The cap is static content.
- `TranscriberKeyCap` lets its glyph be read as text.
- `TranscriberShortcutHint` hides the glyph children and reads the full shortcut label once.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `glyph` | `String` | - | The glyph the part draws. |
| `name` | `String?` | `nil` | The name shown. |
| `width` | `CGFloat?` | `nil` | The preview cap's width in unzoomed points, scaled with `rem()` alongside the height. |
| `fixedWidth` | `CGFloat?` | `nil` | The inline cap's fixed box width in unzoomed points, so caps in a column stand at one width. Nil sizes the cap to its glyph, so a long key name stands in one wide cap. |
| `style` | `TranscriberKeyCap.Style` | `.inline` | The style step the part takes. |
| `isPressed` | `Bool` | `false` | Whether the key cap stands pressed. |
| `size` | `TranscriberKeyCap.Size` | `.inline` | The size step the part takes. |
| `isChosen` | `Bool` | `false` | A preview cap that stands for the chosen key while no key is held: an accent edge, no fill. |
| `ink` | `Color?` | `nil` | The hue of an inline cap on a tinted button. Nil draws the gray hint. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 18 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `cornerKeyCap` | `4 px` | The corner of a key cap. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |
| `spacing5` | `5 px` | A gap or inset of 5 points on the shared spacing scale. |
| `statusBorder` | `0.3` | The edge strength of every status surface. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `onAccent` | `#454647` | Text and glyphs drawn on an `accent` mark: Iron, or white when white contrasts more. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `accent` | `#E6E6E6` | Fills for selection marks, check boxes, progress and played bars. Never the resting face of a button. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Dictations screen: `dictations-view.swift`
- Meeting chat screen: `meeting-chat-view.swift`
- Meeting recording player screen: `meeting-recording-player-view.swift`
- Onboarding screen: `onboarding-view.swift`
- Settings screen: `settings-page.swift`
- Shortcuts screen: `shortcuts-view.swift`

### Parts

- [Creation actions](../../molecules/creation-actions/README.md)
- [Meeting now overlay](../../organisms/meeting-now-overlay/README.md)
- [Selection plate](../../molecules/selection-plate/README.md), [List row](../../molecules/list-row/README.md)
- [Side panel](../../organisms/side-panel/README.md)

### Other files

- Calendar screen event form file: `calendar-screen-event-form.swift`
- Calendar screen question card file: `calendar-screen-question-card.swift`
- Meetings today overview file: `meetings-today-overview.swift`
- Recording confirmation file: `recording-confirmation.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberShortcutHint` wraps the inline cap and can space glyphs for onboarding quick-reference caps.
- The onboarding preview passes per-key widths such as 76, 188, 76, 64 and 60 unzoomed points.
- Never fake a cap for an inline sentence hint. Use plain text.
