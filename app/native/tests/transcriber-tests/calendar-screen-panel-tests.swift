// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Panel Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The right panel of the new Calendar page: what it says in each state, and that every change
// leaves it as a proposal to the gate. All events, meetings and people are invented.
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
private final class SpyGate: CalendarCommitGate {
    var proposals: [CalendarEditProposal] = []
    func submit(_ proposal: CalendarEditProposal) { proposals.append(proposal) }
    func undo() {}
}

@MainActor
@Suite("Calendar screen panel", .serialized)
struct CalendarScreenPanelTests {
    private static func date(_ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private static let now = date(10, 13, 35)

    private static let notes = """
    ## Summary
    We chose the second layout.

    ## Action items
    - [ ] Send the second layout to Jordan
    - [x] Draft the first layout
    """

    private static func meeting(_ id: Int64, _ title: String, day: Int, hour: Int, notes: String = "",
                                eventID: String? = nil, series: String? = nil, folderID: Int64? = nil,
                                status: MeetingStatus = .completed) -> MeetingRecord {
        let occurrence = series.map {
            CalendarOccurrenceReference(provider: .googleCalendar, calendarID: "work", eventID: eventID ?? "earlier",
                                        seriesID: $0, originalStartTime: date(day, hour))
        }
        return MeetingRecord(
            id: id, title: title, startTime: ISO8601DateFormatter().string(from: date(day, hour)),
            durationSeconds: 1_800, rawTranscript: "", formattedNotes: notes, wordCount: 0, folderID: folderID,
            calendarEventID: eventID, calendarOccurrence: occurrence, micAudioPath: nil, systemAudioPath: nil,
            status: status)
    }

    private static func event(
        _ id: String, _ title: String, day: Int, hour: Int, response: CalendarEventResponse? = nil,
        canModify: Bool = false, source: UnifiedCalendarEvent.CalendarSource = .googleCalendar,
        link: Bool = true, series: String? = nil
    ) -> UnifiedCalendarEvent {
        var event = UnifiedCalendarEvent(
            id: id, title: title, startDate: date(day, hour), endDate: date(day, hour + 1), isAllDay: false,
            source: source, calendarID: "work")
        if link { event.meetingURL = URL(string: "https://meet.google.com/aaa-bbbb-ccc") }
        event.accountID = "account"
        event.myResponse = response
        event.canModify = canModify
        event.htmlLink = URL(string: "https://calendar.example.com/\(id)")
        event.guests = [
            CalendarEventGuest(email: "riley@example.com", name: "Riley Hart", response: .accepted, isSelf: false,
                               isOrganizer: true, isOptional: false),
            CalendarEventGuest(email: "alex@example.com", name: "Alex", response: response ?? .accepted, isSelf: true,
                               isOrganizer: false, isOptional: false),
        ]
        if let series {
            event.calendarOccurrence = CalendarOccurrenceReference(
                provider: .googleCalendar, calendarID: "work", eventID: id, seriesID: series,
                originalStartTime: date(day, hour))
        }
        return event
    }

    private static func source(recorded: [MeetingRecord] = [], events: [UnifiedCalendarEvent] = [],
                               consent: Bool = true, busy: Bool = false,
                               playable: [Int64: String] = [:]) -> CalendarPanelSource {
        var inputs = CalendarPageInputs(recorded: recorded, events: events, joinDefault: .joinAndRecord,
                                        isRecordingBusy: busy)
        inputs.playableRecordingPaths = playable
        return CalendarPanelSource(inputs: inputs, consentedAccounts: consent ? ["account"] : [], now: now)
    }

    private static func key(_ event: UnifiedCalendarEvent) -> TodayCardID { .event(CalendarAnswers.key(event)) }

    // MARK: Idle

    @Test("idle shows the next event that is not declined, its last time, open tasks and the week")
    func idleNext() throws {
        let declined = Self.event("no", "Vendor lunch", day: 10, hour: 14, response: .declined)
        let next = Self.event("next", "Quillet weekly sync", day: 10, hour: 15, series: "quillet")
        let last = Self.meeting(1, "Quillet weekly sync", day: 3, hour: 14, notes: Self.notes,
                                eventID: "earlier", series: "quillet")
        var source = Self.source(recorded: [Self.meeting(2, "Planning", day: 9, hour: 9, notes: Self.notes)],
                                 events: [declined, next])
        source.inputs.seriesMeetings = [last]
        let idle = CalendarScreenPanelModel.idle(anchor: Self.now, running: nil, in: source)
        let shown = try #require(idle.next)
        #expect(shown.event.id == "next")
        #expect(shown.heading == CalendarScreenPanelCopy.nextIn("in 85 minutes"))
        #expect(shown.time == "15:00")
        #expect(shown.summary == "We chose the second layout.")
        #expect(shown.people == "Riley")
        #expect(idle.taskGroups.map(\.title) == ["Quillet weekly sync", "Planning · Wed 9 Dec"])
        #expect(idle.openTaskCount == 2)
        #expect(idle.week?.title == CalendarScreenPanelCopy.thisWeek)
    }

    @Test("with nothing to come and nothing open there are no empty sections")
    func idleEmpty() {
        let idle = CalendarScreenPanelModel.idle(anchor: Self.now, running: nil, in: Self.source())
        #expect(idle == CalendarPanelIdle())
    }

    @Test("the next event may stand weeks past the shown range")
    func idleFarAhead() {
        var source = Self.source()
        source.comingEvents = [Self.event("far", "Quarterly review", day: 28, hour: 9)]
        let idle = CalendarScreenPanelModel.idle(anchor: Self.now, running: nil, in: source)
        #expect(idle.next?.time == "Mon 28 Dec · 9:00")
        #expect(idle.next?.heading == CalendarScreenPanelCopy.next)
    }

    @Test("a running recording heads the idle panel")
    func idleLive() {
        let live = Self.meeting(7, "Team standup", day: 10, hour: 13, status: .recording)
        let idle = CalendarScreenPanelModel.idle(anchor: Self.now, running: nil, in: Self.source(recorded: [live]))
        #expect(idle.live == CalendarPanelLive(meetingID: 7, title: "Team standup", start: Self.date(10, 13)))
    }

    // MARK: Chosen item

    @Test("a coming event offers the default join first, then the others and the add")
    func comingEvent() throws {
        let event = Self.event("a", "Sync", day: 10, hour: 15, response: .needsAction)
        let detail = try #require(CalendarScreenPanelModel.detail(of: Self.key(event), in: Self.source(events: [event])))
        #expect(detail.kind == .coming)
        #expect(detail.joins == [.joinAndRecord, .joinOnly, .recordOnly])
        #expect(detail.canAdd)
        #expect(detail.facts == "Thu 10 Dec · 15:00–16:00 · 1h · in\u{00A0}85\u{00A0}minutes")
        #expect(detail.answerSentence == CalendarScreenPanelCopy.invited(by: "Riley Hart"))
        #expect(detail.footLabel == CalendarScreenPanelCopy.invitation)
        #expect(!detail.canEdit && detail.canCopy && !detail.viewOnly)
    }

    @Test("while a recording runs only the plain join is offered")
    func busyRecording() {
        let event = Self.event("a", "Sync", day: 10, hour: 15)
        #expect(CalendarScreenPanelModel.joins(for: event, inputs: Self.source(busy: true).inputs) == [.joinOnly])
    }

    @Test("an ended event has no join, a view only account no change, a Mac event no answer")
    func limits() throws {
        let past = Self.event("p", "Earlier", day: 9, hour: 9, response: .accepted, canModify: true)
        let detail = try #require(CalendarScreenPanelModel.detail(
            of: Self.key(past), in: Self.source(events: [past], consent: false)))
        #expect(detail.kind == .past)
        #expect(detail.joins.isEmpty && !detail.canAdd)
        #expect(detail.viewOnly && !detail.canAnswer && !detail.canEdit && !detail.canCopy)

        let mac = Self.event("m", "Home", day: 11, hour: 9, response: .needsAction, source: .eventKit)
        let local = try #require(CalendarScreenPanelModel.detail(of: Self.key(mac), in: Self.source(events: [mac])))
        #expect(!local.canAnswer && !local.canEdit && !local.viewOnly)
    }

    @Test("a stored meeting finds its event and plays only a recording that is on disk")
    func recorded() throws {
        let event = Self.event("e", "Planning", day: 10, hour: 9, canModify: true)
        let meeting = Self.meeting(3, "Planning", day: 10, hour: 9, notes: Self.notes, eventID: "e")
        let gone = try #require(CalendarScreenPanelModel.detail(
            of: .meeting(3), in: Self.source(recorded: [meeting], events: [event])))
        #expect(gone.event?.id == "e")
        #expect(gone.accepted == 2)
        #expect(gone.recordingPath == nil && gone.joins.isEmpty)
        #expect(gone.tasks.map(\.title) == ["Send the second layout to Jordan"])
        #expect(gone.summaryTitle == CalendarCopy.DetailPane.summary)
        let kept = CalendarScreenPanelModel.detail(
            of: .meeting(3), in: Self.source(recorded: [meeting], playable: [3: "/invented.m4a"]))
        #expect(kept?.recordingPath == "/invented.m4a")
    }

    // MARK: Day list and words

    @Test("a month day lists what ended, what comes and what lasts all day")
    func dayList() {
        var source = Self.source(events: [Self.event("p", "Earlier", day: 10, hour: 9),
                                          Self.event("c", "Later", day: 10, hour: 16)])
        var allDay = Self.event("d", "Release freeze", day: 10, hour: 0)
        allDay = UnifiedCalendarEvent(id: allDay.id, title: allDay.title, startDate: Self.date(10),
                                      endDate: Self.date(11), isAllDay: true, source: .googleCalendar)
        source.allDayEvents = [allDay]
        let day = CalendarScreenPanelModel.dayList(Self.date(10), in: source)
        #expect(day.title == "Thursday 10 Dec")
        #expect(day.rows.map(\.title) == ["Release freeze", "Earlier", "Later"])
        #expect(day.facts == "2 events")
    }

    @Test("call links, reminders and repeats read in plain words")
    func words() {
        #expect(CalendarScreenPanelModel.callName(URL(string: "https://teams.microsoft.com/l/x")!) == "Microsoft Teams")
        #expect(CalendarScreenPanelModel.callName(URL(string: "https://call.example.com/x")!) == "Video call")
        #expect(CalendarScreenPanelModel.reminderWords([CalendarReminder(minutesBefore: 10)]) == "10 minutes before")
        #expect(CalendarScreenPanelModel.reminderWords([CalendarReminder(minutesBefore: 60)]) == "1 hour before")
        #expect(CalendarScreenPanelModel.reminderWords(nil) == nil)
        var event = Self.event("r", "Weekly", day: 10, hour: 9)
        event.isRecurring = true
        #expect(CalendarScreenPanelModel.repeatWords(event, calendar: .current) == CalendarCopy.EventEditor.repeats)
        event.repeatRule = CalendarRepeatRule(frequency: .weekly, weekdays: [.init(day: 5)])
        #expect(CalendarScreenPanelModel.repeatWords(event, calendar: .current) == "Every Thursday")
    }

    @Test("the kept time of a new event reads as a day and its hours")
    func keptTime() {
        #expect(CalendarScreenPanelModel.keptTime(start: Self.date(11, 16), end: Self.date(11, 17), calendar: .current)
                == "Fri 11 Dec, 16:00–17:00")
    }

    // MARK: Hosted

    @MainActor
    private struct Host {
        let fixture: Fixture
        let model = CalendarScreenModel(store: nil)
        let gate = SpyGate()
        let probe: RenderedViewProbe<AnyView>

        init(_ input: CalendarPageRenderInput, choose content: CalendarScreenPanelContent,
             fixture: Fixture, width: CGFloat = 296) {
            self.fixture = fixture
            fixture.appState.calendarAccountWriteConsent = ["account": true]
            model.choose(content)
            let context = CalendarScreenContext(
                appState: fixture.appState, controller: fixture.controller, model: model, gate: gate,
                span: CalendarScreenSpan.make(mode: .week, anchor: input.now, gridWidth: 900, calendar: .current),
                data: CalendarScreenData(inputs: input.inputs(), recordedLanded: true, eventsLanded: true),
                now: input.now)
            probe = RenderedViewProbe(
                AnyView(CalendarScreenPanelView(context: context).environment(\.calendarPageRenderInput, input)),
                width: width, height: 900)
        }
    }

    @Test("answer, edit, duplicate and delete each send one proposal and nothing else")
    func proposals() async throws {
        let event = Self.event("a", "Sync", day: 10, hour: 15, response: .needsAction, canModify: true)
        let host = Host(CalendarPageRenderInput(now: Self.now, events: [event]), choose: .block(Self.key(event)),
                        fixture: try Fixture.make())
        defer { host.probe.close() }
        await host.probe.settle()
        for label in [CalendarCopy.EventEditor.yes, CalendarScreenPanelCopy.editEvent, CalendarScreenPanelCopy.duplicate,
                      CalendarScreenPanelCopy.cancelMeeting] {
            let node = try #require(host.probe.node(label: label), "no control \(label)")
            #expect(node.press())
        }
        #expect(host.gate.proposals.map(\.kind) == [.answer, .edit, .create, .delete])
        #expect(host.gate.proposals.first?.response == .accepted)
        #expect(host.gate.proposals[2].isCopy)
        #expect(host.gate.proposals.allSatisfy { $0.event?.id == "a" })
    }

    /// An event of one's own, with or without a guest beside oneself.
    private static func wordEvent(_ id: String, guests: Bool) -> UnifiedCalendarEvent {
        var event = UnifiedCalendarEvent(
            id: id, title: "Sync", startDate: date(10, 15), endDate: date(10, 16), isAllDay: false,
            source: .googleCalendar, calendarID: "work")
        event.accountID = "account"
        event.canModify = true
        if guests {
            event.guests = [
                CalendarEventGuest(email: "riley@example.com", name: "Riley Hart", response: .accepted, isSelf: false,
                                   isOrganizer: false, isOptional: false),
            ]
        }
        return event
    }

    @Test("edit and the remove word stand in the panel, the row menu and Actions with the same words")
    func wordsEverywhere() async throws {
        for (guests, remove) in [(true, CalendarScreenPanelCopy.cancelMeeting),
                                 (false, CalendarScreenPanelCopy.deleteEvent)] {
            let other = guests ? CalendarScreenPanelCopy.deleteEvent : CalendarScreenPanelCopy.cancelMeeting
            let event = Self.wordEvent("w", guests: guests)
            let fixture = try Fixture.make()
            fixture.appState.calendarAccountWriteConsent = ["account": true]
            let input = CalendarPageRenderInput(now: Self.now, events: [event])
            func context(_ model: CalendarScreenModel) -> CalendarScreenContext {
                CalendarScreenContext(
                    appState: fixture.appState, controller: fixture.controller, model: model, gate: SpyGate(),
                    span: CalendarScreenSpan.make(mode: .week, anchor: input.now, gridWidth: 900, calendar: .current),
                    data: CalendarScreenData(inputs: input.inputs(), recordedLanded: true, eventsLanded: true),
                    now: input.now)
            }
            // The event panel, with the event chosen.
            let model = CalendarScreenModel(store: nil)
            model.choose(.block(Self.key(event)))
            let panel = context(model)
            let probe = RenderedViewProbe(
                AnyView(CalendarScreenPanelView(context: panel).environment(\.calendarPageRenderInput, input)),
                width: 296, height: 900)
            defer { probe.close() }
            await probe.settle()
            #expect(probe.node(label: CalendarScreenPanelCopy.editEvent) != nil, "panel edit, guests \(guests)")
            #expect(probe.node(label: remove) != nil, "panel remove, guests \(guests)")
            #expect(probe.node(label: other) == nil, "panel never the other word, guests \(guests)")
            // The row menu of the event.
            let menu = CalendarScreenBlockMenu.sections(for: event, context: panel).flatMap(\.actions).map(\.title)
            #expect(menu.contains(CalendarScreenPanelCopy.editEvent), "menu edit, guests \(guests)")
            #expect(menu.contains(remove), "menu remove, guests \(guests)")
            #expect(!menu.contains(other), "menu never the other word, guests \(guests)")
            // The Actions of the page, with the event chosen from its blocks.
            let actionsModel = CalendarScreenModel(store: nil)
            let actions = CalendarScreenActions(context: context(actionsModel))
            actions.chooseBlock(forward: true)
            let rows = actions.chosenSections().flatMap(\.actions).map(\.title)
            #expect(rows.contains(CalendarScreenPanelCopy.editEvent), "Actions edit, guests \(guests)")
            #expect(rows.contains(remove), "Actions remove, guests \(guests)")
            #expect(!rows.contains(other), "Actions never the other word, guests \(guests)")
        }
    }

    /// An open invitation on an event that may not be changed here, with an earlier meeting of its
    /// series in a folder: the panel offers the folder picker and names the folder nowhere else.
    private static func invitationInput() -> (CalendarPageRenderInput, UnifiedCalendarEvent) {
        let event = event("orvel", "Orvel partner check", day: 10, hour: 15, response: .needsAction, series: "orvel")
        let earlier = meeting(4, "Orvel budget review", day: 9, hour: 14, series: "orvel", folderID: 1)
        var input = CalendarPageRenderInput(now: now, recorded: [earlier], events: [event])
        input.folderNames = [1: "Zorvane"]
        input.folderTree = [(id: 1, parentID: nil)]
        return (input, event)
    }

    @Test("a folder the picker names leaves no empty section and no second rule")
    func noEmptySectionBesideFolderPicker() async throws {
        let (input, event) = Self.invitationInput()
        let host = Host(input, choose: .block(Self.key(event)), fixture: try Fixture.make())
        defer { host.probe.close() }
        await host.probe.settle()
        let picker = try #require(host.probe.node(label: CalendarScreenFormCopy.folderLabel))
        #expect(picker.value == CalendarScreenFormCopy.noFolder)
        let call = try #require(
            host.probe.nodes.first { $0.text.contains(CalendarScreenPanelCopy.googleMeet) },
            "no call line in \(host.probe.strings)")
        let pickerFrame = try #require(host.probe.localFrame(picker))
        let callFrame = try #require(host.probe.localFrame(call))
        let gap = callFrame.minY - pickerFrame.maxY
        // One rule and the space around it stand between the picker and the next fact. An empty
        // section would add a second rule and two more spaces, so the gap would double.
        #expect(gap < 3 * TranscriberTheme.spacing16, "the gap under the folder picker is \(gap) points")
    }

    @Test("the answer sentence breaks even at the narrowest panel width")
    func answerSentenceAtNarrowWidth() async throws {
        let (input, event) = Self.invitationInput()
        let fixture = try Fixture.make()
        fixture.appState.calendarAccountWriteConsent = ["account": true]
        let model = CalendarScreenModel(store: nil)
        model.choose(.block(Self.key(event)))
        let context = CalendarScreenContext(
            appState: fixture.appState, controller: fixture.controller, model: model, gate: SpyGate(),
            span: CalendarScreenSpan.make(mode: .week, anchor: input.now, gridWidth: 900, calendar: .current),
            data: CalendarScreenData(inputs: input.inputs(), recordedLanded: true, eventsLanded: true),
            now: input.now)
        let probe = RenderedViewProbe(
            AnyView(VStack(alignment: .leading, spacing: 0) {
                CalendarScreenPanelView(context: context).environment(\.calendarPageRenderInput, input)
                Text("Reference line").font(TranscriberTheme.caption()).fixedSize()
            }),
            width: CalendarScreenLayout.panelMinimumWidth, height: 900)
        defer { probe.close() }
        await probe.settle()
        let sentence = CalendarScreenPanelCopy.invited(by: "Riley Hart")
        let node = try #require(
            probe.nodes.first { $0.text.contains { $0.contains("invited you") } },
            "the whole sentence stands, uncut; nodes: \(probe.strings)")
        #expect(node.text.contains(sentence), "the sentence stands whole: \(node.text)")
        let line = try #require(
            probe.nodes.first { $0.text.contains("Reference line") }, "no reference line")
        let sentenceFrame = try #require(probe.localFrame(node))
        let lineFrame = try #require(probe.localFrame(line))
        // Two even lines at the narrowest width, never a third line with one word alone on it.
        #expect(sentenceFrame.height > 1.5 * lineFrame.height, "the sentence fits one line at \(CalendarScreenLayout.panelMinimumWidth) points")
        #expect(sentenceFrame.height < 2.5 * lineFrame.height,
                "the sentence takes \(sentenceFrame.height) points against one line of \(lineFrame.height)")
        if let folder = ProcessInfo.processInfo.environment["TRANSCRIBER_PANEL_PICTURES"] {
            let data = try #require(probe.snapshot()?.representation(using: .png, properties: [:]))
            try data.write(to: URL(fileURLWithPath: folder).appendingPathComponent("panel-240.png"))
        }
    }

    @Test("the cross clears the choice")
    func cross() async throws {
        let event = Self.event("a", "Sync", day: 10, hour: 15)
        let host = Host(CalendarPageRenderInput(now: Self.now, events: [event]), choose: .block(Self.key(event)),
                        fixture: try Fixture.make())
        defer { host.probe.close() }
        await host.probe.settle()
        #expect(try #require(host.probe.node(label: "Close")).press())
        #expect(host.model.panelContent == .idle)
    }

    @Test("a tick writes to the meeting notes and reads the range again")
    func tick() async throws {
        let fixture = try Fixture.make()
        let id = try fixture.store.insertMeeting(
            title: "Planning", calendarEventID: nil, startTime: Self.date(10, 9), endTime: Self.date(10, 10),
            rawTranscript: "", formattedNotes: Self.notes, micAudioPath: nil, systemAudioPath: nil)
        let stored = try #require(try fixture.store.meeting(id: id))
        let host = Host(CalendarPageRenderInput(now: Self.now, recorded: [stored]), choose: .block(.meeting(id)),
                        fixture: fixture)
        defer { host.probe.close() }
        await host.probe.settle()
        #expect(try #require(host.probe.node(label: "Mark as done")).press())
        for _ in 0..<50 where host.model.reloadToken == 0 {
            await host.probe.settle(1)
        }
        #expect(host.model.reloadToken == 1)
        let after = try #require(try fixture.store.meeting(id: id)).formattedNotes
        #expect(after.contains("- [x] Send the second layout to Jordan"))
        try fixture.store.deleteMeeting(id: id)
    }
}
