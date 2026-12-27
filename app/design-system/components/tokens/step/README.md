# Step values and printed page metrics

The plain step values and the lengths of the printed page.

![Step spacing and corners](./tokens-step.png)

| Fact | Value |
|---|---|
| Layer | Tokens |
| Swift type | `TranscriberStep` |
| Code | [`step.swift`](../../../../native/sources/native-app/design-system/tokens/step.swift) |

## When to use it

- When a component metric needs a plain length that its caller scales once through `rem(_:)`.
- When a screen needs a role, read the scaled roles of the [theme](../theme/README.md).
- When the exporter lays out a printed meeting, read `ExportPageMetrics`.

## What it holds

### Plain steps

| Name | Use it for |
|---|---|
| `space2`, `space3`, `space4`, `space5`, `space6`, `space8`, `space9`, `space10`, `space12`, `space14`, `space16`, `space20`, `space24`, `space32` | The plain spacing steps behind the theme's `spacing` roles. |
| `corner1`, `corner2`, `corner4`, `corner6`, `corner8`, `corner12`, `corner14`, `corner16`, `corner20` | The plain corner steps behind the theme's corner roles. |
| `text11`, `text12`, `text13`, `text14`, `text15`, `text16`, `text18`, `text20`, `text24`, `text32` | The plain text size steps. |
| `glyph10`, `glyph12`, `glyph14`, `glyph16`, `glyph18`, `glyph20`, `glyph32` | The plain glyph size steps. |
| `strokeHalf`, `strokeHairline`, `strokeMedium`, `strokeStrong`, `stroke3` | The plain stroke width steps. |
| `opacityFaint`, `opacitySubtle`, `opacityLight`, `opacityMedium`, `opacityStrong`, `opacityHeavy` | The plain opacity steps for fills, strokes and dimmed content. |

### Stroke roles

| Name | Use it for |
|---|---|
| `strokeMedium` | The stroke role above the hairline, scaled with the zoom. |
| `strokeStrong` | The two point stroke role, scaled with the zoom. |
| `strokeCursorRing` | The ring stroke of the computer use cursor, scaled with the zoom. |
| `strokeHairlineHalf` | Half a hairline for a drawn notes table box. It never follows the zoom. |

### Label and wash roles

| Name | Use it for |
|---|---|
| `textLabelHex`, `textLabel` | Detail-pane labels and keyboard list labels, lighter than tertiary text. |
| `surfaceMarkHex`, `surfaceMark` | Initials, an icon square and the label on a Mist fill. |
| `liveWash` | The wash a meeting in progress takes over its fill. |
| `upcomingWash` | The wash a meeting still to come takes over its fill. |
| `todayRowWash` | The wash a today row takes over the page under its day cell and lanes. |

### Printed page

| Name | Use it for |
|---|---|
| `pageWidth` | The width of a printed US Letter page. |
| `pageHeight` | The height of a printed US Letter page. |
| `margin` | The margin on every side of the printed page. |
| `ruleGapSize` | The type size of the empty line that stands for a horizontal rule. |
| `bodySize` | The type size of the body words of a printed meeting. |
| `heading1Size` | The type size of the first heading level of a printed meeting. |
| `heading2Size` | The type size of the second heading level of a printed meeting. |
| `heading3Size` | The type size of the third heading level of a printed meeting. |

## Rules

- A step never reads the palette. A length read from a step is never scaled twice.
- The theme scales a step once into a role. A component metric reads a step as the plain length its caller scales.
- Hairlines of one point or less stay fixed.
- Paper keeps its own points at every zoom. The exporter reads `ExportPageMetrics` and never a screen step.

## Change it safely

1. Change the step or printed length in `step.swift`.
2. Run the token export writer named in [DESIGN.md](../../../DESIGN.md) to rebuild `tokens.json` and the token tables.
3. Run `bash scripts/app.sh look <page>` on a page that uses it and read the sheet.
4. Run `bash scripts/app.sh check-design`.
