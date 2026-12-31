// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Visibility Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The page's own choices: the rules stand in table tests, a page test only for what a person
// sees. Every calendar read only while shown, the switch with its stored choice and migration,
// the kept list, the named and plain keys, the hidden count from the page's own read, a plain
// event's look, and the readers that keep reading the Settings choice alone. Invented only.
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberApp
@MainActor
@Suite("Calendar screen visibility", .serialized)
struct CalendarScreenVisibilityTests {
    private static func date(_ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private static func event(_ id: String, title: String = "Invented sync", day: Int = 10, hour: Int = 14,
                              minute: Int = 0, calendarID: String? = "home", link: String? = nil,
                              allDay: Bool = false) -> UnifiedCalendarEvent {
        UnifiedCalendarEvent(id: id, title: title, startDate: allDay ? date(day) : date(day, hour, minute),
            endDate: allDay ? date(day + 1) : date(day, hour, minute).addingTimeInterval(3_600),
            isAllDay: allDay, source: .eventKit, calendarID: calendarID, meetingURL: link.flatMap(URL.init(string:)))
    }

    private static func store() -> UserDefaults {
        let name = "calendar-visibility-\(UUID().uuidString)"
        let store = UserDefaults(suiteName: name)!
        store.removePersistentDomain(forName: name)
        return store
    }

    // MARK: - The calendar rule

    @Test("the page hides what Settings turned off and the eye hid, unless it shows it here")
    func pageHiddenSet() {
        let cases: [(off: Set<String>, eye: Set<String>, page: Set<String>, hidden: Set<String>)] = [
            (["a", "b"], ["c"], ["b"], ["a", "c"]), ([], [], [], []), (["a"], ["a"], ["a"], []),
        ]
        for c in cases {
            let hidden = CalendarScreenPageCalendars.hiddenOnPage(offInSettings: c.off, hiddenByEye: c.eye, shownOnPage: c.page)
            #expect(hidden == c.hidden)
            // One rule answers both questions: a calendar shows unless the hidden set names it.
            #expect(CalendarScreenPageCalendars.isShown(calendarID: "a", offInSettings: c.off, hiddenByEye: c.eye,
                shownOnPage: c.page) == !c.hidden.contains("a"))
        }
        // A calendar with no id passes, as the event filters let legacy events through.
        #expect(CalendarScreenPageCalendars.isShown(calendarID: nil, offInSettings: ["a"], hiddenByEye: ["a"], shownOnPage: []))
        // The eye stores its choice on the page, apart from Settings, and the model reads it back.
        let model = CalendarScreenModel(store: nil)
        let eye: [(shown: Bool, settingsOn: Bool, hidden: Set<String>, shownIDs: Set<String>, pageHidden: Set<String>)] = [
            (true, false, [], ["off"], []), (false, false, [], [], ["off"]),
            (false, true, ["on"], [], ["on"]), (true, true, [], [], []),
        ]
        for c in eye {
            let id = c.settingsOn ? "on" : "off"
            model.setCalendar(id, shownOnPage: c.shown, settingsOn: c.settingsOn)
            #expect(model.hiddenCalendarIDs == c.hidden && model.shownCalendarIDs == c.shownIDs)
            #expect(model.pageHiddenCalendarIDs(offInSettings: c.settingsOn ? [] : [id]) == c.pageHidden)
        }
        let store = Self.store()
        let stored = CalendarScreenModel(store: store)
        stored.setCalendar("off", shownOnPage: true, settingsOn: false)
        stored.setCalendar("on", shownOnPage: false, settingsOn: true)
        let read = CalendarScreenModel(store: store)
        #expect(read.shownCalendarIDs == ["off"] && read.hiddenCalendarIDs == ["on"])
    }

    // MARK: - The switch and the kept list

    @Test("the switch is off by default, stored on the page, and starts on when the link setting was off")
    func switchStored() {
        let cases: [(stored: Bool?, setting: Bool?, expected: Bool)] = [
            (nil, nil, false), (nil, true, false), (nil, false, true), (false, false, false), (true, true, true),
        ]
        for c in cases {
            let store = Self.store()
            if let stored = c.stored { store.set(stored, forKey: CalendarScreenModel.eventsWithoutMeetingKey) }
            #expect(CalendarScreenModel(store: store, linksOnlySetting: c.setting).showsEventsWithoutMeeting == c.expected)
        }
        let store = Self.store(), model = CalendarScreenModel(store: store)
        model.setEventsWithoutMeeting(true)
        #expect(CalendarScreenModel(store: store).showsEventsWithoutMeeting)
        model.setEventsWithoutMeeting(false)
        #expect(!CalendarScreenModel(store: store).showsEventsWithoutMeeting)
    }

    @Test("the kept list forgets entries older than 90 days, in memory and in the store")
    func keptPruning() {
        let store = Self.store(), now = Date(timeIntervalSince1970: 2_000_000_000)
        CalendarScreenKeptEvents.remember("recent", at: now, in: store)
        CalendarScreenKeptEvents.remember("old", at: now.addingTimeInterval(-91 * 86_400), in: store)
        CalendarScreenKeptEvents.remember("edge", at: now.addingTimeInterval(-90 * 86_400), in: store)
        #expect(CalendarScreenKeptEvents.keptKeys(store, now: now) == ["recent", "edge"])
        // The read prunes the store too, so no stale key outlives its 90 days in storage.
        #expect(Set((store.dictionary(forKey: CalendarScreenKeptEvents.key) ?? [:]).keys) == ["recent", "edge"])
        CalendarScreenKeptEvents.forget("recent", in: store)
        #expect(CalendarScreenKeptEvents.keptKeys(store, now: now) == ["edge"])
        CalendarScreenKeptEvents.remember("nowhere", at: now, in: nil)
        #expect(CalendarScreenKeptEvents.keptKeys(nil, now: now).isEmpty)
        // The model reads the kept list and refreshes it.
        CalendarScreenKeptEvents.remember("made-here", at: now, in: store)
        let model = CalendarScreenModel(store: store)
        #expect(model.keptEventKeys == ["edge", "made-here"])
        CalendarScreenKeptEvents.remember("later", at: now, in: store)
        #expect(model.keptEventKeys == ["edge", "made-here"])
        model.refreshKeptEvents(now: now)
        #expect(model.keptEventKeys == ["edge", "made-here", "later"])
    }

    // MARK: - The event rules

    @Test("the named keys and the plain keys say which events have a meeting")
    func namedAndPlainKeys() {
        let occurrence = CalendarOccurrenceReference(provider: .eventKit, calendarID: "home", eventID: "series",
            seriesID: "series", originalStartTime: Self.date(10, 14))
        let meeting = MeetingRecord(id: 1, title: "Invented standup",
            startTime: ISO8601DateFormatter().string(from: Self.date(10, 9)), durationSeconds: 1500, rawTranscript: "",
            formattedNotes: "", wordCount: 0, folderID: nil, calendarEventID: "added", calendarOccurrence: occurrence,
            micAudioPath: nil, systemAudioPath: nil, status: .completed)
        let named = CalendarScreenEventRules.namedKeys(meetings: [meeting])
        #expect(named.contains("added") && named.contains(CalendarAnswers.key(occurrence)))
        let withMeeting = Self.event("added"), plain = Self.event("plain")
        let linked = Self.event("linked", link: "https://meet.example.com/invented")
        let keys = CalendarScreenEventRules.plainEventKeys(events: [withMeeting, plain, linked], namedKeys: named)
        // A stored meeting's event and a linked event are never marked plain.
        #expect(!keys.contains(CalendarAnswers.key(withMeeting)) && !keys.contains(CalendarAnswers.key(linked)))
        #expect(keys.contains(CalendarAnswers.key(plain)))
        #expect(CalendarScreenEventRules.isPlain(plain, plainKeys: keys))
        #expect(!CalendarScreenEventRules.isPlain(withMeeting, plainKeys: keys))
    }

    // MARK: - The readers keep the Settings choice

    /// The controller's part of the upcoming lists, as the meetings tests build it.
    private struct Bench {
        var answers = CalendarAnswers(), keys = CalendarMeetingKeys()
        var list: [UnifiedCalendarEvent] = [], act: [UnifiedCalendarEvent] = []
        let start = Date(timeIntervalSince1970: 1_797_600_000)
        init(_ accounts: String...) { answers.keep(accounts) }
        func at(_ seconds: TimeInterval) -> Date { start.addingTimeInterval(seconds) }
        mutating func answer(_ source: String, at seconds: TimeInterval, _ events: UnifiedCalendarEvent...) {
            answers.settle(answers.ask(source, at: at(seconds), upTo: at(86_400)), .init(events: events))
        }
        mutating func decide(at seconds: TimeInterval, disabled: Set<String>) {
            let decision = CalendarMeetings.decide(answers, at: at(seconds), keys: keys, shownIDs: Set(list.map(\.id)),
                accountsUntil: at(86_400), disabledCalendarIDs: disabled)
            (list, act, keys) = (decision.list, decision.toActOn, decision.keys)
        }
    }

    @Test("reminders, recording, the week strip and the join prompts read the Settings choice alone")
    func readersKeepSettings() {
        // The page's lists are no input to the decision: only the Settings-off set is.
        var bench = Bench("mac")
        func ev(_ id: String, _ cal: String) -> UnifiedCalendarEvent {
            UnifiedCalendarEvent(id: id, title: id, startDate: bench.at(600), endDate: bench.at(3_600),
                isAllDay: false, source: .eventKit, calendarID: cal)
        }
        bench.answer("mac", at: 0, ev("on", "oncal"), ev("off", "offcal"))
        bench.decide(at: 60, disabled: ["offcal"])
        #expect(bench.list.map(\.id) == ["on"] && bench.act.map(\.id) == ["on"])
        bench.decide(at: 60, disabled: [])
        #expect(Set(bench.list.map(\.id)) == ["on", "off"] && Set(bench.act.map(\.id)) == ["on", "off"])
        // The week strip keeps the link setting's meaning for the band.
        let state = AppState(), linked = Self.event("linked", link: "https://meet.example.com/invented")
        let plain = Self.event("plain")
        state.upcomingCalendarEvents = [linked, plain]
        state.config.calendarMeetingLinksOnly = true
        #expect(state.visibleUpcomingCalendarEvents.map(\.id) == ["linked"] && state.todayBandEvents.map(\.id) == ["linked"])
        state.config.calendarMeetingLinksOnly = false
        #expect(Set(state.todayBandEvents.map(\.id)) == ["linked", "plain"])
        // Join prompts and the notification policy keep needing a link.
        let now = Self.date(10, 13), soon = Self.event("soon", day: 10, hour: 14)
        let linkedSoon = Self.event("linked-soon", day: 10, hour: 14, link: "https://meet.example.com/invented")
        #expect(MeetingNowLogic.candidate(events: [soon, linkedSoon], now: now, leadTime: 3_600, meetingLinksOnly: true)?
            .occurrenceKey == MeetingNowLogic.occurrenceKey(id: "linked-soon", startDate: linkedSoon.startDate))
        #expect(MeetingNowLogic.candidate(events: [soon], now: now, leadTime: 3_600, meetingLinksOnly: false) != nil)
        #expect(!ScheduledMeetingNotificationPolicy.isJoinableMeeting(soon, hiddenEventIDs: []))
        #expect(ScheduledMeetingNotificationPolicy.isJoinableMeeting(linkedSoon, hiddenEventIDs: []))
        let afterStart = soon.startDate.addingTimeInterval(60)
        #expect(!ScheduledMeetingNotificationPolicy.shouldShowStartTimePrompt(for: soon, now: afterStart, hiddenEventIDs: []))
        #expect(ScheduledMeetingNotificationPolicy.shouldShowStartTimePrompt(for: linkedSoon, now: afterStart, hiddenEventIDs: []))
    }

    // MARK: - What a person sees

    @Test("a plain event's block draws a step quieter in the grid and the month")
    func plainBlockQuiet() {
        let plain = Self.event("plain", title: "B")
        let linked = Self.event("linked", title: "A", hour: 15, link: "https://meet.example.com/invented")
        var inputs = CalendarPageInputs(events: [plain, linked])
        inputs.plainEventKeys = [CalendarAnswers.key(plain), plain.id]
        let days = CalendarScreenGridModel.days([Self.date(10)], inputs: inputs, now: Self.date(10, 13), calendar: .current)
        let blocks = days[0].blocks.map(\.block)
        #expect(blocks.first { $0.event?.id == "plain" }?.isPlainEvent == true)
        #expect(blocks.first { $0.event?.id == "linked" }?.isPlainEvent == false)
        // The day head counts meetings only.
        #expect(days[0].meetingCount == 1)
        let month = CalendarScreenMonth.make(anchor: Self.date(10), now: Self.date(10, 13),
            data: CalendarScreenData(inputs: inputs), calendar: .current)
        let entries = month.weeks.flatMap { $0.days }.flatMap { $0.entries }
        #expect(entries.first { $0.block.event?.id == "plain" }?.isPlainEvent == true)
        #expect(entries.first { $0.block.event?.id == "linked" }?.isPlainEvent == false)
    }

    @Test("a plain event is no meeting in the panel, also beyond the shown range")
    func panelPlain() {
        let now = Self.date(10, 13), plain = Self.event("plain")
        let linked = Self.event("linked", hour: 15, link: "https://meet.example.com/invented")
        var inputs = CalendarPageInputs(events: [plain, linked])
        inputs.plainEventKeys = [CalendarAnswers.key(plain), plain.id]
        let source = CalendarPanelSource(inputs: inputs, now: now)
        let plainDetail = CalendarScreenPanelModel.detail(of: .event(CalendarAnswers.key(plain)), in: source)
        #expect(plainDetail?.canAdd == false && plainDetail?.joins.isEmpty == true)
        #expect(CalendarScreenPanelModel.detail(of: .event(CalendarAnswers.key(linked)), in: source)?.canAdd == true)
        // The idle panel names no plain event as the next meeting; the week facts count meetings only.
        #expect(CalendarScreenPanelModel.nextEvent(in: source)?.id == "linked")
        #expect(CalendarScreenPanelModel.idle(anchor: Self.date(10), running: nil, in: source).week?.facts.contains("1 to come") == true)
        // Beyond the shown range the coming events carry the same mark.
        let early = Self.event("early", hour: 13, minute: 30)
        let besides = CalendarPanelSource(inputs: CalendarPageInputs(events: [linked]), comingEvents: [early], now: now)
        #expect(CalendarScreenPanelModel.nextEvent(in: besides)?.id == "linked")
        let onlyBeyond = CalendarPanelSource(inputs: CalendarPageInputs(events: []), comingEvents: [early], now: now)
        #expect(CalendarScreenPanelModel.nextEvent(in: onlyBeyond) == nil)
        #expect(CalendarScreenPanelModel.detail(of: .event(CalendarAnswers.key(early)), in: onlyBeyond)?.canAdd == false)
    }

    @Test("the actions never join or add a plain event")
    func actionsPlain() throws {
        let fixture = try Fixture.make(), plain = Self.event("plain")
        let linked = Self.event("linked", hour: 15, link: "https://meet.example.com/invented")
        var inputs = CalendarPageInputs(events: [plain, linked])
        inputs.plainEventKeys = [CalendarAnswers.key(plain), plain.id]
        let model = CalendarScreenModel(store: nil)
        let context = CalendarScreenContext(appState: fixture.appState, controller: fixture.controller, model: model,
            gate: CalendarScreenCommit(appState: fixture.appState, controller: fixture.controller, model: model),
            span: CalendarScreenSpan.make(mode: .week, anchor: Self.date(10), gridWidth: 900, calendar: .current),
            data: CalendarScreenData(inputs: inputs, recordedLanded: true, eventsLanded: true), now: Self.date(10, 13))
        let actions = CalendarScreenActions(context: context)
        #expect(actions.nextJoin?.id == "linked" && actions.join(plain) == false)
        model.choose(.block(.event(CalendarAnswers.key(plain))))
        #expect(actions.openChosen() == true)
        // The menu of a plain event keeps Add to meetings; a linked event's menu does not offer it.
        #expect(CalendarScreenBlockMenu.sections(for: plain, context: context).contains { $0.actions.contains { $0.id == "add-to-meetings" } })
        #expect(!CalendarScreenBlockMenu.sections(for: linked, context: context).contains { $0.actions.contains { $0.id == "add-to-meetings" } })
    }
}
