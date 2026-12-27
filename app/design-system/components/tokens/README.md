# Tokens

Token values only, with no drawn part and no page beside a token file.

## What belongs here

- Primitives: raw values in `palette.swift`, with no meaning attached.
- Roles: semantic roles in `theme.swift`. A screen or a part reads these roles, never a raw value.
- Metrics: local sizes in each part's own Metrics and shared sizes in the metric files here.
- `token-catalog.swift` is the one list of every named token, with family, value and meaning.

The generated tables on component pages read catalog values from [`tokens.json`](../../tokens/tokens.json) and meanings from the catalog. Local metric roles come from their Swift files and the style reference is [`DESIGN.md`](../../DESIGN.md).

## Files without a page

### Colour and type

- [`palette.swift`](../../../native/sources/native-app/design-system/tokens/palette.swift): the raw primitive values of the first tier. [Page](palette/README.md)
- [`theme.swift`](../../../native/sources/native-app/design-system/tokens/theme.swift): the semantic colour, type and layout roles. [Page](theme/README.md)
- [`status-tone.swift`](../../../native/sources/native-app/design-system/tokens/status-tone.swift): the tones a badge, notice or status note takes. [Page](status-tone/README.md)
- [`chat-theme.swift`](../../../native/sources/native-app/design-system/tokens/chat-theme.swift): the chat and Markdown theme values. [Page](chat-theme/README.md)

### Size and layout

- [`control-size.swift`](../../../native/sources/native-app/design-system/tokens/control-size.swift): the control heights every control shares. [Page](control-size/README.md)
- [`size-ladder.swift`](../../../native/sources/native-app/design-system/tokens/size-ladder.swift): the row height and avatar size ladders. [Page](size-ladder/README.md)
- [`step.swift`](../../../native/sources/native-app/design-system/tokens/step.swift): the plain step values and printed page metrics. [Page](step/README.md)
- [`page-grid.swift`](../../../native/sources/native-app/design-system/tokens/page-grid.swift): the page grid lines every page lays out with. [Page](page-grid/README.md)
- [`fluid.swift`](../../../native/sources/native-app/design-system/tokens/fluid.swift): the page lengths that follow the container width. [Page](fluid/README.md)

### Surface and motion

- [`elevation.swift`](../../../native/sources/native-app/design-system/tokens/elevation.swift): the depth steps of floating surfaces. [Page](elevation/README.md)
- [`layer.swift`](../../../native/sources/native-app/design-system/tokens/layer.swift): the view layers and window levels. [Page](layer/README.md)
- [`motion.swift`](../../../native/sources/native-app/design-system/tokens/motion.swift): the chrome motion durations and curves. [Page](motion/README.md)
- [`focus-modality.swift`](../../../native/sources/native-app/design-system/tokens/focus-modality.swift): whether the pointer or keyboard last moved focus. [Page](focus-modality/README.md)
- [`forced-state.swift`](../../../native/sources/native-app/design-system/tokens/forced-state.swift): the forced interaction state for pictures and checks. [Page](forced-state/README.md)

### Metrics and catalog

- [`meeting-page-metrics.swift`](../../../native/sources/native-app/design-system/tokens/meeting-page-metrics.swift): the shared sizes of the meeting page. [Page](meeting-page-metrics/README.md)
- [`notes-editor-metrics.swift`](../../../native/sources/native-app/design-system/tokens/notes-editor-metrics.swift): the shared sizes of the notes editor. [Page](notes-editor-metrics/README.md)
- [`token-catalog.swift`](../../../native/sources/native-app/design-system/tokens/token-catalog.swift): the one list of named tokens. [Page](token-catalog/README.md)
