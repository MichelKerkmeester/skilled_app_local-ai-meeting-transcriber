// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Audio Cleanup Dialog
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

// MARK: - Confirmation
/// Asks before a clean up time is turned on or shortened. The counts come from the same plan
/// the run applies, and confirming is the only path that stores the confirmed time. Cancel
/// stores nothing, and Return cancels too, so the deletion takes a deliberate press.
struct MeetingAudioCleanupConfirmationView: View {
    let retention: MeetingAudioCleanupRetention
    let preview: MeetingAudioCleanupPreview
    @Binding var includeUnmarked: Bool
    let onCancel: () -> Void
    let onConfirm: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                    Text(MeetingCopy.AudioCleanup.deleteTitle(retentionLabel: retention.label.lowercased()))
                        .font(TranscriberTheme.title2())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                    Text(countsText)
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textRow)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if !preview.couldNotReadLibrary && !preview.isEmpty {
                    TranscriberCard {
                        VStack(alignment: .leading, spacing: 0) {
                            previewRow(MeetingCopy.AudioCleanup.meetings, value: "\(preview.removalMeetingCount)")
                            SettingsDivider()
                            previewRow(MeetingCopy.AudioCleanup.recordings, value: "\(preview.removalFileCount)")
                            SettingsDivider()
                            previewRow(MeetingCopy.AudioCleanup.spaceFreed, value: LocalStorageUsageView.sizeText(preview.removalBytes))
                            if let oldest = preview.oldestEndedAt {
                                SettingsDivider()
                                previewRow(MeetingCopy.AudioCleanup.oldestMeeting, value: TranscriberDateFormatting.listDate(oldest))
                            }
                        }
                    }
                    Text(MeetingCopy.AudioCleanup.permanence)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textRow)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if !preview.couldNotReadLibrary && (preview.unmarkedMeetingCount > 0 || includeUnmarked) {
                    Toggle(isOn: $includeUnmarked) {
                        Text(MeetingCopy.AudioCleanup.alsoDeleteLabel(count: preview.unmarkedMeetingCount, sizeText: LocalStorageUsageView.sizeText(preview.unmarkedBytes)))
                            .font(TranscriberTheme.callout())
                            .foregroundStyle(TranscriberTheme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .toggleStyle(ZoomedCheckboxStyle(showsLabel: true))
                    .accessibilityLabel(MeetingCopy.AudioCleanup.alsoDeleteAccessibilityLabel)
                }
            }
            .padding(TranscriberTheme.spacing24)
            .frame(maxWidth: .infinity, alignment: .leading)

            footer
        }
        .frame(width: MeetingAudioCleanupDialogMetrics.sheetWidth)
        .background(TranscriberTheme.backgroundBase)
    }

    private var countsText: String {
        if preview.couldNotReadLibrary {
            return MeetingCopy.AudioCleanup.countsUnreadable
        }
        if preview.isEmpty {
            return MeetingCopy.AudioCleanup.countsEmpty(retentionLabel: retention.label.lowercased())
        }
        return MeetingCopy.AudioCleanup.countsCounted(retentionLabel: retention.label.lowercased())
    }

    private var footer: some View {
        TranscriberSheetFooter(height: MeetingAudioCleanupDialogMetrics.footerHeight) {
            Spacer(minLength: TranscriberTheme.spacing8)
            // An unreadable library offers no confirmation, because nothing was counted.
            if preview.couldNotReadLibrary {
                Button(action: onCancel) { TranscriberSheetActionLabel(MeetingCopy.Shared.cancel) }
                    .keyboardShortcut(.cancelAction)
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.transcriber(.secondary))
            } else {
                Button(action: onCancel) { TranscriberSheetActionLabel(MeetingCopy.Shared.cancel) }
                    .keyboardShortcut(.cancelAction)
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.transcriber(.secondary))
                Button(action: onConfirm) {
                    TranscriberSheetActionLabel(preview.isEmpty ? MeetingCopy.AudioCleanup.turnOn : MeetingCopy.AudioCleanup.turnOnAndDelete)
                }
                .buttonStyle(.transcriber(preview.isEmpty ? .primary : .destructive))
            }
        }
    }

    private func previewRow(_ label: String, value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing12) {
            Text(label)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textPrimary)
            Spacer(minLength: 0)
            Text(value)
                .font(TranscriberTheme.body())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, TranscriberTheme.spacing8)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Metrics
private enum MeetingAudioCleanupDialogMetrics {
    /// The sheet width of the other confirmation dialogs, so both buttons stay in view at the
    /// smallest window width the settings page allows.
    static var sheetWidth: CGFloat { TranscriberSharedSize.smallSheetWidth }
    /// The footer height of the other confirmation sheets, in unzoomed points.
    static let footerHeight: CGFloat = 60
}
