// ───────────────────────────────────────────────────────────────
// MODULE: People Drafts
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Observation

/// The note about one person while its field is open.
struct PersonNoteDraft: Equatable {
    let personID: String
    /// The words the field opened from.
    var stored: String
    var text: String
    /// Why the last save was refused.
    var failure: String?
    var saving = false

    var isChanged: Bool { text != stored }
}

/// A move away from a person that waits for an answer. No person closes the panel.
struct PeopleLeaveTarget: Equatable {
    let personID: String?
    /// The table row to choose once the move happens.
    let selection: String?
}

/// The typed and unsaved words of the person in the People panel. The page is built anew on every
/// visit, so they stand here, outside it, and come back with their person. Nothing here is written
/// to the store without Save.
@MainActor
@Observable
final class PeopleDrafts {
    var details: PersonDetailsDraft?
    var detailsInitial: PersonDetailsDraft?
    var detailsPersonID: String?
    /// The stamp of the open form, so a save that ends for an earlier form cannot touch the
    /// form of the person chosen after it.
    var detailsGeneration = ModelDownloadGenerationState()
    var detailsSaving = false
    /// How the open form stands: whole, or with one row opened in place.
    var detailsMode: PersonDetailsEditMode = .full
    /// The own field a reading trash asked to remove, by its draft id.
    var detailsPendingRemovalID: UUID?
    /// A stored own field a picture holds hovered, by its place in the stored list.
    var detailsPictureHoveredCustomIndex: Int?
    /// A removed own field a picture holds on its undo line, with its place in the draft.
    var detailsPictureRemovedCustom: PersonDetailsDraft.Custom?
    var detailsPictureRemovedIndex = 0
    /// Holds the removal question in the form for a picture.
    var detailsPictureAsk = false
    var note: PersonNoteDraft?
    /// The name or email being edited in the table, kept here so its words and reason outlive
    /// the page.
    var inlineFlow = PeopleEditFlow()
    /// Set while the page asks before it leaves the person.
    var pending: PeopleLeaveTarget?

    var isDetailsChanged: Bool {
        guard let details, let detailsInitial else { return false }
        return !details.hasSameWords(as: detailsInitial)
    }

    /// The person whose words would be lost by leaving them.
    var changedPersonID: String? {
        if isDetailsChanged { return detailsPersonID }
        if let note, note.isChanged { return note.personID }
        return nil
    }

    /// True when showing `personID`, or no person, would leave changed words behind.
    func holdsBack(_ personID: String?) -> Bool {
        guard let changed = changedPersonID else { return false }
        return changed != personID
    }

    func dropDetails() {
        details = nil
        detailsInitial = nil
        detailsPersonID = nil
        detailsMode = .full
        detailsPendingRemovalID = nil
        detailsPictureHoveredCustomIndex = nil
        detailsPictureRemovedCustom = nil
        detailsPictureRemovedIndex = 0
        detailsPictureAsk = false
        if let token = detailsGeneration.current {
            detailsGeneration.clear(token)
        }
        detailsSaving = false
        withdrawQuestion()
    }

    func dropNote() {
        note = nil
        withdrawQuestion()
    }

    func discardAll() {
        dropDetails()
        dropNote()
    }

    /// Leaving the page keeps changed words only. An untouched form or note has nothing to keep.
    func dropUnchanged() {
        pending = nil
        if details != nil, !isDetailsChanged { dropDetails() }
        if let note, !note.isChanged { dropNote() }
    }

    /// Writes the open note. The field closes only when the store took the words, and a refusal
    /// keeps them with its reason. Answers the reason.
    @discardableResult
    func saveNote(write: @MainActor (_ personID: String, _ note: String) async -> String?) async -> String? {
        guard let open = note, !open.saving else { return nil }
        note?.saving = true
        note?.failure = nil
        let failure = await write(open.personID, open.text)
        guard note?.personID == open.personID else { return failure }
        note?.saving = false
        if let failure {
            note?.failure = failure
        } else if note?.text == open.text {
            dropNote()
        } else {
            // Words typed while the save ran are not stored yet.
            note?.stored = open.text
        }
        return failure
    }

    /// Closes the Details form when the saved words are still the form's words. Words typed
    /// while the save ran stay open over the saved words.
    func detailsDidSave(_ saved: PersonDetailsDraft) {
        guard let current = details else {
            detailsSaving = false
            return
        }
        if current.hasSameWords(as: saved) {
            dropDetails()
        } else {
            detailsInitial = saved
            detailsSaving = false
        }
    }

    private func withdrawQuestion() {
        if changedPersonID == nil { pending = nil }
    }
}
