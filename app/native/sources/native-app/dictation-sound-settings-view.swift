// ───────────────────────────────────────────────────────────────
// MODULE: Dictation Sound Settings View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import TranscriberCore

/// The Sync and storage row for kept dictation sound: how long it is kept, what a minute of it
/// takes, how much is held now, and a button that deletes it all.
struct DictationSoundSettingsRow: View {
    let controller: TranscriberController
    @State private var bytes: Int64 = 0
    @State private var confirmsDelete = false

    var body: some View {
        SettingsRow(label: DictationsCopy.Sound.keepLabel,
                    description: DictationsCopy.Sound.keepDescription(DictationAudioStore.sizePerMinuteText),
                    controlWidth: nil) {
            VStack(alignment: .trailing, spacing: TranscriberTheme.spacing8) {
                TranscriberSettingControl(controller: controller, id: "keep_dictation_sound",
                                          showsUnavailableReason: false)
                HStack(spacing: TranscriberTheme.spacing12) {
                    Text(DictationsCopy.Sound.kept(LocalStorageUsageView.sizeText(bytes)))
                        .font(TranscriberTheme.caption())
                        .monospacedDigit()
                        .foregroundStyle(TranscriberTheme.textSecondary)
                    Button { confirmsDelete = true } label: { TranscriberButtonLabel(DictationsCopy.Sound.deleteKept) }
                        .buttonStyle(.transcriber(.secondary, size: .regular))
                        .disabled(bytes == 0)
                        .transcriberHelp(DictationsCopy.Sound.deleteKeptHelp)
                }
            }
        }
        .alert(DictationsCopy.Sound.deleteTitle, isPresented: $confirmsDelete) {
            Button(DictationsCopy.delete, role: .destructive) { deleteKeptSound() }
            Button(DictationsCopy.cancel, role: .cancel) {}
        } message: {
            Text(DictationsCopy.Sound.deleteMessage)
        }
        .task { await refreshSize() }
        .onChange(of: controller.appState.config.dictationSoundRetention) { _, _ in
            Task { await refreshSize() }
        }
    }

    private func refreshSize() async {
        let store = controller.dictationAudioStore
        bytes = await Task.detached(priority: .utility) { store.totalBytes() }.value
    }

    private func deleteKeptSound() {
        let store = controller.dictationAudioStore
        Task {
            await Task.detached(priority: .utility) { try? store.deleteAll() }.value
            await refreshSize()
        }
    }
}
