// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Commit
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import TranscriberCore

/// The commit gate. Until the questions and the writing exist it drops every proposal, so a
/// page that can be drawn cannot change a calendar.
@MainActor
final class CalendarScreenCommit: CalendarCommitGate {
    let appState: AppState
    let controller: TranscriberController
    let model: CalendarScreenModel

    init(appState: AppState, controller: TranscriberController, model: CalendarScreenModel) {
        self.appState = appState
        self.controller = controller
        self.model = model
    }

    func submit(_ proposal: CalendarEditProposal) {}

    func undo() {}
}

/// Lines under the head that say what cannot be read or written. Empty until they are built.
struct CalendarScreenNoticeView: View {
    let context: CalendarScreenContext

    var body: some View {
        EmptyView()
    }
}

/// The questions and the undo notice, drawn over the whole page. Empty until they are built.
struct CalendarScreenQuestionView: View {
    let context: CalendarScreenContext

    var body: some View {
        EmptyView()
    }
}

/// The rows of the right click menu of one event, for the grid and the month to hang on their
/// blocks. Empty until the menu is built.
@MainActor
enum CalendarScreenBlockMenu {
    static func sections(for event: UnifiedCalendarEvent, context: CalendarScreenContext) -> [TranscriberActionSection] {
        []
    }
}
