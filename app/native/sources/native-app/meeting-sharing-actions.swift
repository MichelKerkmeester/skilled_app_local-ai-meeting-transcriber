// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Sharing Actions
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// What the app does with "Do not share": the questions and refusals a person sees, and the set
// and remove of the mark. The rule itself is `MeetingSharing.decide`.
import AppKit
import SwiftUI
import TranscriberCore

// MARK: - 1. WORDS
enum MeetingSharingCopy {
    static let markedTitle = "This meeting is marked Do not share"
    static func copyTitle(_ noun: String) -> String { "Copy \(noun) marked Do not share?" }
    static func copyMessage(_ noun: String) -> String {
        "You can still paste \(noun == "notes" ? "them" : "it") anywhere, so the app asks each time."
    }
    static let copyAnyway = "Copy anyway"
    static let showAnyway = "Show anyway"
    static let showMessage = "Finder shows the recording file, which can then be moved or sent."
    static let cancel = "Cancel"
    static let allowEllipsis = "Allow sharing…"
    static let refusedTitle = "This meeting is marked Do not share"
    static let refusedMessage = "Nothing was exported. To export it, allow sharing first."
    static let refusedAnswerMessage = "This answer uses a meeting marked Do not share, so it cannot be exported."
    static let unreadableTitle = "Not sent: the mark could not be read"
    static let unreadableMessage = "\(AppIdentity.displayName) could not check Do not share, so nothing leaves the app. Try again."
    static let removeTitle = "Allow sharing this meeting?"
    static let removeMessage = "Export, automatic export and AI tools may use it in other places again."
    static let allowSharing = "Allow sharing"
    static let sharingFact = "Sharing"
    static func marked(_ count: Int) -> String {
        count == 1 ? "Meeting marked Do not share" : "\(count) meetings marked Do not share"
    }
    static let markFailed = "Do not share could not be saved. The meeting is as it was."
    static let earlierExportTitle = "An earlier export stays where it is"
    static let showInFinder = "Show in Finder"
    static func earlierExport(folder: String) -> String {
        "The automatic export wrote a file of this meeting to \(folder) before the mark. It was not deleted."
    }
    static func notExported(_ title: String) -> String { "\(title) was not exported" }
    static func notSent(_ title: String) -> String { "\(title) was not sent to your hook" }
    static let heldBack = "It is marked Do not share."
    static let olderFile = "An older file from before the mark still exists."
    static let symbol = "slash.circle"
    static let disabledReason = "Marked Do not share"
    static let turnOffToExport = "Turn this off to export"
    static let itemID = "do-not-share"
}

// MARK: - 2. THE CARD AND THE NOTICE
/// A question before something leaves, or before the mark goes, on the app's confirmation card in
/// the form of the delete question. Cancel is the safe answer and takes Return.
@MainActor
enum MeetingSharingPrompt {
    /// The window layer. A test answers here and no window opens.
    static var present: (TranscriberConfirmationContent, @escaping (Bool) -> Void) -> Void = presentCard

    static func content(title: String, message: String, confirm: String) -> TranscriberConfirmationContent {
        TranscriberConfirmationContent(
            glyph: .sharing, title: title, meetingName: nil, message: message, offersKeepNotes: false,
            choices: [
                .init(title: MeetingSharingCopy.cancel, role: .cancel, response: .alertFirstButtonReturn),
                .init(title: confirm, role: .secondary, response: .alertSecondButtonReturn, takesKey: false),
            ],
            sideBySide: true)
    }

    static func ask(title: String, message: String, confirm: String, confirmed: @escaping () -> Void) {
        present(content(title: title, message: message, confirm: confirm)) {
            if $0 { confirmed() }
        }
    }

    private static func presentCard(_ content: TranscriberConfirmationContent, answer: @escaping (Bool) -> Void) {
        // After the menu or panel that started this has closed, so the sheet lands on its window.
        DispatchQueue.main.async {
            // Without a window the card has nowhere to stand, and no answer means nothing leaves.
            guard let window = NSApp.keyWindow ?? NSApp.mainWindow ?? NSApp.windows.first(where: \.isVisible) else {
                answer(false)
                return
            }
            let alert = TranscriberConfirmationAlert()
            alert.content = content
            content.choices.forEach { alert.addButton(withTitle: $0.title) }
            NSApp.activate()
            alert.beginSheetModal(for: window) { answer($0 == .alertSecondButtonReturn) }
        }
    }
}

/// What a refusal says, with at most one way on.
struct MeetingSharingNotice {
    let title: String
    let message: String
    var actionTitle: String? = nil
    var perform: () -> Void = {}
}

/// The notice of a refusal under the page head, with its button under the words.
struct MeetingSharingNoticeBar: View {
    let appState: AppState

    var body: some View {
        if let notice = appState.sharingNotice {
            TranscriberNotice(
                style: .neutral, title: notice.title, message: notice.message, symbol: nil, glyph: .prohibit,
                secondaryActionTitle: notice.actionTitle,
                secondaryAction: notice.actionTitle == nil ? nil : {
                    appState.sharingNotice = nil
                    notice.perform()
                },
                onDismiss: { appState.sharingNotice = nil })
            .padding(.horizontal, TranscriberTheme.spacing16)
            .padding(.vertical, TranscriberTheme.spacing8)
        }
    }
}

// MARK: - 3. COPY GATE
/// Runs a copy of meeting text: at once for a meeting that may be shared, after a question for a
/// marked one. A view takes it from the environment, so one set on the page covers its rows.
struct MeetingCopyGate {
    let run: @MainActor (@escaping () -> Void) -> Void

    /// For a view that shows no stored meeting.
    static let open = MeetingCopyGate { $0() }

    /// For the live transcript views, which show the meeting that records now. The controller
    /// answers which one that is.
    @MainActor static var liveState: () -> MeetingSharingState = { .open }
    @MainActor static let live = MeetingCopyGate.asking { liveState() }

    @MainActor static func asking(copying noun: String = "text",
                                  _ state: @escaping @MainActor () -> MeetingSharingState) -> MeetingCopyGate {
        MeetingCopyGate { copy in
            MeetingSharingGate.pass(.copy, state: state(), copying: noun, say: { _ in }, copy)
        }
    }
}

private struct MeetingCopyGateKey: EnvironmentKey {
    static let defaultValue = MeetingCopyGate.open
}

extension EnvironmentValues {
    var meetingCopyGate: MeetingCopyGate {
        get { self[MeetingCopyGateKey.self] }
        set { self[MeetingCopyGateKey.self] = newValue }
    }
}

// MARK: - 4. GATE
@MainActor
enum MeetingSharingGate {
    /// Does `action` when the rule allows it. An ask waits for the person, a refusal says why and,
    /// where the mark can be taken off, offers that.
    static func pass(_ way: MeetingWayOut, state: MeetingSharingState, copying noun: String = "text",
                     remove: (() -> Void)? = nil, say: (MeetingSharingNotice) -> Void, _ action: @escaping () -> Void) {
        switch MeetingSharing.decide(way, state: state) {
        case .allow:
            action()
        case .ask:
            let shows = way == .showRecording
            MeetingSharingPrompt.ask(
                title: shows ? MeetingSharingCopy.markedTitle : MeetingSharingCopy.copyTitle(noun),
                message: shows ? MeetingSharingCopy.showMessage : MeetingSharingCopy.copyMessage(noun),
                confirm: shows ? MeetingSharingCopy.showAnyway : MeetingSharingCopy.copyAnyway,
                confirmed: action)
        case .refuse:
            if state == .unknown {
                say(.init(title: MeetingSharingCopy.unreadableTitle, message: MeetingSharingCopy.unreadableMessage))
            } else {
                say(.init(title: MeetingSharingCopy.refusedTitle,
                          message: way == .chatExport ? MeetingSharingCopy.refusedAnswerMessage : MeetingSharingCopy.refusedMessage,
                          actionTitle: remove == nil ? nil : MeetingSharingCopy.allowEllipsis,
                          perform: { remove?() }))
            }
        }
    }
}

// MARK: - 5. CONTROLLER
extension TranscriberController {
    func sharingState(ofMeeting id: Int64) -> MeetingSharingState {
        dictationStore.meetingSharingState(id: id)
    }

    func copyGate(meetingIDs: [Int64], copying noun: String = "text") -> MeetingCopyGate {
        .asking(copying: noun) { [weak self] in self?.dictationStore.meetingSharingState(ids: meetingIDs) ?? .unknown }
    }

    /// The mark of every meeting a chat answer rests on, earlier turns of its chat included.
    func sharingState(of turn: MeetingChatTurn) -> MeetingSharingState {
        dictationStore.chatSharingState(sessionID: turn.sessionID, throughOrdinal: turn.ordinal,
                                        citing: turn.citations.map(\.meetingID))
    }

    func shareAnswer(_ way: MeetingWayOut, turn: MeetingChatTurn, _ action: @escaping () -> Void) {
        MeetingSharingGate.pass(way, state: sharingState(of: turn), say: { appState.sharingNotice = $0 }, action)
    }

    /// The gate of a way out for one meeting, with the offer to remove the mark in a refusal.
    func shareMeeting(_ way: MeetingWayOut, id: Int64, copying noun: String = "text", _ action: @escaping () -> Void) {
        MeetingSharingGate.pass(way, state: sharingState(ofMeeting: id), copying: noun,
                                remove: { [weak self] in self?.askToRemoveDoNotShare(meetingIDs: [id]) },
                                say: { appState.sharingNotice = $0 }, action)
    }

    /// "Do not share" as every menu draws it: a switch with its check at the end.
    func sharingMenuAction(meetingID: Int64, marked: Bool) -> TranscriberAction {
        var action = TranscriberAction(id: MeetingSharingCopy.itemID, title: MeetingSharing.label,
                                       symbol: MeetingSharingCopy.symbol) { [weak self] in
            self?.toggleDoNotShare(meetingID: meetingID, marked: marked)
        }
        action.mark = marked ? .on : .off
        return action
    }

    func toggleDoNotShare(meetingID: Int64, marked: Bool) {
        if marked {
            askToRemoveDoNotShare(meetingIDs: [meetingID])
        } else {
            setDoNotShare(meetingIDs: [meetingID])
        }
    }

    func setDoNotShare(meetingIDs: [Int64]) {
        let changed = meetingIDs.filter { sharingState(ofMeeting: $0) != .marked }
        guard changeDoNotShare(true, meetingIDs: changed) else { return }
        let undo: () -> Void = { [weak self] in
            _ = self?.changeDoNotShare(false, meetingIDs: changed)
            self?.appState.filingNotice = nil
        }
        appState.filingNotice = FilingNotice(message: MeetingSharingCopy.marked(changed.count), failed: false, perform: undo)
        registerFilingUndo(MeetingSharing.label, undo)
        reportEarlierExport(meetingIDs: changed)
    }

    func askToRemoveDoNotShare(meetingIDs: [Int64]) {
        MeetingSharingPrompt.ask(title: MeetingSharingCopy.removeTitle, message: MeetingSharingCopy.removeMessage,
                                 confirm: MeetingSharingCopy.allowSharing) { [weak self] in
            self?.appState.sharingNotice = nil
            _ = self?.changeDoNotShare(false, meetingIDs: meetingIDs)
            self?.appState.filingNotice = nil
        }
    }

    /// Writes the mark and redraws. False when nothing changed, and a notice says so when it failed.
    private func changeDoNotShare(_ marked: Bool, meetingIDs: [Int64]) -> Bool {
        do {
            guard try !dictationStore.setDoNotShare(marked, meetingIDs: meetingIDs).isEmpty else { return false }
        } catch {
            appState.filingNotice = FilingNotice(message: MeetingSharingCopy.markFailed, failed: false, offersAction: false)
            return false
        }
        syncAppState()
        scheduleICloudSyncAfterLocalChange()
        return true
    }

    /// The mark does not reach a file written before it, so the person is told where it is.
    private func reportEarlierExport(meetingIDs: [Int64]) {
        guard let file = meetingIDs.lazy.compactMap({ self.meetingMarkdownAutoExporter.earlierExport(meetingID: $0) }).first else { return }
        appState.sharingNotice = MeetingSharingNotice(
            title: MeetingSharingCopy.earlierExportTitle,
            message: MeetingSharingCopy.earlierExport(folder: (file.deletingLastPathComponent().path as NSString).abbreviatingWithTildeInPath),
            actionTitle: MeetingSharingCopy.showInFinder) {
            NSWorkspace.shared.activateFileViewerSelecting([file])
        }
    }
}
