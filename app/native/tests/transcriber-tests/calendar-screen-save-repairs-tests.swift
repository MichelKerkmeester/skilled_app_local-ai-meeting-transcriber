// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Save Repairs Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The repairs of the way an event is saved, each proven on the stand-in writer and the model.
// No real calendar, no network, no mail before a yes. Every account, person and event is invented.
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
private final class SaveRepairRig {
    let fixture: Fixture
    let provider = FakeCalendarProvider()
    let model = CalendarScreenModel(store: nil)
    let gate: CalendarScreenCommit
    var terminated = false

    init() throws {
        fixture = try Fixture.make()
        fixture.controller.calendarAccountStore = CalendarAccountStore(
            defaults: nil, initialAccounts: [WriteFixture.google])
        fixture.controller.calendarWriteConsentStore = CalendarWriteConsentStore(
            defaults: nil, initialConsent: [WriteFixture.google.id: true])
        fixture.controller.refreshCalendarAccounts()
        fixture.controller.calendarAnswers.setCalendars(
            [WriteFixture.calendar(WriteFixture.google.id)], for: WriteFixture.google.id)
        fixture.appState.selectedTab = .calendar
        fixture.appState.usesCalendarScreen = true
        gate = CalendarScreenCommit(
            appState: fixture.appState, controller: fixture.controller, model: model,
            writer: WriteFixture.writer(provider), store: nil)
        gate.requestTermination = { [weak self] in self?.terminated = true }
    }

    func openDraft(title: String, guests: [CalendarDraftGuest] = []) {
        let start = WriteFixture.date("2027-01-11T16:00:00Z")
        model.startDraft(in: CalendarEditSlot(start: start, end: start.addingTimeInterval(1800)))
        model.editDraft {
            $0.event.title = title
            $0.event.guests = guests.isEmpty ? nil : guests
        }
    }

    func trigger(_ trigger: CalendarSaveTrigger) async {
        model.trigger(trigger)
        await gate.work?.value
    }

    /// The one event the stand-in holds, with a version of its own where the test names one.
    func version(_ tag: String, summary: String? = nil) {
        guard let key = provider.events.keys.first else { return }
        provider.events[key]?["etag"] = tag
        if let summary { provider.events[key]?["summary"] = summary }
    }
}

@Suite("Calendar screen save repairs")
@MainActor
struct CalendarScreenSaveRepairsTests {
    @Test("a create whose answer was lost and was edited becomes an edit of the found event")
    func lostCreateEditedBecomesEdit() async throws {
        // The first create lands, and its answer is lost.
        let rig = try SaveRepairRig()
        rig.openDraft(title: "Quillet follow-up")
        rig.provider.losesNextAnswer = true
        await rig.trigger(.commandReturn)
        #expect(rig.gate.failure?.mayHaveLanded == true)
        #expect(rig.provider.events.count == 1)

        // The person edits the draft and saves again: the create becomes an edit of the event
        // the first try made, and no second event is made over it.
        rig.model.editDraft { $0.event.title = "Other words" }
        await rig.trigger(.commandReturn)
        #expect(rig.provider.events.count == 1, "a second event was made over the first")
        #expect(rig.provider.writes.filter { $0.method == "POST" }.count == 1, "the create was posted twice")
        guard case .draft(let adopted) = rig.model.panelContent else {
            Issue.record("the form did not stay with the found event")
            return
        }
        #expect(adopted.original != nil, "the draft did not become an edit of the found event")
        #expect(adopted.original?.title == "Quillet follow-up")
        #expect(adopted.event.title == "Other words", "the drafted words were lost")
        #expect(adopted.saving == nil, "the next proposal must take a new id")
        #expect(rig.gate.failure?.message == CalendarCopy.Write.foundToEdit)

        // The next save writes the difference under a new id, and the form closes on the event.
        await rig.trigger(.commandReturn)
        #expect(rig.gate.failure == nil)
        #expect(rig.provider.events.count == 1)
        #expect(rig.provider.events.values.first?["summary"] as? String == "Other words")
        #expect(!rig.model.holdsDraft, "the form did not close after the save")

        // An event somebody else changed in between is still refused by the edit's version check.
        let other = try SaveRepairRig()
        other.openDraft(title: "Quillet follow-up")
        other.provider.losesNextAnswer = true
        await other.trigger(.commandReturn)
        other.version("v1")
        other.model.editDraft { $0.event.title = "Other words" }
        await other.trigger(.commandReturn)
        guard case .draft = other.model.panelContent else {
            Issue.record("the draft did not stay for the outside change")
            return
        }
        other.version("theirs", summary: "Theirs")
        let writesBefore = other.provider.writes.count
        await other.trigger(.commandReturn)
        #expect(other.gate.failure?.message.contains(CalendarCopy.Write.changedWhileSaving) == true)
        #expect(other.provider.writes.count == writesBefore, "the refused save wrote anyway")
        #expect(other.provider.events.values.first?["summary"] as? String == "Theirs",
                "the save wrote over the outside change")

        // With guests, nothing is mailed that this save did not choose.
        for (choice, expected) in [(CalendarSaveTrigger.saveQuietButton, "sendUpdates=none"),
                                   (CalendarSaveTrigger.sendButton, "sendUpdates=all")] {
            let mail = try SaveRepairRig()
            mail.openDraft(title: "Quillet follow-up", guests: [CalendarDraftGuest(email: "jordan@example.com")])
            mail.provider.losesNextAnswer = true
            await mail.trigger(.sendButton)
            #expect(mail.provider.events.count == 1)
            mail.model.editDraft { $0.event.title = "Other words" }
            await mail.trigger(.sendButton)
            guard case .draft(let adoptedMail) = mail.model.panelContent else {
                Issue.record("the guest draft did not stay with the found event")
                continue
            }
            #expect(adoptedMail.original != nil, "the guest draft did not become an edit")
            #expect(mail.provider.events.count == 1, "a second event was made over the first")
            let posts = mail.provider.writes.filter { $0.method == "POST" }.count
            await mail.trigger(choice)
            #expect(mail.gate.failure == nil)
            #expect(mail.provider.events.count == 1)
            #expect(mail.provider.writes.filter { $0.method == "POST" }.count == posts,
                    "\(choice) made a second event")
            #expect(mail.provider.writes.last?.query.contains(expected) == true,
                    "\(choice) mailed against the choice of this save")
            #expect(mail.provider.events.values.first?["summary"] as? String == "Other words")
        }
    }

    @Test("a save refused because the event changed says so without the word undo")
    func saveRefusedForChangedEventSentence() async {
        let provider = FakeCalendarProvider()
        let item = WriteFixture.googleEvent(extra: ["etag": "v1"])
        provider.events["evt1"] = item
        let writer = WriteFixture.writer(provider)
        let event = WriteFixture.unified(google: item)
        provider.events["evt1"]?["etag"] = "v2"
        provider.events["evt1"]?["summary"] = "Theirs"
        let error = await WriteFixture.failure {
            try await writer.perform(WriteFixture.change(WriteFixture.edited(event) { $0.title = "Mine" }))
        }
        #expect(error == .refused(CalendarCopy.Write.changedWhileSaving))
        #expect(CalendarCopy.Write.changedWhileSaving == "This event changed in your calendar, so nothing was saved.")
        #expect(!CalendarCopy.Write.changedWhileSaving.contains("undo"))
        #expect(provider.writes.isEmpty, "the refused save wrote anyway")
        // The undo word stays where an undo is refused.
        #expect(CalendarCopy.Write.changedSince.contains("undo"))
    }

    @Test("a quit that comes while the discard question stands is kept, so Discard also quits")
    func quitKeptWhileDiscardQuestionStands() async throws {
        let rig = try SaveRepairRig()
        rig.openDraft(title: "Quillet follow-up")
        rig.model.trigger(.escape)
        #expect(rig.model.discardQuestion != nil)
        // The quit comes while the question stands: it is held, not dropped.
        let allowed = rig.fixture.appState.calendarSaveGuard?(.quit, .quit)
        #expect(allowed == false, "the quit was not held by the standing question")
        rig.model.discardDraft()
        #expect(rig.terminated, "Discard did not also quit")
    }

    @Test("a held quit brings the window forward only when the window stands closed")
    func heldQuitBringsClosedWindowForward() {
        #expect(TranscriberController.bringsWindowForwardForHeldQuit(windowIsVisible: false))
        #expect(!TranscriberController.bringsWindowForwardForHeldQuit(windowIsVisible: true))
        #expect(!TranscriberController.bringsWindowForwardForHeldQuit(windowIsVisible: nil))
    }

    @Test("the key on Try again retries the same proposal with its mail answer, with guests too")
    func tryAgainKeyRetriesWithGuests() async throws {
        let rig = try SaveRepairRig()
        rig.openDraft(title: "Quillet follow-up", guests: [CalendarDraftGuest(email: "jordan@example.com")])
        rig.provider.refusesNext = 500
        await rig.trigger(.sendButton)
        #expect(rig.gate.failure?.canRetry == true)
        #expect(rig.provider.writes.count == 1)
        #expect(rig.provider.writes.last?.query.contains("sendUpdates=all") == true)
        // The key the Try again button shows retries the same proposal, with the same mail answer.
        await rig.trigger(.commandReturn)
        #expect(rig.gate.failure == nil)
        #expect(rig.provider.writes.count == 2, "the shown key did not retry the write")
        #expect(rig.provider.writes.last?.query.contains("sendUpdates=all") == true, "the mail answer changed")
        #expect(rig.provider.events.count == 1)
    }

    @Test("the discard question says when a lost create may already stand in the calendar")
    func discardSaysCreateMayHaveLanded() async throws {
        let rig = try SaveRepairRig()
        rig.openDraft(title: "Quillet follow-up")
        rig.provider.losesNextAnswer = true
        await rig.trigger(.commandReturn)
        #expect(rig.gate.failure?.mayHaveLanded == true)
        rig.model.trigger(.escape)
        #expect(rig.model.discardQuestion?.message == CalendarQuestionCopy.mayAlreadyBeInCalendar)
        #expect(CalendarQuestionCopy.mayAlreadyBeInCalendar == "It may already be in your calendar.")

        // A draft whose create did not may have landed asks without the sentence.
        let plain = try SaveRepairRig()
        plain.openDraft(title: "Quillet follow-up")
        plain.model.trigger(.escape)
        #expect(plain.model.discardQuestion != nil)
        #expect(plain.model.discardQuestion?.message == "")
    }
}
