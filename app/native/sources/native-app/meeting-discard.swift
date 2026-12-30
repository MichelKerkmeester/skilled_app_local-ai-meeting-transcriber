// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Discard
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Stop and discard: the one name every surface gives it, the confirmation sheet's buttons and
// answers, the order of a meeting's actions in the Meetings panel, and the phase of a stop that
// is still processing, which decides whether a discard can still land. The rules are pure
// values so a test can pin them without a running recording.
import AppKit

// MARK: - 1. CONFIRMATION SHEET
/// The sheet every discard path opens. Cancel answers Return, so a stray Return never discards.
/// The destructive button comes last and needs Command-Delete, the key the Stop warning uses.
struct MeetingDiscardSheet: Equatable {
    enum Kind: Equatable {
        /// The recording is still capturing: discarding stops it and processes nothing.
        case live
        /// A plain Stop already started processing: discarding stops it before notes are saved.
        case processing
    }

    let kind: Kind
    let meetingTitle: String
    /// The person typed notes during the meeting, so the sheet offers to keep them.
    var hasWrittenNotes = false

    static let cancelTitle = MeetingCopy.DiscardSheet.cancel
    static let processInsteadTitle = MeetingCopy.DiscardSheet.processInstead
    static let discardTitle = MeetingCopy.DiscardSheet.discard
    static let processingDiscardTitle = MeetingCopy.DiscardSheet.processingDiscard
    static let keepNotesTitle = MeetingCopy.DiscardSheet.keepNotes
    static let liveTitle = MeetingCopy.DiscardSheet.liveTitle
    static let liveMessage = MeetingCopy.DiscardSheet.liveMessage
    static let processingMessage = MeetingCopy.DiscardSheet.processingMessage
    static let uncheckedNotesExplanation = MeetingCopy.DiscardSheet.uncheckedNotes
    static let checkedNotesOutcome = MeetingCopy.DiscardSheet.checkedNotes
    static let checkedAudioOutcome = MeetingCopy.DiscardSheet.checkedAudio
    static let footerHint = MeetingCopy.DiscardSheet.footerHint

    var title: String {
        switch kind {
        case .live: return Self.liveTitle
        case .processing: return MeetingCopy.DiscardSheet.processingTitle(meetingTitle)
        }
    }

    var message: String {
        switch kind {
        case .live:
            let notes = hasWrittenNotes ? " \(Self.uncheckedNotesExplanation)" : ""
            return "\(meetingTitle)\n\n\(Self.liveMessage)\(notes)"
        case .processing:
            return "\(meetingTitle)\n\n\(Self.processingMessage)"
        }
    }

    /// The buttons in the order the sheet adds them: Cancel first so it takes Return, the
    /// destructive button last.
    var buttonTitles: [String] {
        switch kind {
        case .live: return [Self.cancelTitle, Self.processInsteadTitle, Self.discardTitle]
        case .processing: return [Self.cancelTitle, Self.processingDiscardTitle]
        }
    }

    /// What the person chose. Escape and Return end the sheet on its first button.
    func answer(for response: NSApplication.ModalResponse) -> MeetingDiscardAnswer {
        switch (kind, response) {
        case (.live, .alertSecondButtonReturn): return .processInstead
        case (.live, .alertThirdButtonReturn): return .discard
        case (.processing, .alertSecondButtonReturn): return .discard
        default: return .cancel
        }
    }
}

/// The answer to a discard sheet.
enum MeetingDiscardAnswer: Equatable {
    case cancel
    /// Stop the recording the usual way, with processing, as plain Stop does.
    case processInstead
    case discard
}

// MARK: - 2. STOP PHASE
/// Where a confirmed Stop is on its way to a saved meeting. A discard can land only while the
/// stop is processing. The persist gate and a discard request both run on the main actor, so a
/// discard can never fall between the gate's check and the save.
enum MeetingStopPhase: Equatable {
    case processing(MeetingProcessingStage)
    case discardRequested
    case committed

    /// A discard is still possible: nothing has been saved yet.
    var acceptsDiscard: Bool {
        if case .processing = self { return true }
        return false
    }

    /// Asks to discard. Refused once the meeting is saved or a discard is already asked for.
    @discardableResult
    mutating func requestDiscard() -> Bool {
        guard acceptsDiscard else { return false }
        self = .discardRequested
        return true
    }

    /// Follows the stop's progress while it is processing. A requested discard or a saved
    /// meeting keeps its phase.
    mutating func advance(to stage: MeetingProcessingStage) {
        guard acceptsDiscard else { return }
        self = .processing(stage)
    }

    /// The last step before the meeting is saved: throws when a discard was asked for, and
    /// otherwise commits so no later discard is accepted.
    mutating func passPersistGate() throws {
        if self == .discardRequested { throw MeetingLifecycleError.discardedDuringProcessing }
        self = .committed
    }
}

// MARK: - 3. MEETINGS PANEL ORDER
/// The order of one meeting's actions in the Meetings panel and its context menu: go to the
/// meeting, the recording with Stop first, organize, and the destructive rows last and apart,
/// so a slip from Stop lands on Pause or a separator and never on discard.
enum MeetingsMeetingActionLayout {
    struct Section: Equatable {
        let id: String
        let actionIDs: [String]
    }

    static func sections(isLive: Bool, hasCaptureMode: Bool, canDiscardProcessing: Bool,
                         canHideWindow: Bool = false) -> [Section] {
        var sections = [Section(id: "meeting", actionIDs: ["open", "copy-summary", "copy-notes", "do-not-share"])]
        if isLive {
            sections.append(Section(id: "recording",
                                    actionIDs: ["stop", "pause"] + (hasCaptureMode ? ["capture-mode"] : [])
                                        + (canHideWindow ? ["recording-window"] : [])))
        }
        sections.append(Section(id: "organize", actionIDs: ["rename", "move", "edit-people"]))
        var destructive: [String] = []
        if isLive {
            destructive.append("discard")
        } else if canDiscardProcessing {
            destructive.append("discard-processing")
        }
        destructive.append("delete")
        sections.append(Section(id: "delete", actionIDs: destructive))
        return sections
    }

    static func title(of sectionID: String) -> String? {
        switch sectionID {
        case "recording": return MeetingCopy.Discard.recordingSection
        case "organize": return MeetingCopy.Discard.organizeSection
        case "delete": return MeetingCopy.Discard.deleteSection
        default: return nil
        }
    }
}
