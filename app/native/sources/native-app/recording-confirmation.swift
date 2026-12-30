// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Recording Confirmation
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Both recording warnings and every delete question draw our own card as a window sheet and keep
// one safe keyboard contract. The NSAlert still carries the buttons, keys and answers, so every caller and every
// answer stays the same.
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
/// What the card says and offers, as plain values so a test can pin each of the three dialogs.
struct TranscriberConfirmationContent: Equatable {
    enum Glyph: Equatable {
        case stop, discard, processing
        /// A delete question draws no glyph.
        case delete
        /// A question about the Do not share mark, in the form of the delete question, with its sign.
        case sharing
    }

    enum Role: Equatable {
        case cancel, secondary, destructive
        /// The answer that keeps the recording, green and first.
        case positive

        /// The key cap of the role's usual key. A choice may give the delete key away or take it.
        var keyLabel: String? {
            switch self {
            case .cancel, .positive: return TranscriberShortcut.returnKey.label
            case .destructive: return TranscriberShortcut(key: .delete, .command).label
            case .secondary: return nil
            }
        }
    }

    struct Choice: Equatable {
        let title: String
        let role: Role
        let response: NSApplication.ModalResponse
        var hint: String? = nil
        var isEnabled = true
        /// False on a delete that takes no key, so no habit deletes a recording.
        var takesKey = true
        /// Cancel beside a positive answer leaves Return to it and names its Escape.
        var yieldsReturn = false
        /// A line stands over this choice and parts it from the others.
        var standsApart = false

        var keyLabel: String? {
            guard takesKey else { return nil }
            return yieldsReturn ? TranscriberShortcut.escape.label : role.keyLabel
        }
    }

    let glyph: Glyph
    let title: String
    let meetingName: String?
    let message: String
    let offersKeepNotes: Bool
    let choices: [Choice]
    /// The processing dialog has two choices and puts them in one row.
    let sideBySide: Bool

    /// The ink of the header glyph. Stopping a recording takes the coral of the recording bar,
    /// discarding takes the destructive ink and processing stays quiet.
    var glyphTint: Color {
        switch glyph {
        case .stop: return TranscriberTheme.recording
        case .discard: return TranscriberTheme.destructiveText
        case .processing, .delete, .sharing: return TranscriberTheme.textRow
        }
    }

    /// The line or lines under the keep-notes checkbox, which say what happens either way.
    static func keepNotesOutcome(checked: Bool) -> [String] {
        checked
            ? [MeetingDiscardSheet.checkedNotesOutcome, MeetingDiscardSheet.checkedAudioOutcome]
            : [MeetingDiscardSheet.uncheckedNotesExplanation]
    }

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

// MARK: - 3. ALERT HOST
/// Shows the card in the alert's own window, so a caller that ends the sheet or watches its
/// parent still works on `alert.window`.
final class TranscriberConfirmationAlert: NSAlert {
    var content: TranscriberConfirmationContent?

    override func beginSheetModal(for sheetWindow: NSWindow,
                                  completionHandler handler: ((NSApplication.ModalResponse) -> Void)? = nil) {
        guard let content else {
            super.beginSheetModal(for: sheetWindow, completionHandler: handler)
            return
        }
        let panel = window
        let checkbox = accessoryView as? NSButton
        let visible = (sheetWindow.screen ?? NSScreen.main)?.visibleFrame
        let width = Self.cardWidth(content: content, hostWidth: sheetWindow.frame.width,
                                   hostIsPanel: sheetWindow is NSPanel,
                                   screenWidth: visible?.width ?? .greatestFiniteMagnitude)
        let card = TranscriberConfirmationCard(
            content: content,
            width: width,
            onKeepNotesChange: { checkbox?.state = $0 ? .on : .off },
            onChoose: { [weak panel] response in
                guard let panel, let parent = panel.sheetParent else { return }
                parent.endSheet(panel, returnCode: response)
            }
        )
        var hosting = NSHostingView(rootView: AnyView(card))
        var size = hosting.fittingSize
        let tallest = visible?.height ?? size.height
        if size.height > tallest - TranscriberTheme.spacing32 {
            size.height = tallest - TranscriberTheme.spacing32
            hosting = NSHostingView(rootView: AnyView(ScrollView { card }.frame(width: size.width, height: size.height)))
        }
        panel.appearance = NSAppearance(named: .darkAqua)
        panel.backgroundColor = TranscriberTheme.backgroundRaisedNSColor
        panel.contentView = hosting
        panel.setContentSize(size)
        panel.initialFirstResponder = hosting
        panel.setAccessibilityLabel(content.title)
        sheetWindow.beginSheet(panel) { response in handler?(response) }
    }

    /// The card keeps its own width. Only a normal window at least as wide as the window minimum
    /// holds it in. A panel such as the recording pill can be narrower than one button, and a
    /// sheet may be wider than its host.
    static func cardWidth(content: TranscriberConfirmationContent? = nil, hostWidth: CGFloat,
                          hostIsPanel: Bool, screenWidth: CGFloat) -> CGFloat {
        let preferred = content?.glyph == .delete || content?.glyph == .sharing
            ? TranscriberConfirmationMetrics.deleteWidth : TranscriberConfirmationMetrics.width
        let full = min(rem(preferred), screenWidth - TranscriberTheme.spacing32)
        guard !hostIsPanel, hostWidth >= rem(DashboardWindowLayout.minimumContentWidth) else { return full }
        return min(full, hostWidth - TranscriberTheme.spacing32)
    }
}

// MARK: - 4. CARD
struct TranscriberConfirmationCard: View {
    let content: TranscriberConfirmationContent
    let width: CGFloat
    /// Only renders set this: the choice drawn with the focus ring, which an offscreen card
    /// never receives. The focus the card takes as it appears stays as it is.
    let drawnFocus: TranscriberConfirmationContent.Role?
    let onKeepNotesChange: (Bool) -> Void
    let onChoose: (NSApplication.ModalResponse) -> Void

    @State private var keepsNotes: Bool
    @FocusState private var focusedChoice: String?

    init(content: TranscriberConfirmationContent,
         width: CGFloat,
         keepsNotes: Bool = false,
         drawnFocus: TranscriberConfirmationContent.Role? = nil,
         onKeepNotesChange: @escaping (Bool) -> Void = { _ in },
         onChoose: @escaping (NSApplication.ModalResponse) -> Void) {
        self.content = content
        self.width = width
        self.drawnFocus = drawnFocus
        self.onKeepNotesChange = onKeepNotesChange
        self.onChoose = onChoose
        _keepsNotes = State(initialValue: keepsNotes)
    }

    var body: some View {
        Group {
            if content.glyph == .delete || content.glyph == .sharing { deleteQuestion } else { recordingQuestion }
        }
        .padding(TranscriberTheme.spacing24)
        .frame(width: width, alignment: .leading)
        .background(TranscriberTheme.backgroundRaised,
                    in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerDialog))
        .overlay {
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerDialog)
                .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        }
        // Escape always cancels, also where no caller watches for it.
        .background {
            Button(MeetingDiscardSheet.cancelTitle) { onChoose(.alertFirstButtonReturn) }
                .keyboardShortcut(.cancelAction)
                .opacity(0)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .onAppear { focusedChoice = content.choices.first?.title }
    }

    private var recordingQuestion: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            header
            TranscriberDivider(tone: .list)
            // One sentence per line in the card; the alert text keeps its words.
            Text(content.message.replacingOccurrences(of: ". ", with: ".\n"))
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textRow)
                .fixedSize(horizontal: false, vertical: true)
            if content.offersKeepNotes {
                keepNotesChoice
            }
            choiceButtons
                .padding(.top, TranscriberTheme.spacing8)
        }
    }

    /// The title, what goes and what stays, then the two buttons at the right with room between
    /// them for the focus ring.
    private var deleteQuestion: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing8) {
                if content.glyph == .sharing {
                    TranscriberIcon(.prohibit, size: TranscriberTheme.glyphMedium)
                        .foregroundStyle(content.glyphTint)
                        .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + TranscriberTheme.spacing4 }
                        .accessibilityHidden(true)
                }
                Text(content.title)
                    .font(TranscriberTheme.title3Semibold())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            if !content.message.isEmpty {
                Text(content.message)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textRow)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, TranscriberTheme.spacing8)
            }
            HStack(spacing: TranscriberTheme.spacing12) {
                Spacer(minLength: 0)
                ForEach(content.choices, id: \.title) { choice in
                    deleteButton(choice)
                }
            }
            .padding(.top, TranscriberTheme.spacing20)
        }
    }

    private func deleteButton(_ choice: TranscriberConfirmationContent.Choice) -> some View {
        Button { onChoose(choice.response) } label: {
            HStack(spacing: TranscriberTheme.spacing8) {
                TranscriberButtonLabel(choice.title)
                if choice.role == .cancel, let key = choice.keyLabel {
                    TranscriberKeyCap(glyph: key)
                        .accessibilityHidden(true)
                }
            }
        }
        .buttonStyle(.transcriber(buttonKind(choice.role), size: .regular))
        .keyboardShortcut(keyboardShortcut(choice))
        .disabled(!choice.isEnabled)
        .focused($focusedChoice, equals: choice.title)
        .transcriberPictureState(drawnFocus == choice.role ? .focused : nil)
    }

    private var header: some View {
        HStack(spacing: TranscriberTheme.spacing12) {
            TranscriberIcon(glyphName, size: TranscriberTheme.glyphLarge)
                .foregroundStyle(content.glyphTint)
                .frame(width: rem(TranscriberConfirmationMetrics.glyphTile),
                       height: rem(TranscriberConfirmationMetrics.glyphTile))
                .background(TranscriberTheme.surfacePrimary,
                            in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                Text(content.title)
                    .font(TranscriberTheme.title3Semibold())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if let meetingName = content.meetingName {
                    Text(meetingName)
                        .font(TranscriberTheme.captionMedium())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .transcriberCut(meetingName, lines: 2)
                }
            }
        }
    }

    private var glyphName: TranscriberPhosphorName {
        switch content.glyph {
        case .stop: return .stop
        case .discard: return .trash
        case .processing: return .arrowClockwise
        case .delete: return .trash
        case .sharing: return .prohibit
        }
    }

    private var keepNotesChoice: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
            Toggle(MeetingDiscardSheet.keepNotesTitle, isOn: $keepsNotes)
                .toggleStyle(ZoomedCheckboxStyle(showsLabel: true))
                .font(TranscriberTheme.calloutSemibold())
                .foregroundStyle(TranscriberTheme.textPrimary)
            ForEach(TranscriberConfirmationContent.keepNotesOutcome(checked: keepsNotes), id: \.self) { line in
                Text(line)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textRow)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, TranscriberTheme.spacing24)
            }
        }
        .onChange(of: keepsNotes) { _, keeps in onKeepNotesChange(keeps) }
    }

    @ViewBuilder
    private var choiceButtons: some View {
        if content.sideBySide {
            HStack(spacing: TranscriberTheme.spacing16) {
                ForEach(content.choices, id: \.title) { choice in
                    choiceButton(choice)
                        .frame(width: choice.role == .cancel
                            ? rem(TranscriberConfirmationMetrics.sideCancelWidth) : nil)
                }
            }
        } else {
            VStack(spacing: TranscriberTheme.spacing16) {
                ForEach(content.choices, id: \.title) { choice in
                    if choice.standsApart {
                        TranscriberDivider(tone: .list)
                    }
                    VStack(spacing: TranscriberTheme.spacing4) {
                        choiceButton(choice)
                        if let hint = choice.hint {
                            Text(hint)
                                .font(TranscriberTheme.caption())
                                .foregroundStyle(TranscriberTheme.textRow)
                                .frame(maxWidth: .infinity)
                        }
                    }
                }
            }
        }
    }

    private func choiceButton(_ choice: TranscriberConfirmationContent.Choice) -> some View {
        Button { onChoose(choice.response) } label: {
            TranscriberButtonLabel(choice.title)
                .frame(maxWidth: .infinity)
                .overlay(alignment: .trailing) {
                    if let key = choice.keyLabel {
                        TranscriberKeyCap(glyph: key, ink: choice.role == .positive ? TranscriberTheme.successText : nil)
                            .padding(.trailing, TranscriberTheme.spacing8)
                            .accessibilityHidden(true)
                    }
                }
        }
        .buttonStyle(.transcriber(buttonKind(choice.role), size: .regular))
        .keyboardShortcut(keyboardShortcut(choice))
        .focused($focusedChoice, equals: choice.title)
        .transcriberPictureState(drawnFocus == choice.role ? .focused : nil)
    }

    private func buttonKind(_ role: TranscriberConfirmationContent.Role) -> TranscriberButtonStyle.Kind {
        switch role {
        case .cancel, .secondary: return .secondary
        case .destructive: return .destructive
        case .positive: return .positive
        }
    }

    private func keyboardShortcut(_ choice: TranscriberConfirmationContent.Choice) -> KeyboardShortcut? {
        guard choice.takesKey else { return nil }
        switch choice.role {
        // The hidden button of the card takes Escape.
        case .cancel: return choice.yieldsReturn ? nil : .defaultAction
        case .positive: return .defaultAction
        case .destructive: return KeyboardShortcut(.delete, modifiers: .command)
        case .secondary: return nil
        }
    }
}

// MARK: - 5. DELETE QUESTION
// Every question before a delete draws the card as a sheet of the window the asking view stands
// in. Return and Escape both cancel, Command-Delete deletes.
extension View {
    /// Asks before a delete. `message` says what goes and what stays. The binding turns false
    /// after either answer.
    func transcriberDeleteDialog(
        isPresented: Binding<Bool>,
        title: String,
        message: String = "",
        cancel: String = "Cancel",
        confirm: String,
        canConfirm: Bool = true,
        action: @escaping () -> Void
    ) -> some View {
        modifier(TranscriberDeleteDialogModifier(isPresented: isPresented, title: title, message: message,
                                                 cancel: cancel, confirm: confirm, canConfirm: canConfirm,
                                                 action: action))
    }
}

/// Holds the window of the asking view and the sheet that stands on it.
@MainActor
final class TranscriberDeleteDialogHost {
    weak var view: NSView?
    private(set) var alert: NSAlert?

    func present(title: String, message: String, cancel: String, confirm: String, canConfirm: Bool,
                 answered: @escaping (Bool) -> Void) {
        guard alert == nil, let window = view?.window else { return }
        // A popover closes as soon as it loses the keyboard, so its sheet stands on the window under it.
        let target = window.className.contains("Popover") ? window.parent ?? window : window
        let alert = TranscriberRecordingConfirmation.make(
            header: .init(title: title, message: message),
            actions: .delete(cancel: cancel, confirm: confirm, canConfirm: canConfirm))
        self.alert = alert
        alert.beginSheetModal(for: target) { [weak self] response in
            self?.alert = nil
            answered(response == .alertSecondButtonReturn)
        }
    }

    func dismiss() {
        guard let sheet = alert?.window, let parent = sheet.sheetParent else { return }
        parent.endSheet(sheet, returnCode: .alertFirstButtonReturn)
    }
}

private struct TranscriberDeleteDialogModifier: ViewModifier {
    @Binding var isPresented: Bool
    let title: String
    let message: String
    let cancel: String
    let confirm: String
    let canConfirm: Bool
    let action: () -> Void
    @State private var host = TranscriberDeleteDialogHost()

    func body(content: Content) -> some View {
        content
            .background(TranscriberDeleteDialogAnchor(host: host).accessibilityHidden(true))
            .onChange(of: isPresented, initial: true) { _, shown in
                guard shown else {
                    host.dismiss()
                    return
                }
                // One turn later the view stands in its window and the state the words read is set.
                DispatchQueue.main.async { present() }
            }
            .onDisappear { host.dismiss() }
    }

    private func present() {
        guard isPresented else { return }
        host.present(title: title, message: message, cancel: cancel, confirm: confirm,
                     canConfirm: canConfirm) { confirmed in
            if confirmed { action() }
            isPresented = false
        }
    }
}

private struct TranscriberDeleteDialogAnchor: NSViewRepresentable {
    let host: TranscriberDeleteDialogHost

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        host.view = view
        return view
    }

    func updateNSView(_ view: NSView, context: Context) {
        host.view = view
    }
}

// MARK: - 6. METRICS
/// The card's lengths in plain points, scaled where they are used.
private enum TranscriberConfirmationMetrics {
    static let width: CGFloat = 520
    static let deleteWidth: CGFloat = 420
    static let glyphTile: CGFloat = 36
    static let sideCancelWidth: CGFloat = 160
}
