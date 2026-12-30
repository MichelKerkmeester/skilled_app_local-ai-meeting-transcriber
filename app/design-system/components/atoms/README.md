# Atoms

The smallest parts: glyphs, buttons, fields, switches and badges, one control at a time.

## What belongs here

- An atom draws one thing and reads its values from tokens.
- An atom never uses a molecule or an organism.

## Parts

<!-- component-pages:folder-list:start -->
- [`button.md`](button/README.md): Button (`TranscriberButtonStyle`) in `button-style.swift`.
- [`floating-glass-button.md`](floating-glass-button/README.md): Floating glass button (`TranscriberFloatingGlassButtonStyle`) in `floating-glass-button-style.swift`.
- [`text-button.md`](text-button/README.md): Text button (`TranscriberTextButton`) in `text-button.swift`.
- [`badge.md`](badge/README.md): Badge (`TranscriberBadge`) in `badge.swift`.
- [`icon.md`](icon/README.md): Icon (`TranscriberIcon`) in `icon.swift`.
- [`stored-icon.md`](stored-icon/README.md): Stored icon (`TranscriberStoredIcon`) in `icon.swift`.
- [`key-cap.md`](key-cap/README.md): Key cap (`TranscriberKeyCap`) in `key-cap.swift`.
- [`shortcut-hint.md`](shortcut-hint/README.md): Shortcut hint (`TranscriberShortcutHint`) in `key-cap.swift`.
- [`avatar.md`](avatar/README.md): Avatar (`TranscriberAvatar`) in `avatar.swift`.
- [`switch.md`](switch/README.md): Switch (`TranscriberSwitchStyle`) in `switch-style.swift`.
- [`zoomed-checkbox.md`](zoomed-checkbox/README.md): Zoomed checkbox (`ZoomedCheckboxStyle`) in `screen-control-styles.swift`.
- [`icon-button.md`](icon-button/README.md): Icon button (`TranscriberIconButtonStyle`) in `icon-button.swift`.
- [`icon-label.md`](icon-label/README.md): Icon label (`TranscriberIconLabelStyle`) in `icon-button.swift`.
- [`field.md`](field/README.md): Field (`TranscriberFieldStyle`) in `field-style.swift`.
- [`brand-mark.md`](brand-mark/README.md): Brand mark (`TranscriberBrandMark`) in `brand-mark.swift`.
- [`divider.md`](divider/README.md): Divider (`TranscriberDivider`) in `divider.swift`.
- [`trigger-chrome.md`](trigger-chrome/README.md): Trigger chrome (`TranscriberTriggerChrome`) in `trigger-chrome.swift`.
- [`time-link.md`](time-link/README.md): Time link (`TranscriberTimeLink`) in `time-link.swift`.
- [`update-badge.md`](update-badge/README.md): Update badge (`TranscriberUpdateBadge`) in `update-badge.swift`.
- [`phosphor-icon.md`](phosphor-icon/README.md): Phosphor icon (`TranscriberPhosphorIcon`) in `phosphor-icon.swift`.
- [`shimmer.md`](shimmer/README.md): Shimmer (`TranscriberShimmer`) in `shimmer.swift`.
<!-- component-pages:folder-list:end -->

## Helpers without a page

Each file below draws no part a designer places whole, or stands as a modifier of placed parts.

- `drag-hand-cursor.swift`: `DragHandCursorOwner` and the drag hand cursor modifier. It changes the pointer over drag grips and headings, draws no control and is listed in the manifest internals.
- `hover-tip.swift`: `TranscriberHoverTip` and `transcriberHoverTip(_:)`, the tooltip of the app. `transcriberHelp` and a cut text show it. It is listed in the manifest internals.
- `pointer-and-cut.swift`: the pointer and the cut text modifiers and `TranscriberPlainButtonStyle`. It draws no control of its own and is listed in the manifest internals.
- `focus-ring.swift`: `transcriberFocusRing`, the shared keyboard focus ring drawn by the part that takes focus. [Button](button/README.md), [Switch](switch/README.md) and the tab parts name it in their States.
- `person-given-focus.swift`: `transcriberPersonGivenFocus`, the gate that lets a part take the keyboard only from a person. Pane edges, sliders, tab rows, tags and charts use it.
- `phosphor-icon-image.swift`: `TranscriberPhosphorImage`, the drawing backend of [Icon](icon/README.md). Only `icon.swift` uses it.
- `screen-control-styles.swift`: screen-local styles in one file with no one gallery picture, because the screen that places a style owns its drawing. The `ZoomedCheckboxStyle` in the same file has its own page at [Zoomed checkbox](zoomed-checkbox/README.md).
- `spinner.swift`: `transcriberSpinner()`, the shared spinner a screen applies while work runs. It sizes the native `ProgressView` and draws nothing of its own.

### Wrap modes

- `text-wrap.swift`: `TranscriberTextWrap`, the balance and pretty wrap modes. [Text wrap](text-wrap/README.md) says when a part uses which.
