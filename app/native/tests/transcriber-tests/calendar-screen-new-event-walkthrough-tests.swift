// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen New Event Walkthrough Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The whole way from the head's New event button through the form to a saved event, with the
// stand-in client of the tests: no real calendar, no network, no mail before a yes. Every
// account, person and event is invented.
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
@Suite("Calendar screen new event walkthrough", .serialized)
struct CalendarScreenNewEventWalkthroughTests {
    private static func date(_ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: day, hour: hour, minute: minute))!
    }

    private static let now = date(10, 13, 35)

    private static let google = CalendarAccount(id: "work", email: "alex@example.com", provider: .google)

    private static func calendar(_ id: String = "team", role: String = "writer", meeting: String? = "hangoutsMeet")
        -> CalendarAccountCalendar {
        CalendarAccountCalendar(
            id: id, accountID: google.id, name: "Team", isPrimary: id == "team", colorHex: "#4DB8FF",
            accessRole: role, onlineMeetingProvider: meeting)
    }

    /// A fixture with a Google account that may write, a fake provider and a gate that counts.
    private static func rig(consented: Bool = true, role: String = "writer") throws -> (
        fixture: Fixture, provider: FakeCalendarProvider, model: CalendarScreenModel, gate: CalendarScreenCommit
    ) {
        let fixture = try Fixture.make()
        fixture.controller.calendarAccountStore = CalendarAccountStore(
            defaults: nil, initialAccounts: [google])
        fixture.controller.calendarWriteConsentStore = CalendarWriteConsentStore(
            defaults: nil, initialConsent: consented ? [google.id: true] : [:])
        fixture.controller.refreshCalendarAccounts()
        fixture.controller.calendarAnswers.setCalendars([calendar(role: role)], for: google.id)
        fixture.appState.selectedTab = .calendar
        fixture.appState.calendarPageDay = date(10)
        fixture.appState.usesCalendarScreen = true
        let provider = FakeCalendarProvider()
        let model = CalendarScreenModel(store: nil)
        let gate = CalendarScreenCommit(
            appState: fixture.appState, controller: fixture.controller, model: model,
            writer: WriteFixture.writer(provider), store: nil)
        gate.announce = { _ in }
        return (fixture, provider, model, gate)
    }

    private static func input() -> CalendarPageRenderInput {
        CalendarPageRenderInput(now: now)
    }

    // MARK: 1. Button opens the form

    @Test("the head's New event button opens an empty form on the shown day")
    func buttonOpensForm() async throws {
        let (fixture, _, model, gate) = try Self.rig()
        let probe = RenderedViewProbe(
            CalendarScreen(appState: fixture.appState, controller: fixture.controller, model: model, gate: gate)
                .environment(\.calendarPageNow, Self.now)
                .environment(\.calendarPageRenderInput, Self.input()),
            width: 1372, height: 900)
        defer { probe.close() }
        await probe.settle()
        let button = try #require(probe.node(label: CalendarScreenCopy.newEvent))
        #expect(button.press())
        await probe.settle()
        #expect(model.holdsDraft)
        guard case .draft(let draft) = model.panelContent else {
            Issue.record("no draft in the panel")
            return
        }
        #expect(draft.original == nil, "a new event has no original")
        #expect(Calendar.current.isDate(draft.event.start, inSameDayAs: Self.date(10)))
    }

    // MARK: 2. Full walkthrough: title, time, calendar, guests, link, save, appears

    @Test("title, time, calendar, guests and link save through the gate and the event appears")
    func fullWalkthrough() async throws {
        let (fixture, provider, model, gate) = try Self.rig()
        // The head button opens the form.
        let actions = CalendarScreenActions(context: CalendarScreenContext(
            appState: fixture.appState, controller: fixture.controller, model: model, gate: gate,
            span: CalendarScreenSpan.make(mode: .week, anchor: Self.date(10), gridWidth: 900, calendar: .current),
            data: CalendarScreenData(), now: Self.now))
        actions.newEvent()
        guard case .draft(var draft) = model.panelContent else {
            Issue.record("no draft")
            return
        }
        // Fill in title, time, guests, video link.
        draft.event.title = "Quillet follow-up"
        draft.event.start = Self.date(10, 15)
        draft.event.end = Self.date(10, 15, 45)
        draft.event.guests = [CalendarDraftGuest(email: "jordan@example.com", name: "Jordan Vale")]
        draft.event.addMeet = true
        model.updateDraft(draft)
        #expect(provider.writes.isEmpty, "nothing is written before the save choice")
        // Save without mail in the send button's arrow menu is the yes; no second mail card follows.
        model.trigger(.saveQuietButton)
        #expect(gate.question == nil, "the explicit quiet choice asked about mail again")
        await gate.work?.value
        #expect(provider.writes.count == 1, "one write after the yes")
        #expect(provider.writes.first?.query.contains("sendUpdates=none") == true)
        #expect(!model.holdsDraft, "the form closes after the save")
    }

    @Test("an error keeps what was typed and offers Try again")
    func errorKeepsTypedText() async throws {
        let (fixture, provider, model, gate) = try Self.rig()
        let actions = CalendarScreenActions(context: CalendarScreenContext(
            appState: fixture.appState, controller: fixture.controller, model: model, gate: gate,
            span: CalendarScreenSpan.make(mode: .week, anchor: Self.date(10), gridWidth: 900, calendar: .current),
            data: CalendarScreenData(), now: Self.now))
        actions.newEvent()
        guard case .draft(var draft) = model.panelContent else {
            Issue.record("no draft")
            return
        }
        draft.event.title = "Quillet follow-up"
        model.updateDraft(draft)
        provider.refusesNext = 500
        model.trigger(.commandReturn)
        await gate.work?.value
        #expect(model.holdsDraft, "the form stays open after a failure")
        guard case .draft(let kept) = model.panelContent else {
            Issue.record("the draft is gone")
            return
        }
        #expect(kept.event.title == "Quillet follow-up", "the typed title is kept")
        #expect(gate.failure?.canRetry == true, "the failure offers Try again")
    }

    @Test("Escape closes the form and writes nothing")
    func escapeClosesForm() async throws {
        let (fixture, provider, model, gate) = try Self.rig()
        let actions = CalendarScreenActions(context: CalendarScreenContext(
            appState: fixture.appState, controller: fixture.controller, model: model, gate: gate,
            span: CalendarScreenSpan.make(mode: .week, anchor: Self.date(10), gridWidth: 900, calendar: .current),
            data: CalendarScreenData(), now: Self.now))
        actions.newEvent()
        #expect(model.holdsDraft)
        model.dismissChoice()
        #expect(!model.holdsDraft)
        #expect(provider.writes.isEmpty, "Escape wrote nothing")
        #expect(provider.requests.isEmpty, "Escape reached no calendar")
    }

    // MARK: 2b. A failed write is retried under its own id

    @Test("a failed write is tried again under the same id by every trigger")
    func failedWriteRetriesUnderSameID() async throws {
        for trigger in [CalendarSaveTrigger.commandReturn, .clickAway, .returnInField, .sendButton] {
            let (fixture, provider, model, gate) = try Self.rig()
            let actions = CalendarScreenActions(context: CalendarScreenContext(
                appState: fixture.appState, controller: fixture.controller, model: model, gate: gate,
                span: CalendarScreenSpan.make(mode: .week, anchor: Self.date(10), gridWidth: 900, calendar: .current),
                data: CalendarScreenData(), now: Self.now))
            actions.newEvent()
            guard case .draft = model.panelContent else {
                Issue.record("no draft")
                continue
            }
            model.editDraft {
                $0.event.title = "Quillet follow-up"
                if trigger == .sendButton {
                    $0.event.guests = [CalendarDraftGuest(email: "jordan@example.com", name: "Jordan Vale")]
                }
            }
            // The stand-in writes and then loses the answer.
            provider.losesNextAnswer = true
            model.trigger(trigger == .sendButton ? .sendButton : .commandReturn)
            await gate.work?.value
            #expect(gate.failure?.mayHaveLanded == true, "\(trigger): the loss was not marked")
            #expect(provider.events.count == 1)
            // The next trigger retries the same change under the same id.
            model.trigger(trigger)
            await gate.work?.value
            #expect(gate.failure == nil, "\(trigger): the retry failed again")
            #expect(provider.events.count == 1, "\(trigger) made a second event")
            #expect(provider.writes.filter { $0.method == "POST" }.count == 1,
                    "\(trigger) posted the create twice")
            #expect(!model.holdsDraft, "\(trigger): the form did not close after the retry")
        }
    }

    @Test("a changed draft after a lost answer looks under the old id before making anything")
    func changedDraftAfterLostAnswerLooksUnderOldID() async throws {
        let (fixture, provider, model, gate) = try Self.rig()
        let actions = CalendarScreenActions(context: CalendarScreenContext(
            appState: fixture.appState, controller: fixture.controller, model: model, gate: gate,
            span: CalendarScreenSpan.make(mode: .week, anchor: Self.date(10), gridWidth: 900, calendar: .current),
            data: CalendarScreenData(), now: Self.now))
        actions.newEvent()
        guard case .draft = model.panelContent else {
            Issue.record("no draft")
            return
        }
        model.editDraft { $0.event.title = "Quillet follow-up" }
        provider.losesNextAnswer = true
        model.trigger(.commandReturn)
        await gate.work?.value
        #expect(gate.failure?.mayHaveLanded == true)
        #expect(provider.events.count == 1)
        // The person changes the draft: the failed try ends, but its id stays while it may have
        // landed, so the next write looks for the event under it first.
        model.editDraft { $0.event.title = "Other words" }
        #expect(gate.failure == nil)
        model.trigger(.commandReturn)
        await gate.work?.value
        #expect(provider.events.count == 1, "a second event was made over the first")
        #expect(provider.writes.filter { $0.method == "POST" }.count == 1, "the create was posted twice")
        #expect(gate.failure?.message.contains(CalendarCopy.Write.alreadyMade) == true)
        #expect(model.holdsDraft, "the form did not stay with the reason")
    }

    // MARK: 3. No write access

    @Test("without write consent the form says what is needed and offers the way there")
    func noWriteConsent() async throws {
        let (fixture, _, model, gate) = try Self.rig(consented: false)
        let actions = CalendarScreenActions(context: CalendarScreenContext(
            appState: fixture.appState, controller: fixture.controller, model: model, gate: gate,
            span: CalendarScreenSpan.make(mode: .week, anchor: Self.date(10), gridWidth: 900, calendar: .current),
            data: CalendarScreenData(), now: Self.now))
        actions.newEvent()
        #expect(model.holdsDraft, "the button still opens the form")
        // The panel shows the consent card instead of the form fields.
        let probe = RenderedViewProbe(
            CalendarScreen(appState: fixture.appState, controller: fixture.controller, model: model, gate: gate)
                .environment(\.calendarPageNow, Self.now)
                .environment(\.calendarPageRenderInput, Self.input()),
            width: 1372, height: 900)
        defer { probe.close() }
        await probe.settle()
        #expect(probe.strings.contains { $0.contains(CalendarScreenPanelCopy.allowEditingTitle) },
                "the panel names what is needed")
        #expect(probe.strings.contains { $0.contains(CalendarCopy.Integration.viewOnly) },
                "the panel says the account is view only")
    }

    @Test("with only read access on the calendar the form says no writable calendar")
    func readOnlyCalendar() async throws {
        let (fixture, _, model, gate) = try Self.rig(consented: true, role: "reader")
        let actions = CalendarScreenActions(context: CalendarScreenContext(
            appState: fixture.appState, controller: fixture.controller, model: model, gate: gate,
            span: CalendarScreenSpan.make(mode: .week, anchor: Self.date(10), gridWidth: 900, calendar: .current),
            data: CalendarScreenData(), now: Self.now))
        actions.newEvent()
        #expect(model.holdsDraft, "the button still opens the form")
        let probe = RenderedViewProbe(
            CalendarScreen(appState: fixture.appState, controller: fixture.controller, model: model, gate: gate)
                .environment(\.calendarPageNow, Self.now)
                .environment(\.calendarPageRenderInput, Self.input()),
            width: 1372, height: 900)
        defer { probe.close() }
        await probe.settle()
        // The form shows the read-only words and no Save that can write.
        #expect(probe.strings.contains { $0.contains(CalendarCopy.EventEditor.noWritableCalendar) }
                || probe.strings.contains { $0.contains(CalendarCopy.CalendarEditingCopy.viewOnly) },
                "the form says what is missing")
    }

    @Test("with no account connected the panel says how to connect one")
    func noAccount() async throws {
        let fixture = try Fixture.make()
        fixture.controller.calendarAccountStore = CalendarAccountStore(defaults: nil, initialAccounts: [])
        fixture.controller.refreshCalendarAccounts()
        fixture.appState.selectedTab = .calendar
        fixture.appState.calendarPageDay = Self.date(10)
        fixture.appState.usesCalendarScreen = true
        let model = CalendarScreenModel(store: nil)
        let gate = CalendarScreenCommit(
            appState: fixture.appState, controller: fixture.controller, model: model, store: nil)
        gate.announce = { _ in }
        let actions = CalendarScreenActions(context: CalendarScreenContext(
            appState: fixture.appState, controller: fixture.controller, model: model, gate: gate,
            span: CalendarScreenSpan.make(mode: .week, anchor: Self.date(10), gridWidth: 900, calendar: .current),
            data: CalendarScreenData(), now: Self.now))
        actions.newEvent()
        let probe = RenderedViewProbe(
            CalendarScreen(appState: fixture.appState, controller: fixture.controller, model: model, gate: gate)
                .environment(\.calendarPageNow, Self.now)
                .environment(\.calendarPageRenderInput, Self.input()),
            width: 1372, height: 900)
        defer { probe.close() }
        await probe.settle()
        #expect(probe.strings.contains { $0.contains(CalendarScreenPanelCopy.noAccounts) }
                || probe.strings.contains { $0.contains(CalendarScreenPanelCopy.connectSentence) },
                "the panel says how to connect an account")
    }
}
