// ───────────────────────────────────────────────────────────────
// MODULE: Today State Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pictures of the states of the Today band, for the screenshot reference. Every
// name, title and address in them is invented.
import SwiftUI
import TranscriberCore
@testable import TranscriberApp

@MainActor
enum TodayStateShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    static func screens() -> [Shot] { [] }

    static func components() -> [Shot] {
        [
            shot("today-band-two-long-titles", "A 452 point pane with two cards on the hour axis whose long titles end in an ellipsis",
                 meetings: [meeting(1, "Vantor budget review", hour: 8, minute: 53, status: .processing),
                            meeting(2, "Halvik launch standup", hour: 10, status: .recording)],
                 width: 452),
            shot("today-band-interrupted", "The Today band with a recording that has no end, a processing and a failed meeting and one coming up, while nothing records",
                 meetings: [meeting(1, "Quillet standup", hour: 8, status: .recording),
                            meeting(2, "Vantor budget review", hour: 9, status: .processing),
                            meeting(3, "Design handover", hour: 9, minute: 30, status: .failed)],
                 events: 1),
            shot("today-band-many", "The Today timeline with nine meetings coming up: lanes of cards, a +N control where a lane is full, and the sideways arrows",
                 events: 9),
            shot("today-band-one-row", "The Today timeline at one row: one lane of cards ending before the next start, with Next and its Join in the header",
                 meetings: [meeting(1, "Zorvane quarterly planning", hour: 9, status: .completed),
                            meeting(2, "Halvik launch standup", hour: 10, minute: 45, status: .completed)],
                 events: 1, rows: 1),
            shot("today-band-held", "The Today timeline with its lower edge held for one row: the line across the edge, the up and down pointer and the 1 row plate",
                 meetings: [meeting(1, "Zorvane quarterly planning", hour: 9, status: .completed),
                            meeting(2, "Halvik launch standup", hour: 10, minute: 45, status: .completed)],
                 events: 1, preview: .oneRow),
            shot("today-band-paused", "The live card of a paused meeting: Paused in amber on its second line, the recorded length standing still",
                 meetings: [meeting(1, "Quillet standup", hour: 10, status: .recording)],
                 events: 1, recordingID: 1, isPaused: true),
            shot("today-band-mode-switch", "A capture mode switch in flight is not drawn on the card face: the mode stands in the card menu and in the folded header glyph menu",
                 meetings: [meeting(1, "Quillet standup", hour: 10, status: .recording)],
                 events: 1, recordingID: 1, isSwitchingMode: true),
            shot("today-band-folded-long-title", "The folded header under a long next title: Today, the date and the counts, then Next with its title, start and wait, the model and capture glyph menus, Join and the caret",
                 events: 2, foldedTitle: "Quarterly planning review with the whole Vantor launch group"),
            shot("today-band-folded-recording", "The folded header while a meeting records: Next with Join only and the capture and model glyph menus before it, the reason in the title tooltip",
                 meetings: [meeting(1, "Quillet standup", hour: 10, status: .recording)],
                 events: 3, recordingID: 1, foldedTitle: "Quillet weekly sync"),
            shot("today-band-finished-only", "The Today timeline on a day with finished meetings only: the disclosure stands in the header and the finished meetings stand on the strip",
                 meetings: [meeting(1, "Quillet standup", hour: 8, status: .completed),
                            meeting(2, "Vantor budget review", hour: 8, minute: 30, status: .completed)]),
            shot("today-band-next-day", "Nothing left today under a long title tomorrow: the header keeps the date and the time and cuts the name",
                 meetings: [meeting(1, "Quillet standup", hour: 8, status: .completed),
                            meeting(2, "Vantor budget review", hour: 8, minute: 30, status: .completed)],
                 nextDayTitle: "Quarterly planning review with the whole Vantor launch group"),
        ]
    }

    private static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()

    private static func date(_ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: 15, hour: hour, minute: minute))!
    }

    /// A recording that stands paused after the given recorded seconds.
    private static func paused(after seconds: TimeInterval, from start: Date) -> MeetingRecordedTime {
        var recorded = MeetingRecordedTime(startedAt: start)
        recorded.setPaused(true, at: start.addingTimeInterval(seconds))
        return recorded
    }

    private static func meeting(_ id: Int64, _ title: String, hour: Int, minute: Int = 0,
                                status: MeetingStatus) -> MeetingRecord {
        MeetingRecord(id: id, title: title, startTime: ISO8601DateFormatter().string(from: date(hour, minute)),
                      durationSeconds: 1_800, rawTranscript: "", formattedNotes: "", wordCount: 0,
                      folderID: nil, calendarEventID: nil, status: status)
    }

    /// The folded header models under an invented title, with a hosted final model so its
    /// glyph menu has a name to read.
    private static func foldedModels() -> MeetingModelMenu {
        MeetingModelMenu(
            scope: .upcomingEvent, final: .mistral, live: .off, hasOwnChoice: true,
            defaultFinal: .local(.parakeetMultilingual), defaultLive: .off,
            finalOptions: MeetingModelCatalog.finalOptions(compatible: [.parakeetMultilingual],
                                                           isDownloaded: { _ in true }, mistral: .ready, languages: []),
            liveOptions: MeetingModelCatalog.liveOptions(availableIDs: [], finalModelHasPreview: true,
                                                         mistral: .ready, languages: []),
            needsConsent: false)
    }

    private static func shot(_ name: String, _ state: String, meetings: [MeetingRecord] = [], events: Int = 0,
                             isCompact: Bool = false, recordingID: Int64? = nil, isPaused: Bool = false,
                             isSwitchingMode: Bool = false, foldedTitle: String? = nil,
                             nextDayTitle: String? = nil, width: CGFloat = 620, rows: Int = 2,
                             preview: TodayTimelineStop? = nil) -> Shot {
        .init(name: name, state: state, fitWidth: width, view: { _ in
            var upcoming = (0..<events).map { index in
                let start = date(13).addingTimeInterval(Double(index) * 2_400)
                return UnifiedCalendarEvent(id: "today-shot-\(index)", title: "Fixture review \(index + 1)",
                                            startDate: start, endDate: start.addingTimeInterval(1_800),
                                            isAllDay: false, source: .eventKit,
                                            meetingURL: URL(string: "https://meet.example.com/fixture"))
            }
            if let nextDayTitle {
                let start = date(9, 30).addingTimeInterval(86_400)
                upcoming.append(UnifiedCalendarEvent(id: "today-shot-next-day", title: nextDayTitle,
                                                     startDate: start, endDate: start.addingTimeInterval(1_800),
                                                     isAllDay: false, source: .eventKit, meetingURL: nil))
            }
            if let foldedTitle, !upcoming.isEmpty {
                let first = upcoming[0]
                upcoming[0] = UnifiedCalendarEvent(id: first.id, title: foldedTitle, startDate: first.startDate,
                                                   endDate: first.endDate, isAllDay: false, source: first.source,
                                                   meetingURL: first.meetingURL)
            }
            let now = date(10, 30)
            let overview = TodayOverviewLogic.overview(meetings: meetings, upcoming: upcoming, now: now, calendar: calendar)
            return AnyView(TodayOverviewBand(
                overview: overview,
                now: now,
                selection: nil,
                recordingID: recordingID,
                isPaused: isPaused,
                recordedTime: isPaused ? paused(after: 1_204, from: date(10)) : nil,
                columns: TodayOverviewBand.columns(forWidth: width),
                rowAction: { card in
                    TodayCardActionLogic.resolve(kind: card.kind, hasMeetingURL: card.event?.meetingURL != nil,
                                                 joinDefault: .joinAndRecord, isRecordingBusy: recordingID != nil)
                },
                captureMode: { card in
                    if case .recorded = card.kind { return nil }
                    return TodayCardCaptureMode(mode: .call, isSwitching: isSwitchingMode)
                },
                isCompact: isCompact,
                isFolded: foldedTitle != nil,
                storedRows: rows,
                onToggleFold: {},
                onSetStop: { _ in },
                foldedCaptureMode: foldedTitle != nil ? .call : nil,
                onSelectFoldedCaptureMode: { _ in },
                foldedModels: foldedTitle != nil ? foldedModels() : nil,
                foldedExplanation: recordingID != nil && foldedTitle != nil
                    ? "Quillet standup is recording. Joining opens the call without transcription." : nil,
                onSelect: { _ in },
                onActivate: { _ in },
                onRunRowAction: { _, _ in },
                onToggleFinished: {}
            )
            .background(TranscriberTheme.backgroundBase)
            .environment(\.meetingsTodayTimelinePreview, preview))
        }, canvas: .sheet)
    }
}
