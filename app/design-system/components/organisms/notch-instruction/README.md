# Notch instruction

The live instruction panel under the notch for working and review states.

![Notch instruction gallery](notch-instruction.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `NotchLiveInstructionView` |
| Code | [`notch-instruction.swift`](../../../../native/sources/native-app/design-system/organisms/notch-instruction.swift) |
| Based on | [Untitled UI's public alerts page](https://www.untitledui.com/react/components/alerts) (public page, not in the open library) and React Aria Dialog |
| Made for this app | Live instruction under the notch that leaves the keyboard with the front app. |

## When to use it

### Use it for

- The live instruction panel and the review handoff under the notch.

### Use something else

- An in-window notice: [Notice](../../molecules/notice/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Header | The app glyph, app name and collapse chevron | No |
| App glyph | The app icon or a fallback glyph | No |
| App name | The app name in `caption` | No |
| Collapse control | A compact quiet chevron with a 22 point target | No |
| Request | The instruction words in 13 point medium | No |
| Divider | A surface divider | No |
| Working row | A `textLabel` spinner, status and pinned Cancel action | Yes |
| Tool results | Up to three finished tool result rows, two lines each | Yes |
| Outcome row | The outcome glyph, status and Dismiss | Yes |
| Review block | The amber warning icon, Review needed lead line, reason, Dismiss and Review in app | Yes |

### Layout

- The panel fits its text in every state, with no cut line or empty band.
- A request scrolls beyond 64 points and its last line fades.
- A reason keeps two lines and its full text in its help.
- Review in app is the sole primary action with its arrow, grouped with Dismiss on one baseline.
- Cancel is a compact secondary button. Dismiss is a quiet button, compact alone and regular beside Review in app.

### Surface

- The panel is hardware black like the camera housing, with an accent edge on the sides and bottom only.
- It takes the same edge every panel under the camera takes from `notchPanel(radius:accent:)`. The bar above drops its round corners while it is open.
- It stays at actual size when the windows zoom.

### Working state

- It reuses the header and request, with the working row in place of the review block.

## States

| State | What shows |
|---|---|
| Working | The working row and its tool result rows |
| Finished without review | The outcome row alone, with no working row, Cancel or Review in app |
| Review | The review block with its lead line, reason and actions |

- The `textLabel` spinner stays legible on black.
- The review state leads with `warningText` and never claims the edit was applied.
- The reason stays out when it repeats the lead line or the request.
- The working row reads Working while finished operations are listed, so no operation shows twice.
- Collapsing keeps the instruction.

## Behaviour

### Space guard

- A guard stops a Space press held where Cancel stood from dismissing the result.
- Dismiss stays disabled until the key is released.

## Keyboard and VoiceOver

### Keyboard

- The live panel never takes the keyboard from the app in front.
- Inside a preview with the keyboard, buttons show the shared focus ring after keyboard navigation.
- Working starts on Cancel.
- A finished outcome without review starts on Dismiss.
- The review handoff moves focus to Review in app.

### VoiceOver

- VoiceOver reads the header, request, review lead line, reason and actions in that order.
- Every glyph that carries meaning has a text label beside it.
- The collapse control reads `Collapse instruction`.
- The working spinner reads `Processing`.
- A tool result glyph reads `Tool response` or `Tool did not complete`.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `instruction` | `String` | - | The instruction words the part shows. |
| `status` | `String` | - | The status words the part shows. |
| `appName` | `String` | - | The name of the app the part names. |
| `appIcon` | `NSImage?` | - | The icon of the app the part names. |
| `accent` | `Color` | - | The accent colour the part draws with. |
| `requiresReview` | `Bool` | `false` | Whether the instruction needs a review. |
| `outcome` | `NotchOutcome?` | `nil` | The finished outcome behind the instruction, when one stands. |
| `toolResults` | `[NotchToolResult]` | `[]` | The tool results the instruction lists. |
| `onReview` | `() -> Void` | `{}` | Called when the reader reviews the request. |
| `onCollapse` | `() -> Void` | - | Called when the part collapses. |
| `onCancel` | `() -> Void` | - | Called when the reader cancels. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 24 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `NotchInstructionMetrics.horizontalPadding` | `18` | The horizontal padding inside the notch instruction panel. |
| `NotchInstructionMetrics.verticalPadding` | `TranscriberStep.space10` | The vertical padding inside the notch instruction panel. |
| `hardwareBlack` | `#000000` | The camera housing black the notch surfaces continue. |
| `NotchInstructionMetrics.panelRadius` | `18` | The corner radius of the notch instruction panel. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `NotchInstructionMetrics.requestFadeHeight` | `TranscriberTheme.fixed.spacing12` | The fade over the last line of a request that scrolls. |
| `NotchInstructionMetrics.appIconSize` | `18` | The size of the app icon on the notch instruction panel. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `successText` | `#59D499` | Success status labels, legible on cards and success tints. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `recordingFill` | `#FF6363` | Labelled stop/record buttons: coral, the one live color, with dark ink so the label reads. |
| `NotchInstructionMetrics.reviewLeadSize` | `TranscriberStep.text13` | The font size of the review lead line on the notch instruction panel. |
| `NotchInstructionMetrics.instructionSize` | `TranscriberStep.text13` | The font size of the instruction text on the notch instruction panel. |
| `TranscriberSpinnerMetrics.side` | `16` | The side of the native small spinner, in plain points. |
| `NotchInstructionMetrics.toolResultSize` | `TranscriberStep.text13` | The font size of tool result text on the notch instruction panel. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `NotchInstructionMetrics.toolResultMinHeight` | `28` | The least height of a tool result row on the notch instruction panel. |
| `NotchInstructionMetrics.accentBorderWidth` | `0.75` | The width of the accent border on the notch instruction panel. |
| `notchEdgeAlpha` | `0.5` | The accent edge of the notch instruction panel under the camera. |
| `NotchInstructionMetrics.reviewReasonLines` | `2` | How many lines the review reason may take on the notch instruction panel. |
| `NotchInstructionMetrics.reviewLeadHeight` | `16` | The line of the lead: its 14 point glyph and 13 point words share 16 points. |
| `NotchInstructionMetrics.outcomeTrailingWidth` | `100` | What the outcome glyph, Dismiss and their gaps take beside the status. |
| `NotchInstructionMetrics.instructionMaxHeight` | `64` | Four lines of the request. A longer one scrolls. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Other files

- Notch indicator controller file: `notch-indicator-controller.swift`
- Notch instruction preview file: `notch-instruction-preview.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Hand the outcome message to `status`, so the person reads why review is needed.
- Do not lead a pending review with Done or a small attention line.
- The model is `NotchInstructionLogic` in `notch-instruction.swift`.
