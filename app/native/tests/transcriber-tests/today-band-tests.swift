// ───────────────────────────────────────────────────────────────
// MODULE: Today Band Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import EventKit
import Foundation
import HeadlessPresentationTestSupport
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

/// Stands in for macOS: the access it grants and the events it hands out only with that access.
private final class CalendarStub: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: EKAuthorizationStatus
    private var asked = 0
    let events: [UnifiedCalendarEvent]

    init(_ status: EKAuthorizationStatus, events: [UnifiedCalendarEvent]) {
        stored = status
        self.events = events
    }

    var status: EKAuthorizationStatus { lock.withLock { stored } }
    var requests: Int { lock.withLock { asked } }

    var reader: CalendarReader {
        CalendarReader(
            availableCalendars: { [] },
            upcomingEvents: { _, _, _, _ in self.status == .fullAccess ? self.events : [] },
            accessStatus: { self.status },
            requestAccess: {
                self.lock.withLock {
                    self.asked += 1
                    self.stored = .fullAccess
                }
                return true
            })
    }
}

@Suite("Calendar access in the Today band")
@MainActor
struct TodayBandCalendarTests {
    /// Noon, so an hour either side stays on the same day.
    private let now = Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: Date())!

    private func event(_ id: String, days: Int = 0, hour: Int = 13) -> UnifiedCalendarEvent {
        let day = Calendar.current.date(byAdding: .day, value: days, to: now)!
        let start = Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: day)!
        return UnifiedCalendarEvent(id: id, title: id, startDate: start, endDate: start.addingTimeInterval(1_800),
                                    isAllDay: false, source: .eventKit,
                                    meetingURL: URL(string: "https://meet.example.com/\(id)"))
    }

    private func makeController(_ stub: CalendarStub, accounts: [CalendarAccount] = []) -> TranscriberController {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("today-band-\(UUID().uuidString)", isDirectory: true)
        try? FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let store = DictationStore(databaseURL: root.appendingPathComponent("test.db"))
        try? store.migrateIfNeeded()
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: root, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store,
            configStore: makeTestConfigStore())
        controller.updateConfig { $0.onboardingUseCase = OnboardingUseCase.meetings.rawValue }
        controller.calendarReader = stub.reader
        controller.calendarAccountStore = CalendarAccountStore(defaults: nil, initialAccounts: accounts)
        return controller
    }

    private func overview(_ controller: TranscriberController) -> TodayOverview {
        TodayOverviewLogic.overview(meetings: [], upcoming: controller.appState.todayBandEvents, now: now, calendar: .current)
    }

    @Test("Without access the row names what is missing and offers the one way to mend it", arguments: [
        (EKAuthorizationStatus.notDetermined, MeetingsCopy.TodayOverview.calendarAccessNotGiven,
         MeetingsCopy.TodayOverview.allowAccess),
        (.denied, MeetingsCopy.TodayOverview.calendarAccessOff, MeetingsCopy.TodayOverview.openSystemSettings),
        (.restricted, MeetingsCopy.TodayOverview.calendarAccessOff, MeetingsCopy.TodayOverview.openSystemSettings),
        (.writeOnly, MeetingsCopy.TodayOverview.calendarAccessAddOnly, MeetingsCopy.TodayOverview.openSystemSettings),
    ])
    func noAccess(status: EKAuthorizationStatus, message: String, action: String) async {
        let controller = makeController(CalendarStub(status, events: [event("sync")]))
        await controller.refreshUpcomingCalendarEvents()
        #expect(controller.appState.calendarAccessNotice == CalendarAccessNotice(message: message, action: action))
        #expect(overview(controller).statusLine(calendar: controller.appState.calendarAccess)
            == MeetingsCopy.TodayOverview.nothingRecordedToday)
        #expect(overview(controller).closingLine(calendar: controller.appState.calendarAccess) == nil)
    }

    @Test("Nothing is claimed before the calendar was read")
    func beforeTheFirstRead() {
        let controller = makeController(CalendarStub(.denied, events: []))
        #expect(controller.appState.calendarAccessNotice == nil)
        #expect(overview(controller).closingLine(calendar: controller.appState.calendarAccess) == nil)
    }

    @Test("A closed row stays closed, also after a restart, and a dictation-only setup never sees it")
    func closedRow() async throws {
        let controller = makeController(CalendarStub(.denied, events: []))
        await controller.refreshUpcomingCalendarEvents()
        #expect(controller.appState.calendarAccessNotice != nil)
        controller.updateConfig { $0.showCalendarAccessRow = false }
        #expect(controller.appState.calendarAccessNotice == nil)
        let saved = try JSONEncoder().encode(controller.config)
        #expect(try JSONDecoder().decode(AppConfig.self, from: saved).showCalendarAccessRow == false)
        #expect(try JSONDecoder().decode(AppConfig.self, from: Data("{}".utf8)).showCalendarAccessRow)

        controller.updateConfig {
            $0.showCalendarAccessRow = true
            $0.onboardingUseCase = OnboardingUseCase.dictation.rawValue
        }
        #expect(controller.appState.calendarAccessNotice == nil)
    }

    @Test("The button asks while macOS still asks, and the events appear without a restart")
    func grant() async {
        let stub = CalendarStub(.notDetermined, events: [event("sync", days: 1)])
        let controller = makeController(stub)
        var opened = 0
        controller.openCalendarPrivacy = { opened += 1 }
        await controller.refreshUpcomingCalendarEvents()
        #expect(overview(controller).cards.isEmpty)

        await controller.grantCalendarAccess()

        #expect(stub.requests == 1)
        #expect(opened == 0)
        #expect(controller.appState.calendarAccessNotice == nil)
        #expect(controller.appState.todayBandEvents.map(\.id) == ["sync"])
    }

    @Test("The button opens System Settings when macOS no longer asks",
          arguments: [EKAuthorizationStatus.denied, .restricted, .writeOnly])
    func openSettings(status: EKAuthorizationStatus) async {
        let stub = CalendarStub(status, events: [])
        let controller = makeController(stub)
        var opened = 0
        controller.openCalendarPrivacy = { opened += 1 }

        await controller.grantCalendarAccess()

        #expect(opened == 1)
        #expect(stub.requests == 0)
    }

    @Test("A connected account that answers needs no access from macOS, and one that fails does not count")
    func connectedAccount() async {
        let account = CalendarAccount(id: "google:a@example.com", email: "a@example.com", provider: .google)
        let controller = makeController(CalendarStub(.denied, events: []), accounts: [account])
        let meeting = event("remote", days: 1)
        controller.calendarAccountFetcher = { _, _, _ in CalendarAccountFetchResult(events: [meeting]) }
        await controller.refreshUpcomingCalendarEvents()
        #expect(controller.appState.calendarAccessNotice == nil)
        #expect(controller.appState.todayBandEvents.map(\.id) == ["remote"])
        controller.calendarAccountFetcher = { _, _, _ in throw URLError(.userAuthenticationRequired) }
        await controller.refreshUpcomingCalendarEvents()
        #expect(controller.appState.calendarAccessNotice?.message == MeetingsCopy.TodayOverview.calendarAccessOff)
    }

    @Test("With nothing left today the band names the next meeting of the coming days, outside the reminder window")
    func nextOfTheComingDays() async {
        let stub = CalendarStub(.fullAccess, events: [event("far", days: 2), event("early", days: 1, hour: 9)])
        let controller = makeController(stub)
        await controller.refreshUpcomingCalendarEvents()
        #expect(controller.appState.upcomingCalendarEvents.isEmpty)
        #expect(overview(controller).isEmpty)
        #expect(overview(controller).closingLine(calendar: controller.appState.calendarAccess)?
            .hasPrefix(MeetingsCopy.TodayOverview.nextPrefix + "early, " + MeetingsCopy.TodayOverview.tomorrowWord + " ")
            == true)

        controller.appState.hiddenCalendarEventIDs = ["early"]
        #expect(overview(controller).nextLine?
            .hasPrefix(MeetingsCopy.TodayOverview.nextPrefix + "far, ") == true)
        controller.appState.hiddenCalendarEventIDs = ["early", "far"]
        #expect(overview(controller).nextLine == nil)
    }

    @Test("A finished day without another meeting says so, and only with a readable calendar")
    func closingWords() {
        let done = ListFixture.meeting(1, "Standup", start: ListFixture.date(hour: 9))
        let day = TodayOverviewLogic.overview(meetings: [done], upcoming: [], now: ListFixture.now, calendar: ListFixture.calendar)
        #expect(day.closingLine(calendar: CalendarAccessSnapshot(status: .fullAccess, accountReadable: false))
            == MeetingsCopy.TodayOverview.noMoreMeetingsToday)
        #expect(day.closingLine(calendar: CalendarAccessSnapshot(status: .denied, accountReadable: true))
            == MeetingsCopy.TodayOverview.noMoreMeetingsToday)
        #expect(day.closingLine(calendar: CalendarAccessSnapshot(status: .denied, accountReadable: false)) == nil)
        #expect(day.closingLine(calendar: nil) == nil)
    }
}
