# Notch instruction

The live instruction panel under the notch for working and review states. Tier 2, a behaviour model and a Root with named slots. Follows Untitled UI's Alerts and React Aria's Dialog.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `instruction` | `String` | - | The instruction words the part shows. | init |
| `status` | `String` | - | The status words the part shows. | init |
| `appName` | `String` | - | The name of the app the part names. | init |
| `appIcon` | `NSImage?` | - | The icon of the app the part names. | init |
| `accent` | `Color` | - | The accent colour the part draws with. | init |
| `requiresReview` | `Bool` | `false` | Whether the instruction needs a review. | init |
| `outcome` | `NotchOutcome?` | `nil` | The finished outcome behind the instruction, when one stands. | init |
| `toolResults` | `[NotchToolResult]` | `[]` | The tool results the instruction lists. | init |
| `onReview` | `() -> Void` | `{}` | Called when the reader reviews the request. | init |
| `onCollapse` | `() -> Void` | - | Called when the part collapses. | init |
| `onCancel` | `() -> Void` | - | Called when the reader cancels. | init |
<!-- component-pages:properties:end -->

**Anatomy.** A header with the app glyph, the app name and the quiet collapse chevron, the request in 13 point medium, a divider, then the working row, the finished outcome row or the review block. The working row holds the textSecondary spinner, the status and the pinned Cancel action, with up to three tool result rows below. The review block holds the amber warning icon and the Review needed lead line, the reason in `caption` `textSecondary` below it, then Dismiss and Review in app grouped on one baseline with Review in app as the sole primary action and its arrow glyph.

**Variants and sizes.** The panel is as high as its text in every state, so no line is cut and no empty band is left. A request scrolls beyond 64 points and its last line fades. A reason keeps two lines and carries its full text in its help. The working state uses the same header and request with the working row in place of the review block. Tool result rows keep a two-line cap. Cancel is a compact secondary button, Dismiss and the collapse chevron are compact quiet ones and the chevron has a 22 point target. The panel is hardware black like the camera housing, with its accent edge on the sides and the bottom only, the same edge every panel under the camera takes from `notchPanel(radius:accent:)`, and the bar above it drops its round corners while the panel is open. It stays at actual size when the main window zooms. Tool results are set in 12 points.

**States.** A finished outcome without review draws the outcome glyph, status and Dismiss, with no working spinner, Cancel or Review in app action. The review state shows the amber warning role on the lead line and never claims the edit was applied. The reason stays out when it repeats the lead line or the request. The working row reads Working while finished operations are listed, so no operation shows twice. The textSecondary spinner stays legible on black. Collapsing keeps the instruction. A guard on the Dismiss action stops a Space press held from the former Cancel position from dismissing the result.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `NotchInstructionMetrics.horizontalPadding` | `18` | The horizontal padding inside the notch instruction panel. |
| `NotchInstructionMetrics.verticalPadding` | `TranscriberStep.space10` | The vertical padding inside the notch instruction panel. |
| `hardwareBlack` | `#000000` | The camera housing black the notch surfaces continue. |
| `NotchInstructionMetrics.panelRadius` | `18` | The corner radius of the notch instruction panel. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `NotchInstructionMetrics.requestFadeHeight` | `TranscriberTheme.fixed.spacing12` | The fade over the last line of a request that scrolls. |
| `NotchInstructionMetrics.appIconSize` | `18` | The size of the app icon on the notch instruction panel. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `successText` | `#59D499` | Success status labels, legible on cards and success tints. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `recordingFill` | `#FF6363` | Labelled stop/record buttons: coral, the one live color, with dark ink so the label reads. |
| `NotchInstructionMetrics.reviewLeadSize` | `TranscriberStep.text13` | The font size of the review lead line on the notch instruction panel. |
| `NotchInstructionMetrics.instructionSize` | `TranscriberStep.text13` | The font size of the instruction text on the notch instruction panel. |
| `TranscriberSpinnerMetrics.side` | `16` | The side of the native small spinner, in plain points. |
| `NotchInstructionMetrics.toolResultSize` | `TranscriberStep.text12` | The font size of tool result text on the notch instruction panel. |
| `NotchInstructionMetrics.toolResultMinHeight` | `28` | The least height of a tool result row on the notch instruction panel. |
| `NotchInstructionMetrics.accentBorderWidth` | `0.75` | The width of the accent border on the notch instruction panel. |
| `NotchInstructionMetrics.accentBorderOpacity` | `0.5` | The opacity of the accent border on the notch instruction panel. |
| `NotchInstructionMetrics.reviewReasonLines` | `2` | How many lines the review reason may take on the notch instruction panel. |
| `NotchInstructionMetrics.reviewLeadHeight` | `16` | The line of the lead: its 14 point glyph and 13 point words share 16 points. |
| `NotchInstructionMetrics.outcomeTrailingWidth` | `100` | What the outcome glyph, Dismiss and their gaps take beside the status. |
| `NotchInstructionMetrics.instructionMaxHeight` | `64` | Four lines of the request. A longer one scrolls. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The live panel never takes the keyboard from the app in front, so no key press reaches it there. Inside a window that has the keyboard, such as the preview, the buttons show the shared focus ring after keyboard navigation. Working starts on Cancel. A finished outcome without review starts on Dismiss. The review handoff moves to Review in app. VoiceOver reads the header first, then the request, the review lead line, the reason and the actions. Every glyph that carries meaning has a text label beside it.

**Usage.**

- Use `NotchLiveInstructionView` for the live instruction panel and the review handoff under the notch.
- Use `TranscriberNotice` for in-window notices.
- Hand the outcome's own message to `status`, so the person reads why a review is needed.
- Do not lead a pending review with Done or a small attention line under the first row.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/notch-indicator-controller.swift`: Notch indicator controller file, 2 mentions.
- `app/native/sources/native-app/notch-instruction-preview.swift`: Notch instruction preview file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Notch instruction gallery](../../../../../assets/screenshots/components/dark/notch-instruction.png)

Swift: `NotchLiveInstructionView(instruction:status:appName:appIcon:accent:requiresReview:outcome:toolResults:onReview:onCollapse:onCancel:)` in `design-system/organisms/notch-instruction.swift`. Model: `NotchInstructionLogic` in `design-system/organisms/notch-instruction.swift`.

## Source

- [`notch-instruction.swift`](notch-instruction.swift)
