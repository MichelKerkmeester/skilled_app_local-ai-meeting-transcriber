// ───────────────────────────────────────────────────────────────
// MODULE: State Shot Catalog
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Joins the pictures that live outside the shared fixture file, one file per part of the app, so
// two parts can add a picture without editing the same lines.
@testable import TranscriberApp

@MainActor
enum StateShotCatalog {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    static func screens() -> [Shot] {
        let parts: [[Shot]] = [
            FoundationStateShots.screens(),
            MeetingsStateShots.screens(),
            MeetingPageStateShots.screens(),
            MeetingSharingStateShots.screens(),
            NotesStateShots.screens(),
            FloatingStateShots.screens(),
            SettingsStateShots.screens(),
            ModelsStateShots.screens(),
            TemplatesStateShots.screens(),
            LibraryStateShots.screens(),
            InsightsStateShots.screens(),
            ChatSearchStateShots.screens(),
            SetupSheetStateShots.screens(),
            ControlsStateShots.screens(),
            HoverTipStateShots.screens(),
            RowsStateShots.screens(),
            MenusStateShots.screens(),
            FrameStateShots.screens(),
            FormsStateShots.screens(),
            TodayStateShots.screens(),
            DictationsStateShots.screens(),
            RecordingStateShots.screens(),
            NotchStateShots.screens(),
            SidebarStateShots.screens(),
            SystemPanelStateShots.screens(),
            CalendarScreenStateShots.screens(),
            CalendarScreenGridStateShots.screens(),
            CalendarScreenStripMonthShots.screens(),
            CalendarScreenColumnShots.screens(),
            CalendarScreenVisibilityShots.screens(),
            CalendarScreenPanelStateShots.screens(),
            CalendarScreenWriteStateShots.screens() + CalendarScreenReachShots.screens(),
            CalendarScreenNewEventShots.screens(),
            CalendarScreenNotionShots.screens(),
            CalendarScreenAdditionsShots.screens(),
        ]
        return parts.flatMap { $0 }
    }

    static func components() -> [Shot] {
        let parts: [[Shot]] = [
            FoundationStateShots.components(),
            MeetingsStateShots.components(),
            MeetingPageStateShots.components(),
            NotesStateShots.components(),
            FloatingStateShots.components(),
            CalendarStateShots.components(),
            SettingsStateShots.components(),
            ModelsStateShots.components(),
            TemplatesStateShots.components(),
            LibraryStateShots.components(),
            InsightsStateShots.components(),
            ChatSearchStateShots.components(),
            SetupSheetStateShots.components(),
            ControlsStateShots.components(),
            RowsStateShots.components(),
            MenusStateShots.components(),
            FrameStateShots.components(),
            FormsStateShots.components(),
            TodayStateShots.components(),
            DictationsStateShots.components(),
            RecordingStateShots.components(),
            NotchStateShots.components(),
            SidebarStateShots.components(),
            SystemPanelStateShots.components(),
            StateFamilyShots.components(),
        ]
        return parts.flatMap { $0 }.map { shot in
            guard floating.contains(shot.name) else { return shot }
            return floatingOnPageGround.contains(shot.name) ? shot.atActualSizeOnPageGround() : shot.atActualSize()
        }
    }

    /// Every screen and component name the picture catalog can draw. The finder checks its reach
    /// list against this set so a surface cannot stay unvisited without a named reason.
    static var screenNames: Set<String> {
        Set(screens().map(\.name))
    }

    /// The galleries of surfaces that float outside the window and keep their size at every zoom.
    /// A run at another zoom fails when one of them changes by a byte.
    private static let floating: Set<String> = [
        "recording-island-time", "island-paused-clock", "notch-bar-with-panel",
        "notch-instruction-states", "notch-instruction-interaction",
        "call-notice-inactivity", "meeting-prompt",
        "call-notice-kinds",
        "word-suggestion", "permission-guides",        "question-panel",
    ]

    /// The floating galleries whose own view paints no ground, so the catalog lays the page
    /// ground under them. An actual-size canvas paints none of its own.
    private static let floatingOnPageGround: Set<String> = ["question-panel"]
}
