# Page grid

The lines every page of the main window stands on.

| Fact | Value |
|---|---|
| Layer | Tokens |
| Swift type | `TranscriberPageGrid` |
| Code | [`page-grid.swift`](../../../../native/sources/native-app/design-system/tokens/page-grid.swift) |

## When to use it

- To place a page bar, path row, search row, actions row or content column.
- To compare a pane with a breakpoint.
- To align a page on the same edges as the pages beside it.

## What it holds

### Rows under the window title

| Name | Use it for |
|---|---|
| `barHeight` | The page bar, always the first row. |
| `barTitleInset` | The inset of the page bar title. |
| `pathRowHeight` | The path row, always the second row of a page that has a path. |
| `actionsRowHeight` | The actions row height. |
| `searchRowHeight` | The search row height. |
| `pageBarInset` | The room over and under a large control in the page bar. |
| `pageBarHeight` | The page bar height with that inset over and under a large control. |

### Edges and gaps

| Name | Use it for |
|---|---|
| `gutter` | The side margin of cards and forms at every window width. |
| `listPlateInset` | The closer edge of a list page's plates. |
| `listTextInset` | The inset of the text of a list page. |
| `sideListInset` | The inset of the plates of a side list column, as Settings and Templates draw it. |
| `contentTop` | The first content under the bar on a page of cards and the gap between two cards. |
| `cardGap` | The gap between two cards on the page grid. |

### Columns

| Name | Use it for |
|---|---|
| `readingColumn` | The reading column width of a meeting page. |
| `readingText` | The widest reading text of a meeting page. |
| `formColumn` | The form column width. |
| `wideColumn` | The widest list, table or chart page, centred beyond it. |
| `mainListMinimum` | The least a main list keeps while other panes stand beside it. |
| `previewCompact` | The compact preview pane width. |
| `preview` | The regular preview pane width. |
| `previewMaximum` | The widest the preview pane grows. |
| `previewGrowthStart` | The page width where the preview pane starts to grow. |
| `previewGrowth` | The share the preview pane takes beyond that start. |

### Breakpoints

| Name | Use it for |
|---|---|
| `narrowBreakpoint` | One column below this page width. |
| `twoColumnBreakpoint` | The page width where Insights and Templates change to two columns. |

## Rules

- Values are plain points. Pass them through `rem(_:)`, except in a pure layout function with its own zoom factor.
- A breakpoint is compared in unzoomed points. The `isBelow` check multiplies it by the zoom factor, so a narrow pane stays narrow at 150 percent.
- The edge of a page's content does not move from page to page.

## Change it safely

1. Change the row, edge, column or breakpoint in `page-grid.swift`.
2. Run the token export writer named in [DESIGN.md](../../../DESIGN.md) to rebuild `tokens.json` and the token tables.
3. Run `bash scripts/app.sh look <page>` on a page that shows it and read the sheet.
4. Run `bash scripts/app.sh check-design`.
