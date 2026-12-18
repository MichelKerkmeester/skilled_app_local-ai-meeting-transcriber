// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Preparation Banner
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

struct MeetingPreparationBanner: View {
    let status: String?
    let onCancel: () -> Void

    var body: some View {
        HStack(spacing: TranscriberTheme.spacing12) {
            ProgressView()
                .controlSize(TranscriberTheme.controlSize(.small))
                .frame(width: rem(18), height: rem(18))
                .accessibilityLabel("Preparing transcription")

            VStack(alignment: .leading, spacing: rem(2)) {
                Text("Preparing transcription")
                    .font(TranscriberTheme.font(size: 13, weight: .semibold))
                    .foregroundStyle(TranscriberTheme.textPrimary)
                Text(status ?? "Meeting transcription will start shortly.")
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .lineLimit(2)
            }

            Spacer(minLength: TranscriberTheme.spacing12)

            Button(action: onCancel) {
                Label { Text("Cancel") } icon: { TranscriberIcon(.xCircle, size: TranscriberTheme.glyphMedium) }
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .padding(.horizontal, rem(8))
                    .frame(minHeight: rem(28))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.transcriber(.quiet))
            .help("Cancel meeting preparation")
        }
        .padding(TranscriberTheme.spacing12)
        .background(TranscriberTheme.backgroundRaised)
        .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerLarge))
        .overlay(
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerLarge)
                .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: 1)
        )
    }
}
