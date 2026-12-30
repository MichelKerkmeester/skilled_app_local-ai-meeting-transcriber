# Callout

An informational or suggestion callout inside a guided form, with optional actions.

![Callout gallery](callout.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberCallout` |
| Code | [`form-parts.swift`](../../../../native/sources/native-app/design-system/molecules/form-parts.swift) |
| Based on | [Untitled UI's public alerts page](https://www.untitledui.com/react/components/alerts) (public page, not in the open library) |
| Made for this app | A quiet in-page note that is never announced as an alarm. Words carry the meaning. |

## When to use it

### Use it for

- Guidance inside a form or editor.
- An explanation or a next step beside the field it belongs to.

### Use something else

- A page-level status, warning or progress notice: [Notice](../notice/README.md).
- One sentence tied to a field: the help line of [Form section header](../form-section-header/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Glyph | A 14 point glyph at `glyphSmall` in `textTertiary`, in a 16 point frame | No |
| Message | Text at `caption` in `textRow`, with an optional semibold lead in `textPrimary` | No |
| Actions | Any trailing view under the message | Yes |

- The glyph and the stack sit `spacing8` apart. The message and actions stack with `spacing8`.
- Padding is 12 points at the sides and 8 points above and below.
- It draws `backgroundRaised` with a 1 point `surfaceBorder` hairline at `cornerMedium`, 8 points.
- `TranscriberCallout.lead(_:_:)` builds a message with a semibold lead in `textPrimary` and the rest in the body ink.

## Variants

### Tone

| Value | Looks like | Use it for |
|---|---|---|
| `info` | The info glyph | An explanation |
| `suggestion` | The lightbulb glyph | A suggested next step |

- The tone picks only the glyph, so a callout never carries a state hue.

## States

- Rest only. A button inside the actions draws its own states.

## Keyboard and VoiceOver

### Keyboard

- None. The callout is not a control and buttons inside its actions keep their own keyboard behavior.

### VoiceOver

- No widget pattern. The message reads as static text in place and is never posted as an announcement.
- Actions read as buttons.
- The leading glyph is hidden. Meaning comes from the words, never the tint.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `message` | `Text` | - | The message words shown. |
| `tone` | `TranscriberCallout.Tone` | `.info` | The tone the part takes. |
| `actions` | `() -> Actions` | - | The actions the part offers. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 29 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `headline` | `fontSize 13 px, fontWeight 600` | The headline type role at 13 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `compactControlHeight` | `22 px` | The height of a compact control. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `stateOverlayPressed` | `0.11` | A neutral overlay over a filled face while pressed. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `cornerTag` | `6 px` | The corner of a tag and a filter chip. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `TranscriberFormPartsMetrics.tagContentSpacing` | `TranscriberTheme.spacing3` | The spacing inside a tag between its glyph and label. |
| `TranscriberFormPartsMetrics.insertTagFontSize` | `TranscriberStep.text11` | The font size of an insert tag label. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting templates screen: `meeting-templates-view.swift`

### Other files

- Chat settings inspector file: `chat-settings-inspector.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberCallout` shares `form-parts.swift` with the form section header, tag group, popover title and text area chrome.
- `TranscriberCallout.lead(_:_:)` exists when `Actions` is `EmptyView`.
