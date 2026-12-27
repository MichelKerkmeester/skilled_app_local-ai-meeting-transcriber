# Token catalog

The one list of every named token with its family, value and meaning.

| Fact | Value |
|---|---|
| Layer | Tokens |
| Swift type | `TranscriberTokenCatalog` |
| Code | [`token-catalog.swift`](../../../../native/sources/native-app/design-system/tokens/token-catalog.swift) |

## When to use it

- To find a token's family, value, meaning, warning or replacement.
- To add a token or mark one replaced. The export, the tests and the documents read this list.

## What it holds

### The families

| Name | Holds |
|---|---|
| `primitive` | Raw palette values of the first tier. |
| `color` | Semantic colour roles of the second tier. |
| `opacity` | Opacity strengths for borders, tints, scrims, marks and surfaces. |
| `spacing` | Shared spacing scale roles. |
| `radius` | Shared corner roles. |
| `size` | Control heights, hairlines, focus ring and glyph sizes. |
| `layout` | Page and reading widths. |
| `setup` | Onboarding setup surface lengths. |
| `chat` | Chat column widths and heights. |
| `markdown` | Markdown block and heading rhythm. |
| `ladder` | Row heights and avatar sizes. |
| `fluid` | Responsive page lengths. |
| `grid` | Page grid rows, edges, columns and breakpoints. |
| `elevation` | Depth steps. |
| `motion` | Overlay artwork motion timings and bounces. |
| `easing` | Overlay artwork easing curves. |
| `artwork` | Glass, glow and shader tokens for overlay artwork. |
| `type` | Type roles and the font family. |
| `chromeMotion` | Chrome durations, pressed scale and loops. |
| `chart` | Chart motion roles and chart geometry. |
| `stroke` | Stroke roles. |
| `layer` | View stacking layers. |
| `windowLevel` | Window levels. |
| `step` | Plain spacing, corner, text, glyph, stroke and opacity steps. |
| `print` | Printed page lengths. |

### Each entry

| Name | Use it for |
|---|---|
| `name` | The token name. |
| `family` | The family the token belongs to. |
| `value` | The value as the app resolves it. |
| `meaning` | The part of the interface the token is for. |
| `neverFor` | Where a token is wrong, when it has a warning. |
| `replacedBy` | The token that replaces a deprecated token. |

- `entry(family:name:)` returns the entry of one token in one family or nil.

## Rules

- Swift stays the source. The catalog is the one list where each token stands with its meaning beside it.
- The export, the tests and the documents read this list. Never edit a generated file by hand.
- `DESIGN.md` token tables, `tokens.json` and the `design-system.html` swatches are built from this catalog.
- A deprecated token names its replacement. A token with `neverFor` warns where it is wrong.

## Change it safely

1. Add or change the entry in `token-catalog.swift` in the same commit as the token.
2. Run the token export writer named in [DESIGN.md](../../../DESIGN.md) to rebuild `tokens.json`, the token tables and the swatches.
3. Run `bash scripts/app.sh look <page>` on a page that uses the token and read the sheet.
4. Run `bash scripts/app.sh check-design`.
