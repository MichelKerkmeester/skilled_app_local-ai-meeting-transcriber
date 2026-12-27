# Tokens

Where a token value lives, from the Swift palette to the design tools.

## In short

- The theme has three tiers: primitives, semantic roles and component values.
- A screen reads semantic roles only.
- A raw hex value lives once, in `TranscriberPalette`.
- Swift stays the source and `TranscriberTokenCatalog` is the one list.
- A token change and its publications land in one commit.

## Three tiers

| Tier | Holds | Swift |
|---|---|---|
| Primitive | Raw values such as the surface ladder and hues | `TranscriberPalette` in [palette.swift](../../native/sources/native-app/design-system/tokens/palette.swift) |
| Semantic | What each value means: colours, type, spacing, radii and sizes | `TranscriberTheme` in [theme.swift](../../native/sources/native-app/design-system/tokens/theme.swift) |
| Component | One component's local decisions | a `Tokens` or `Metrics` enum in its own file |

- Raw hex lives once in `TranscriberPalette`.
- [mapping.md](../styles/mapping.md) section 8 records the tier arrangement and the two rules that keep the tiers apart.
- It also names the pane-title, control-height, hairline and icon roles the audit found missing.

## Design token export

- [tokens.json](../tokens/tokens.json) publishes the same tokens in the W3C design tokens format.
- It is laid out as four Figma variable collections: Primitives, Roles, Metrics and Motion.
- Motion holds the `chrome` and `chart` groups.

### Values

- Roles alias their primitive. A translucent or derived role carries its resolved value.
- Lengths export as dimension values in px at actual size, because Figma has no zoom.
- Times export as durations in s.
- Opacities, shares and scales stay plain numbers.

### Descriptions

- Every token carries its meaning as `$description` from the catalog.
- A token with a replacement carries `$deprecated` naming it.
- The Metrics collection also carries the `motion`, `easing` and `artwork` groups the ported overlay artwork reads.

## Source and tests

- Swift stays the source.
- `TranscriberTokenCatalog` in [token-catalog.swift](../../native/sources/native-app/design-system/tokens/token-catalog.swift) is the one list.
- `DesignTokenExportTests` builds the export, the token tables in [DESIGN.md](../DESIGN.md) section 2a and the swatches in [design-system.html](../design-system.html) from that catalog.
- It fails when a committed file differs and prints the command that regenerates all three.
- A token change and its publications land in one commit, as the role map does.
- The hand-written role map in [mapping.md](../styles/mapping.md) stays unchanged as the independent check on colour values.
- No Figma file exists yet, so nothing imports the export today.

## Related

- [Visual language](visual-language.md)
- [Sizes and zoom](sizes-and-zoom.md)
- [Raycast style mapping](../styles/mapping.md)
- [Design token tables](../DESIGN.md)
