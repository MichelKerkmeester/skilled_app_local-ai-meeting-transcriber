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
                    Text("Delete audio after \(retention.label.lowercased())?")
                        .font(TranscriberTheme.title2())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                    Text(countsText)
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if !preview.couldNotReadLibrary && !preview.isEmpty {
                    TranscriberCard {
                        VStack(alignment: .leading, spacing: 0) {
                            previewRow("Meetings", value: "\(preview.removalMeetingCount)")
                            SettingsDivider()
                            previewRow("Recordings", value: "\(preview.removalFileCount)")
                            SettingsDivider()
                            previewRow("Space freed", value: LocalStorageUsageView.sizeText(preview.removalBytes))
                            if let oldest = preview.oldestEndedAt {
                                SettingsDivider()
                                previewRow("Oldest meeting", value: TranscriberDateFormatting.listDate(oldest))
                            }
                        }
                    }
                    Text("Those meetings can no longer be played, transcribed again, split, repaired from audio, or used for a voice sample. Their notes and transcripts stay. This cannot be undone.")
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if !preview.couldNotReadLibrary && (preview.unmarkedMeetingCount > 0 || includeUnmarked) {
                    Toggle(isOn: $includeUnmarked) {
                        Text("Also delete audio of older meetings, whose transcripts the app cannot check for gaps (\(preview.unmarkedMeetingCount) meetings, \(LocalStorageUsageView.sizeText(preview.unmarkedBytes))).")
                            .font(TranscriberTheme.callout())
                            .foregroundStyle(TranscriberTheme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .toggleStyle(ZoomedCheckboxStyle(showsLabel: true))
                    .accessibilityLabel("Also delete audio of older meetings, whose transcripts the app cannot check for gaps")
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
            return "The meeting library could not be read, so no recordings are counted and nothing is turned on. Close this and try again."
        }
        if preview.isEmpty {
            return "No recordings are old enough to delete. Turning this on deletes recordings as they reach \(retention.label.lowercased())."
        }
        return "The recordings counted below are deleted at once. Later each recording is deleted when it reaches \(retention.label.lowercased())."
    }

    private var footer: some View {
        TranscriberSheetFooter(height: MeetingAudioCleanupDialogMetrics.footerHeight) {
            Spacer(minLength: TranscriberTheme.spacing8)
            // An unreadable library offers no confirmation, because nothing was counted.
            if preview.couldNotReadLibrary {
                Button(action: onCancel) { TranscriberSheetActionLabel("Cancel") }
                    .keyboardShortcut(.cancelAction)
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.transcriber(.secondary))
            } else {
                Button(action: onCancel) { TranscriberSheetActionLabel("Cancel") }
                    .keyboardShortcut(.cancelAction)
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.transcriber(.secondary))
                Button(action: onConfirm) {
                    TranscriberSheetActionLabel(preview.isEmpty ? "Turn on" : "Turn on and delete")
                }
                .buttonStyle(.transcriber(preview.isEmpty ? .primary : .destructive))
            }
        }
    }

    private func previewRow(_ label: String, value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing12) {
            Text(label)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textSecondary)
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
    static var sheetWidth: CGFloat { rem(430) }
    /// The footer height of the other confirmation sheets, in unzoomed points.
    static let footerHeight: CGFloat = 60
}
