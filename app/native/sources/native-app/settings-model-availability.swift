// ───────────────────────────────────────────────────────────────
// MODULE: Settings Model Availability
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import TranscriberCore

/// Disk-backed facts for presentation. Mutation paths still validate the live files.
struct SettingsModelAvailability: Equatable, Sendable {
    var backendIDs: Set<String> = []
    var postProcessorIDs: Set<String> = []
    /// Installed build of each Transcriber-published cleanup model, keyed by option id.
    var postProcessorReleases: [String: CleanupModelRelease] = [:]
    var liveCaptionIDs: Set<String> = []
    var gemmaIDs: Set<String> = []
    var claudeCodeAvailable = false
    var localPlannerIDs: Set<String> = []

    func contains(_ option: BackendOption) -> Bool {
        backendIDs.contains(option.backend + ":" + option.model)
    }

    static func scan(claudeCodePath: String) -> Self {
        let releases = PostProcessorOption.all.reduce(into: [String: CleanupModelRelease]()) { result, option in
            result[option.id] = option.installedRelease
        }
        return Self(
            backendIDs: Set(BackendOption.all.filter(\.isDownloaded).map { $0.backend + ":" + $0.model }),
            postProcessorIDs: Set(PostProcessorOption.downloaded.map(\.id)),
            postProcessorReleases: releases,
            liveCaptionIDs: Set(MeetingLiveCaptionBackend.allCases.filter(\.isDownloaded).map(\.rawValue)),
            gemmaIDs: Set(Gemma4LiteRTModel.allCases.filter { Gemma4LiteRTModelStore.isAvailableLocally(model: $0) }.map(\.rawValue)),
            claudeCodeAvailable: ClaudeCodeSummarizer.executableURL(configuredPath: claudeCodePath) != nil,
            localPlannerIDs: Set(ComputerUseLocalPlanner.models.filter(\.available).map(\.id))
        )
    }
}

/// Owned by the Settings surface, so closure-backed definitions cannot retain the
/// controller through a controller-owned cache. Live readback stays in each definition.
@MainActor
final class SettingsPresentationCatalog {
    private var config: AppConfig?
    private var availability: SettingsModelAvailability?
    private var calendarKey: [[String]] = []
    private var speechLanguages: [AppleSpeechLanguageOption] = []
    private var summaryBackend: MeetingSummaryBackendOption?
    private var definitions: [TranscriberSetting] = []
    private(set) var rebuildCount = 0

    /// The definitions already built, without reading the state that decides whether they
    /// need rebuilding. A folded composer keeps these in its environment and reads none of
    /// the settings state until it shows again.
    var cachedDefinitions: [TranscriberSetting] { definitions }

    func definitions(for controller: TranscriberController) -> [TranscriberSetting] {
        let state = controller.appState
        let calendars = state.availableEventKitCalendars.map { [$0.id, $0.sourceTitle, $0.title] }
        if config != state.config || availability != state.settingsModelAvailability
            || calendarKey != calendars
            || summaryBackend != state.selectedMeetingSummaryBackend
            || speechLanguages != state.settingsAppleSpeechLanguages {
            speechLanguages = state.settingsAppleSpeechLanguages
            config = state.config
            availability = state.settingsModelAvailability
            calendarKey = calendars
            summaryBackend = state.selectedMeetingSummaryBackend
            definitions = controller.settingsDefinitions(availability: state.settingsModelAvailability)
            rebuildCount += 1
        }
        return definitions
    }
}
