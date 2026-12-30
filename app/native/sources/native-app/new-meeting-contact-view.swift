// ───────────────────────────────────────────────────────────────
// MODULE: New Meeting Contact View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import TranscriberCore
import SwiftUI

/// The draft and the saving flag a picture of the sheet opens with. Nil in the app, which starts
/// empty and fills the draft from the fields, so a picture passes both.
struct NewContactPreviewState {
    var draft = NewMeetingContactDraft()
    var isSaving = false
}

struct NewMeetingContactView: View {
    let onCreated: (MeetingParticipantDraft) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var draft: NewMeetingContactDraft
    @State private var isSaving: Bool
    @State private var errorMessage: String?
    @State private var isAccessDenied = false
    @FocusState private var focusedField: Field?

    private enum Field {
        case firstName
        case lastName
        case email
    }

    init(previewState: NewContactPreviewState? = nil, onCreated: @escaping (MeetingParticipantDraft) -> Void) {
        self.onCreated = onCreated
        _draft = State(initialValue: previewState?.draft ?? NewMeetingContactDraft())
        _isSaving = State(initialValue: previewState?.isSaving ?? false)
        _errorMessage = State(initialValue: nil)
    }

    var body: some View {
        VStack(spacing: 0) {
            form
                .padding(TranscriberTheme.spacing24)
                .frame(maxWidth: .infinity, alignment: .leading)

            footer
        }
        .frame(width: NewMeetingContactMetrics.sheetWidth)
        .background(TranscriberTheme.backgroundBase)
        .interactiveDismissDisabled(isSaving)
        .onAppear {
            focusedField = .firstName
        }
        .transcriberDialog(isPresented: errorBinding, title: MeetingPeopleCopy.NewMeetingContactCopy.saveFailedTitle,
                           message: errorMessage ?? MeetingPeopleCopy.NewMeetingContactCopy.saveFailedMessage, glyph: .failure,
                           actions: (isAccessDenied ? [
            .init(title: MeetingPeopleCopy.NewMeetingContactCopy.openSystemSettings) {
                openContactsPrivacyPane()
                errorMessage = nil
            },
        ] : [.init(title: MeetingPeopleCopy.NewMeetingContactCopy.tryAgain) { save() }]) + [.cancel(MeetingPeopleCopy.NewMeetingContactCopy.close) { errorMessage = nil }])
    }

    private var form: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                Text(MeetingPeopleCopy.NewMeetingContactCopy.title)
                    .font(TranscriberTheme.title3Semibold())
                Text(MeetingPeopleCopy.NewMeetingContactCopy.detail)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textRow)
            }

            Grid(alignment: .leading, horizontalSpacing: TranscriberTheme.spacing12, verticalSpacing: TranscriberTheme.spacing12) {
                contactField(MeetingPeopleCopy.NewMeetingContactCopy.firstName, text: $draft.givenName, field: .firstName)
                contactField(MeetingPeopleCopy.NewMeetingContactCopy.lastName, text: $draft.familyName, field: .lastName)
                contactField(MeetingPeopleCopy.NewMeetingContactCopy.emailLabel, text: $draft.emailAddress, field: .email)
            }
            .disabled(isSaving)
        }
    }

    private var footer: some View {
        TranscriberSheetFooter(height: 60) {
            if isSaving {
                ProgressView()
                    .transcriberSpinner()
                Text(MeetingPeopleCopy.NewMeetingContactCopy.saving)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textRow)
            } else if !draft.canSave {
                Text(MeetingPeopleCopy.NewMeetingContactCopy.nameHint)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: TranscriberTheme.spacing8)

            Button { dismiss() } label: { TranscriberSheetActionLabel(MeetingPeopleCopy.NewMeetingContactCopy.cancel) }
                .buttonStyle(.transcriber(.secondary))
                .keyboardShortcut(.cancelAction)
                .disabled(isSaving)

            Button { save() } label: { TranscriberSheetActionLabel(MeetingPeopleCopy.NewMeetingContactCopy.save) }
                .buttonStyle(.transcriber(.primary))
                .keyboardShortcut(.defaultAction)
                .disabled(!draft.canSave || isSaving)
        }
    }

    private func contactField(_ label: String, text: Binding<String>, field: Field) -> some View {
        GridRow {
            Text(label)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .frame(width: NewMeetingContactMetrics.labelColumn, alignment: .leading)
            TextField("", text: text)
                .textFieldStyle(.plain)
                .focused($focusedField, equals: field)
                // The label beside the field names it, so no placeholder says it twice.
                .transcriberField(nil, value: text.wrappedValue, isFocused: focusedField == field,
                                  accessibilityLabel: label)
                .frame(minWidth: NewMeetingContactMetrics.fieldMinimum)
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { errorMessage != nil },
            set: { presented in
                if !presented {
                    errorMessage = nil
                }
            }
        )
    }

    private func save() {
        guard draft.canSave, !isSaving else { return }
        isSaving = true
        Task { @MainActor in
            defer { isSaving = false }
            do {
                let participant = try await MeetingContactCreator.create(draft)
                dismiss()
                onCreated(participant)
            } catch {
                isAccessDenied = (error as? MeetingContactCreatorError) == .accessDenied
                errorMessage = error.localizedDescription
            }
        }
    }

    private func openContactsPrivacyPane() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Contacts") else {
            return
        }
        NSWorkspace.shared.open(url)
    }
}

// MARK: - SHEET METRICS
private enum NewMeetingContactMetrics {
    static var sheetWidth: CGFloat { TranscriberSharedSize.smallSheetWidth }
    /// As wide as the longest label, so the labels stand on the line of the title and the fields
    /// start on one line.
    static var labelColumn: CGFloat {
        ceil(TranscriberTableMeasurement.textWidth(MeetingPeopleCopy.NewMeetingContactCopy.emailLabel,
                                                   size: TranscriberStep.text13, weight: .regular))
    }
    static var fieldMinimum: CGFloat { rem(252) }
}
