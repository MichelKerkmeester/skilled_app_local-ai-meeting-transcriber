// ───────────────────────────────────────────────────────────────
// MODULE: People Drafts Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import TranscriberCore
import Testing
@testable import TranscriberApp

@MainActor
@Suite("People drafts")
struct PeopleDraftsTests {
    private func changedForm(personID: String) -> PeopleDrafts {
        let drafts = PeopleDrafts()
        let stored = PersonDetailsDraft()
        var typed = stored
        typed.jobTitle = "Surveyor"
        drafts.details = typed
        drafts.detailsInitial = stored
        drafts.detailsPersonID = personID
        return drafts
    }

    @Test("a changed Details form holds back another person and a closing panel")
    func changedFormAsks() {
        let drafts = changedForm(personID: "a")
        #expect(drafts.holdsBack("b"))
        #expect(drafts.holdsBack(nil))
        #expect(!drafts.holdsBack("a"))
    }

    @Test("an untouched form holds nobody and is dropped with the page")
    func untouchedFormLeaves() {
        let drafts = changedForm(personID: "a")
        drafts.details = drafts.detailsInitial
        #expect(!drafts.holdsBack("b"))
        drafts.dropUnchanged()
        #expect(drafts.details == nil)
    }

    @Test("leaving the page keeps the changed words with their person")
    func changedWordsStay() {
        let drafts = changedForm(personID: "a")
        drafts.pending = PeopleLeaveTarget(personID: "b", selection: nil)
        drafts.dropUnchanged()
        #expect(drafts.details?.jobTitle == "Surveyor")
        #expect(drafts.changedPersonID == "a")
        #expect(drafts.pending == nil)
    }

    @Test("a changed note holds back another person")
    func changedNoteAsks() {
        let drafts = PeopleDrafts()
        drafts.note = PersonNoteDraft(personID: "a", stored: "", text: "Prefers mornings")
        #expect(drafts.holdsBack("b"))
        drafts.discardAll()
        #expect(!drafts.holdsBack("b"))
    }

    @Test("a refused note save keeps the field open with the words and the reason")
    func refusedNoteStays() async {
        let drafts = PeopleDrafts()
        drafts.note = PersonNoteDraft(personID: "a", stored: "", text: "Prefers mornings")
        let failure = await drafts.saveNote { _, _ in "The library cannot be written." }
        #expect(failure == "The library cannot be written.")
        #expect(drafts.note?.text == "Prefers mornings")
        #expect(drafts.note?.failure == "The library cannot be written.")
        #expect(drafts.note?.saving == false)
    }

    @Test("a store that refuses the note leaves the field open")
    func storeRefusesNote() async throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("transcriber-people-drafts-\(UUID().uuidString).db")
        defer { try? FileManager.default.removeItem(at: url) }
        try DictationStore(databaseURL: url).migrateIfNeeded()
        let model = PeopleViewModel(databaseURL: url)
        let drafts = PeopleDrafts()
        // The store refuses a person it does not hold.
        drafts.note = PersonNoteDraft(personID: "nobody", stored: "", text: "Prefers mornings")
        await drafts.saveNote { await model.saveNote(personID: $0, note: $1) }
        #expect(drafts.note?.text == "Prefers mornings")
        #expect(drafts.note?.failure != nil)
    }

    @Test("a stored note closes the field")
    func storedNoteCloses() async {
        let drafts = PeopleDrafts()
        drafts.note = PersonNoteDraft(personID: "a", stored: "", text: "Prefers mornings")
        await drafts.saveNote { _, _ in nil }
        #expect(drafts.note == nil)
    }
}
