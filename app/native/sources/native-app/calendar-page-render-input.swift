// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Page Render Input
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The invented inputs a fixture render of the Calendar page draws, so no picture reads a
// calendar or a library. The running app never sets them.
import SwiftUI
import TranscriberCore

// MARK: - 1. RENDER INPUT
/// The invented day a reference picture draws, so no picture reads a calendar or a library.
struct CalendarPageRenderInput {
    var now: Date
    var recorded: [MeetingRecord] = []
    var seriesMeetings: [MeetingRecord] = []
    var events: [UnifiedCalendarEvent] = []
    var knownAs: [String: Set<String>] = [:]
    var attendeesByMeeting: [Int64: [String]] = [:]
    var folderNames: [Int64: String] = [:]
    var folderTree: [(id: Int64, parentID: Int64?)] = []
    var playableRecordingPaths: [Int64: String] = [:]
    var joinDefault: MeetingJoinDefaultAction = .joinOnly
    var failures: [String] = []
    var accessNotice: CalendarAccessNotice? = nil
    var monthRecorded: [MeetingRecord] = []
    var monthEvents: [UnifiedCalendarEvent] = []
    /// The keys of the shown events no meeting stands behind, for a picture of the page.
    var plainEventKeys: Set<String> = []
    /// The events the page's switch holds back in the shown range, for a picture of the page.
    var hiddenEventCount = 0

    func inputs() -> CalendarPageInputs {
        CalendarPageInputs(recorded: recorded, seriesMeetings: seriesMeetings, events: events,
                           knownAs: knownAs, attendeesByMeeting: attendeesByMeeting,
                           folderNamesByID: folderNames, folderTree: folderTree,
                           playableRecordingPaths: playableRecordingPaths,
                           joinDefault: joinDefault, failures: failures,
                           plainEventKeys: plainEventKeys)
    }
}

private struct CalendarPageNowKey: EnvironmentKey {
    static let defaultValue: Date? = nil
}

private struct CalendarPageRenderInputKey: EnvironmentKey {
    static let defaultValue: CalendarPageRenderInput? = nil
}

extension EnvironmentValues {
    /// A fixed present moment for the Calendar page in a fixture render.
    var calendarPageNow: Date? {
        get { self[CalendarPageNowKey.self] }
        set { self[CalendarPageNowKey.self] = newValue }
    }
    /// The invented inputs of a fixture render. The running app never sets it.
    var calendarPageRenderInput: CalendarPageRenderInput? {
        get { self[CalendarPageRenderInputKey.self] }
        set { self[CalendarPageRenderInputKey.self] = newValue }
    }
}
