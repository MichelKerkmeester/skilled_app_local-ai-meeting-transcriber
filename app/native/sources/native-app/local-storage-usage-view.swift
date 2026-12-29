// ───────────────────────────────────────────────────────────────
// MODULE: Local Storage Usage View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import TranscriberCore

struct LocalStorageUsageView: View {
    @State private var usage: LocalStorageUsage?
    @State private var refreshID = UUID()
    @State private var isScanning = false
    @State private var showModels = false
    @State private var showDetails = false

    /// Category tags of the usage bar: the four rationed hues first, then three grays, so the
    /// bar stays mostly achromatic and no category borrows the look of a control.
    private let categories: [(LocalStorageUsage.Category, String, String, Color)] = [
        (.models, SettingsCopy.LocalStorage.modelsCategory, "cpu", TranscriberTheme.info),
        (.meetingAudio, SettingsCopy.LocalStorage.audioCategory, "waveform", TranscriberTheme.success),
        (.meetingVideo, SettingsCopy.LocalStorage.videoCategory, "video", TranscriberTheme.transcribing),
        (.database, SettingsCopy.LocalStorage.databaseCategory, "externaldrive", TranscriberTheme.storageDatabase),
        (.waveformCache, SettingsCopy.LocalStorage.waveformCacheCategory, "waveform.path", TranscriberTheme.storageWaveformCache),
        (.other, SettingsCopy.LocalStorage.otherCategory, "folder", TranscriberTheme.storageOther)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            // One form row: the whole row folds the breakdown and ends in its caret. Refresh
            // stands over it, before the caret, because it does something else.
            TranscriberDisclosureRow(isExpanded: showDetails, metric: { rem($0) }, caret: .atEnd,
                                     rowHeight: SettingsFormMetrics.rowHeight, toggle: toggleDetails) {
                HStack(spacing: TranscriberTheme.spacing8) {
                    Text(SettingsCopy.LocalStorage.appDataTitle)
                        .font(TranscriberTheme.body())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                    Spacer()
                    if isScanning { ProgressView().transcriberSpinner() }
                    Text(totalText)
                        .font(TranscriberTheme.body())
                        .monospacedDigit()
                        .foregroundStyle(TranscriberTheme.textSecondary)
                    // The room of the refresh button.
                    Color.clear.frame(width: TranscriberTheme.controlHeight, height: TranscriberTheme.hairline)
                }
            }
            .disabled(usage == nil)
            .accessibilityLabel(SettingsCopy.LocalStorage.appDataTitle)
            .accessibilityValue("\(totalText), \(showDetails ? "Expanded" : "Collapsed")")
            .overlay(alignment: .trailing) {
                Button { refreshID = UUID() } label: {
                    TranscriberIcon(.arrowClockwise, size: TranscriberTheme.glyphMedium).frame(width: TranscriberTheme.controlHeight, height: TranscriberTheme.controlHeight)
                }
                .buttonStyle(.transcriber(.quiet)).disabled(isScanning).transcriberHelp(SettingsCopy.LocalStorage.refreshUsage)
                .accessibilityLabel(SettingsCopy.LocalStorage.refreshUsage)
                // Clear of the row's caret and the gap before it.
                .padding(.trailing, rem(TranscriberStep.glyph14 + TranscriberStep.space8))
            }
            .frame(minHeight: rem(SettingsFormMetrics.rowHeight))
            if let usage, showDetails {
                GeometryReader { geometry in
                    HStack(spacing: 0) {
                        ForEach(categories, id: \.0) { category, _, _, color in
                            Rectangle().fill(color).frame(width: geometry.size.width * Double(usage.bytes[category, default: 0]) / Double(max(1, usage.totalBytes)))
                        }
                    }
                }
                .frame(height: LocalStorageUsageMetrics.barHeight).background(TranscriberTheme.chartTrack).clipShape(Capsule())
                .accessibilityHidden(true)

                ForEach(categories, id: \.0) { category, title, icon, color in
                    VStack(spacing: TranscriberTheme.spacing12) {
                        if category == .models && !usage.models.isEmpty {
                            TranscriberDisclosureRow(isExpanded: showModels, metric: { rem($0) }, caret: .inLabel,
                                                     toggle: { showModels.toggle() }) {
                                categoryLine(usage, category: category, title: title, icon: icon, color: color,
                                             folds: true)
                            }
                            .accessibilityValue(showModels ? SettingsCopy.Common.expanded : SettingsCopy.Common.collapsed)
                        } else {
                            categoryLine(usage, category: category, title: title, icon: icon, color: color,
                                         folds: false)
                        }
                        if category == .models && showModels {
                            ForEach(usage.models) { model in
                                HStack {
                                    Text(model.name).transcriberCut(model.name).transcriberHelp(model.name)
                                    Spacer()
                                    Text(formatted(model.bytes)).monospacedDigit()
                                }.font(TranscriberTheme.font(.caption)).foregroundStyle(TranscriberTheme.textSecondary).padding(.leading, LocalStorageUsageMetrics.modelRowLeadingInset)
                            }
                        }
                    }
                }
                SettingsDivider()
                HStack {
                    Text(SettingsCopy.LocalStorage.includesSharedCaches)
                        .transcriberHelp("Allocated file sizes in \(AppIdentity.displayName)'s app data and known model folders. Model caches may also be used by other \(AppIdentity.displayName) builds or apps. The database includes dictation history. APFS sharing and compression can affect physical disk usage. App binaries, temporary recordings and system-managed caches are excluded.")
                    Spacer()
                    if let free = usage.freeBytes { Text("\(formatted(free)) available") }
                }.font(TranscriberTheme.font(.caption)).foregroundStyle(TranscriberTheme.textSecondary)
                if usage.unavailableLocations > 0 {
                    Text(SettingsCopy.LocalStorage.measureWarning).font(TranscriberTheme.font(.caption)).foregroundStyle(TranscriberTheme.textSecondary)
                }
            }
        }
        // Opened, the last line would stand on the card's edge.
        .padding(.bottom, showDetails && usage != nil ? rem(SettingsFormMetrics.cardBlockCompactInset) : 0)
        .task(id: refreshID) {
            isScanning = true
            let support = AppIdentity.supportDirectoryURL
            let home = FileManager.default.homeDirectoryForCurrentUser
            let roots = [support.appendingPathComponent("Models"), home.appendingPathComponent(".cache/transcriber/models"),
                         ManagedASRModelPlans.fluidAudioModelsRoot(),
                         home.appendingPathComponent("Documents/huggingface/models/argmaxinc/whisperkit-coreml")]
            let scan = Task.detached(priority: .utility) { LocalStorageUsage.scan(support: support, modelRoots: roots) }
            let snapshot = await withTaskCancellationHandler { await scan.value } onCancel: { scan.cancel() }
            guard !Task.isCancelled else { return }
            usage = snapshot
            isScanning = false
        }
    }

    private func categoryLine(_ usage: LocalStorageUsage, category: LocalStorageUsage.Category, title: String,
                              icon: String, color: Color, folds: Bool) -> some View {
        HStack(spacing: TranscriberTheme.spacing12) {
            TranscriberStoredIcon(symbol: icon, size: TranscriberTheme.glyphMedium).foregroundStyle(color)
                .frame(width: LocalStorageUsageMetrics.iconColumn)
            HStack(spacing: TranscriberTheme.spacing6) {
                Text(title)
                if folds { TranscriberDisclosureCaret.mark(isExpanded: showModels) }
            }
            Spacer()
            Text(formatted(usage.bytes[category, default: 0])).monospacedDigit()
                .foregroundStyle(TranscriberTheme.textSecondary)
        }
    }

    private var totalText: String { usage.map { formatted($0.totalBytes) } ?? SettingsCopy.LocalStorage.calculating }

    private func toggleDetails() {
        if usage != nil { showDetails.toggle() }
    }

    private func formatted(_ bytes: Int64) -> String { Self.sizeText(bytes) }

    /// Nothing reads as a figure like every other size, not as the word "Zero".
    static func sizeText(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        formatter.allowsNonnumericFormatting = false
        return formatter.string(fromByteCount: bytes)
    }
}

// MARK: - LOCAL STORAGE USAGE METRICS
/// The nested model row leading inset beside the shared theme spacing roles. The theme applies
/// the window zoom when it reads a length.
private enum LocalStorageUsageMetrics {
    static var modelRowLeadingInset: CGFloat { rem(30) }
    static var barHeight: CGFloat { rem(8) }
    static var iconColumn: CGFloat { rem(TranscriberStep.glyph20) }
}
