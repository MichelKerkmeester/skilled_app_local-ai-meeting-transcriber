// ───────────────────────────────────────────────────────────────
// MODULE: People Drafts Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import SwiftUI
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


// MARK: - 2. PAGE LEAVE AND SLOW SAVES
@MainActor
extension PeopleDraftsTests {
    @Test("words typed while a note save runs stay and update the stored words")
    func slowNoteSaveKeepsNewerWords() async {
        let gate = NoteSaveGate()
        let drafts = PeopleDrafts()
        drafts.note = PersonNoteDraft(personID: "a", stored: "", text: "Prefers mornings")
        let save = Task {
            await drafts.saveNote { _, _ in
                await gate.wait()
                return nil
            }
        }
        await gate.awaitEntered()
        drafts.note?.text = "Prefers mornings and short calls"
        await gate.open()
        #expect(await save.value == nil)
        #expect(drafts.note?.text == "Prefers mornings and short calls")
        #expect(drafts.note?.stored == "Prefers mornings")
        #expect(drafts.note?.saving == false)
    }

    @Test("a refused note save keeps its words and reason with the person when the page is left")
    func refusedNoteSurvivesPageLeave() async {
        let drafts = PeopleDrafts()
        drafts.note = PersonNoteDraft(personID: "a", stored: "", text: "Prefers mornings")
        _ = await drafts.saveNote { _, _ in "The library cannot be written." }
        drafts.dropUnchanged()
        #expect(drafts.note?.text == "Prefers mornings")
        #expect(drafts.note?.failure == "The library cannot be written.")
        #expect(drafts.note?.stored == "")
        #expect(drafts.changedPersonID == "a")
    }

    @Test("a Details form with a refused field keeps its words and reason when the page is left")
    func detailsRefusalSurvivesPageLeave() {
        let drafts = changedForm(personID: "a")
        drafts.details?.errors[PersonDetailsField.email.errorKey] = MeetingPersonEmail.formatMessage
        drafts.dropUnchanged()
        #expect(drafts.details?.jobTitle == "Surveyor")
        #expect(drafts.details?.errors[PersonDetailsField.email.errorKey] == MeetingPersonEmail.formatMessage)
        #expect(drafts.changedPersonID == "a")
    }

    @Test("a refused name edit returns with its text and reason after the page is left")
    @MainActor
    func refusedInlineEditSurvivesPageLeave() async throws {
        let library = SampleLibrary.preview()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let targetID = try #require(library.store.searchMeetingPeople(query: "Jordan Vale").first?.personID)
        let pages = PeoplePageSwitch()
        let probe = RenderedViewProbe(
            PeoplePageHost(pages: pages) {
                PeopleView(appState: library.controller.appState, controller: library.controller)
                    .environment(\.peopleInitialSelection, PeopleListLogic.personItemID(targetID))
            },
            width: 1225, height: 800)
        defer { probe.close() }
        #expect(await settlePeopleProbe(probe, seconds: 10) {
            editablePeopleFields(in: probe).contains { $0.stringValue == "Jordan Vale" } ||
                probe.nodes.contains { ($0.label ?? "").hasPrefix("Jordan Vale") }
        })
        let rename = try #require(NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: [.command], timestamp: 0,
            windowNumber: probe.window.windowNumber, context: nil, characters: "r",
            charactersIgnoringModifiers: "r", isARepeat: false, keyCode: 15))
        NSApp.sendEvent(rename)
        await probe.settle(16)
        #expect(await settlePeopleProbe(probe, seconds: 5) {
            editablePeopleFields(in: probe).contains { $0.stringValue == "Jordan Vale" }
        })
        let field = try #require(editablePeopleFields(in: probe).first { $0.stringValue == "Jordan Vale" })
        #expect(probe.window.makeFirstResponder(field))
        let editor = try #require(field.currentEditor() as? NSTextView)
        editor.selectAll(nil)
        editor.insertText("Avery Quinn", replacementRange: editor.selectedRange())
        await probe.settle(16)
        pages.showsContent = false
        await probe.settle(20)
        try? await Task.sleep(for: .milliseconds(800))
        pages.showsContent = true
        await probe.settle(24)
        let message = try #require(DictationStoreError.personRenameTaken.errorDescription)
        let errorLabel = PeopleCopy.Table.fieldError(field: PeopleCopy.Table.name, message: message)
        #expect(await settlePeopleProbe(probe, seconds: 10) {
            probe.strings.contains(errorLabel)
        }, "missing \(errorLabel) in \(probe.strings)")
        #expect(editablePeopleFields(in: probe).contains { $0.stringValue == "Avery Quinn" },
                "the typed name did not return: \(editablePeopleFields(in: probe).map(\.stringValue))")
        let stored = try #require(try library.store.searchMeetingPeople(query: "Jordan Vale").first)
        #expect(stored.displayName == "Jordan Vale")
    }
}

private actor NoteSaveGate {
    private var entered = false
    private var opened = false
    private var enteredWaiters: [CheckedContinuation<Void, Never>] = []
    private var openWaiters: [CheckedContinuation<Void, Never>] = []

    func wait() async {
        entered = true
        let waiting = enteredWaiters
        enteredWaiters.removeAll()
        for waiter in waiting { waiter.resume() }
        guard !opened else { return }
        await withCheckedContinuation { openWaiters.append($0) }
    }

    func awaitEntered() async {
        guard !entered else { return }
        await withCheckedContinuation { enteredWaiters.append($0) }
    }

    func open() {
        opened = true
        let waiting = openWaiters
        openWaiters.removeAll()
        for waiter in waiting { waiter.resume() }
    }
}

@MainActor
private final class PeoplePageSwitch: ObservableObject {
    @Published var showsContent = true
}

private struct PeoplePageHost<Content: View>: View {
    @ObservedObject var pages: PeoplePageSwitch
    let content: () -> Content

    init(pages: PeoplePageSwitch, @ViewBuilder content: @escaping () -> Content) {
        self.pages = pages
        self.content = content
    }

    var body: some View {
        if pages.showsContent { content() } else { Color.clear }
    }
}

@MainActor
private func editablePeopleFields(in probe: RenderedViewProbe<some View>) -> [NSTextField] {
    func all(_ view: NSView) -> [NSTextField] {
        ((view as? NSTextField).map { $0.isEditable ? [$0] : [] } ?? []) + view.subviews.flatMap(all)
    }
    guard let root = probe.window.contentView else { return [] }
    return all(root)
}

@MainActor
private func settlePeopleProbe<V: View>(_ probe: RenderedViewProbe<V>, seconds: Double = 8,
                                        until condition: () -> Bool) async -> Bool {
    let deadline = Date().addingTimeInterval(seconds)
    while !condition() && Date() < deadline {
        await probe.settle(1, milliseconds: 10)
    }
    return condition()
}
