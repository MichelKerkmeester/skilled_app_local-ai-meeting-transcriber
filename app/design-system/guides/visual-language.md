# Visual language

The one Dark look of the app, with its type, feel and colour roles.

## In short

- Skilled Transcriber is Dark only, and its look follows one measured Style Reference.
- Read [mapping.md](../styles/mapping.md) before choosing a colour, a radius or a depth.
- Inter sets every app text and Phosphor draws every app glyph.
- Colour marks meaning only, so a plain control carries no hue.

## Style reference

- Skilled Transcriber takes its look from the measured Raycast reference in [styles/raycast](../styles/raycast/DESIGN.md).
- [mapping.md](../styles/mapping.md) maps every token to its `TranscriberTheme` role.
- It holds the text hierarchy, the accent decision, the contrast table and the ledger of every Raycast rule.
- The ledger says whether each rule is applied, adapted or not applied.
- `TranscriberModeStyleTests` reads the role map and fails when a theme value drifts from it.
- A changed theme value changes the role map in the same commit.

### Veil port

- The Veil port maps its concepts onto the same tokens in the Veil rows of [mapping.md](../styles/mapping.md).
- [veil-provenance.md](../styles/veil-provenance.md) records the licence basis and the operator decisions.
- It also records the one-line provenance notice every ported file carries.
- The motion and artwork tokens in section 9 of `TranscriberTheme` serve the ported overlay artwork only.
- Chrome keeps the colour roles and `TranscriberMotion`.

## Current visual language

- Inter is the app-wide text family, in onboarding, chat, settings and auxiliary surfaces too.
- In SwiftUI use `TranscriberTheme.font` and the semantic typography helpers.
- In AppKit use `AppFonts`.
- Phosphor icons draw as SwiftUI vectors through `TranscriberIcon` and `TranscriberStoredIcon`.
- Code keeps a system monospaced font and rendered answers draw inline code at 14 points.
- The bundled regular, medium, semibold, bold, italic and bold italic faces share one registration and cache.

### Type scale

| Role | Size and weight |
|---|---|
| Page title | 24 medium |
| Section title | 20 medium, or 20 semibold for a page section |
| Smaller title | 18 medium |
| Pane title | 15 semibold |
| Headline | 14 semibold |
| Reading | 16 regular, at most 720 points wide |
| Body and settings label | 14 regular |
| Callout | 13 regular |
| Helper and warning | 12 regular and medium |
| Settings group heading | Pane title in cards and 12 semibold in a form |
| Metadata and keyboard hint | 11 medium |

### Feel and interaction

- Keep the feel quiet and tactile: layered surfaces, restrained borders, rounded controls and a readable hierarchy.
- Pressed and selected states stay clear.
- Depth serves interaction, with no expensive decorative blur, animation or shadow.
- Keep native keyboard navigation, focus, input methods, selection and undo intact.
- Honor Reduce Motion.
- A font or palette change must not rebuild view identity or start background work.

## Colour roles

Colours, surfaces and the roles that give each hue its one meaning stand in [Colour roles](visual-language/colour-roles.md).

## Related

- [Raycast style mapping](../styles/mapping.md)
- [Veil port provenance](../styles/veil-provenance.md)
- [Design token tables](../DESIGN.md)
- [Sizes and zoom](sizes-and-zoom.md)
