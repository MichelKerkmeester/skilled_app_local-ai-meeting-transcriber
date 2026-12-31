// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Notion Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The felt gaps of making and changing events against Notion Calendar, proven through the real
// page in a hidden window that gets its own mouse and key events: the double click on free time,
// the hue of the draft block, the question before a filled draft is dropped, the typed length
// beside the times and the N and B keys. Every account, calendar and event is invented.
import AppKit
import Foundation
import HeadlessPresentationTestSupport
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

/// The whole page over two invented events of one Monday, with a Google account that may write
/// and two of its calendars, so the form and the grid both stand.
@MainActor
private struct NotionPage {
    let fixture: Fixture
    let model: CalendarScreenModel
    let gate: CalendarScreenCommit
    let provider: FakeCalendarProvider
    let probe: RenderedViewProbe<AnyView>
    let first: UnifiedCalendarEvent
    let second: UnifiedCalendarEvent

    static let google = CalendarAccount(id: "work", email: "alex@example.com", provider: .google)

    static func date(_ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: day, hour: hour, minute: minute))!
    }

    static func calendar(_ id: String, name: String, hex: String, primary: Bool = false) -> CalendarAccountCalendar {
        CalendarAccountCalendar(
            id: id, accountID: google.id, name: name, isPrimary: primary, colorHex: hex,
            accessRole: "writer", onlineMeetingProvider: "hangoutsMeet")
    }

    static func event(_ id: String, _ title: String, _ start: Date, _ end: Date,
                      calendarID: String, hex: String) -> UnifiedCalendarEvent {
        var event = UnifiedCalendarEvent(
            id: id, title: title, startDate: start, endDate: end, isAllDay: false,
            source: .googleCalendar, calendarID: calendarID)
        event.calendarColorHex = hex
        event.accountID = google.id
        event.canModify = true
        return event
    }

    static func make(width: CGFloat = 1372, writer: ((FakeCalendarProvider) -> CalendarWriter)? = nil) async throws -> NotionPage {
        let fixture = try Fixture.make()
        fixture.controller.calendarAccountStore = CalendarAccountStore(
            defaults: nil, initialAccounts: [google])
        fixture.controller.calendarWriteConsentStore = CalendarWriteConsentStore(
            defaults: nil, initialConsent: [google.id: true])
        fixture.controller.refreshCalendarAccounts()
        fixture.controller.calendarAnswers.setCalendars([
            calendar("team", name: "Team", hex: "#4DB8FF", primary: true),
            calendar("green", name: "Green", hex: "#33B679"),
        ], for: google.id)
        fixture.appState.selectedTab = .calendar
        fixture.appState.calendarPageDay = date(11)
        let first = event("evt1", "Sample review", date(11, 10), date(11, 10, 30), calendarID: "team", hex: "#4DB8FF")
        let second = event("evt2", "Quillet sync", date(11, 14), date(11, 15), calendarID: "green", hex: "#33B679")
        let now = date(11, 9)
        var input = CalendarPageRenderInput(now: now)
        input.events = [first, second]
        let model = CalendarScreenModel(store: nil)
        let provider = FakeCalendarProvider()
        let gate = CalendarScreenCommit(
            appState: fixture.appState, controller: fixture.controller, model: model,
            writer: writer?(provider) ?? WriteFixture.writer(provider), store: nil)
        gate.announce = { _ in }
        let probe = RenderedViewProbe(
            AnyView(CalendarScreen(appState: fixture.appState, controller: fixture.controller, model: model, gate: gate)
                .environment(\.calendarPageNow, now)
                .environment(\.calendarPageRenderInput, input)),
            width: width, height: 900)
        await probe.settle()
        // A gesture only hears the mouse in a window that is ordered in. This one is wholly
        // transparent and takes nothing from the real pointer.
        TranscriberHeadlessPresentationOrderInTransparent(probe.window)
        await probe.settle()
        return NotionPage(
            fixture: fixture, model: model, gate: gate, provider: provider, probe: probe, first: first, second: second)
    }

    func mouse(_ type: NSEvent.EventType, _ point: CGPoint, clicks: Int = 1) async throws {
        let height = probe.window.contentView?.bounds.height ?? 0
        let event = try #require(NSEvent.mouseEvent(
            with: type, location: NSPoint(x: point.x, y: height - point.y), modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: probe.window.windowNumber,
            context: nil, eventNumber: 0, clickCount: clicks, pressure: type == .leftMouseUp ? 0 : 1))
        probe.window.sendEvent(event)
        await probe.settle(2, milliseconds: 10)
    }

    /// One click: the press and the release, with the click count a double click carries.
    func click(_ point: CGPoint, clicks: Int = 1) async throws {
        try await mouse(.leftMouseDown, point, clicks: clicks)
        try await mouse(.leftMouseUp, point, clicks: clicks)
        await probe.settle()
    }

    func press(_ text: String, _ keyCode: UInt16, _ flags: NSEvent.ModifierFlags = []) async throws {
        let event = try #require(NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: flags,
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: probe.window.windowNumber, context: nil,
            characters: text, charactersIgnoringModifiers: text, isARepeat: false, keyCode: keyCode))
        NSApp.sendEvent(event)
        await probe.settle()
    }

    func type(_ text: String, into label: String) async throws {
        let node = try #require(probe.node(label: label), "no field named \(label)")
        let frame = try #require(probe.localFrame(node))
        try await click(CGPoint(x: frame.midX, y: frame.midY))
        let editor = try #require(probe.window.firstResponder as? NSTextView, "\(label) took no caret")
        editor.selectAll(nil)
        editor.insertText(text, replacementRange: editor.selectedRange())
        await probe.settle()
    }

    func close() { probe.close() }
}

/// The editable text fields of a hosted page, outermost last, so the topmost field is last.
private func editableFields(in probe: RenderedViewProbe<some View>) -> [NSTextField] {
    func all(_ view: NSView) -> [NSTextField] {
        ((view as? NSTextField).map { $0.isEditable ? [$0] : [] } ?? []) + view.subviews.flatMap(all)
    }
    return probe.window.contentView.map(all) ?? []
}

/// Holds a write in its transport until the test opens it, so a test can see the page mid-write.
@MainActor
private final class WriteHolder {
    private var continuation: CheckedContinuation<Void, Never>?

    func wait() async {
        await withCheckedContinuation { continuation = $0 }
    }

    func open() {
        continuation?.resume()
        continuation = nil
    }
}

@MainActor
@Suite("CalendarNotion create and edit", .serialized)
struct CalendarNotionCreateEditTests {
    /// Opens a new draft on the shown day through the model, as a click on free time does.
    private func openDraft(_ page: NotionPage, at start: Date, minutes: Int = 30) async throws -> CalendarScreenDraft {
        page.model.startDraft(in: CalendarEditSlot(start: start, end: start.addingTimeInterval(Double(minutes * 60))))
        await page.probe.settle()
        guard case .draft(let draft) = page.model.panelContent else {
            Issue.record("no draft in the panel")
            return CalendarScreenDraft(slot: CalendarEditSlot(start: start, end: start))
        }
        return draft
    }

    // MARK: Row 20, the double click on free time

    @Test("a double click on free time makes a draft and keeps its form, with the caret in the title")
    func doubleClickMakesDraft() async throws {
        let page = try await NotionPage.make()
        defer { page.close() }
        let block = try #require(page.probe.node(containing: "Sample review, "), "no block")
        let frame = try #require(page.probe.localFrame(block))
        // Free time below the morning event, off the hour lines.
        try await page.click(CGPoint(x: frame.midX, y: frame.maxY + 130))
        guard case .draft(let first) = page.model.panelContent else {
            Issue.record("the first click made no draft")
            return
        }
        // The draft block stands under the pointer now, so the second click of the double
        // click lands on it, not on free time.
        let draftBlock = try #require(page.probe.node(containing: "New event, "), "the draft block is not drawn")
        let draftFrame = try #require(page.probe.localFrame(draftBlock))
        try await page.click(CGPoint(x: draftFrame.midX, y: draftFrame.midY), clicks: 2)
        guard case .draft(let second) = page.model.panelContent else {
            Issue.record("the second click closed the form: \(page.model.panelContent)")
            return
        }
        #expect(page.model.holdsDraft)
        #expect(second.event.start == first.event.start && second.event.end == first.event.end,
                "the second click made another draft instead of keeping the first")
        #expect(page.probe.isTypingTarget, "the caret is not in a field: \(page.probe.responderName)")
    }

    @Test("a double click on an existing block still chooses and opens it")
    func doubleClickOnBlockOpens() async throws {
        let page = try await NotionPage.make()
        defer { page.close() }
        let block = try #require(page.probe.node(containing: "Sample review, "), "no block")
        let frame = try #require(page.probe.localFrame(block))
        try await page.click(CGPoint(x: frame.midX, y: frame.midY), clicks: 1)
        try await page.click(CGPoint(x: frame.midX, y: frame.midY), clicks: 2)
        #expect(page.model.chosenBlockID == .event(CalendarAnswers.key(page.first)))
        #expect(!page.model.holdsDraft)
    }

    // MARK: Row 29, the question before a filled draft is dropped

    @Test("Escape on a filled new draft asks before dropping it, and an empty one goes quietly")
    func escapeAsksBeforeDropping() async throws {
        let page = try await NotionPage.make()
        defer { page.close() }
        // An empty draft goes away without a word.
        _ = try await openDraft(page, at: NotionPage.date(11, 16))
        _ = page.probe.window.makeFirstResponder(nil)
        try await page.press("\u{1B}", 53)
        #expect(!page.model.holdsDraft, "an empty draft did not go away")
        // A filled one asks.
        var draft = try await openDraft(page, at: NotionPage.date(11, 16))
        draft.event.title = "Typed title"
        page.model.updateDraft(draft)
        await page.probe.settle()
        _ = page.probe.window.makeFirstResponder(nil)
        try await page.press("\u{1B}", 53)
        #expect(page.model.holdsDraft, "Escape dropped the filled draft without a word")
        #expect(page.probe.node(label: "Discard this event?") != nil, "no question stands over the page")
        // Escape on the card takes Keep editing, and the draft stays.
        _ = page.probe.window.makeFirstResponder(nil)
        try await page.press("\u{1B}", 53)
        #expect(page.model.holdsDraft, "Keep editing dropped the draft")
        #expect(page.probe.node(label: "Discard this event?") == nil, "the question did not go away")
        guard case .draft(let kept) = page.model.panelContent else {
            Issue.record("the draft is gone after Keep editing")
            return
        }
        #expect(kept.event.title == "Typed title", "the typed title was lost")
        // Escape again asks again, and Discard drops the draft.
        _ = page.probe.window.makeFirstResponder(nil)
        try await page.press("\u{1B}", 53)
        let discard = try #require(page.probe.node(label: "Discard"), "no Discard button on the card")
        #expect(discard.press())
        await page.probe.settle()
        #expect(!page.model.holdsDraft, "Discard did not drop the draft")
    }

    // MARK: Row 5, the draft block in its calendar's colour

    @Test("the draft block's hue follows the calendar the form chooses")
    func draftHueFollows() async throws {
        let page = try await NotionPage.make()
        defer { page.close() }
        let context = CalendarScreenContext(
            appState: page.fixture.appState, controller: page.fixture.controller, model: page.model, gate: page.gate,
            span: CalendarScreenSpan.make(mode: .week, anchor: NotionPage.date(11), gridWidth: 900, calendar: .current),
            data: CalendarScreenData(), now: NotionPage.date(11, 9))
        // No calendar chosen yet: the default the column marks, the primary Team calendar.
        var draft = try await openDraft(page, at: NotionPage.date(11, 16))
        #expect(context.newDraftHue == CalendarScreenHue.nearest(hexString: "#4DB8FF"),
                "the unchosen draft does not stand in the default calendar's hue")
        // Another calendar chosen in the form: the hue follows.
        draft.target = CalendarEventWriteTarget(
            account: NotionPage.google,
            calendar: NotionPage.calendar("green", name: "Green", hex: "#33B679"))
        page.model.updateDraft(draft)
        #expect(context.newDraftHue == CalendarScreenHue.nearest(hexString: "#33B679"),
                "the hue did not follow the calendar chosen in the form")
    }

    // MARK: Row 7, the typed length

    @Test("the length beside the times is a field that takes typed words")
    func typedLength() async throws {
        let page = try await NotionPage.make()
        defer { page.close() }
        _ = try await openDraft(page, at: NotionPage.date(11, 16))
        let shown = CalendarPageModel.durationLabel(seconds: 1800)
        let field = editableFields(in: page.probe).first { $0.stringValue == shown }
        #expect(field != nil, "no editable field shows the length \(shown)")
        guard let field else { return }
        let node = try #require(page.probe.node(label: CalendarScreenFormCopy.lengthLabel), "no length field by name")
        let frame = try #require(page.probe.localFrame(node))
        let title = try #require(page.probe.node(label: CalendarCopy.EventEditor.title), "no title field")
        let titleFrame = try #require(page.probe.localFrame(title))
        // Type a length and leave the field: the end follows.
        try await page.click(CGPoint(x: frame.midX, y: frame.midY))
        let editor = try #require(page.probe.window.firstResponder as? NSTextView, "the length field took no caret")
        editor.selectAll(nil)
        editor.insertText("1h", replacementRange: editor.selectedRange())
        await page.probe.settle()
        try await page.click(CGPoint(x: titleFrame.midX, y: titleFrame.midY))
        guard case .draft(let moved) = page.model.panelContent else {
            Issue.record("the form closed while the length was typed")
            return
        }
        #expect(moved.event.end == moved.event.start.addingTimeInterval(3600),
                "the end did not follow the typed length: \(moved.event.end) vs \(moved.event.start)")
        // A wrong text goes back to the old length without an error window.
        try await page.click(CGPoint(x: frame.midX, y: frame.midY))
        let again = try #require(page.probe.window.firstResponder as? NSTextView, "the length field took no caret")
        again.selectAll(nil)
        again.insertText("xx", replacementRange: again.selectedRange())
        await page.probe.settle()
        try await page.click(CGPoint(x: titleFrame.midX, y: titleFrame.midY))
        guard case .draft(let kept) = page.model.panelContent else {
            Issue.record("the form closed on a wrong length")
            return
        }
        #expect(kept.event.end == kept.event.start.addingTimeInterval(3600), "a wrong text moved the end")
        let reverted = editableFields(in: page.probe).first {
            $0.stringValue == CalendarPageModel.durationLabel(seconds: 3600)
        }
        #expect(reverted != nil, "the wrong text did not go back to the old length")
        #expect(!page.probe.strings.contains(CalendarCopy.CalendarTypedCopy.unreadable), "an error window stood up")
    }

    // MARK: Row 30, the N and B keys

    @Test("N chooses the next event and B or shift-N the one before, through the real page")
    func nextAndPreviousKeys() async throws {
        let page = try await NotionPage.make()
        defer { page.close() }
        let first = CalendarAnswers.key(page.first)
        let second = CalendarAnswers.key(page.second)
        _ = page.probe.window.makeFirstResponder(nil)
        try await page.press("n", 45)
        #expect(page.model.chosenBlockID == .event(first), "N chose \(String(describing: page.model.chosenBlockID))")
        _ = page.probe.window.makeFirstResponder(nil)
        try await page.press("n", 45)
        #expect(page.model.chosenBlockID == .event(second), "the second N chose \(String(describing: page.model.chosenBlockID))")
        _ = page.probe.window.makeFirstResponder(nil)
        try await page.press("N", 45, .shift)
        #expect(page.model.chosenBlockID == .event(first), "shift-N chose \(String(describing: page.model.chosenBlockID))")
        _ = page.probe.window.makeFirstResponder(nil)
        try await page.press("n", 45)
        _ = page.probe.window.makeFirstResponder(nil)
        try await page.press("b", 11)
        #expect(page.model.chosenBlockID == .event(first), "B chose \(String(describing: page.model.chosenBlockID))")
    }

    @Test("the list of shortcuts names N and B")
    func shortcutListNamesThem() async throws {
        let page = try await NotionPage.make()
        defer { page.close() }
        _ = page.probe.window.makeFirstResponder(nil)
        try await page.press("k", 40, .command)
        await page.probe.settle()
        #expect(page.probe.strings.contains { $0.contains(CalendarScreenCopy.chooseNext) },
                "the Actions panel does not name N")
        #expect(page.probe.strings.contains { $0.contains(CalendarScreenCopy.choosePrevious) },
                "the Actions panel does not name B")
    }
}

@MainActor
@Suite("CalendarNotion saving", .serialized)
struct CalendarNotionSavingTests {
    private func openNew(
        _ page: NotionPage, title: String? = "Typed title", guests: [CalendarDraftGuest] = []
    ) async throws {
        let start = NotionPage.date(11, 16)
        page.model.startDraft(in: CalendarEditSlot(start: start, end: start.addingTimeInterval(1800)))
        guard case .draft(var draft) = page.model.panelContent else {
            Issue.record("no new draft")
            return
        }
        draft.event.title = title ?? ""
        draft.event.guests = guests.isEmpty ? nil : guests
        page.model.updateDraft(draft)
        await page.probe.settle()
    }

    private func stored(_ page: NotionPage, guests: Bool) -> UnifiedCalendarEvent {
        let item = WriteFixture.googleEvent(guests: guests, extra: ["id": "evt1", "etag": "v0"])
        page.provider.events["evt1"] = item
        var event = WriteFixture.unified(google: item)
        event.accountID = NotionPage.google.id
        event.calendarID = "team"
        event.canModify = true
        return event
    }

    private func openStored(_ page: NotionPage, guests: Bool) async throws {
        let event = stored(page, guests: guests)
        page.model.choose(.draft(CalendarScreenFormModel.editing(event, folderID: nil)))
        await page.probe.settle()
        #expect(page.model.holdsDraft)
    }

    private func chooseSecond(_ page: NotionPage) async {
        page.model.choose(.block(.event(CalendarAnswers.key(page.second))))
        await page.probe.settle()
    }

    @Test("Return in a field saves once")
    func returnSavesOnce() async throws {
        let page = try await NotionPage.make()
        defer { page.close() }
        try await openNew(page, title: nil)
        try await page.type("Typed title", into: CalendarCopy.EventEditor.title)
        try await page.press("\r", 36)
        await page.gate.work?.value
        #expect(page.provider.writes.count == 1)
        #expect(!page.model.holdsDraft)
    }

    @Test("a click away saves once and opens the other event")
    func clickAwaySavesAndOpens() async throws {
        let page = try await NotionPage.make()
        defer { page.close() }
        try await openNew(page)
        await chooseSecond(page)
        await page.gate.work?.value
        #expect(page.provider.writes.count == 1)
        #expect(page.model.chosenBlockID == .event(CalendarAnswers.key(page.second)))
        #expect(!page.model.holdsDraft)
    }

    @Test("with guests a click away asks and Return keeps editing")
    func guestClickAwayAsksAndReturnKeeps() async throws {
        let page = try await NotionPage.make()
        defer { page.close() }
        try await openNew(page, guests: [CalendarDraftGuest(email: "guest@example.com", name: "Guest")])
        await chooseSecond(page)
        #expect(page.gate.question?.defaultAnswer == .cancel)
        #expect(page.gate.question?.choices.map(\.title).contains(CalendarQuestionCopy.sendInvite) == true)
        #expect(page.gate.question?.choices.map(\.title).contains(CalendarQuestionCopy.saveWithoutMail) == true)
        #expect(page.gate.question?.choices.map(\.title).contains(CalendarQuestionCopy.keepEditing) == true)
        #expect(page.gate.question?.choices.map(\.title).contains(CalendarQuestionCopy.discard) == true)
        try await page.press("\r", 36)
        #expect(page.gate.question == nil)
        #expect(page.model.holdsDraft)
        #expect(page.provider.writes.isEmpty)
        #expect(page.model.chosenBlockID != .event(CalendarAnswers.key(page.second)))
    }

    @Test("Send invite sends once without a second question")
    func sendInviteSendsOnce() async throws {
        let page = try await NotionPage.make()
        defer { page.close() }
        try await openNew(page, guests: [CalendarDraftGuest(email: "guest@example.com", name: "Guest")])
        let send = try #require(page.probe.node(label: CalendarQuestionCopy.sendInvite), "no Send invite button")
        #expect(send.press())
        await page.probe.settle()
        await page.gate.work?.value
        #expect(page.provider.writes.count == 1)
        #expect(page.provider.writes.first?.query.contains("sendUpdates=all") == true)
        #expect(page.gate.question == nil)
    }

    @Test("an unchanged event with guests closes silently")
    func unchangedGuestsCloseSilently() async throws {
        let page = try await NotionPage.make()
        defer { page.close() }
        try await openStored(page, guests: true)
        await chooseSecond(page)
        #expect(page.model.chosenBlockID == .event(CalendarAnswers.key(page.second)))
        #expect(!page.model.holdsDraft)
        #expect(page.gate.question == nil)
        #expect(page.provider.writes.isEmpty)
    }

    @Test("a failed write keeps the text and does not open the other event")
    func failedWriteKeepsText() async throws {
        let page = try await NotionPage.make()
        defer { page.close() }
        try await openNew(page)
        page.provider.refusesNext = 500
        await chooseSecond(page)
        await page.gate.work?.value
        #expect(page.model.holdsDraft)
        guard case .draft(let kept) = page.model.panelContent else {
            Issue.record("the failed draft is gone")
            return
        }
        #expect(kept.event.title == "Typed title")
        #expect(page.gate.failure?.canRetry == true)
        #expect(page.model.chosenBlockID != .event(CalendarAnswers.key(page.second)))
    }

    @Test("leaving by the side nav waits for the write and then opens the page")
    func sideNavWaitsForWrite() async throws {
        let page = try await NotionPage.make()
        defer { page.close() }
        try await openNew(page)
        page.fixture.appState.selectedTab = .meetings
        // The didSet guard rejects the first assignment synchronously, before the fake write can finish.
        #expect(page.fixture.appState.selectedTab == .calendar, "the page left before the write landed")
        await page.probe.settle()
        await page.gate.work?.value
        #expect(page.provider.writes.count == 1)
        #expect(page.fixture.appState.selectedTab == .meetings)
    }

    @Test("removing the last guest still asks before the update")
    func removingLastGuestAsks() async throws {
        let page = try await NotionPage.make()
        defer { page.close() }
        try await openStored(page, guests: true)
        guard case .draft(var draft) = page.model.panelContent else {
            Issue.record("no stored draft")
            return
        }
        CalendarScreenGuestModel.remove("guest@example.com", from: &draft)
        page.model.updateDraft(draft)
        await chooseSecond(page)
        #expect(page.gate.question?.choices.map(\.title).contains(CalendarQuestionCopy.sendUpdate) == true)
        #expect(page.provider.writes.isEmpty)
        page.gate.answer(.quiet)
        await page.gate.work?.value
        #expect(page.provider.writes.count == 1)
        #expect(page.provider.writes.first?.query == "sendUpdates=none")
        #expect(page.model.chosenBlockID == .event(CalendarAnswers.key(page.second)))
    }

    @Test("a click on an empty place outside the form saves the draft")
    func emptyPlacesSave() async throws {
        let page = try await NotionPage.make()
        defer { page.close() }
        // The hour gutter left of the day columns.
        try await openNew(page)
        let hour = try #require(page.probe.node(containing: "8:00"), "no hour label in the gutter")
        let hourFrame = try #require(page.probe.localFrame(hour))
        try await page.click(CGPoint(x: hourFrame.midX, y: hourFrame.midY))
        await page.gate.work?.value
        #expect(page.provider.writes.count == 1, "the gutter click saved nothing")
        #expect(!page.model.holdsDraft, "the form stayed open after the gutter click")
        // The blank of the day head, on the zone name left of the day buttons.
        try await openNew(page)
        let zone = try #require(page.probe.node(containing: "CET"), "no zone name in the day head")
        let zoneFrame = try #require(page.probe.localFrame(zone))
        try await page.click(CGPoint(x: zoneFrame.midX, y: zoneFrame.midY))
        await page.gate.work?.value
        #expect(page.provider.writes.count == 2, "the day head click saved nothing")
        #expect(!page.model.holdsDraft, "the form stayed open after the day head click")
    }

    @Test("a half-typed guest address says what to do, and Escape asks before dropping it")
    func guestTypingCaptionAndEscape() async throws {
        let page = try await NotionPage.make()
        defer { page.close() }
        try await openNew(page)
        try await page.type("jordan@", into: CalendarScreenFormCopy.guestLabel)
        #expect(page.probe.strings.contains(CalendarScreenFormCopy.guestTyping),
                "no quiet caption stood under the guest field")
        // Escape asks before dropping the work, as it does for any other work.
        _ = page.probe.window.makeFirstResponder(nil)
        try await page.press("\u{1B}", 53)
        #expect(page.probe.node(label: CalendarQuestionCopy.discardTitle) != nil,
                "Escape dropped the half-typed address without a word")
        #expect(page.model.holdsDraft)
        #expect(page.provider.writes.isEmpty)
    }

    @Test("the foot says the event saves when you leave, and says nothing with guests")
    func footCaption() async throws {
        let page = try await NotionPage.make()
        defer { page.close() }
        try await openNew(page)
        #expect(page.probe.strings.contains(CalendarScreenFormCopy.savesWhenYouLeave),
                "the foot without guests says nothing about saving by itself")
        // With guests the caption goes and the send button stands.
        page.model.editDraft {
            $0.event.guests = [CalendarDraftGuest(email: "jordan@example.com", name: "Jordan Vale")]
        }
        await page.probe.settle()
        #expect(!page.probe.strings.contains(CalendarScreenFormCopy.savesWhenYouLeave),
                "the caption stood beside the send button")
        #expect(page.probe.node(label: CalendarQuestionCopy.sendInvite) != nil)
    }

    @Test("the fields are off while a write runs, for as short as it lasts")
    func fieldsOffDuringWrite() async throws {
        let holder = WriteHolder()
        let page = try await NotionPage.make { provider in
            CalendarWriter { account, calendar in
                CalendarGoogleBackend(
                    calendar: calendar,
                    transport: { request in
                        await holder.wait()
                        return try await provider.transport(request)
                    },
                    token: { _ in "token" }, timeZone: WriteFixture.utc, pause: {})
            }
        }
        defer { page.close() }
        try await openNew(page)
        page.model.trigger(.commandReturn)
        await page.probe.settle()
        let fields = editableFields(in: page.probe)
        #expect(!fields.isEmpty)
        #expect(fields.allSatisfy { !$0.isEnabled }, "a field stayed on while the write ran")
        holder.open()
        await page.gate.work?.value
        #expect(page.provider.writes.count == 1)
        #expect(!page.model.holdsDraft)
    }
}

// MARK: - Zone repairs, hosted

/// A page over one invented account, for the zone repairs: the form of a stored event whose
/// zone is not this Mac's, and of an Outlook event whose zone name the Mac cannot read.
@MainActor
private struct ZonePage {
    let fixture: Fixture
    let model: CalendarScreenModel
    let gate: CalendarScreenCommit
    let probe: RenderedViewProbe<AnyView>

    static func make(account: CalendarAccount, calendar: CalendarAccountCalendar,
                     event: UnifiedCalendarEvent, now: Date) async throws -> ZonePage {
        let fixture = try Fixture.make()
        fixture.controller.calendarAccountStore = CalendarAccountStore(
            defaults: nil, initialAccounts: [account])
        fixture.controller.calendarWriteConsentStore = CalendarWriteConsentStore(
            defaults: nil, initialConsent: [account.id: true])
        fixture.controller.refreshCalendarAccounts()
        fixture.controller.calendarAnswers.setCalendars([calendar], for: account.id)
        fixture.appState.selectedTab = .calendar
        fixture.appState.calendarPageDay = now
        let model = CalendarScreenModel(store: nil)
        let gate = CalendarScreenCommit(
            appState: fixture.appState, controller: fixture.controller, model: model,
            writer: WriteFixture.writer(FakeCalendarProvider()), store: nil)
        gate.announce = { _ in }
        var input = CalendarPageRenderInput(now: now)
        input.events = [event]
        let probe = RenderedViewProbe(
            AnyView(CalendarScreen(appState: fixture.appState, controller: fixture.controller, model: model, gate: gate)
                .environment(\.calendarPageNow, now)
                .environment(\.calendarPageRenderInput, input)),
            width: 1372, height: 900)
        await probe.settle()
        TranscriberHeadlessPresentationOrderInTransparent(probe.window)
        await probe.settle()
        return ZonePage(fixture: fixture, model: model, gate: gate, probe: probe)
    }

    func close() { probe.close() }

    func type(_ text: String, into label: String) async throws {
        let node = try #require(probe.node(label: label), "no field named \(label)")
        let frame = try #require(probe.localFrame(node))
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            let height = probe.window.contentView?.bounds.height ?? 0
            let event = try #require(NSEvent.mouseEvent(
                with: type, location: NSPoint(x: frame.midX, y: height - frame.midY), modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: probe.window.windowNumber,
                context: nil, eventNumber: 0, clickCount: 1, pressure: type == .leftMouseUp ? 0 : 1))
            probe.window.sendEvent(event)
        }
        await probe.settle(2, milliseconds: 10)
        let editor = try #require(probe.window.firstResponder as? NSTextView, "\(label) took no caret")
        editor.selectAll(nil)
        editor.insertText(text, replacementRange: editor.selectedRange())
        await probe.settle()
    }
}

@MainActor
@Suite("CalendarNotion zone repairs", .serialized)
struct CalendarNotionZoneRepairTests {
    private static func date(_ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: day, hour: hour, minute: minute))!
    }

    private static let now = date(11, 9)

    @Test("a typed clock time reads in the zone of the draft, not in this Mac's zone")
    func typedTimeReadsInDraftZone() async throws {
        let newYork = TimeZone(identifier: "America/New_York")!
        #expect(newYork.identifier != TimeZone.current.identifier)
        let account = CalendarAccount(id: "work", email: "alex@example.com", provider: .google)
        let calendar = CalendarAccountCalendar(
            id: "team", accountID: account.id, name: "Team", isPrimary: true, colorHex: "#4DB8FF",
            accessRole: "writer", onlineMeetingProvider: "hangoutsMeet")
        var event = UnifiedCalendarEvent(
            id: "evt1", title: "Sample review",
            startDate: Self.date(11, 10), endDate: Self.date(11, 10, 30),
            isAllDay: false, source: .googleCalendar, calendarID: calendar.id)
        event.accountID = account.id
        event.canModify = true
        event.timeZone = newYork
        let page = try await ZonePage.make(account: account, calendar: calendar, event: event, now: Self.now)
        defer { page.close() }
        page.model.choose(.draft(CalendarScreenFormModel.editing(event, folderID: nil)))
        await page.probe.settle()

        // What the field must hand over when the person types 14:00 into a form that reads New York.
        var newYorkCalendar = Calendar(identifier: .gregorian)
        newYorkCalendar.timeZone = newYork
        let expected = CalendarTimeEntry.date(event.startDate, at: (14, 0), calendar: newYorkCalendar)
        try await page.type("14:00", into: CalendarCopy.EventEditor.startTime)
        guard case .draft(let draft) = page.model.panelContent else {
            Issue.record("the form closed while typing")
            return
        }
        #expect(draft.typedDates.startTime == .readable(expected),
                "the typed clock was read in this Mac's zone: \(String(describing: draft.typedDates.startTime))")
    }

    @Test("an Outlook event whose zone name this Mac cannot read shows no zone word in its form")
    func unreadableZoneShowsNoWord() async throws {
        let held = WriteFixture.outlookEvent(extra: [
            "originalStartTimeZone": "W. Europe Standard Time",
            "originalEndTimeZone": "W. Europe Standard Time",
        ])
        let event = WriteFixture.unified(outlook: held)
        #expect(event.timeZone == nil, "the fixture must hold a zone name the Mac cannot read")
        let page = try await ZonePage.make(
            account: WriteFixture.outlook, calendar: WriteFixture.calendar(WriteFixture.outlook.id),
            event: event, now: Self.now)
        defer { page.close() }
        page.model.choose(.draft(CalendarScreenFormModel.editing(event, folderID: nil)))
        await page.probe.settle()
        #expect(page.probe.node(label: CalendarScreenFormCopy.timeZone) == nil,
                "the form named a zone for an event whose zone it cannot read")
    }

    @Test("the zone menu builds its rows only when the menu opens")
    func zoneRowsBuiltOnlyOnOpen() async throws {
        let page = try await NotionPage.make()
        defer { page.close() }
        let start = Self.date(11, 16)
        page.model.startDraft(in: CalendarEditSlot(start: start, end: start.addingTimeInterval(1800)))
        let before = PerformanceCounters.value(.calendarZoneMenuRows)
        await page.probe.settle()
        #expect(PerformanceCounters.value(.calendarZoneMenuRows) == before,
                "the form built the zone rows while it only stood there")
        // Opening the menu builds them, once.
        page.fixture.openItemContextMenu(in: page.probe.window) { $0 == "calendar-screen.form.zone" }
        await page.probe.settle()
        #expect(PerformanceCounters.value(.calendarZoneMenuRows) > before, "opening the menu built no rows")
    }
}

@MainActor
@Suite("Calendar strip free cell", .serialized)
struct CalendarStripCellClickTests {
    private static func date(_ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: day, hour: hour, minute: minute))!
    }

    @Test("a click on the free cell of the standing all day row makes an all day draft on that day")
    func freeCellClickMakesAllDayDraft() async throws {
        let account = CalendarAccount(id: "work", email: "alex@example.com", provider: .google)
        let calendar = CalendarAccountCalendar(
            id: "team", accountID: account.id, name: "Team", isPrimary: true, colorHex: "#4DB8FF",
            accessRole: "writer", onlineMeetingProvider: "hangoutsMeet")
        var event = UnifiedCalendarEvent(
            id: "evt1", title: "Sample review",
            startDate: Self.date(11, 10), endDate: Self.date(11, 10, 30),
            isAllDay: false, source: .googleCalendar, calendarID: calendar.id)
        event.accountID = account.id
        event.canModify = true
        let page = try await ZonePage.make(
            account: account, calendar: calendar, event: event, now: Self.date(11, 9))
        defer { page.close() }
        await page.probe.settle()

        // The standing row holds one free cell per shown day, and each names its day.
        let cells = page.probe.nodes.filter { ($0.label ?? "").hasPrefix("New all day event, ") }
        #expect(!cells.isEmpty, "the standing all day row showed no free cell")
        let cell = try #require(cells.first)
        let frame = try #require(page.probe.localFrame(cell))
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            let height = page.probe.window.contentView?.bounds.height ?? 0
            let click = try #require(NSEvent.mouseEvent(
                with: type, location: NSPoint(x: frame.midX, y: height - frame.midY), modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: page.probe.window.windowNumber,
                context: nil, eventNumber: 0, clickCount: 1, pressure: type == .leftMouseUp ? 0 : 1))
            page.probe.window.sendEvent(click)
        }
        await page.probe.settle()

        guard case .draft(let draft) = page.model.panelContent else {
            Issue.record("a click on the free cell of the standing row opened no all day draft")
            return
        }
        #expect(draft.event.isAllDay, "the click on the free cell made a timed draft")
        let words = CalendarScreenPanelModel.words(draft.event.start, format: "EEEE d MMM", calendar: .current)
        #expect(cell.label == CalendarScreenStripMonthCopy.newAllDay(words),
                "the draft landed on another day than the clicked cell names")
    }
}
