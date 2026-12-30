// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Detail Chrome
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The keyboard chrome of a meeting page: the slim header's meta line, the Copy action the
// action bar names, the Command-K actions the page lists for each state, and which keys the
// page answers itself.
// MARK: - 1. IMPORTS
import Foundation
import TranscriberCore

// MARK: - 2. SHORTCUTS
/// Every key a meeting page answers. None may belong to a menu item: Command-1 and Command-2
/// open Dictations and Meetings from the View menu, so the document switch takes Option-Command.
enum MeetingDetailShortcuts {
    static let notes = TranscriberShortcut("1", [.command, .option])
    static let transcript = TranscriberShortcut("2", [.command, .option])
    static let copy = TranscriberShortcut("c", [.command, .shift])
    static let resume = TranscriberShortcut("r", [.command, .option])
    static let export = TranscriberShortcut("e", .command)
    static let regenerate = TranscriberShortcut("r", [.command, .control])
    /// The key that renames in every list, so it never writes a summary here.
    static let rename = MeetingsBottomEdge.renameShortcut
    static let template = TranscriberShortcut("t", .command)
    static let move = MeetingsBottomEdge.moveShortcut
    static let people = TranscriberShortcut("p", [.command, .shift])
    static let playPause = TranscriberShortcut("p", [.command, .option])
    static let edit = TranscriberShortcut("e", [.command, .option])
    static let delete = MeetingsBottomEdge.deleteShortcut
    /// Marks the moment in a live recording's notes. It shares its key with Move, which shows
    /// no key while a recording runs, so the two never meet on one page.
    static let mark = TranscriberShortcut("m", [.command, .shift])
    /// The Meeting menu owns Stop; the page draws its key and leaves it to the menu.
    static let stop = MeetingsBottomEdge.stopShortcut
    /// The Meeting menu owns Stop and discard as well, so the page draws its key only.
    static let discard = MeetingsBottomEdge.discardShortcut
    /// Switches a live meeting between Live meeting and In person, the key the list uses too.
    static let captureMode = MeetingCaptureModeControl.shortcut
    /// The rows above and below in the list. The notes editor keeps both keys while it is typed in.
    static let previousMeeting = TranscriberShortcut(key: .upArrow, [.command, .option])
    static let nextMeeting = TranscriberShortcut(key: .downArrow, [.command, .option])

    /// The keys the page itself matches, which a test holds free of the app menu.
    static let pageShortcuts: [TranscriberShortcut] = [
        MeetingsBottomEdge.askShortcut, MeetingsBottomEdge.actionsShortcut,
        notes, transcript, copy, resume, export, regenerate, rename, template, move, people, playPause, edit, delete,
        captureMode, previousMeeting, nextMeeting,
    ]
}

// MARK: - 3. PAGE STATE
/// What the chrome of one meeting page depends on, read once per render.
struct MeetingDetailChromeState: Equatable {
    var status: MeetingStatus
    var documentMode: MeetingDocumentMode
    var isGranolaImport = false
    var canResume = false
    var hasSavedRecording = false
    /// Whether the meeting is marked Do not share.
    var doNotShare = false
    var canDelete = true
    var canSummarize = true
    var canRetranscribe = false
    var canRepairTranscript = false
    var hasFolders = false
    var hasRestorableNotes = false
    var hasPendingTemplate = false
    /// A recording of this meeting is capturing now, not merely marked as recording.
    var isCapturing = false
    var isPaused = false
    var isPreparing = false
    /// Whether the floating recording window is hidden, nil where it cannot be told.
    var isWindowHidden: Bool? = nil
    /// The mode the live meeting records in as the controller reads it back, nil when this
    /// meeting is not the one capturing.
    var captureMode: MeetingCaptureMode? = nil
    var isSwitchingCaptureMode = false
    var canRecordScreen = false
    var isSummarizing = false
    var isRetranscribing = false
    var isSplitting = false
    /// The meeting was resumed, so its one recording does not hold the whole transcript.
    var holdsSeveralSessions = false
    var isEditing = false
    /// A confirmed Stop of this meeting is still processing and has saved no notes yet.
    var canDiscardProcessing = false
    /// False while the shown document has no words to copy.
    var canCopy = true
    /// A live meeting shows its transcript and no notes, so Copy takes the transcript.
    var showsOnlyLiveTranscript = false
    /// Whether the notes on screen have a step to take back, nil while no notes editor is open.
    var canUndoNotes: Bool? = nil
    var canRedoNotes = false
    /// Whether a meeting stands above or below this one, for the two steps through the list.
    var hasPreviousMeeting = false
    var hasNextMeeting = false
    /// When the clean up deleted this meeting's audio. Nil while a recording can still play.
    var audioRemovedDate: Date? = nil
    /// Whether the person asked to keep this meeting's audio.
    var keepsAudio = false
    /// Whether the notes hold a written summary the app made, as opposed to none or a stand-in.
    var hasWrittenSummary = true
    /// Whether the meeting offers the person's own notes beside its summary.
    var offersAddNotes = false
    /// Whether a transcript line stands ready to quote into the notes.
    var hasQuoteTurn = false
    /// Whether following playback currently follows the playing line. The find line offers
    /// resume only, so the panel row carries the choice both ways.
    var followsPlayback = true
    /// The label of the chosen summary provider, for the row that cannot run without it.
    var summaryBackendLabel: String? = nil

    /// The notes editor replaces the document while a meeting is live, being processed, a note
    /// or failed, so only a finished meeting has the Notes and Transcript switch.
    var showsDocument: Bool { status == .completed }
    /// The keys and panel rows of the two documents follow the tabs.
    var showsDocumentTabs: Bool { MeetingDocumentTabsPolicy.showsTabs(status: status) }
    var isLive: Bool { status == .recording }
    var isBusy: Bool { isSummarizing || isRetranscribing || isSplitting || isEditing }
}

// MARK: - 4. PRIMARY ACTION
/// The action the bar names, on Shift-Command-C in every state. It copies what the page shows:
/// the transcript while it is the open document or the only open pane of a live meeting, the notes
/// otherwise. Return runs nothing.
enum MeetingDetailPrimaryAction: Equatable {
    case copyNotes
    case copyTranscript

    var label: String {
        switch self {
        case .copyNotes: return "Copy notes"
        case .copyTranscript: return "Copy transcript"
        }
    }

    var copiedToast: String {
        switch self {
        case .copyNotes: return "Copied the notes"
        case .copyTranscript: return "Copied the transcript"
        }
    }

    static func resolve(_ state: MeetingDetailChromeState) -> MeetingDetailPrimaryAction {
        if state.isLive { return state.showsOnlyLiveTranscript ? .copyTranscript : .copyNotes }
        return state.showsDocument && state.documentMode == .transcript ? .copyTranscript : .copyNotes
    }
}

// MARK: - 5. ACTIONS
/// One command of the meeting page's action panel, without what it does: the view gives each
/// id its work, and the tests read the list for every state.
struct MeetingDetailActionItem: Equatable {
    enum ID: String, CaseIterable {
        case copy, notes, transcript, ask
        case resume, followUp, recordingWindow, pauseRecording, switchCaptureMode, stopRecording, markMoment, recordScreen
        case playPause, export, regenerate, regenerateWith, applyRestore, template, retranscribe, repairTranscript, edit
        case keepAudio
        case addNotes, addToNotes
        case followingPlayback
        case undoNotes, redoNotes
        case rename, move, people, sharing, showRecording, splitRecording
        case previousMeeting, nextMeeting
        case discardRecording, discardProcessing, delete
    }

    let id: ID
    let title: String
    let symbol: String
    var shortcut: TranscriberShortcut? = nil
    var isDestructive = false
    var isEnabled = true
    var shortcutIsMenuOwned = false
    /// The second line of the row, which says why a dimmed action cannot run.
    var subtitle: String? = nil
    /// The action opens a second page of choices instead of running.
    var opensPage = false
    /// Whether a toggle action currently stands on, drawn as its checked state.
    var isChecked = false
}

struct MeetingDetailActionGroup: Equatable {
    let id: String
    let title: String
    let items: [MeetingDetailActionItem]
}

enum MeetingDetailActionLogic {
    /// Every action of the page for this state, in panel order: the document, the recording,
    /// the notes, the meeting's place in the library, and the destructive rows last in coral,
    /// with Stop and discard first among them and a group away from Stop.
    static func groups(_ state: MeetingDetailChromeState) -> [MeetingDetailActionGroup] {
        var groups: [MeetingDetailActionGroup] = []
        groups.append(MeetingDetailActionGroup(id: "document", title: "Meeting", items: documentItems(state)))
        let recording = recordingItems(state)
        if !recording.isEmpty {
            groups.append(MeetingDetailActionGroup(id: "recording", title: "Recording", items: recording))
        }
        let notes = notesItems(state) + historyItems(state)
        if !notes.isEmpty {
            groups.append(MeetingDetailActionGroup(id: "notes", title: "Notes", items: notes))
        }
        groups.append(MeetingDetailActionGroup(id: "library", title: "Organize", items: libraryItems(state)))
        groups.append(MeetingDetailActionGroup(id: "danger", title: "Delete", items: dangerItems(state)))
        return groups
    }

    static func ids(_ state: MeetingDetailChromeState) -> [MeetingDetailActionItem.ID] {
        groups(state).flatMap(\.items).map(\.id)
    }

    private static func documentItems(_ state: MeetingDetailChromeState) -> [MeetingDetailActionItem] {
        let primary = MeetingDetailPrimaryAction.resolve(state)
        var items = [
            MeetingDetailActionItem(id: .copy, title: primary.label, symbol: "doc.on.doc",
                                    shortcut: MeetingDetailShortcuts.copy, isEnabled: state.canCopy),
            // Beside Copy, since both are about the meeting leaving the app.
            MeetingDetailActionItem(id: .sharing, title: MeetingSharing.label, symbol: MeetingSharingCopy.symbol,
                                    isChecked: state.doNotShare),
        ]
        if state.showsDocumentTabs {
            items.append(MeetingDetailActionItem(id: .notes, title: "Show notes", symbol: "doc.text",
                                                 shortcut: MeetingDetailShortcuts.notes,
                                                 isEnabled: !state.isEditing && state.documentMode != .notes))
            items.append(MeetingDetailActionItem(id: .transcript, title: "Show transcript", symbol: "text.quote",
                                                 shortcut: MeetingDetailShortcuts.transcript,
                                                 isEnabled: !state.isEditing && state.documentMode != .transcript))
        }
        items.append(MeetingDetailActionItem(id: .ask, title: "Ask about this meeting", symbol: "bubble.left.and.text.bubble.right",
                                             shortcut: MeetingsBottomEdge.askShortcut))
        return items
    }

    private static func recordingItems(_ state: MeetingDetailChromeState) -> [MeetingDetailActionItem] {
        var items: [MeetingDetailActionItem] = []
        if state.isLive {
            let canControl = state.isCapturing && !state.isPreparing
            items.append(MeetingDetailActionItem(id: .stopRecording, title: "Stop recording", symbol: "stop.fill",
                                                 shortcut: MeetingDetailShortcuts.stop, isEnabled: canControl,
                                                 shortcutIsMenuOwned: true))
            items.append(MeetingDetailActionItem(id: .pauseRecording,
                                                 title: state.isPaused ? "Resume recording" : "Pause recording",
                                                 symbol: state.isPaused ? "play.fill" : "pause.fill",
                                                 isEnabled: canControl))
            if let hidden = state.isWindowHidden {
                items.append(MeetingDetailActionItem(id: .recordingWindow,
                                                     title: hidden ? LiveTranscriptCopy.Recorder.showWindow
                                                         : LiveTranscriptCopy.Recorder.hideWindow,
                                                     symbol: hidden ? "eye" : "eye.slash", isEnabled: canControl))
            }
            if let mode = state.captureMode {
                items.append(MeetingDetailActionItem(id: .switchCaptureMode,
                                                     title: MeetingCaptureModeControl.switchTitle(from: mode),
                                                     symbol: MeetingCaptureModeControl.symbol(for: mode.toggled),
                                                     shortcut: MeetingDetailShortcuts.captureMode,
                                                     isEnabled: canControl && !state.isSwitchingCaptureMode))
            }
            if !state.isPreparing {
                items.append(MeetingDetailActionItem(id: .markMoment, title: "Mark this moment", symbol: "bookmark",
                                                     shortcut: MeetingDetailShortcuts.mark))
            }
            if state.canRecordScreen {
                items.append(MeetingDetailActionItem(id: .recordScreen, title: "Record screen…", symbol: "record.circle"))
            }
            return items
        }
        if state.canResume {
            items.append(MeetingDetailActionItem(id: .resume, title: "Resume recording", symbol: "record.circle",
                                                 shortcut: MeetingDetailShortcuts.resume, isEnabled: !state.isBusy))
            items.append(MeetingDetailActionItem(id: .followUp, title: "Start a follow-up", symbol: "arrow.turn.down.right",
                                                 isEnabled: !state.isBusy))
        }
        if state.hasSavedRecording && state.status != .processing {
            items.append(MeetingDetailActionItem(id: .playPause, title: "Play or pause recording", symbol: "playpause.fill",
                                                 shortcut: MeetingDetailShortcuts.playPause))
        }
        if state.hasSavedRecording && state.status == .completed {
            items.append(MeetingDetailActionItem(
                id: .splitRecording,
                title: state.isSplitting ? "Splitting recording…" : "Split recording",
                symbol: "scissors",
                isEnabled: !state.isBusy && !state.holdsSeveralSessions,
                subtitle: state.holdsSeveralSessions ? "A resumed meeting has one recording per session" : nil
            ))
            items.append(MeetingDetailActionItem(
                id: .keepAudio,
                title: "Keep this meeting's audio",
                symbol: "pin",
                isChecked: state.keepsAudio
            ))
        } else if state.audioRemovedDate != nil && state.status == .completed {
            items.append(MeetingDetailActionItem(
                id: .splitRecording,
                title: "Split recording",
                symbol: "scissors",
                isEnabled: false,
                subtitle: "The audio was deleted by the clean up in Settings"
            ))
        }
        return items
    }

    private static func dangerItems(_ state: MeetingDetailChromeState) -> [MeetingDetailActionItem] {
        var items: [MeetingDetailActionItem] = []
        if state.isLive {
            items.append(MeetingDetailActionItem(id: .discardRecording, title: MeetingCopy.Discard.panelTitle,
                                                 symbol: MeetingCopy.Discard.symbol, shortcut: MeetingDetailShortcuts.discard,
                                                 isDestructive: true, isEnabled: state.isCapturing && !state.isPreparing,
                                                 shortcutIsMenuOwned: true))
        } else if state.status == .processing && state.canDiscardProcessing {
            items.append(MeetingDetailActionItem(id: .discardProcessing, title: MeetingCopy.Discard.processingPanelTitle,
                                                 symbol: MeetingCopy.Discard.symbol, shortcut: MeetingDetailShortcuts.discard,
                                                 isDestructive: true, shortcutIsMenuOwned: true))
        }
        items.append(MeetingDetailActionItem(id: .delete, title: "Delete meeting…", symbol: "trash",
                                             shortcut: MeetingDetailShortcuts.delete, isDestructive: true,
                                             isEnabled: state.canDelete && !state.isLive))
        return items
    }

    /// Why the summary action rests. A set up service that is merely busy needs no words.
    private static func summarySubtitle(_ state: MeetingDetailChromeState, canRun: Bool) -> String? {
        guard !canRun, !state.canSummarize else { return nil }
        guard state.hasWrittenSummary else { return "Set up a summary service in Settings to write a summary." }
        return state.summaryBackendLabel.map { "Set up \($0) in Settings to regenerate the summary" }
    }

    private static func notesItems(_ state: MeetingDetailChromeState) -> [MeetingDetailActionItem] {
        guard !state.isLive else {
            return [MeetingDetailActionItem(id: .template, title: "Change template", symbol: "square.and.pencil",
                                            shortcut: MeetingDetailShortcuts.template, isEnabled: !state.isPreparing,
                                            opensPage: true)]
        }
        guard state.status != .processing else { return [] }
        var items: [MeetingDetailActionItem] = [
            MeetingDetailActionItem(id: .export, title: "Export", symbol: "square.and.arrow.up",
                                    shortcut: MeetingDetailShortcuts.export, isEnabled: !state.isEditing, opensPage: true),
        ]
        if state.showsDocument {
            let canRun = !state.isBusy && state.canSummarize
            items.append(MeetingDetailActionItem(id: .regenerate,
                                                 title: state.hasPendingTemplate ? "Apply template" : (state.hasWrittenSummary ? "Regenerate summary" : "Write summary"),
                                                 symbol: "arrow.clockwise", shortcut: MeetingDetailShortcuts.regenerate,
                                                 isEnabled: canRun,
                                                 subtitle: summarySubtitle(state, canRun: canRun)))
        }
        if state.showsDocument && !state.isGranolaImport {
            items.append(MeetingDetailActionItem(id: .regenerateWith, title: "Regenerate with", symbol: "sparkles",
                                                 isEnabled: !state.isSummarizing && !state.isRetranscribing,
                                                 opensPage: true))
            items.append(MeetingDetailActionItem(id: .template, title: "Change template", symbol: "square.and.pencil",
                                                 shortcut: MeetingDetailShortcuts.template,
                                                 isEnabled: !state.isSummarizing, opensPage: true))
            if state.offersAddNotes, state.documentMode == .notes {
                items.append(MeetingDetailActionItem(id: .addNotes, title: "Add notes", symbol: "plus"))
            }
        }
        // Restoring earlier notes stands apart from the actions an import leaves out.
        if state.showsDocument && state.hasRestorableNotes && !state.isSummarizing {
            items.append(MeetingDetailActionItem(id: .applyRestore, title: "Restore previous notes",
                                                 symbol: "arrow.uturn.backward"))
        }
        if state.canRetranscribe || state.audioRemovedDate != nil {
            items.append(MeetingDetailActionItem(id: .retranscribe, title: "Re-transcribe", symbol: "waveform",
                                                 isEnabled: !state.isBusy && state.audioRemovedDate == nil,
                                                 subtitle: state.audioRemovedDate != nil ? "The audio was deleted by the clean up in Settings" : nil,
                                                 opensPage: true))
        }
        if state.canRepairTranscript || state.audioRemovedDate != nil {
            items.append(MeetingDetailActionItem(id: .repairTranscript, title: "Repair transcript", symbol: "bandage",
                                                 isEnabled: !state.isBusy && state.audioRemovedDate == nil,
                                                 subtitle: state.audioRemovedDate != nil ? "The audio was deleted by the clean up in Settings" : nil))
        }
        if state.showsDocument, state.documentMode == .transcript, state.hasQuoteTurn {
            items.append(MeetingDetailActionItem(id: .addToNotes, title: "Add to notes", symbol: "plus"))
        }
        if state.showsDocument, state.documentMode == .transcript, state.hasSavedRecording {
            items.append(MeetingDetailActionItem(
                id: .followingPlayback,
                title: state.followsPlayback ? "Following playback" : "Resume following",
                symbol: "waveform",
                subtitle: state.followsPlayback ? "Turn following off" : "Follow the playing line again"))
        }
        if state.showsDocument, state.documentMode == .transcript {
            items.append(MeetingDetailActionItem(id: .edit,
                                                 title: state.isEditing ? "Done editing" : "Edit transcript",
                                                 symbol: state.isEditing ? "checkmark.circle" : "pencil",
                                                 shortcut: MeetingDetailShortcuts.edit,
                                                 isEnabled: state.isEditing || (!state.isRetranscribing && !state.isSplitting)))
        }
        return items
    }

    /// The steps of the notes editor. The Edit menu owns both keys, and a title or a search field that
    /// holds the keyboard keeps them for its own text.
    private static func historyItems(_ state: MeetingDetailChromeState) -> [MeetingDetailActionItem] {
        guard let canUndo = state.canUndoNotes else { return [] }
        return [
            MeetingDetailActionItem(id: .undoNotes, title: "Undo", symbol: "arrow.uturn.backward",
                                    shortcut: TranscriberActionBarHistory.undoShortcut, isEnabled: canUndo,
                                    shortcutIsMenuOwned: true),
            MeetingDetailActionItem(id: .redoNotes, title: "Redo", symbol: "arrow.clockwise",
                                    shortcut: TranscriberActionBarHistory.redoShortcut, isEnabled: state.canRedoNotes,
                                    shortcutIsMenuOwned: true),
        ]
    }

    private static func libraryItems(_ state: MeetingDetailChromeState) -> [MeetingDetailActionItem] {
        // Mark holds Shift-Command-M while a recording takes notes, so Move shows no key there.
        var items = [
            MeetingDetailActionItem(id: .rename, title: "Rename…", symbol: "pencil",
                                    shortcut: MeetingDetailShortcuts.rename),
            MeetingDetailActionItem(id: .move, title: "Move to folder", symbol: "folder",
                                    shortcut: state.isLive ? nil : MeetingDetailShortcuts.move, opensPage: true),
            MeetingDetailActionItem(id: .people, title: "Edit people…", symbol: "person.2",
                                    shortcut: MeetingDetailShortcuts.people),
        ]
        if state.hasSavedRecording && !state.isLive {
            items.append(MeetingDetailActionItem(id: .showRecording, title: "Show recording in Finder", symbol: "folder.badge.gearshape"))
        }
        // A running recording is not left by a stray key, so the steps wait until it stopped.
        if !state.isLive, state.hasPreviousMeeting || state.hasNextMeeting {
            items.append(MeetingDetailActionItem(id: .previousMeeting, title: "Previous meeting", symbol: "chevron.up",
                                                 shortcut: MeetingDetailShortcuts.previousMeeting,
                                                 isEnabled: state.hasPreviousMeeting && !state.isEditing))
            items.append(MeetingDetailActionItem(id: .nextMeeting, title: "Next meeting", symbol: "chevron.down",
                                                 shortcut: MeetingDetailShortcuts.nextMeeting,
                                                 isEnabled: state.hasNextMeeting && !state.isEditing))
        }
        return items
    }
}

// MARK: - 6. KEYS
/// What a key press on the meeting page does, given what holds the keyboard and which panel is open.
enum MeetingDetailKeyOutcome: Equatable {
    case back
    case closeChat
    case toggleChat
    case toggleActions
    case itemMenu
    case action(TranscriberShortcut)
    case ignore
}

enum MeetingDetailKeyLogic {
    /// The keys a notes editor gives up: Command-J for the composer, and Mark while a recording
    /// runs, since marking the moment is done while typing.
    static func editorShortcuts(isLive: Bool) -> Set<TranscriberShortcut> {
        isLive ? [MeetingsBottomEdge.askShortcut, MeetingDetailShortcuts.mark] : [MeetingsBottomEdge.askShortcut]
    }

    /// The page's answer to a routed key while no panel is open. Escape closes the composer
    /// first and goes back only when no text input holds the keyboard. Return does nothing,
    /// because Copy has one key.
    static func outcome(
        for command: TranscriberListCommand,
        focus: TranscriberKeyRouting.Focus,
        chatOpen: Bool,
        canGoBack: Bool,
        editorShortcuts: Set<TranscriberShortcut> = [MeetingsBottomEdge.askShortcut]
    ) -> MeetingDetailKeyOutcome {
        switch command {
        case .escape:
            if chatOpen { return .closeChat }
            return focus == .none && canGoBack ? .back : .ignore
        case .activate:
            return .ignore
        case .moveUp, .moveDown:
            // A document scrolls with the arrows; the page keeps no selection.
            return .ignore
        case .itemMenu:
            return .itemMenu
        case .shortcut(let shortcut):
            if shortcut == MeetingsBottomEdge.askShortcut { return .toggleChat }
            if focus == .multiLineEditor { return editorShortcuts.contains(shortcut) ? .action(shortcut) : .ignore }
            if shortcut == MeetingsBottomEdge.actionsShortcut { return .toggleActions }
            // A field keeps the arrows it moves its caret with.
            if focus == .singleLineField,
               [MeetingDetailShortcuts.previousMeeting, MeetingDetailShortcuts.nextMeeting].contains(shortcut) { return .ignore }
            return .action(shortcut)
        }
    }
}

// MARK: - 7. HEADER
enum MeetingDetailHeaderLogic {
    /// The header is one Raycast line: 48 points tall with a 14 point title.
    static let headerHeight: CGFloat = 48
    static let titleSize: CGFloat = TranscriberStep.text13

    /// The width the title needs on its line, so the meta line beside it starts right after it
    /// rather than at the far edge of a field that takes every free point.
    static func titleWidth(_ title: String, pointSize: CGFloat) -> CGFloat {
        let shown = title.isEmpty ? "Meeting Title" : title
        let width = (shown as NSString).size(withAttributes: [.font: AppFonts.bold(pointSize)]).width
        return width.rounded(.up) + 6
    }

    /// The crumb above the title: where the back step goes.
    static func crumb(forBackLabel label: String) -> String {
        let trimmed = label.hasPrefix("Back to ") ? String(label.dropFirst("Back to ".count)) : label
        return trimmed.isEmpty ? "Meetings" : trimmed
    }

    /// "9 Oct 2025 at 09:53 · 25 min · In person · Avery Quinn, Jordan Vale +1": the date, the
    /// length when the meeting has one, its capture mode when it stored one, and up to two people
    /// with a count for the rest. A tight header asks
    /// for fewer names, so the line folds a name into the count before it is cut short.
    static func metaLine(
        startTime: String,
        durationSeconds: Double,
        showsDuration: Bool,
        isGranolaImport: Bool,
        people: [String],
        peopleShown: Int = 2,
        captureMode: String? = nil,
        locale: Locale = .current,
        timeZone: TimeZone = .current
    ) -> String {
        var parts: [String] = []
        if let start = MeetingBrowserLogic.parseDate(startTime) {
            var style = Date.FormatStyle(date: .abbreviated, time: .shortened)
            style.locale = locale
            style.timeZone = timeZone
            parts.append((isGranolaImport ? "Created " : "") + start.formatted(style))
        } else {
            parts.append(MeetingBrowserLogic.formatStartTime(startTime))
        }
        if showsDuration, !isGranolaImport, let duration = MeetingsListFormatting.duration(durationSeconds) {
            parts.append(duration)
        }
        // How the meeting listened sits before the people, so a tight header that folds the
        // names away still says it.
        if let captureMode, !captureMode.isEmpty {
            parts.append(captureMode)
        }
        if let peopleText = peopleSummary(people, shown: peopleShown) {
            parts.append(peopleText)
        }
        return parts.joined(separator: " · ")
    }

    static func peopleSummary(_ people: [String], shown count: Int = 2) -> String? {
        let names = people.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        guard !names.isEmpty else { return nil }
        let kept = max(count, 1)
        let shown = names.prefix(kept).joined(separator: ", ")
        return names.count > kept ? "\(shown) +\(names.count - kept)" : shown
    }
}
