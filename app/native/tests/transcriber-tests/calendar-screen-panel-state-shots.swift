// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Panel State Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pictures of the right panel of the new Calendar page, drawn on the page without the side
// nav rail, at 1440 and 1024 point windows and at 100 and 150 percent. The smallest window's
// picture is the covering panel alone at the page width. Everything is invented.
import Foundation
import SwiftUI
import TranscriberCore
@testable import TranscriberApp

@MainActor
enum CalendarScreenPanelStateShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    private struct Variant {
        let name: String
        let state: String
        let input: CalendarPageRenderInput
        var content: CalendarScreenPanelContent = .idle
        /// The idle panel of a narrow window stands only after a press on its button.
        var pressed = false
        var readOnly = false
        /// The smallest window, where the panel covers the page.
        var covers = false
    }

    static func screens() -> [Shot] {
        let zooms: [(String, TranscriberZoomStep)] = [("", .percent100), ("-150", .percent150)]
        return variants().flatMap { variant in
            zooms.flatMap { suffix, zoom -> [Shot] in
                let rail = 68 * zoom.factor
                if variant.covers {
                    return [shot(variant, "calendar-screen-panel-\(variant.name)\(suffix)",
                                 NSSize(width: 520 - rail, height: 600), zoom)]
                }
                return [(1440.0, 900.0, ""), (1024.0, 700.0, "-1024")].map { width, height, narrow in
                    shot(variant, "calendar-screen-panel-\(variant.name)\(narrow)\(suffix)",
                         NSSize(width: width - rail, height: height), zoom)
                }
            }
        }
    }

    private static func shot(_ variant: Variant, _ name: String, _ size: NSSize, _ zoom: TranscriberZoomStep) -> Shot {
        Shot(name: name, state: variant.state, size: size, zoom: zoom,
             prepare: { fixture in prepare(fixture, variant) },
             view: { fixture in
                 let model = CalendarScreenModel(store: nil)
                 model.choose(variant.content)
                 // Only a 1440 point window at 100 percent has room to show the idle panel unasked.
                 if variant.pressed, zoom != .percent100 || size.width < 1_200 { model.showPanel() }
                 let page = variant.covers
                     ? AnyView(panel(fixture, variant, model))
                     : AnyView(CalendarScreen(appState: fixture.appState, controller: fixture.controller, model: model))
                 return AnyView(page
                     .environment(\.calendarPageNow, variant.input.now)
                     .environment(\.calendarPageRenderInput, variant.input))
             })
    }

    private static func panel(_ fixture: Fixture, _ variant: Variant, _ model: CalendarScreenModel) -> some View {
        let context = CalendarScreenContext(
            appState: fixture.appState, controller: fixture.controller, model: model,
            gate: CalendarScreenCommit(appState: fixture.appState, controller: fixture.controller, model: model),
            span: CalendarScreenSpan.make(mode: .week, anchor: variant.input.now, gridWidth: 900, calendar: .current),
            data: CalendarScreenData(inputs: variant.input.inputs(), recordedLanded: true, eventsLanded: true),
            now: variant.input.now)
        return CalendarScreenPanelView(context: context)
            .background(TranscriberTheme.backgroundRaised)
    }

    private static func prepare(_ fixture: Fixture, _ variant: Variant) {
        let accounts = [
            CalendarAccount(id: "work", email: "alex@example.com", provider: .google),
            CalendarAccount(id: "other", email: "alex@quillet.example", provider: .google),
        ]
        fixture.controller.calendarAccountStore = CalendarAccountStore(defaults: nil, initialAccounts: accounts)
        fixture.controller.calendarWriteConsentStore = CalendarWriteConsentStore(
            defaults: nil, initialConsent: variant.readOnly ? [:] : ["work": true, "other": true])
        fixture.controller.refreshCalendarAccounts()
        // The calendars the events of these pictures name, so the column lists them by name.
        fixture.controller.calendarAnswers.setCalendars([
            CalendarAccountCalendar(id: "team", accountID: "work", name: "Team", isPrimary: true,
                                    colorHex: "#4DB8FF", accessRole: "writer", onlineMeetingProvider: "hangoutsMeet"),
        ], for: "work")
        fixture.controller.calendarAnswers.setCalendars([
            CalendarAccountCalendar(id: "calendar", accountID: "other", name: "Calendar", isPrimary: true,
                                    colorHex: "#A78BFA", accessRole: "writer", onlineMeetingProvider: nil),
            CalendarAccountCalendar(id: "launches", accountID: "other", name: "Launches", isPrimary: false,
                                    colorHex: "#FACC15", accessRole: "writer", onlineMeetingProvider: nil),
        ], for: "other")
        fixture.appState.availableEventKitCalendars = []
        fixture.appState.selectedTab = .calendar
        fixture.appState.calendarPageDay = Calendar.current.startOfDay(for: variant.input.now)
        fixture.appState.usesCalendarScreen = true
    }

    private static func date(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private static func meeting(_ id: Int64, _ title: String, day: Int, hour: Int, minute: Int = 0,
                                minutes: Double = 30, notes: String = "", eventID: String? = nil,
                                series: String? = nil, status: MeetingStatus = .completed) -> MeetingRecord {
        let occurrence = series.map {
            CalendarOccurrenceReference(provider: .googleCalendar, calendarID: "team",
                                        eventID: eventID ?? "earlier-\(id)", seriesID: $0,
                                        originalStartTime: date(day, hour, minute))
        }
        return MeetingRecord(
            id: id, title: title, startTime: ISO8601DateFormatter().string(from: date(day, hour, minute)),
            durationSeconds: minutes * 60, rawTranscript: "", formattedNotes: notes, wordCount: 0, folderID: 1,
            calendarEventID: eventID, calendarOccurrence: occurrence, micAudioPath: nil, systemAudioPath: nil,
            status: status)
    }

    private static func guest(_ name: String, _ response: CalendarEventResponse, organizer: Bool = false,
                              optional: Bool = false, isSelf: Bool = false) -> CalendarEventGuest {
        CalendarEventGuest(email: "\(name.lowercased().replacingOccurrences(of: " ", with: "."))@example.com",
                           name: name, response: response, isSelf: isSelf, isOrganizer: organizer,
                           isOptional: optional)
    }

    private static func event(
        _ id: String, _ title: String, day: Int, hour: Int, minute: Int = 0, minutes: Double = 60,
        calendarName: String = "Team", hex: String = "#4DB8FF", response: CalendarEventResponse? = nil,
        series: String? = nil, guests: [CalendarEventGuest] = [], location: String? = nil, account: String = "work"
    ) -> UnifiedCalendarEvent {
        var event = UnifiedCalendarEvent(
            id: id, title: title, startDate: date(day, hour, minute),
            endDate: date(day, hour, minute).addingTimeInterval(minutes * 60), isAllDay: false,
            source: .googleCalendar, calendarID: "team")
        event.accountID = account
        event.calendarName = calendarName
        event.calendarColorHex = hex
        event.meetingURL = URL(string: "https://meet.google.com/aaa-bbbb-ccc")
        event.htmlLink = URL(string: "https://calendar.example.com/\(id)")
        event.myResponse = response
        event.guests = guests
        event.location = location
        event.canModify = response == nil || response == .accepted
        if let series {
            event.isRecurring = true
            event.repeatRule = CalendarRepeatRule(frequency: .weekly, weekdays: [.init(day: 5)])
            event.calendarOccurrence = CalendarOccurrenceReference(
                provider: .googleCalendar, calendarID: "team", eventID: id, seriesID: series,
                originalStartTime: date(day, hour, minute))
        }
        return event
    }

    private static func notes(_ summary: String, _ tasks: [String]) -> String {
        "## Summary\n\(summary)\n\n## Action items\n" + tasks.map { "- [ ] \($0)" }.joined(separator: "\n")
    }

    private static func variants() -> [Variant] {
        var zorvaneEvent = event("zorvane", "Zorvane quarterly planning", day: 10, hour: 9, minute: 53, minutes: 70,
                                 response: .accepted, guests: [guest("Sam Lee", .accepted),
                                                               guest("Jordan Vale", .accepted),
                                                               guest("Riley Hart", .accepted, organizer: true)])
        zorvaneEvent.reminders = [CalendarReminder(minutesBefore: 10)]
        let weekly = event("weekly", "Quillet weekly sync", day: 10, hour: 14, minutes: 45,
                           calendarName: "Calendar", hex: "#A78BFA", response: .accepted, series: "quillet",
                           guests: [guest("Sam Lee", .accepted), guest("Jordan Vale", .accepted),
                                    guest("Avery Cole", .needsAction)], account: "other")
        let orvel = event("orvel", "Orvel partner check", day: 11, hour: 14, calendarName: "Launches",
                          hex: "#FACC15", response: .needsAction, series: "orvel",
                          guests: [guest("Riley Hart", .accepted, organizer: true),
                                   guest("Alex", .needsAction, isSelf: true),
                                   guest("Avery Cole", .tentative, optional: true)],
                          location: "Room 4, second floor", account: "other")
        let lunch = event("lunch", "Vendor lunch", day: 11, hour: 12, calendarName: "Launches", hex: "#FACC15",
                          response: .declined, guests: [guest("Riley Hart", .accepted, organizer: true),
                                                        guest("Alex", .declined, isSelf: true),
                                                        guest("Avery Cole", .tentative, optional: true)],
                          location: "Room 4, second floor", account: "other")
        let recorded = meeting(2, "Zorvane quarterly planning", day: 10, hour: 9, minute: 53, minutes: 70,
                               notes: notes("The team kept the March date. Riley owns the pricing draft. "
                                            + "The pilot starts with two customers.",
                                            ["Share the budget sheet", "Book the review room"]),
                               eventID: "zorvane")
        let base = [
            recorded,
            meeting(1, "Quillet weekly sync", day: 3, hour: 14,
                    notes: notes("We chose the second layout.", ["Send the second layout to Jordan",
                                                                 "Cut one line from the header",
                                                                 "Check the header in a small window"]),
                    series: "quillet"),
            meeting(3, "Telodo roadmap sync", day: 7, hour: 16, minute: 45, minutes: 45,
                    notes: notes("The roadmap holds.", ["Write the release note"])),
            meeting(4, "Orvel budget review", day: 9, hour: 14,
                    notes: notes("Orvel asked for a smaller first order.", []), series: "orvel"),
        ]
        func input(live: Bool = false) -> CalendarPageRenderInput {
            var input = CalendarPageRenderInput(now: date(10, 13, 35))
            input.recorded = base
            if live {
                input.recorded.append(meeting(9, "Team standup", day: 10, hour: 13, minute: 30, status: .recording))
            }
            input.events = [zorvaneEvent, weekly, orvel, lunch]
            input.attendeesByMeeting = [2: ["Sam Lee", "Jordan Vale", "Riley Hart"]]
            input.folderNames = [1: "Zorvane"]
            input.folderTree = [(id: 1, parentID: nil)]
            input.playableRecordingPaths = [2: "/invented/zorvane.m4a"]
            input.joinDefault = .joinAndRecord
            return input
        }
        func chosen(_ event: UnifiedCalendarEvent) -> CalendarScreenPanelContent {
            .block(.event(CalendarAnswers.key(event)))
        }
        let draft = CalendarScreenDraft(slot: CalendarEditSlot(start: date(11, 16), end: date(11, 17)))
        return [
            Variant(name: "idle", state: "Nothing chosen: the next meeting, last time, open tasks and the week",
                    input: input(), pressed: true),
            Variant(name: "live", state: "Nothing chosen while a recording runs: its card stands first",
                    input: input(live: true), pressed: true),
            Variant(name: "recorded", state: "A recorded meeting chosen: open, play, summary and open tasks",
                    input: input(), content: .block(.meeting(2))),
            Variant(name: "invite", state: "An open invitation chosen: the answer, guests and last time",
                    input: input(), content: chosen(orvel)),
            Variant(name: "declined", state: "A declined invitation chosen", input: input(), content: chosen(lunch)),
            Variant(name: "readonly", state: "A new time on a view only account: allow editing, the time kept",
                    input: input(), content: .draft(draft), readOnly: true),
            Variant(name: "day", state: "A day chosen in the month: its meetings and events as a list",
                    input: input(), content: .day(date(10, 0))),
            Variant(name: "minpanel", state: "The smallest window: the coming meeting covers the page",
                    input: input(), content: chosen(weekly), covers: true),
        ]
    }
}
