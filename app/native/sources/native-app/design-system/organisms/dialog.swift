// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Dialog
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The one dialog of the app. Every question and message draws this card as a window sheet, or as
// a window of its own when no window can hold it. An NSAlert still carries the buttons, keys and
// answers, so a caller reads the answer as it always did.
import AppKit
import SwiftUI

// MARK: - 1. CONTENT
/// What a dialog says and offers, as plain values so a test can pin each dialog.
struct TranscriberConfirmationContent: Equatable {
    enum Glyph: Equatable {
        case stop, discard, processing
        /// A question or message that draws no glyph, such as every delete question.
        case delete
        /// A question about the Do not share mark.
        case sharing
        /// Something went wrong.
        case failure
    }

    enum Role: Equatable {
        case cancel, secondary, destructive
        /// The answer that keeps the recording, green and first.
        case positive
        /// The one main action of a dialog that deletes nothing.
        case primary

        /// The key cap of the role's usual key. A choice may give the delete key away or take it.
        var keyLabel: String? {
            switch self {
            case .cancel, .positive, .primary: return TranscriberShortcut.returnKey.label
            case .destructive: return TranscriberShortcut(key: .delete, .command).label
            case .secondary: return nil
            }
        }
    }

    enum Key: Equatable { case returnKey, escape, commandDelete, unbound }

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
        /// The key the alert gave this button, where the role's usual key is not it.
        var assignedKey: Key? = nil
        /// Rests while the dialog's field is empty.
        var requiresText = false

        var key: Key {
            if let assignedKey { return assignedKey }
            guard takesKey else { return .unbound }
            if yieldsReturn { return .escape }
            switch role {
            case .cancel, .positive, .primary: return .returnKey
            case .destructive: return .commandDelete
            case .secondary: return .unbound
            }
        }

        var keyLabel: String? {
            switch key {
            case .returnKey: return TranscriberShortcut.returnKey.label
            case .escape: return TranscriberShortcut.escape.label
            case .commandDelete: return TranscriberShortcut(key: .delete, .command).label
            case .unbound: return nil
            }
        }
    }

    /// A line of text the person types.
    struct Field: Equatable {
        let placeholder: String
        var text: String = ""
    }

    let glyph: Glyph
    let title: String
    let meetingName: String?
    let message: String
    let offersKeepNotes: Bool
    let choices: [Choice]
    /// The buttons stand together in one row at the right. Otherwise they stack at full width.
    let sideBySide: Bool
    /// A long text the person reads before answering, in a box that scrolls.
    var document: String? = nil
    var field: Field? = nil
    /// What Escape answers. Nil where no answer is safe to take by a stray key.
    var escape: NSApplication.ModalResponse? = .alertFirstButtonReturn

    /// The ink of the header glyph. Stopping a recording takes the coral of the recording bar,
    /// discarding and failing take the destructive ink and the rest stays quiet.
    var glyphTint: Color {
        switch glyph {
        case .stop: return TranscriberTheme.recording
        case .discard, .failure: return TranscriberTheme.destructiveText
        case .processing, .delete, .sharing: return TranscriberTheme.textRow
        }
    }

    var glyphName: TranscriberPhosphorName? {
        switch glyph {
        case .stop: return .stop
        case .discard: return .trash
        case .processing: return .arrowClockwise
        case .failure: return .warning
        case .sharing: return .prohibit
        case .delete: return nil
        }
    }

    /// The width follows what the dialog holds: a short question, a set of choices or a long text.
    var width: CGFloat {
        if document != nil { return TranscriberDialogMetrics.readingWidth }
        switch glyph {
        case .stop, .discard, .processing: return TranscriberDialogMetrics.width
        case .delete, .sharing, .failure:
            return choices.count > 2 ? TranscriberDialogMetrics.width : TranscriberDialogMetrics.narrowWidth
        }
    }

    /// The row from left to right: the other ways, then Cancel, then the main action.
    var rowChoices: [Choice] {
        let main = choices.first { $0.role == .primary || $0.role == .positive }
            ?? choices.first { $0.role == .destructive }
        let cancel = choices.first { $0.role == .cancel }
        let others = choices.filter { $0.response != main?.response && $0.response != cancel?.response }
        // Without a main action, Cancel stands first and the ways on follow it.
        guard let main else { return [cancel].compactMap { $0 } + others }
        return others + [cancel].compactMap { $0 } + [main]
    }

    /// The lines under the keep-notes checkbox, which say what happens either way.
    static func keepNotesOutcome(checked: Bool) -> [String] {
        checked
            ? [MeetingDiscardSheet.checkedNotesOutcome, MeetingDiscardSheet.checkedAudioOutcome]
            : [MeetingDiscardSheet.uncheckedNotesExplanation]
    }
}

// MARK: - 2. ALERT HOST
/// Shows the card in the alert's own window, so a caller that ends the sheet or watches its
/// parent still works on `alert.window`. Without set content the card reads the alert's own
/// title, text, buttons and keys.
final class TranscriberConfirmationAlert: NSAlert {
    var content: TranscriberConfirmationContent?
    var glyph: TranscriberConfirmationContent.Glyph = .delete
    /// The button Escape answers with, where no button is named Cancel.
    var cancelIndex: Int?
    /// The button that reads as the main action, where Return stays on another.
    var mainIndex: Int?
    var document: String?
    var field: TranscriberConfirmationContent.Field?
    /// The buttons that rest while the field is empty.
    var requiresText: Set<Int> = []
    /// What the person typed into the field.
    private(set) var fieldText = ""
    var onFieldChange: ((String) -> Void)?

    /// What the card draws: the set content, or the alert read as content.
    var resolvedContent: TranscriberConfirmationContent {
        if let content { return content }
        if buttons.isEmpty { addButton(withTitle: "OK") }
        let keys = buttons.map { button -> TranscriberConfirmationContent.Key in
            switch button.keyEquivalent {
            case "\r": return .returnKey
            case "\u{1b}": return .escape
            case "\u{8}": return .commandDelete
            default: return .unbound
            }
        }
        let cancel = buttons.count == 1 ? nil : cancelIndex ?? keys.firstIndex(of: .escape)
        let free = buttons.indices.filter { $0 != cancel && !buttons[$0].hasDestructiveAction }
        let main = mainIndex ?? free.first { keys[$0] == .returnKey } ?? free.first
        let choices = buttons.enumerated().map { index, button in
            let role: TranscriberConfirmationContent.Role = button.hasDestructiveAction ? .destructive
                : index == cancel ? .cancel : index == main ? .primary : .secondary
            let key = index == cancel && keys[index] == .unbound ? .escape : keys[index]
            return TranscriberConfirmationContent.Choice(
                title: button.title, role: role,
                response: NSApplication.ModalResponse(rawValue: NSApplication.ModalResponse.alertFirstButtonReturn.rawValue + index),
                isEnabled: button.isEnabled, assignedKey: key, requiresText: requiresText.contains(index))
        }
        let escape = buttons.count == 1 ? choices.first?.response : cancel.map { choices[$0].response }
        return TranscriberConfirmationContent(
            glyph: glyph, title: messageText, meetingName: nil, message: informativeText,
            offersKeepNotes: false, choices: choices, sideBySide: true,
            document: document, field: field, escape: escape)
    }

    override func beginSheetModal(for sheetWindow: NSWindow,
                                  completionHandler handler: ((NSApplication.ModalResponse) -> Void)? = nil) {
        let visible = (sheetWindow.screen ?? NSScreen.main)?.visibleFrame
        let panel = prepare(hostWidth: sheetWindow.frame.width, hostIsPanel: sheetWindow is NSPanel, screen: visible) {
            [weak self] response in
            guard let panel = self?.window, let parent = panel.sheetParent else { return }
            parent.endSheet(panel, returnCode: response)
        }
        let dim = sheetWindow is NSPanel ? nil : TranscriberDialogDim.add(to: sheetWindow)
        // The sheet holds the alert until it ends. A caller lets go of it at once, and the buttons
        // of an alert that is gone answer to nothing.
        sheetWindow.beginSheet(panel) { response in
            withExtendedLifetime(self) {
                dim?.removeFromSuperview()
                handler?(response)
            }
        }
    }

    /// A message with no window to stand on opens in a window of its own.
    override func runModal() -> NSApplication.ModalResponse {
        let visible = NSScreen.main?.visibleFrame
        let panel = prepare(hostWidth: 0, hostIsPanel: false, screen: visible) { NSApp.stopModal(withCode: $0) }
        panel.center()
        let response = NSApp.runModal(for: panel)
        panel.orderOut(nil)
        return response
    }

    /// Puts the card into the alert's window at the size it needs.
    private func prepare(hostWidth: CGFloat, hostIsPanel: Bool, screen: CGRect?,
                         choose: @escaping (NSApplication.ModalResponse) -> Void) -> NSWindow {
        let content = resolvedContent
        let panel = window
        let checkbox = accessoryView as? NSButton
        fieldText = content.field?.text ?? ""
        let width = Self.cardWidth(content: content, hostWidth: hostWidth, hostIsPanel: hostIsPanel,
                                   screenWidth: screen?.width ?? .greatestFiniteMagnitude)
        func card(scrolls: Bool) -> TranscriberConfirmationCard {
            TranscriberConfirmationCard(
                content: content, width: width, scrolls: scrolls,
                onKeepNotesChange: { checkbox?.state = $0 ? .on : .off },
                onFieldChange: { [weak self] text in
                    self?.fieldText = text
                    self?.onFieldChange?(text)
                },
                onChoose: choose)
        }
        var hosting = NSHostingView(rootView: AnyView(card(scrolls: false)))
        var size = hosting.fittingSize
        let tallest = (screen?.height ?? size.height) - TranscriberTheme.spacing32
        if size.height > tallest {
            size.height = tallest
            hosting = NSHostingView(rootView: AnyView(card(scrolls: true).frame(height: tallest)))
        }
        panel.identifier = TranscriberDialogPlacement.identifier
        panel.appearance = NSAppearance(named: .darkAqua)
        panel.backgroundColor = TranscriberTheme.backgroundRaisedNSColor
        panel.contentView = hosting
        panel.setContentSize(size)
        panel.initialFirstResponder = hosting
        panel.setAccessibilityLabel(content.title)
        return panel
    }

    /// The card keeps its own width. Only a normal window at least as wide as the window minimum
    /// holds it in. A panel such as the recording pill can be narrower than one button, and a
    /// sheet may be wider than its host.
    static func cardWidth(content: TranscriberConfirmationContent? = nil, hostWidth: CGFloat,
                          hostIsPanel: Bool, screenWidth: CGFloat) -> CGFloat {
        let preferred = content?.width ?? TranscriberDialogMetrics.width
        let full = min(rem(preferred), screenWidth - TranscriberTheme.spacing32)
        guard !hostIsPanel, hostWidth >= rem(DashboardWindowLayout.minimumContentWidth) else { return full }
        return min(full, hostWidth - TranscriberTheme.spacing32)
    }
}

/// The dim over a window while its dialog stands, which fades in unless Reduce Motion is on.
private final class TranscriberDialogDim: NSView {
    @MainActor
    static func add(to window: NSWindow) -> NSView? {
        guard let content = window.contentView,
              !content.subviews.contains(where: { $0 is TranscriberDialogDim }) else { return nil }
        let dim = TranscriberDialogDim(frame: content.bounds)
        dim.autoresizingMask = [.width, .height]
        dim.wantsLayer = true
        dim.layer?.backgroundColor = NSColor(TranscriberTheme.scrim).cgColor
        dim.setAccessibilityElement(false)
        dim.alphaValue = 0
        content.addSubview(dim)
        NSAnimationContext.runAnimationGroup { context in
            context.duration = TranscriberMotion.prefersReducedMotion ? 0 : TranscriberMotion.revealDuration
            dim.animator().alphaValue = 1
        }
        return dim
    }
}

/// Where every dialog stands: centred in its window, a little above the middle.
enum TranscriberDialogPlacement {
    /// The share of the free height that stays above the dialog.
    static let above: CGFloat = 0.4
    static let identifier = NSUserInterfaceItemIdentifier("transcriber.dialog")

    /// What a window's delegate answers for `willPositionSheet`. The rect's origin is where the
    /// sheet's top edge hangs. Any other sheet, and a dialog taller than its window, stays where
    /// AppKit puts it.
    @MainActor
    static func sheetRect(for sheet: NSWindow, in window: NSWindow, proposed: NSRect) -> NSRect {
        guard sheet.identifier == identifier else { return proposed }
        let height = window.contentLayoutRect.height
        let free = height - sheet.frame.height
        guard free > 0 else { return proposed }
        var rect = proposed
        rect.origin.y = min(proposed.origin.y, height - free * above)
        rect.size.height = 0
        return rect
    }
}

/// Stands a card drawn inside a page where a window sheet would stand.
struct TranscriberDialogCentered<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        GeometryReader { proxy in
            content
                .fixedSize(horizontal: false, vertical: true)
                .alignmentGuide(.top) { card in
                    -max(0, proxy.size.height - card.height) * TranscriberDialogPlacement.above
                }
                .frame(width: proxy.size.width, height: proxy.size.height, alignment: .top)
        }
    }
}

// MARK: - 3. SHARED ANATOMY
/// The raised surface every dialog stands on.
struct TranscriberDialogSurface: ViewModifier {
    let width: CGFloat

    func body(content: Content) -> some View {
        content
            .frame(width: width, alignment: .leading)
            .background(TranscriberTheme.backgroundRaised,
                        in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerDialog))
            .overlay {
                RoundedRectangle(cornerRadius: TranscriberTheme.cornerDialog)
                    .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
                    .allowsHitTesting(false)
            }
    }
}

/// The title, with the glyph tile and the name of the thing it is about where the dialog has them.
struct TranscriberDialogHeader: View {
    let title: String
    var subtitle: String? = nil
    var glyph: TranscriberPhosphorName? = nil
    var tint = TranscriberTheme.textRow

    var body: some View {
        HStack(spacing: TranscriberTheme.spacing12) {
            if let glyph {
                TranscriberIcon(glyph, size: TranscriberTheme.glyphLarge)
                    .foregroundStyle(tint)
                    .frame(width: rem(TranscriberDialogMetrics.glyphTile), height: rem(TranscriberDialogMetrics.glyphTile))
                    .background(TranscriberTheme.surfacePrimary,
                                in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                TranscriberTextWrap(title, mode: .balance)
                    .font(TranscriberTheme.title3Semibold())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if let subtitle {
                    Text(subtitle)
                        .font(TranscriberTheme.captionMedium())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .transcriberCut(subtitle, lines: 2)
                }
            }
        }
    }
}

/// The text of a dialog: what follows from the answer.
struct TranscriberDialogMessage: View {
    let text: String

    var body: some View {
        TranscriberTextWrap(text, mode: .balance)
            .font(TranscriberTheme.callout())
            .foregroundStyle(TranscriberTheme.textRow)
            .lineSpacing(TranscriberTheme.spacing2)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// A row button's words and key cap. The cap keeps the same room to the edge as in a stacked
/// button, which the label's own side padding does not give it.
struct TranscriberDialogButtonLabel: View {
    let title: String
    let cap: String?
    @Environment(\.transcriberDialogButtonExpands) private var expands

    var body: some View {
        let row = HStack(spacing: 0) {
            TranscriberButtonLabel(title)
            // A stacked button that takes the full width of its card carries its cap at the
            // trailing edge, as the confirmation dialog's stacked buttons do.
            if expands { Spacer(minLength: 0) }
            if let cap {
                TranscriberKeyCap(glyph: cap)
                    .padding(.trailing, TranscriberTheme.spacing8)
                    .accessibilityHidden(true)
            }
        }
        // A stacked button that takes the full width of its card needs a label that expands with
        // it: the button's plate is drawn around this label, so a hugging label would leave the
        // plate hugging its words in the middle of the row.
        if expands {
            row.frame(maxWidth: .infinity)
        } else {
            row
        }
    }
}

private struct TranscriberDialogButtonExpandsKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// True when a stacked dialog button takes the full width of its card. The row sets it for
    /// its own buttons only, so a row that stacks them at their own width keeps the old look.
    var transcriberDialogButtonExpands: Bool {
        get { self[TranscriberDialogButtonExpandsKey.self] }
        set { self[TranscriberDialogButtonExpandsKey.self] = newValue }
    }
}

/// The buttons together at the right in their given order, or stacked with the last one on top
/// where one row does not hold them.
struct TranscriberDialogButtonRow<Item: Identifiable, Label: View>: View {
    let items: [Item]
    /// True when a stacked button takes the full width of the card instead of its own word.
    var stacksFullWidth = false
    @ViewBuilder let button: (Item) -> Label

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: TranscriberTheme.spacing12) {
                ForEach(items) { button($0).fixedSize() }
            }
            VStack(alignment: stacksFullWidth ? .leading : .trailing, spacing: TranscriberTheme.spacing8) {
                ForEach(items.reversed()) { item in
                    if stacksFullWidth {
                        button(item)
                            .environment(\.transcriberDialogButtonExpands, true)
                            .frame(maxWidth: .infinity)
                    } else {
                        button(item)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
    }
}

extension TranscriberConfirmationContent.Choice: Identifiable {
    var id: String { title }
}

// MARK: - 4. CARD
struct TranscriberConfirmationCard: View {
    let content: TranscriberConfirmationContent
    let width: CGFloat
    /// Only renders set this: the choice drawn with the focus ring, which an offscreen card
    /// never receives. The focus the card takes as it appears stays as it is.
    let drawnFocus: TranscriberConfirmationContent.Role?
    /// The text above the buttons scrolls, on a screen too low for the whole card.
    let scrolls: Bool
    let onKeepNotesChange: (Bool) -> Void
    let onFieldChange: (String) -> Void
    let onChoose: (NSApplication.ModalResponse) -> Void

    @State private var keepsNotes: Bool
    @State private var text: String
    @FocusState private var focusedChoice: String?
    @FocusState private var fieldFocused: Bool

    init(content: TranscriberConfirmationContent,
         width: CGFloat,
         keepsNotes: Bool = false,
         drawnFocus: TranscriberConfirmationContent.Role? = nil,
         scrolls: Bool = false,
         onKeepNotesChange: @escaping (Bool) -> Void = { _ in },
         onFieldChange: @escaping (String) -> Void = { _ in },
         onChoose: @escaping (NSApplication.ModalResponse) -> Void) {
        self.content = content
        self.width = width
        self.drawnFocus = drawnFocus
        self.scrolls = scrolls
        self.onKeepNotesChange = onKeepNotesChange
        self.onFieldChange = onFieldChange
        self.onChoose = onChoose
        _keepsNotes = State(initialValue: keepsNotes)
        _text = State(initialValue: content.field?.text ?? "")
    }

    /// The recording dialogs, which give the delete key its cap and each sentence its own line.
    private var isRecording: Bool {
        [.stop, .discard, .processing].contains(content.glyph)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing24) {
            if scrolls {
                ScrollView { reading }
            } else {
                reading
            }
            buttons
        }
        .padding(TranscriberTheme.spacing24)
        .modifier(TranscriberDialogSurface(width: width))
        // Escape cancels, also where no caller watches for it.
        .background {
            if let escape = content.escape {
                Button(MeetingDiscardSheet.cancelTitle) { onChoose(escape) }
                    .keyboardShortcut(.cancelAction)
                    .opacity(0)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
        .onAppear {
            if content.field != nil {
                fieldFocused = true
            } else {
                focusedChoice = (content.choices.first { $0.key == .returnKey } ?? content.choices.first)?.title
            }
        }
    }

    /// Everything above the buttons.
    private var reading: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            VStack(alignment: .leading, spacing: content.glyphName == nil ? TranscriberTheme.spacing8 : TranscriberTheme.spacing16) {
                TranscriberDialogHeader(title: content.title, subtitle: content.meetingName,
                                        glyph: content.glyphName, tint: content.glyphTint)
                if !content.message.isEmpty {
                    TranscriberDialogMessage(text: isRecording
                        ? content.message.replacingOccurrences(of: ". ", with: ".\n") : content.message)
                        .textSelection(.enabled)
                }
            }
            if let document = content.document { documentBox(document) }
            if let field = content.field { fieldRow(field) }
            if content.offersKeepNotes { keepNotesChoice }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func documentBox(_ document: String) -> some View {
        ScrollView {
            Text(document)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textRow)
                .textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(TranscriberTheme.spacing12)
        }
        .frame(height: rem(TranscriberDialogMetrics.documentHeight))
        .background(TranscriberTheme.backgroundBase,
                    in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
        .overlay {
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        }
    }

    private func fieldRow(_ field: TranscriberConfirmationContent.Field) -> some View {
        TextField("", text: $text)
            .textFieldStyle(.plain)
            .focused($fieldFocused)
            .transcriberField(field.placeholder, value: text, isFocused: fieldFocused)
            .onChange(of: text) { _, typed in onFieldChange(typed) }
            .onSubmit {
                if let choice = content.choices.first(where: { $0.key == .returnKey }), isOn(choice) {
                    onChoose(choice.response)
                }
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
    private var buttons: some View {
        if content.sideBySide {
            TranscriberDialogButtonRow(items: content.rowChoices) { button($0, stacked: false) }
        } else {
            VStack(spacing: TranscriberTheme.spacing12) {
                ForEach(content.choices) { choice in
                    if choice.standsApart {
                        TranscriberDivider(tone: .list)
                    }
                    VStack(spacing: TranscriberTheme.spacing4) {
                        button(choice, stacked: true)
                        if let hint = choice.hint {
                            Text(hint)
                                .font(TranscriberTheme.caption())
                                .foregroundStyle(TranscriberTheme.textRow)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity)
                        }
                    }
                }
            }
        }
    }

    private func isOn(_ choice: TranscriberConfirmationContent.Choice) -> Bool {
        choice.isEnabled && !(choice.requiresText && text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
    }

    /// A row names the key of the safe answer and the main action. A stacked button carries its
    /// cap at its trailing edge.
    private func button(_ choice: TranscriberConfirmationContent.Choice, stacked: Bool) -> some View {
        let cap = choice.key == .commandDelete && !isRecording ? nil : choice.keyLabel
        let ink = choice.role == .positive ? TranscriberTheme.successText : nil
        return Button { onChoose(choice.response) } label: {
            if stacked {
                TranscriberButtonLabel(choice.title)
                    .frame(maxWidth: .infinity)
                    .overlay(alignment: .trailing) {
                        if let cap {
                            TranscriberKeyCap(glyph: cap, ink: ink)
                                .padding(.trailing, TranscriberTheme.spacing8)
                                .accessibilityHidden(true)
                        }
                    }
            } else {
                TranscriberDialogButtonLabel(title: choice.title, cap: isOn(choice) ? cap : nil)
            }
        }
        .buttonStyle(.transcriber(Self.kind(choice.role), size: .regular))
        .keyboardShortcut(Self.shortcut(choice.key))
        .disabled(!isOn(choice))
        .focused($focusedChoice, equals: choice.title)
        .transcriberPictureState(drawnFocus == choice.role ? .focused : nil)
    }

    static func kind(_ role: TranscriberConfirmationContent.Role) -> TranscriberButtonStyle.Kind {
        switch role {
        case .cancel, .secondary: return .secondary
        case .destructive: return .destructive
        case .positive: return .positive
        case .primary: return .primary
        }
    }

    /// Escape belongs to the card's hidden button.
    private static func shortcut(_ key: TranscriberConfirmationContent.Key) -> KeyboardShortcut? {
        switch key {
        case .returnKey: return .defaultAction
        case .commandDelete: return KeyboardShortcut(.delete, modifiers: .command)
        case .escape, .unbound: return nil
        }
    }
}

// MARK: - 5. DIALOG FROM A VIEW
/// One button of a dialog a view asks for.
struct TranscriberDialogAction {
    enum Role { case primary, secondary, cancel, destructive }

    let title: String
    var role: Role = .primary
    var requiresText = false
    var run: () -> Void = {}

    static func cancel(_ title: String, run: @escaping () -> Void = {}) -> Self {
        Self(title: title, role: .cancel, run: run)
    }
}

extension View {
    /// Asks before a delete. `message` says what goes and what stays. Return and Escape both
    /// cancel, Command-Delete deletes. The binding turns false after either answer.
    func transcriberDeleteDialog(
        isPresented: Binding<Bool>,
        title: String,
        message: String = "",
        cancel: String = "Cancel",
        confirm: String,
        canConfirm: Bool = true,
        action: @escaping () -> Void
    ) -> some View {
        modifier(TranscriberDialogModifier(isPresented: isPresented, actions: [.cancel(cancel), .init(title: confirm, role: .destructive, run: action)]) {
            TranscriberRecordingConfirmation.make(header: .init(title: title, message: message),
                                                  actions: .delete(cancel: cancel, confirm: confirm, canConfirm: canConfirm))
        })
    }

    /// A message or question with its buttons, and a field where `field` is given. Return takes
    /// the first primary action, else Cancel. Escape takes Cancel, or the only button.
    func transcriberDialog(
        isPresented: Binding<Bool>,
        title: String,
        message: String = "",
        glyph: TranscriberConfirmationContent.Glyph = .delete,
        placeholder: String? = nil,
        text: Binding<String>? = nil,
        actions: [TranscriberDialogAction]
    ) -> some View {
        modifier(TranscriberDialogModifier(isPresented: isPresented, actions: actions) {
            let alert = TranscriberDialogModifier.alert(title: title, message: message, actions: actions)
            alert.glyph = glyph
            if let placeholder, let text {
                alert.field = .init(placeholder: placeholder, text: text.wrappedValue)
                alert.onFieldChange = { text.wrappedValue = $0 }
            }
            return alert
        })
    }
}

/// Holds the window of the asking view and the sheet that stands on it.
@MainActor
final class TranscriberDialogHost {
    weak var view: NSView?
    private(set) var alert: NSAlert?
    /// The actions of the newest draw, so an answer acts on the state the view holds then.
    var actions: [TranscriberDialogAction] = []
    private var withdrawn = false

    func present(_ make: () -> NSAlert, closed: @escaping () -> Void) {
        guard alert == nil, let window = view?.window else { return }
        // A popover closes as soon as it loses the keyboard, so its sheet stands on the window under it.
        let target = window.className.contains("Popover") ? window.parent ?? window : window
        let alert = make()
        self.alert = alert
        withdrawn = false
        alert.beginSheetModal(for: target) { [weak self] response in
            guard let self else { return }
            self.alert = nil
            let index = response.rawValue - NSApplication.ModalResponse.alertFirstButtonReturn.rawValue
            if !self.withdrawn, self.actions.indices.contains(index) { self.actions[index].run() }
            closed()
        }
    }

    /// Takes the dialog away without an answer.
    func dismiss() {
        guard let sheet = alert?.window, let parent = sheet.sheetParent else { return }
        withdrawn = true
        parent.endSheet(sheet, returnCode: .abort)
    }
}

struct TranscriberDialogModifier: ViewModifier {
    @Binding var isPresented: Bool
    let actions: [TranscriberDialogAction]
    let make: @MainActor () -> NSAlert
    @State private var host = TranscriberDialogHost()

    /// An alert with the buttons of `actions` in their order and the keys their roles take.
    static func alert(title: String, message: String, actions: [TranscriberDialogAction]) -> TranscriberConfirmationAlert {
        let alert = TranscriberConfirmationAlert()
        alert.messageText = title
        alert.informativeText = message
        let cancel = actions.firstIndex { $0.role == .cancel }
        let takesReturn = actions.firstIndex { $0.role == .primary } ?? cancel ?? 0
        for (index, action) in actions.enumerated() {
            let button = alert.addButton(withTitle: action.title)
            button.keyEquivalent = index == takesReturn ? "\r" : index == cancel ? "\u{1b}" : ""
            button.hasDestructiveAction = action.role == .destructive
            if action.requiresText { alert.requiresText.insert(index) }
        }
        alert.cancelIndex = cancel
        return alert
    }

    func body(content: Content) -> some View {
        host.actions = actions
        return content
            .background(TranscriberDialogAnchor(host: host).accessibilityHidden(true))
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
        host.present(make) { isPresented = false }
    }
}

private struct TranscriberDialogAnchor: NSViewRepresentable {
    let host: TranscriberDialogHost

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
/// The dialog's lengths in plain points, scaled where they are used.
enum TranscriberDialogMetrics {
    static let narrowWidth: CGFloat = 420
    static let width: CGFloat = 520
    static let readingWidth: CGFloat = 600
    static let documentHeight: CGFloat = 280
    static let glyphTile: CGFloat = 36
}
