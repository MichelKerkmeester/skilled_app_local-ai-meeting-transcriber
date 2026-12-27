# Atoms

The smallest parts of the design system: glyphs, button styles, fields, switches and badges, one control at a time. An atom draws one thing and reads its values from tokens. It never uses a molecule or an organism.

## Parts

<!-- component-pages:folder-list:start -->
- [`button.md`](button.md): Button (`TranscriberButtonStyle`) in `button-style.swift`.
- [`floating-glass-button.md`](floating-glass-button.md): Floating glass button (`TranscriberFloatingGlassButtonStyle`) in `floating-glass-button-style.swift`.
- [`text-button.md`](text-button.md): Text button (`TranscriberTextButton`) in `text-button.swift`.
- [`badge.md`](badge.md): Badge (`TranscriberBadge`) in `badge.swift`.
- [`icon.md`](icon.md): Icon (`TranscriberIcon`) in `icon.swift`.
- [`stored-icon.md`](stored-icon.md): Stored icon (`TranscriberStoredIcon`) in `icon.swift`.
- [`key-cap.md`](key-cap.md): Key cap (`TranscriberKeyCap`) in `key-cap.swift`.
- [`shortcut-hint.md`](shortcut-hint.md): Shortcut hint (`TranscriberShortcutHint`) in `key-cap.swift`.
- [`avatar.md`](avatar.md): Avatar (`TranscriberAvatar`) in `avatar.swift`.
- [`switch.md`](switch.md): Switch (`TranscriberSwitchStyle`) in `switch-style.swift`.
- [`zoomed-checkbox.md`](zoomed-checkbox.md): Zoomed checkbox (`ZoomedCheckboxStyle`) in `screen-control-styles.swift`.
- [`icon-button.md`](icon-button.md): Icon button (`TranscriberIconButtonStyle`) in `icon-button.swift`.
- [`icon-label.md`](icon-label.md): Icon label (`TranscriberIconLabelStyle`) in `icon-button.swift`.
- [`field.md`](field.md): Field (`TranscriberFieldStyle`) in `field-style.swift`.
- [`divider.md`](divider.md): Divider (`TranscriberDivider`) in `divider.swift`.
- [`trigger-chrome.md`](trigger-chrome.md): Trigger chrome (`TranscriberTriggerChrome`) in `trigger-chrome.swift`.
- [`time-link.md`](time-link.md): Time link (`TranscriberTimeLink`) in `time-link.swift`.
- [`update-badge.md`](update-badge.md): Update badge (`TranscriberUpdateBadge`) in `update-badge.swift`.
- [`phosphor-icon.md`](phosphor-icon.md): Phosphor icon (`TranscriberPhosphorIcon`) in `phosphor-icon.swift`.
- [`shimmer.md`](shimmer.md): Shimmer (`TranscriberShimmer`) in `shimmer.swift`.
<!-- component-pages:folder-list:end -->

## Helpers without a page

Each file below draws no part a designer places whole, or stands as a modifier the placed parts describe. The reason stands with it.

- `drag-hand-cursor.swift`: `DragHandCursorOwner` and the drag hand cursor modifier. A helper, not a placed part: it changes the pointer over drag grips and headings and draws no control of its own. The manifest internals list names both types.
- `focus-ring.swift`: `transcriberFocusRing`, the shared keyboard focus ring. A helper only, with no page of its own: the ring is a state treatment drawn by the part that takes focus, and the pages of Button, Switch and the tab parts name it in their States.
- `phosphor-icon-image.swift`: `TranscriberPhosphorImage`, the drawing backend of Icon. Only `icon.swift` uses it.
- `screen-control-styles.swift`: screen-local styles in one file. No page of its own: the file holds many screen styles with no one gallery picture, and the screen that places a style owns its drawing. `ZoomedCheckboxStyle` in the same file has its own page (`zoomed-checkbox.md`).
- `spinner.swift`: `transcriberSpinner()`, the shared spinner a screen applies while work runs. A helper only, with no page of its own: it sizes the native `ProgressView` and draws nothing of its own.
