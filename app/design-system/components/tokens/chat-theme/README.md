<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/tokens/README.md -->
# Tokens

Token values only. No drawn part lives in this folder, and no file here gets a page of its own: a token file is a list of values, and the catalog below is the one list of them in words. No value is written by hand a second time in this README.

## The three tiers

1. **Primitives.** `palette.swift` holds the raw values: the hex steps every colour role resolves to, written once.
2. **Roles.** `theme.swift` names what each primitive is for. A screen or a part reads these semantic roles, never a raw value.
3. **Metrics.** Each part keeps its local sizes in its own Metrics values beside its page, and the shared metric files below hold the sizes whole areas share, such as the meeting page and the notes editor.

`token-catalog.swift` is the one list beside the tiers: every named token with its family, its value and the part of the interface it is for. The generated blocks on the component pages read their token values and meanings from it and from its export for design tools at [`tokens.json`](../../../tokens/tokens.json). The canonical style reference is [`DESIGN.md`](../../../DESIGN.md).

## Files without a page

Each file below is covered by the tiers and the catalog above. That is the reason it has no page beside it.

- `chat-theme.swift`: the chat and Markdown panel theme values.
- `control-size.swift`: the compact, regular and large control heights.
- `elevation.swift`: the panel and menu elevation steps.
- `fluid.swift`: lengths that follow the window width in steps.
- `focus-modality.swift`: whether the pointer or the keyboard last moved focus, and the logic that tracks it.
- `forced-state.swift`: the forced interaction state for pictures and checks, and the interaction record the parts read.
- `layer.swift`: drawing layers and window levels for floating surfaces.
- `meeting-page-metrics.swift`: the meeting page sizes and column widths.
- `motion.swift`: the shared animation durations and curves.
- `notes-editor-metrics.swift`: the notes editor sizes.
- `page-grid.swift`: the page grid lengths every page lays out with.
- `palette.swift`: the raw primitive values of the first tier.
- `size-ladder.swift`: the row height and avatar size ladders.
- `status-tone.swift`: the status tones the badge and notice parts take.
- `step.swift`: the step values and the export page metrics.
- `theme.swift`: the semantic roles of the second tier, with the metrics and text styles they carry.
- `token-catalog.swift`: the one list of named tokens, with family, value and meaning for each.
