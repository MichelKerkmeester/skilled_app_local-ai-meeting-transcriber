// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Recording Confirmation
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The buttons, keys and words of both recording warnings and of every delete question. The shared
// dialog of the design system draws them.
import AppKit
import SwiftUI

// MARK: - 1. RECORDING CONFIRMATION
@MainActor
enum TranscriberRecordingConfirmation {
    struct Header {
        let title: String
        let message: String
    }

    /// The optional alternative precedes discard. The Stop warning instead ends on a discard
    /// button, which looks like a delete, acts at once and carries no key.
    enum Actions {
        case stop(StopRecordingWarning)
        case discard(MeetingDiscardSheet)
        /// A question before something is deleted: Cancel, then the button that deletes.
        case delete(cancel: String, confirm: String, canConfirm: Bool)
    }

    static func make(header: Header, actions: Actions) -> NSAlert {
        let alert = TranscriberConfirmationAlert()
        alert.content = TranscriberConfirmationContent.make(header: header, actions: actions)
        alert.alertStyle = .warning
        alert.messageText = header.title
        alert.informativeText = header.message
        let buttons: [NSButton]
        switch actions {
        case .stop(let warning):
            buttons = [StopRecordingWarning.cancelTitle, StopRecordingWarning.confirmTitle].map {
                alert.addButton(withTitle: $0)
            }
            let discard = alert.addButton(withTitle: StopRecordingWarning.discardTitle)
            discard.toolTip = warning.discardOutcome
        case .discard(let sheet):
            // Only the live discard offers the keep-notes choice; a processing discard has
            // no live recording choices and never shows the checkbox.
            if sheet.kind == .live, sheet.hasWrittenNotes { alert.accessoryView = keepNotesCheckbox() }
            buttons = sheet.buttonTitles.map { alert.addButton(withTitle: $0) }
        case .delete(let cancel, let confirm, let canConfirm):
            buttons = [cancel, confirm].map { alert.addButton(withTitle: $0) }
            buttons.last?.isEnabled = canConfirm
        }
        // AppKit assigns keys as buttons are added. Set the final roles only once
        // the complete footer exists, including the Stop warning's discard button.
        for button in buttons {
            button.keyEquivalent = ""
            button.keyEquivalentModifierMask = []
            button.hasDestructiveAction = false
        }
        // Return takes the safe answer: Save & Process on the Stop warning, which keeps the
        // recording, and Cancel on the other two. Escape always cancels. Command-Delete goes to the
        // button that deletes, and the discard of the Stop warning has no key at all.
        switch actions {
        case .stop:
            buttons.first?.keyEquivalent = "\u{1b}"
            buttons.last?.keyEquivalent = "\r"
            alert.window.initialFirstResponder = buttons.last
        case .discard, .delete:
            buttons.first?.keyEquivalent = "\r"
            buttons.last?.keyEquivalent = "\u{8}"
            buttons.last?.keyEquivalentModifierMask = [.command]
            buttons.last?.hasDestructiveAction = true
            alert.window.initialFirstResponder = buttons.first
        }
        return alert
    }

    private static func keepNotesCheckbox() -> NSButton {
        let checkbox = NSButton(checkboxWithTitle: MeetingDiscardSheet.keepNotesTitle, target: nil, action: nil)
        checkbox.font = AppFonts.font(size: NSFont.systemFontSize)
        checkbox.state = .off
        checkbox.toolTip = MeetingDiscardSheet.uncheckedNotesExplanation
        checkbox.setAccessibilityHelp(MeetingDiscardSheet.uncheckedNotesExplanation + " " + MeetingDiscardSheet.checkedNotesOutcome)
        checkbox.sizeToFit()
        return checkbox
    }
}

// MARK: - 2. CONTENT
extension TranscriberConfirmationContent {
    @MainActor
    static func make(
        header: TranscriberRecordingConfirmation.Header,
        actions: TranscriberRecordingConfirmation.Actions
    ) -> TranscriberConfirmationContent {
        switch actions {
        case .stop(let warning):
            // The Stop warning's message is the meeting's name, a blank line and the sentence.
            let split = header.message.range(of: "\n\n", options: .backwards)
            return TranscriberConfirmationContent(
                glyph: .stop,
                title: header.title,
                meetingName: split.map { String(header.message[..<$0.lowerBound]) },
                message: split.map { String(header.message[$0.upperBound...]) } ?? header.message,
                offersKeepNotes: false,
                choices: [
                    Choice(title: StopRecordingWarning.confirmTitle, role: .positive,
                           response: .alertSecondButtonReturn),
                    Choice(title: StopRecordingWarning.cancelTitle, role: .cancel,
                           response: .alertFirstButtonReturn, yieldsReturn: true),
                    Choice(title: StopRecordingWarning.discardTitle, role: .destructive,
                           response: .alertThirdButtonReturn, hint: warning.discardOutcome,
                           takesKey: false, standsApart: true),
                ],
                sideBySide: false
            )
        case .discard(let sheet):
            let live = sheet.kind == .live
            var choices = [Choice(title: MeetingDiscardSheet.cancelTitle, role: .cancel,
                                  response: .alertFirstButtonReturn)]
            if live {
                choices.append(Choice(title: MeetingDiscardSheet.processInsteadTitle, role: .secondary,
                                      response: .alertSecondButtonReturn))
                choices.append(Choice(title: MeetingDiscardSheet.discardTitle, role: .destructive,
                                      response: .alertThirdButtonReturn))
            } else {
                choices.append(Choice(title: MeetingDiscardSheet.processingDiscardTitle, role: .destructive,
                                      response: .alertSecondButtonReturn))
            }
            return TranscriberConfirmationContent(
                glyph: live ? .discard : .processing,
                title: header.title,
                // The processing title already names the meeting.
                meetingName: live ? sheet.meetingTitle : nil,
                message: live ? MeetingDiscardSheet.liveMessage : MeetingDiscardSheet.processingMessage,
                offersKeepNotes: live && sheet.hasWrittenNotes,
                choices: choices,
                sideBySide: !live
            )
        case .delete(let cancel, let confirm, let canConfirm):
            return TranscriberConfirmationContent(
                glyph: .delete,
                title: header.title,
                meetingName: nil,
                message: header.message,
                offersKeepNotes: false,
                choices: [
                    Choice(title: cancel, role: .cancel, response: .alertFirstButtonReturn),
                    Choice(title: confirm, role: .destructive, response: .alertSecondButtonReturn,
                           isEnabled: canConfirm),
                ],
                sideBySide: true
            )
        }
    }
}
