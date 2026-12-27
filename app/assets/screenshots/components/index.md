---
title: "Skilled Transcriber component reference"
description: "Every shared component of the Skilled Transcriber main window, grouped by tier, each with its component folder, its Swift source, its states and its dedicated gallery picture, in the one Dark appearance."
trigger_phrases:
  - "Skilled Transcriber components"
  - "Skilled Transcriber design system pictures"
importance_tier: normal
contextType: reference
version: 1.2.0.0
---

# Component reference

Head: c92d2609c5c6179f68ccc7fab1a1d923c1df5db6
tree: the working tree at e757bf2e for the earlier sets, at aa698627 for the twelve folded chat galleries, and at ad90355a for the markdown response, tool and activity row galleries re-taken after the convention token fix, at d08a30c3 for the page header gallery, and at 1359a8c8 for the sidebar and donut chart galleries, at c4b5f4d1 for the chart, stat strip, list row, notice, action bar and achievement galleries, and at f04ba73a and 251253b6 for the notice, bar chart, calendar heatmap, stat strip and sparkline galleries, and at e5ad959c for the achievement, bar chart, sparkline, stat strip, creation actions, action panel and pop-up button galleries, and at a756756b for the three Today card galleries, then at 0cc609ef for the same three, all drawn in the test host with the fixture harness. On 2026-12-22 all galleries were drawn once more at e46c5208 and compared with the drawing before them: only two moving galleries differ, so none was replaced, and up to ff2447b5 the app sources changed only in the text of a system alert, which no picture shows. Up to 5ac22c32 they changed in the cleanup model list, a licence row and the first launch, which no gallery shows. The settings rows gallery was drawn there again and matches. Up to fce1bf70 they changed in how a downloaded cleanup model is chosen, and the settings rows gallery drawn there differs only in faint shading, and at 9228a3c8 for the page actions gallery, and at e65f87ef for the page bar gallery
app: Skilled Transcriber 0.1.1.0 (the fork), drawn at 100 percent zoom, 1x pixels
pictures: 141 component galleries, grouped by tier and stored under `dark/`
font: Inter, bundled with the app; Phosphor icons for glyphs

Each picture is one dedicated gallery of a shared component: every variant, size and state the component takes, including the forced hover, pressed, focused, disabled and selected looks read through `TranscriberForcedInteractionState`. Shared sheets that remain from earlier sets stay listed under Extra galleries.

The component manifest in `app/design-system/components.json` names each component, its tier, its variants, its component page beside its Swift file under `app/native/sources/native-app/design-system/<tier>/<name>.md` and its dedicated gallery.

## Tier 1

| # | Gallery | Component | Page | Source | Picture |
|---|---|---|---|---|---|
| 1 | buttons | Button | `app/native/sources/native-app/design-system/atoms/button.md` | `app/native/sources/native-app/design-system/atoms/button-style.swift` | [dark](./dark/buttons.png) |
| 2 | floating-glass-button | Floating glass button | `app/native/sources/native-app/design-system/atoms/floating-glass-button.md` | `app/native/sources/native-app/design-system/atoms/floating-glass-button-style.swift` | [dark](./dark/floating-glass-button.png) |
| 3 | text-button | Text button | `app/native/sources/native-app/design-system/atoms/text-button.md` | `app/native/sources/native-app/design-system/atoms/text-button.swift` | [dark](./dark/text-button.png) |
| 4 | badge | Badge | `app/native/sources/native-app/design-system/atoms/badge.md` | `app/native/sources/native-app/design-system/atoms/badge.swift` | [dark](./dark/badge.png) |
| 5 | icon | Icon | `app/native/sources/native-app/design-system/atoms/icon.md` | `app/native/sources/native-app/design-system/atoms/icon.swift` | [dark](./dark/icon.png) |
| 6 | stored-icon | Stored icon | `app/native/sources/native-app/design-system/atoms/stored-icon.md` | `app/native/sources/native-app/design-system/atoms/icon.swift` | [dark](./dark/stored-icon.png) |
| 7 | key-cap | Key cap | `app/native/sources/native-app/design-system/atoms/key-cap.md` | `app/native/sources/native-app/design-system/atoms/key-cap.swift` | [dark](./dark/key-cap.png) |
| 8 | shortcut-hint | Shortcut hint | `app/native/sources/native-app/design-system/atoms/shortcut-hint.md` | `app/native/sources/native-app/design-system/atoms/key-cap.swift` | [dark](./dark/shortcut-hint.png) |
| 9 | selection-plate | Selection plate | `app/native/sources/native-app/design-system/molecules/selection-plate.md` | `app/native/sources/native-app/design-system/molecules/list-row.swift` | [dark](./dark/selection-plate.png) |
| 10 | list-row | List row | `app/native/sources/native-app/design-system/molecules/list-row.md` | `app/native/sources/native-app/design-system/molecules/list-row.swift` | [dark](./dark/list-row.png) |
| 11 | avatar | Avatar | `app/native/sources/native-app/design-system/atoms/avatar.md` | `app/native/sources/native-app/design-system/atoms/avatar.swift` | [dark](./dark/avatar.png) |
| 12 | section-header | List section header | `app/native/sources/native-app/design-system/molecules/section-header.md` | `app/native/sources/native-app/design-system/molecules/section-header.swift` | [dark](./dark/section-header.png) |
| 13 | scope-chip | Scope chip | `app/native/sources/native-app/design-system/molecules/scope-chip.md` | `app/native/sources/native-app/design-system/molecules/scope-chip.swift` | [dark](./dark/scope-chip.png) |
| 14 | action-bar | Action bar | `app/native/sources/native-app/design-system/organisms/action-bar.md` | `app/native/sources/native-app/design-system/organisms/action-bar.swift` | [dark](./dark/action-bar.png) |
| 15 | form-section-header | Form section header | `app/native/sources/native-app/design-system/molecules/form-section-header.md` | `app/native/sources/native-app/design-system/molecules/form-parts.swift` | [dark](./dark/form-section-header.png) |
| 16 | callout | Callout | `app/native/sources/native-app/design-system/molecules/callout.md` | `app/native/sources/native-app/design-system/molecules/form-parts.swift` | [dark](./dark/callout.png) |
| 17 | tag-group | Tag group | `app/native/sources/native-app/design-system/molecules/tag-group.md` | `app/native/sources/native-app/design-system/molecules/form-parts.swift` | [dark](./dark/tag-group.png) |
| 18 | popover-title | Popover title | `app/native/sources/native-app/design-system/molecules/popover-title.md` | `app/native/sources/native-app/design-system/molecules/form-parts.swift` | [dark](./dark/popover-title.png) |
| 19 | segmented-switch | Segmented control | `app/native/sources/native-app/design-system/molecules/segmented-control.md` | `app/native/sources/native-app/design-system/molecules/segmented-control.swift` | [dark](./dark/segmented-switch.png) |
| 20 | underline-tabs | Underline tabs | `app/native/sources/native-app/design-system/molecules/underline-tabs.md` | `app/native/sources/native-app/design-system/molecules/underline-tabs.swift` | [dark](./dark/underline-tabs.png) |
| 21 | stepped-slider | Stepped slider | `app/native/sources/native-app/design-system/molecules/stepped-slider.md` | `app/native/sources/native-app/design-system/molecules/stepped-slider.swift` | [dark](./dark/stepped-slider.png) |
| 22 | search-field | Search field | `app/native/sources/native-app/design-system/molecules/search-field.md` | `app/native/sources/native-app/design-system/molecules/search-bar.swift` | [dark](./dark/search-field.png) |
| 23 | search-bar | Search bar | `app/native/sources/native-app/design-system/molecules/search-bar.md` | `app/native/sources/native-app/design-system/molecules/search-bar.swift` | [dark](./dark/search-bar.png) |
| 24 | empty-state | Empty state | `app/native/sources/native-app/design-system/molecules/empty-state.md` | `app/native/sources/native-app/design-system/molecules/empty-state.swift` | [dark](./dark/empty-state.png) |
| 25 | switch | Switch | `app/native/sources/native-app/design-system/atoms/switch.md` | `app/native/sources/native-app/design-system/atoms/switch-style.swift` | [dark](./dark/switch.png) |
| 26 | zoomed-checkbox | Zoomed checkbox | `app/native/sources/native-app/design-system/atoms/zoomed-checkbox.md` | `app/native/sources/native-app/design-system/atoms/screen-control-styles.swift` | [dark](./dark/zoomed-checkbox.png) |
| 27 | setting-control | Setting control | `app/native/sources/native-app/design-system/organisms/setting-control.md` | `app/native/sources/native-app/design-system/organisms/setting-control.swift` | [dark](./dark/setting-control.png) |
| 28 | slider | Slider | `app/native/sources/native-app/design-system/molecules/slider.md` | `app/native/sources/native-app/design-system/molecules/slider.swift` | [dark](./dark/slider.png) |
| 29 | sort-chip | Sort chip | `app/native/sources/native-app/design-system/organisms/sort-chip.md` | `app/native/sources/native-app/design-system/organisms/sort-chip.swift` | [dark](./dark/sort-chip.png) |
| 30 | folder-tile | Folder tile | `app/native/sources/native-app/design-system/organisms/folder-tile.md` | `app/native/sources/native-app/design-system/organisms/meetings-folder-browser.swift` | [dark](./dark/folder-tile.png) |
| 31 | path-bar | Path bar | `app/native/sources/native-app/design-system/organisms/path-bar.md` | `app/native/sources/native-app/design-system/organisms/path-bar.swift` | [dark](./dark/path-bar.png) |
| 32 | avatar-stack | Avatar stack | `app/native/sources/native-app/design-system/organisms/avatar-stack.md` | `app/native/sources/native-app/design-system/organisms/person-card.swift` | [dark](./dark/avatar-stack.png) |
| 33 | pop-up-button | Pop-up button | `app/native/sources/native-app/design-system/organisms/pop-up-button.md` | `app/native/sources/native-app/design-system/organisms/menu-panel.swift` | [dark](./dark/pop-up-button.png) |
| 34 | overlay-dismiss-layer | Overlay dismiss layer | `app/native/sources/native-app/design-system/molecules/overlay-dismiss-layer.md` | `app/native/sources/native-app/design-system/molecules/overlay-dismiss-layer.swift` | [dark](./dark/overlay-dismiss-layer.png) |
| 35 | editor | Text area | `app/native/sources/native-app/design-system/molecules/text-area.md` | `app/native/sources/native-app/design-system/molecules/form-parts.swift` | [dark](./dark/editor.png) |
| 36 | panel-button | Panel button | `app/native/sources/native-app/design-system/organisms/panel-button.md` | `app/native/sources/native-app/design-system/organisms/item-context-menu.swift` | [dark](./dark/panel-button.png) |
| 37 | settings-rows | Side panel | `app/native/sources/native-app/design-system/organisms/side-panel.md` | `app/native/sources/native-app/design-system/organisms/side-panel.swift` | [dark](./dark/settings-rows.png) |
| 38 | icon-button | Icon button | `app/native/sources/native-app/design-system/atoms/icon-button.md` | `app/native/sources/native-app/design-system/atoms/icon-button.swift` | [dark](./dark/icon-button.png) |
| 39 | icon-label | Icon label | `app/native/sources/native-app/design-system/atoms/icon-label.md` | `app/native/sources/native-app/design-system/atoms/icon-button.swift` | [dark](./dark/icon-label.png) |
| 40 | field | Field | `app/native/sources/native-app/design-system/atoms/field.md` | `app/native/sources/native-app/design-system/atoms/field-style.swift` | [dark](./dark/field.png) |
| 41 | divider | Divider | `app/native/sources/native-app/design-system/atoms/divider.md` | `app/native/sources/native-app/design-system/atoms/divider.swift` | [dark](./dark/divider.png) |
| 42 | pane-header | Pane header | `app/native/sources/native-app/design-system/molecules/pane-header.md` | `app/native/sources/native-app/design-system/molecules/pane-header.swift` | [dark](./dark/pane-header.png) |
| 43 | notice | Notice | `app/native/sources/native-app/design-system/molecules/notice.md` | `app/native/sources/native-app/design-system/molecules/notice.swift` | [dark](./dark/notice.png) |
| 44 | progress-bar | Progress bar | `app/native/sources/native-app/design-system/molecules/progress-bar.md` | `app/native/sources/native-app/design-system/molecules/progress-bar.swift` | [dark](./dark/progress-bar.png) |
| 45 | skeleton-row | Skeleton row | `app/native/sources/native-app/design-system/molecules/skeleton-row.md` | `app/native/sources/native-app/design-system/molecules/skeleton-row.swift` | [dark](./dark/skeleton-row.png) |
| 46 | menu-label | Menu label | `app/native/sources/native-app/design-system/molecules/menu-label.md` | `app/native/sources/native-app/design-system/molecules/menu-label.swift` | [dark](./dark/menu-label.png) |
| 47 | trigger-chrome | Trigger chrome | `app/native/sources/native-app/design-system/atoms/trigger-chrome.md` | `app/native/sources/native-app/design-system/atoms/trigger-chrome.swift` | [dark](./dark/trigger-chrome.png) |
| 48 | card | Card | `app/native/sources/native-app/design-system/organisms/card.md` | `app/native/sources/native-app/design-system/organisms/card.swift` | [dark](./dark/card.png) |
| 49 | selectable-card | Selectable card | `app/native/sources/native-app/design-system/molecules/selectable-card.md` | `app/native/sources/native-app/design-system/molecules/selectable-card.swift` | [dark](./dark/selectable-card.png) |
| 50 | player-controls | Player controls | `app/native/sources/native-app/design-system/organisms/player-controls.md` | `app/native/sources/native-app/design-system/organisms/player-controls.swift` | [dark](./dark/player-controls.png) |
| 51 | list-screen | List screen | `app/native/sources/native-app/design-system/organisms/list-screen.md` | `app/native/sources/native-app/design-system/organisms/list-screen.swift` | [dark](./dark/list-screen.png) |
| 52 | search-highlight | Search highlight | `app/native/sources/native-app/design-system/molecules/search-highlight.md` | `app/native/sources/native-app/design-system/molecules/search-highlight.swift` | [dark](./dark/search-highlight.png) |
| 53 | time-link | Time link | `app/native/sources/native-app/design-system/atoms/time-link.md` | `app/native/sources/native-app/design-system/atoms/time-link.swift` | [dark](./dark/time-link.png) |
| 54 | decision-row | Decision row | `app/native/sources/native-app/design-system/molecules/decision-row.md` | `app/native/sources/native-app/design-system/molecules/decision-row.swift` | [dark](./dark/decision-row.png) |
| 55 | action-item-row | Action item row | `app/native/sources/native-app/design-system/molecules/action-item-row.md` | `app/native/sources/native-app/design-system/molecules/action-item-row.swift` | [dark](./dark/action-item-row.png) |
| 56 | transcript-turn | Transcript turn | `app/native/sources/native-app/design-system/molecules/transcript-turn.md` | `app/native/sources/native-app/design-system/molecules/transcript-turn.swift` | [dark](./dark/transcript-turn.png) |
| 57 | recording-bar | Recording bar | `app/native/sources/native-app/design-system/organisms/recording-bar.md` | `app/native/sources/native-app/design-system/organisms/recording-bar.swift` | [dark](./dark/recording-bar.png) |
| 58 | starting-bar | Starting bar | `app/native/sources/native-app/design-system/molecules/starting-bar.md` | `app/native/sources/native-app/design-system/molecules/starting-bar.swift` | [dark](./dark/starting-bar.png) |
| 59 | block-handle | Block handle | `app/native/sources/native-app/design-system/molecules/block-handle.md` | `app/native/sources/native-app/design-system/molecules/block-handle.swift` | [dark](./dark/block-handle.png) |
| 60 | page-actions | Page actions | `app/native/sources/native-app/design-system/molecules/page-actions.md` | `app/native/sources/native-app/design-system/molecules/page-actions.swift` | [dark](./dark/page-actions.png) |
| 61 | stat-strip | Stat strip | `app/native/sources/native-app/design-system/molecules/stat-strip.md` | `app/native/sources/native-app/design-system/molecules/stat-strip.swift` | [dark](./dark/stat-strip.png) |
| 62 | line-numbered-editor | Line-numbered editor | `app/native/sources/native-app/design-system/molecules/line-numbered-editor.md` | `app/native/sources/native-app/design-system/molecules/line-numbered-editor.swift` | [dark](./dark/line-numbered-editor.png) |
| 63 | sample-notes-preview | Sample notes preview | `app/native/sources/native-app/design-system/molecules/sample-notes-preview.md` | `app/native/sources/native-app/design-system/molecules/sample-notes-preview.swift` | [dark](./dark/sample-notes-preview.png) |
| 64 | sheet-footer | Sheet footer | `app/native/sources/native-app/design-system/molecules/sheet-footer.md` | `app/native/sources/native-app/design-system/molecules/sheet-footer.swift` | [dark](./dark/sheet-footer.png) |
| 65 | capture-mode-switch | Capture mode switch | `app/native/sources/native-app/design-system/molecules/capture-mode-switch.md` | `app/native/sources/native-app/design-system/molecules/capture-mode-switch.swift` | [dark](./dark/capture-mode-switch.png) |
| 66 | update-badge | Update badge | `app/native/sources/native-app/design-system/atoms/update-badge.md` | `app/native/sources/native-app/design-system/atoms/update-badge.swift` | [dark](./dark/update-badge.png) |
| 67 | creation-actions | Creation actions | `app/native/sources/native-app/design-system/molecules/creation-actions.md` | `app/native/sources/native-app/design-system/molecules/creation-actions.swift` | [dark](./dark/creation-actions.png) |
| 68 | stats-line | Stats line | `app/native/sources/native-app/design-system/molecules/stats-line.md` | `app/native/sources/native-app/design-system/molecules/stats-line.swift` | [dark](./dark/stats-line.png) |
| 69 | model-picker-header | Model picker header | `app/native/sources/native-app/design-system/molecules/model-picker-header.md` | `app/native/sources/native-app/design-system/molecules/model-picker-header.swift` | [dark](./dark/model-picker-header.png) |
| 70 | model-uses | Model uses | `app/native/sources/native-app/design-system/molecules/model-uses.md` | `app/native/sources/native-app/design-system/molecules/model-use-list.swift` | [dark](./dark/model-uses.png) |
| 71 | phosphor-icon | Phosphor icon | `app/native/sources/native-app/design-system/atoms/phosphor-icon.md` | `app/native/sources/native-app/design-system/atoms/phosphor-icon.swift` | [dark](./dark/phosphor-icon.png) |
| 72 | shimmer | Shimmer | `app/native/sources/native-app/design-system/atoms/shimmer.md` | `app/native/sources/native-app/design-system/atoms/shimmer.swift` | [dark](./dark/shimmer.png) |
| 73 | disclosure | Disclosure | `app/native/sources/native-app/design-system/molecules/disclosure.md` | `app/native/sources/native-app/design-system/molecules/disclosure.swift` | [dark](./dark/disclosure.png) |
| 74 | activity-row | Activity row | `app/native/sources/native-app/design-system/molecules/activity-row.md` | `app/native/sources/native-app/design-system/molecules/activity-row.swift` | [dark](./dark/activity-row.png) |
| 75 | reasoning | Reasoning | `app/native/sources/native-app/design-system/organisms/reasoning.md` | `app/native/sources/native-app/design-system/organisms/reasoning.swift` | [dark](./dark/reasoning.png) |
| 76 | source-passage | Source passage | `app/native/sources/native-app/design-system/molecules/source-passage.md` | `app/native/sources/native-app/design-system/molecules/source-passage.swift` | [dark](./dark/source-passage.png) |
| 77 | message | Message | `app/native/sources/native-app/design-system/molecules/message.md` | `app/native/sources/native-app/design-system/molecules/message.swift` | [dark](./dark/message.png) |
| 78 | attachment | Attachment | `app/native/sources/native-app/design-system/molecules/attachment.md` | `app/native/sources/native-app/design-system/molecules/attachment.swift` | [dark](./dark/attachment.png) |
| 79 | attachment-preview | Attachment preview | `app/native/sources/native-app/design-system/molecules/attachment-preview.md` | `app/native/sources/native-app/design-system/molecules/attachment-preview.swift` | [dark](./dark/attachment-preview.png) |
| 80 | tool | Tool | `app/native/sources/native-app/design-system/molecules/tool.md` | `app/native/sources/native-app/design-system/molecules/tool.swift` | [dark](./dark/tool.png) |
| 81 | markdown-box | Markdown box | `app/native/sources/native-app/design-system/organisms/markdown-box.md` | `app/native/sources/native-app/design-system/organisms/markdown-layout.swift` | [dark](./dark/markdown-box.png) |
| 82 | markdown-response | Markdown response | `app/native/sources/native-app/design-system/organisms/markdown-response.md` | `app/native/sources/native-app/design-system/organisms/markdown-response.swift` | [dark](./dark/markdown-response.png) |
| 83 | achievement-badge | Achievement badge | `app/native/sources/native-app/design-system/organisms/achievement-badge.md` | `app/native/sources/native-app/design-system/organisms/achievement-card.swift` | [dark](./dark/achievement-badge.png) |
| 84 | achievement-card | Achievement card | `app/native/sources/native-app/design-system/organisms/achievement-card.md` | `app/native/sources/native-app/design-system/organisms/achievement-card.swift` | [dark](./dark/achievement-card.png) |
| 85 | achievement-gallery | Achievement gallery | `app/native/sources/native-app/design-system/organisms/achievement-gallery.md` | `app/native/sources/native-app/design-system/organisms/achievement-card.swift` | [dark](./dark/achievement-gallery.png) |
| 86 | settings-form-skeleton | Settings form skeleton | `app/native/sources/native-app/design-system/organisms/settings-form-skeleton.md` | `app/native/sources/native-app/design-system/organisms/setting-row.swift` | [dark](./dark/settings-form-skeleton.png) |
| 87 | pull-down-button | Pull-down button | `app/native/sources/native-app/design-system/organisms/pull-down-button.md` | `app/native/sources/native-app/design-system/organisms/item-context-menu.swift` | [dark](./dark/pull-down-button.png) |
| 88 | page-bar | Page bar | `app/native/sources/native-app/design-system/molecules/page-bar.md` | `app/native/sources/native-app/design-system/molecules/page-bar.swift` | [dark](./dark/page-bar.png) |
| 89 | detail-pane | Detail pane | `app/native/sources/native-app/design-system/organisms/detail-pane.md` | `app/native/sources/native-app/design-system/organisms/detail-pane.swift` | [dark](./dark/detail-pane.png) |
| 90 | event-card | Event card | `app/native/sources/native-app/design-system/molecules/event-card.md` | `app/native/sources/native-app/design-system/molecules/event-card.swift` | [dark](./dark/event-card.png) |
| 91 | pane-divider | Pane divider | `app/native/sources/native-app/design-system/molecules/pane-divider.md` | `app/native/sources/native-app/design-system/molecules/pane-divider.swift` | [dark](./dark/pane-divider.png) |
| 92 | choice-chip | Choice chip | `app/native/sources/native-app/design-system/molecules/choice-chip.md` | `app/native/sources/native-app/design-system/molecules/choice-chip.swift` | [dark](./dark/choice-chip.png) |

## Tier 2

| # | Gallery | Component | Page | Source | Picture |
|---|---|---|---|---|---|
| 1 | toolbar-tabs | Toolbar tabs | `app/native/sources/native-app/design-system/molecules/toolbar-tabs.md` | `app/native/sources/native-app/design-system/molecules/toolbar-tabs.swift` | [dark](./dark/toolbar-tabs.png) |
| 2 | action-panel | Action panel | `app/native/sources/native-app/design-system/organisms/action-panel.md` | `app/native/sources/native-app/design-system/organisms/action-panel.swift` | [dark](./dark/action-panel.png) |
| 3 | menu-trigger | Menu trigger | `app/native/sources/native-app/design-system/organisms/menu-trigger.md` | `app/native/sources/native-app/design-system/organisms/item-context-menu.swift` | [dark](./dark/menu-trigger.png) |
| 4 | context-menu | Context menu | `app/native/sources/native-app/design-system/organisms/context-menu.md` | `app/native/sources/native-app/design-system/organisms/item-context-menu.swift` | [dark](./dark/context-menu.png) |
| 5 | inline-table-parts | Editable table | `app/native/sources/native-app/design-system/organisms/editable-table.md` | `app/native/sources/native-app/design-system/organisms/editable-table.swift` | [dark](./dark/inline-table-parts.png) |
| 6 | people-parts | Person card | `app/native/sources/native-app/design-system/organisms/person-card.md` | `app/native/sources/native-app/design-system/organisms/person-card.swift` | [dark](./dark/people-parts.png) |
| 7 | date-field | Date field | `app/native/sources/native-app/design-system/organisms/date-field.md` | `app/native/sources/native-app/design-system/organisms/date-field.swift` | [dark](./dark/date-field.png) |
| 8 | calendar | Calendar | `app/native/sources/native-app/design-system/organisms/calendar.md` | `app/native/sources/native-app/design-system/organisms/date-field.swift` | [dark](./dark/calendar.png) |
| 9 | sidebar | Sidebar | `app/native/sources/native-app/design-system/organisms/sidebar.md` | `app/native/sources/native-app/design-system/organisms/sidebar-view.swift` | [dark](./dark/sidebar.png) |
| 10 | sidebar-overlay | Sidebar overlay | `app/native/sources/native-app/design-system/organisms/sidebar-overlay.md` | `app/native/sources/native-app/design-system/organisms/dashboard-sidebar-overlay.swift` | [dark](./dark/sidebar-overlay.png) |
| 11 | setup-steps | Setup steps | `app/native/sources/native-app/design-system/molecules/setup-steps.md` | `app/native/sources/native-app/design-system/molecules/setup-steps.swift` | [dark](./dark/setup-steps.png) |
| 12 | context-rail | Context rail | `app/native/sources/native-app/design-system/organisms/context-rail.md` | `app/native/sources/native-app/design-system/organisms/context-rail.swift` | [dark](./dark/context-rail.png) |
| 13 | notes-toolbar | Notes toolbar | `app/native/sources/native-app/design-system/organisms/notes-toolbar.md` | `app/native/sources/native-app/design-system/organisms/notes-toolbar.swift` | [dark](./dark/notes-toolbar.png) |
| 14 | selection-bubble | Selection bubble | `app/native/sources/native-app/design-system/organisms/selection-bubble.md` | `app/native/sources/native-app/design-system/organisms/selection-bubble.swift` | [dark](./dark/selection-bubble.png) |
| 15 | bar-chart | Bar chart | `app/native/sources/native-app/design-system/organisms/bar-chart.md` | `app/native/sources/native-app/design-system/organisms/bar-chart.swift` | [dark](./dark/bar-chart.png) |
| 16 | calendar-heatmap | Calendar heatmap | `app/native/sources/native-app/design-system/organisms/calendar-heatmap.md` | `app/native/sources/native-app/design-system/organisms/calendar-heatmap.swift` | [dark](./dark/calendar-heatmap.png) |
| 17 | call-notice | Call notice | `app/native/sources/native-app/design-system/organisms/call-notice.md` | `app/native/sources/native-app/design-system/organisms/call-notice.swift` | [dark](./dark/call-notice.png) |
| 18 | meeting-now-overlay | Meeting now overlay | `app/native/sources/native-app/design-system/organisms/meeting-now-overlay.md` | `app/native/sources/native-app/design-system/organisms/meeting-now-overlay.swift` | [dark](./dark/meeting-now-overlay.png) |
| 19 | notch-instruction | Notch instruction | `app/native/sources/native-app/design-system/organisms/notch-instruction.md` | `app/native/sources/native-app/design-system/organisms/notch-instruction.swift` | [dark](./dark/notch-instruction.png) |
| 20 | quill-answer-panel | Quill answer panel | `app/native/sources/native-app/design-system/organisms/quill-answer-panel.md` | `app/native/sources/native-app/design-system/organisms/quill-answer-panel.swift` | [dark](./dark/quill-answer-panel.png) |
| 21 | recording-indicator-style-picker | Recording indicator style picker | `app/native/sources/native-app/design-system/organisms/recording-indicator-style-picker.md` | `app/native/sources/native-app/design-system/organisms/recording-indicator-picker.swift` | [dark](./dark/recording-indicator-style-picker.png) |
| 22 | donut-chart | Donut chart | `app/native/sources/native-app/design-system/organisms/donut-chart.md` | `app/native/sources/native-app/design-system/organisms/donut-chart.swift` | [dark](./dark/donut-chart.png) |
| 23 | meeting-model-control | Meeting model control | `app/native/sources/native-app/design-system/organisms/meeting-model-control.md` | `app/native/sources/native-app/design-system/organisms/meeting-model-control.swift` | [dark](./dark/meeting-model-control.png) |
| 24 | sparkline | Sparkline | `app/native/sources/native-app/design-system/molecules/sparkline.md` | `app/native/sources/native-app/design-system/molecules/sparkline.swift` | [dark](./dark/sparkline.png) |
| 25 | line-chart | Line chart | `app/native/sources/native-app/design-system/organisms/line-chart.md` | `app/native/sources/native-app/design-system/organisms/line-chart.swift` | [dark](./dark/line-chart.png) |
| 26 | folder-tree-row | Folder tree row | `app/native/sources/native-app/design-system/organisms/folder-tree-row.md` | `app/native/sources/native-app/design-system/organisms/folder-tree-row.swift` | [dark](./dark/folder-tree-row.png) |
| 27 | drag-plate | Drag plate | `app/native/sources/native-app/design-system/molecules/drag-plate.md` | `app/native/sources/native-app/design-system/molecules/drag-feedback.swift` | [dark](./dark/drag-plate.png) |
| 28 | drop-outline | Drop outline | `app/native/sources/native-app/design-system/molecules/drop-outline.md` | `app/native/sources/native-app/design-system/molecules/drag-feedback.swift` | [dark](./dark/drop-outline.png) |

## Extra galleries

Shared sheets and earlier renders kept as extras.

| Gallery | Picture |
|---|---|
| button-shapes | [dark](./dark/button-shapes.png) |
| capture-mode-control | [dark](./dark/capture-mode-control.png) |
| chip | [dark](./dark/chip.png) |
| dictation-row | [dark](./dark/dictation-row.png) |
| dictionary-parts | [dark](./dark/dictionary-parts.png) |
| folder-browser-parts | [dark](./dark/folder-browser-parts.png) |
| form-parts | [dark](./dark/form-parts.png) |
| keyed-segments | [dark](./dark/keyed-segments.png) |
| live-transcript-bubbles | [dark](./dark/live-transcript-bubbles.png) |
| meeting-row | [dark](./dark/meeting-row.png) |
| new-feature-badges | [dark](./dark/new-feature-badges.png) |
| page-header | [dark](./dark/page-header.png) |
| phosphor-icons | [dark](./dark/phosphor-icons.png) |
| player | [dark](./dark/player.png) |
| preparation-banner | [dark](./dark/preparation-banner.png) |
| recording-controls | [dark](./dark/recording-controls.png) |
| small-parts | [dark](./dark/small-parts.png) |
| today-card-action-rows-hover | [dark](./dark/today-card-action-rows-hover.png) |
| today-card-action-rows-pressed | [dark](./dark/today-card-action-rows-pressed.png) |
| today-card-action-rows-rest | [dark](./dark/today-card-action-rows-rest.png) |
| transcript-bubbles | [dark](./dark/transcript-bubbles.png) |
