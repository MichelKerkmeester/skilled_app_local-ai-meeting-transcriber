# Tokens

Every shared value of the app: the Swift files that define them and one JSON file for design tools.

| Open | What it holds |
|---|---|
| [tokens.json](tokens.json) | Primitives, roles, metrics and motion with their values. |
| [chat-theme.swift](../../native/sources/native-app/design-system/tokens/chat-theme.swift) | The colours, type and spacing that chat and Markdown parts read. |
| [control-size.swift](../../native/sources/native-app/design-system/tokens/control-size.swift) | The one size name and height every control shares. |
| [elevation.swift](../../native/sources/native-app/design-system/tokens/elevation.swift) | The depth steps that float a surface above the page. |
| [fluid.swift](../../native/sources/native-app/design-system/tokens/fluid.swift) | The page lengths that take a share of the width between two limits. |
| [focus-modality.swift](../../native/sources/native-app/design-system/tokens/focus-modality.swift) | Whether the pointer or the keyboard last moved focus. |
| [forced-state.swift](../../native/sources/native-app/design-system/tokens/forced-state.swift) | The fixed interaction state that pictures and the debug screen request. |
| [layer.swift](../../native/sources/native-app/design-system/tokens/layer.swift) | The stacking order of views and windows in the app. |
| [meeting-page-metrics.swift](../../native/sources/native-app/design-system/tokens/meeting-page-metrics.swift) | The shared sizes of the meeting page and the parts it places. |
| [motion.swift](../../native/sources/native-app/design-system/tokens/motion.swift) | The durations and curves of the app's chrome motion. |
| [notes-editor-metrics.swift](../../native/sources/native-app/design-system/tokens/notes-editor-metrics.swift) | The board sizes and rhythm of the always-editable notes block editor. |
| [page-grid.swift](../../native/sources/native-app/design-system/tokens/page-grid.swift) | The lines every page of the main window stands on. |
| [palette.swift](../../native/sources/native-app/design-system/tokens/palette.swift) | The raw primitive colours of the first tier, with no meaning attached. |
| [size-ladder.swift](../../native/sources/native-app/design-system/tokens/size-ladder.swift) | The row heights and avatar sizes that have a role. |
| [status-tone.swift](../../native/sources/native-app/design-system/tokens/status-tone.swift) | The tones that a badge, notice or status note takes for a state. |
| [step.swift](../../native/sources/native-app/design-system/tokens/step.swift) | The plain step values and the lengths of the printed page. |
| [theme.swift](../../native/sources/native-app/design-system/tokens/theme.swift) | The semantic colour, type and layout roles every screen and part reads. |
| [token-catalog.swift](../../native/sources/native-app/design-system/tokens/token-catalog.swift) | The one list of every named token with its family, value and meaning. |

The export is written from the [token catalog](../../native/sources/native-app/design-system/tokens/token-catalog.swift).

Change a value in its Swift file and never in the JSON file. The Swift files here are links to the sources.

The [change a token recipe](../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-a-token.md) names each step. The code of each token file is described under [Tokens](../components/tokens/README.md).

Token files carry their comments in a head box with a Section Index and boxed numbered sections. The form stands in [section 6 of the token reference](../../../sk-code--skilled-transcriber/sk-code-app/references/swiftui/design-system.md).
