// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Task Tick
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The guarded tick of an action item from a list page: it saves only while the store still holds
// the notes that were read, so a tick never writes over newer notes.
import Foundation
import TranscriberCore

@MainActor
enum MeetingsTaskTick {
    nonisolated static let changedMeanwhile = "Not saved, the notes changed meanwhile"
    nonisolated static let notSaved = "Not saved, try again"

    /// Flips the checkbox on `line` of the notes of `meeting` and saves them. Answers the words to
    /// show when nothing was saved, else nil.
    static func toggle(line: Int, of meeting: MeetingRecord, controller: TranscriberController) -> String? {
        let earlier = meeting.formattedNotes
        guard let next = MeetingNotesCheckbox.toggled(earlier, line: line) else { return nil }
        guard controller.storedMeeting(id: meeting.id)?.formattedNotes == earlier else {
            controller.syncAppState()
            return changedMeanwhile
        }
        switch controller.updateMeetingNotes(id: meeting.id, notes: next, replacing: earlier) {
        case .saved: return nil
        case .superseded: return changedMeanwhile
        case .refused: return "Not saved yet, the app tries again"
        }
    }
}
