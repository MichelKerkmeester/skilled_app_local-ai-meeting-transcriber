# Organisms

The largest parts of the design system, placed whole on a page.

## What belongs here

- A bar, a panel, a table or another part a page places whole.
- An organism may use molecules, atoms and tokens.

## Parts

<!-- component-pages:folder-list:start -->
- [`action-bar.md`](action-bar.md): Action bar (`TranscriberActionBar`) in `action-bar.swift`.
- [`setting-control.md`](setting-control.md): Setting control (`TranscriberSettingControl`) in `setting-control.swift`.
- [`settings-form-skeleton.md`](settings-form-skeleton.md): Settings form skeleton (`SettingsFormSkeleton`) in `setting-row.swift`.
- [`action-panel.md`](action-panel.md): Action panel (`TranscriberActionPanel`) in `action-panel.swift`.
- [`pull-down-button.md`](pull-down-button.md): Pull-down button (`TranscriberMenuButton`) in `item-context-menu.swift`.
- [`meeting-model-control.md`](meeting-model-control.md): Meeting model control (`MeetingModelControl`) in `meeting-model-control.swift`.
- [`menu-trigger.md`](menu-trigger.md): Menu trigger (`TranscriberMenuTrigger`) in `item-context-menu.swift`.
- [`context-menu.md`](context-menu.md): Context menu (`TranscriberItemContextMenuPresenter`) in `item-context-menu.swift`.
- [`editable-table.md`](editable-table.md): Editable table (`TranscriberEditableTable`) in `editable-table.swift`.
- [`sort-chip.md`](sort-chip.md): Sort chip (`TranscriberSortChip`) in `sort-chip.swift`.
- [`folder-tile.md`](folder-tile.md): Folder tile (`FolderTile`) in `meetings-folder-browser.swift`.
- [`folder-tree-row.md`](folder-tree-row.md): Folder tree row (`TranscriberFolderTreeRow`) in `folder-tree-row.swift`.
- [`path-bar.md`](path-bar.md): Path bar (`TranscriberPathBar`) in `path-bar.swift`.
- [`avatar-stack.md`](avatar-stack.md): Avatar stack (`TranscriberAvatarStack`) in `person-card.swift`.
- [`person-card.md`](person-card.md): Person card (`TranscriberPersonCard`) in `person-card.swift`.
- [`pop-up-button.md`](pop-up-button.md): Pop-up button (`TranscriberPopUpButton`) in `menu-panel.swift`.
- [`date-field.md`](date-field.md): Date field (`TranscriberDateField`) in `date-field.swift`.
- [`calendar.md`](calendar.md): Calendar (`TranscriberCalendarPanelView`) in `date-field.swift`.
- [`sidebar.md`](sidebar.md): Sidebar (`SidebarView`) in `sidebar-view.swift`.
- [`sidebar-overlay.md`](sidebar-overlay.md): Sidebar overlay (`DashboardSidebarOverlay`) in `dashboard-sidebar-overlay.swift`.
- [`panel-button.md`](panel-button.md): Panel button (`TranscriberPanelButton`) in `item-context-menu.swift`.
- [`detail-pane.md`](detail-pane.md): Detail pane (`TranscriberDetailPane`) in `detail-pane.swift`.
- [`side-panel.md`](side-panel.md): Side panel (`TranscriberSidePanel`) in `side-panel.swift`.
- [`card.md`](card.md): Card (`TranscriberCard`) in `card.swift`.
- [`player-controls.md`](player-controls.md): Player controls (`TranscriberPlayerControls`) in `player-controls.swift`.
- [`list-screen.md`](list-screen.md): List screen (`TranscriberListScreen`) in `list-screen.swift`.
- [`recording-bar.md`](recording-bar.md): Recording bar (`TranscriberRecordingBar`) in `recording-bar.swift`.
- [`context-rail.md`](context-rail.md): Context rail (`TranscriberContextRail`) in `context-rail.swift`.
- [`notes-toolbar.md`](notes-toolbar.md): Notes toolbar (`TranscriberNotesToolbar`) in `notes-toolbar.swift`.
- [`selection-bubble.md`](selection-bubble.md): Selection bubble (`TranscriberSelectionBubble`) in `selection-bubble.swift`.
- [`bar-chart.md`](bar-chart.md): Bar chart (`TranscriberBarChart`) in `bar-chart.swift`.
- [`line-chart.md`](line-chart.md): Line chart (`TranscriberLineChart`) in `line-chart.swift`.
- [`calendar-heatmap.md`](calendar-heatmap.md): Calendar heatmap (`TranscriberCalendarHeatmap`) in `calendar-heatmap.swift`.
- [`donut-chart.md`](donut-chart.md): Donut chart (`TranscriberDonutChart`) in `donut-chart.swift`.
- [`achievement-badge.md`](achievement-badge.md): Achievement badge (`AchievementBadge`) in `achievement-card.swift`.
- [`achievement-card.md`](achievement-card.md): Achievement card (`AchievementCard`) in `achievement-card.swift`.
- [`achievement-gallery.md`](achievement-gallery.md): Achievement gallery (`AchievementGallery`) in `achievement-card.swift`.
- [`call-notice.md`](call-notice.md): Call notice (`TranscriberCallNotice`) in `call-notice.swift`.
- [`meeting-now-overlay.md`](meeting-now-overlay.md): Meeting now overlay (`MeetingNowOverlay`) in `meeting-now-overlay.swift`.
- [`notch-instruction.md`](notch-instruction.md): Notch instruction (`NotchLiveInstructionView`) in `notch-instruction.swift`.
- [`quill-answer-panel.md`](quill-answer-panel.md): Quill answer panel (`QuillAssistantView`) in `quill-answer-panel.swift`.
- [`recording-indicator-style-picker.md`](recording-indicator-style-picker.md): Recording indicator style picker (`RecordingIndicatorStylePicker`) in `recording-indicator-picker.swift`.
- [`reasoning.md`](reasoning.md): Reasoning (`TranscriberReasoning`) in `reasoning.swift`.
- [`markdown-box.md`](markdown-box.md): Markdown box (`TranscriberMarkdownBox`) in `markdown-layout.swift`.
- [`markdown-response.md`](markdown-response.md): Markdown response (`TranscriberMarkdownResponse`) in `markdown-response.swift`.
<!-- component-pages:folder-list:end -->

## Helpers without a page

- `markdown-block.swift`: Parses Markdown into blocks and draws nothing. The [Markdown box](markdown-box.md) and [Markdown response](markdown-response.md) pages cover the blocks drawn from it.
