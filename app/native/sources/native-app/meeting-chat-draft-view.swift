// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Chat Draft View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import TranscriberCore

struct MeetingChatDraftView: View {
    let turn: MeetingChatTurn
    let onSave: (String) -> Void
    @State private var text: String
    @Environment(\.dismiss) private var dismiss
    init(turn: MeetingChatTurn, onSave: @escaping (String) -> Void) {
        self.turn = turn; self.onSave = onSave
        _text = State(initialValue: turn.editableDraft ?? turn.originalAnswer ?? "")
    }
    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            Label { Text(ChatCopy.Draft.editDraft) } icon: { TranscriberIcon(.notePencil, size: TranscriberTheme.glyphMedium) }.font(TranscriberTheme.title2())
            Text(ChatCopy.Draft.originalPreserved).font(TranscriberTheme.font(.caption)).foregroundStyle(TranscriberTheme.textSecondary)
            TextEditor(text: $text).font(TranscriberTheme.reading()).scrollContentBackground(.hidden)
                .padding(TranscriberTheme.spacing12).frame(minHeight: TranscriberTheme.draftEditorMinimumHeight).background(TranscriberTheme.backgroundDeep, in: RoundedRectangle(cornerRadius: MeetingChatDraftMetrics.editorCorner))
                .accessibilityLabel(ChatCopy.Draft.editableAnswerDraft)
            HStack {
                Spacer()
                Button { dismiss() } label: { TranscriberButtonLabel(ChatCopy.Common.cancel) }
                    .buttonStyle(.transcriber(.quiet, size: .regular)).keyboardShortcut(.cancelAction)
                Button { onSave(text); dismiss() } label: {
                    Text(ChatCopy.Draft.saveDraft).font(TranscriberTheme.captionSemibold()).padding(.horizontal, TranscriberTheme.spacing12).frame(minHeight: TranscriberTheme.controlHeight)
                }.buttonStyle(.transcriber(.primary)).keyboardShortcut("s", modifiers: .command)
            }
        }.padding(TranscriberTheme.spacing24).frame(width: TranscriberTheme.draftSheetWidth)
    }
}

// MARK: - MEETING CHAT DRAFT METRICS
/// Local corner radius for the editable answer draft. The theme applies the window zoom when it
/// reads a length.
private enum MeetingChatDraftMetrics {
    static var editorCorner: CGFloat { rem(10) }
}
