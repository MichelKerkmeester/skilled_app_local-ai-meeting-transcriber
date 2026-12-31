// ───────────────────────────────────────────────────────────────
// MODULE: Settings State Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pictures of the states of the Settings pages, for the screenshot reference. Every
// name, title and address in them is invented.
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
enum SettingsStateShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    // MARK: - 1. FIXTURE STATE
    /// The settings as they stood before one of these pictures changed them.
    private static var savedConfig: AppConfig?
    /// The meetings the drawn picture adds to the seeded library, deleted again by reset.
    private static var drawnSeededMeetingIDs: [Int64] = []

    /// Takes back what these pictures set, so no later picture shows it.
    static func reset(_ fixture: Fixture) {
        for id in drawnSeededMeetingIDs { try? fixture.store.deleteMeeting(id: id) }
        drawnSeededMeetingIDs = []
        guard let saved = savedConfig else { return }
        savedConfig = nil
        fixture.controller.updateConfig { $0 = saved }
        let state = fixture.appState
        state.dictationProvider = .local
        state.selectedMeetingSummaryBackend = .resolved(saved.meetingSummaryBackend)
        state.credentialStorageError = nil
        state.launchAtLoginRegistrationState = .disabled
        state.iCloudBridgeState = .notConfigured
        state.iCloudSyncStatus = nil
        // What a picture set beside the config, so a later zoom of another picture starts clean.
        state.isMeetingRecording = false
        state.meetingModels.consentSettingID = nil
        state.meetingModels.connection = .idle
        state.settingsSearchAnchor = nil
    }

    private static func change(_ fixture: Fixture, _ edit: @escaping (inout AppConfig) -> Void) {
        if savedConfig == nil { savedConfig = fixture.controller.config }
        fixture.controller.updateConfig { edit(&$0) }
    }

    // MARK: - 2. SCREENS
    private static let window = NSSize(width: 1225, height: 800)

    /// One Settings page in the real window with its sidebar, as the operator sees it.
    private static func page(_ name: String, _ state: String, pane: SettingsPane, size: NSSize = window,
                             prepare: @escaping (Fixture) -> Void) -> Shot {
        .init(name: name, state: state, size: size, prepare: { fixture in
            fixture.appState.selectedSettingsPane = pane
            prepare(fixture)
            fixture.show(.settings)
        }, view: { $0.dashboard })
    }

    /// The Shortcuts page in the real window with its sidebar, as the operator sees it.
    private static func shortcutsPage(_ name: String, _ state: String, size: NSSize = window,
                                      prepare: @escaping (Fixture) -> Void) -> Shot {
        .init(name: name, state: state, size: size, prepare: { fixture in
            prepare(fixture)
            fixture.show(.shortcuts)
        }, view: { $0.dashboard })
    }

    /// Scrolls the page to a group of the Meetings page once it has laid out.
    private static func scrolled(to section: String) -> (Fixture, NSWindow) -> Void {
        { fixture, _ in fixture.appState.settingsSearchAnchor = SettingsCopy.Meetings.jumpAnchor(forSection: section) }
    }

    /// At 150 percent the Languages row sits below the fold, so the shot sets the page's search
    /// anchor to the row itself. The scroll follows only where a view carries that anchor id.
    private static func scrolledToLanguages() -> (Fixture, NSWindow) -> Void {
        { fixture, _ in
            guard TranscriberTheme.zoom.factor > 1 else { return }
            fixture.appState.settingsSearchAnchor = SettingsSearchIndex.anchor(SettingsCopy.Mistral.languagesTitle)
        }
    }

    static func screens() -> [Shot] {
        [
            page("26-settings-general-recording", "General while a meeting records: Clear cannot be used", pane: .general) { fixture in
                // Marks the fixture as changed, so reset takes the recording back.
                change(fixture) { _ in }
            }.opening { fixture, _ in
                // Set after the page appears: showing the page reads the flag back from the controller.
                fixture.appState.isMeetingRecording = true
            },
            page("26-settings-general-sync-error", "General with a sync that stopped and its way back", pane: .general) { fixture in
                // The row shows its state only while sync is on, or it offers Set up sync.
                change(fixture) { $0.iCloudSyncEnabled = true }
            }.opening { fixture, _ in
                fixture.appState.iCloudBridgeState = .error
                fixture.appState.iCloudSyncStatus = "The last sync did not finish."
            },
            page("26-settings-general-login-approval", "General while macOS waits for a yes to opening at login", pane: .general) { fixture in
                change(fixture) { _ in }
                fixture.appState.launchAtLoginRegistrationState = .requiresApproval
            }.opening { fixture, _ in fixture.appState.launchAtLoginRegistrationState = .requiresApproval },
            page("26-settings-credentials-error", "General when the keychain could not be read: the notice above the form", pane: .general) { fixture in
                change(fixture) { _ in }
            }.opening { fixture, _ in
                // The app's own words for this failure, so the picture proves the notice's copy.
                fixture.appState.credentialStorageError = "Your saved keys were not read when the app opened. Quit the app, unlock your login keychain and open it again."
            },
            page("26-settings-search-audio", "Settings searched for audio: hits in several pages", pane: .general) { $0.listSearch = "audio" },
            page("26-settings-search-history", "Settings searched for history: each found row carries its Clear button", pane: .general) { $0.listSearch = "history" },
            page("26-settings-search-restart", "Settings searched for restart", pane: .general) { $0.listSearch = "restart" },
            page("26-settings-search-provider", "Settings searched for provider with the Mistral question under the found row", pane: .dictation) { fixture in
                change(fixture) { $0.mistralAPIKey = "synthetic-key-for-pictures" }
                fixture.listSearch = "provider"
                fixture.appState.meetingModels.consentSettingID = "dictation_provider"
            },
            page("27-settings-dictation-languages", "Dictations with Mistral and two languages chosen", pane: .dictation) { fixture in
                mistral(fixture, languages: ["nl", "en"])
            }.opening(scrolledToLanguages()),
            page("27-settings-dictation-languages-5", "Dictations with Mistral and five languages chosen", pane: .dictation) { fixture in
                mistral(fixture, languages: ["nl", "en", "de", "fr", "es"])
            }.opening(scrolledToLanguages()),
            page("27-settings-dictation-cleanup-on", "Dictations with cleanup on and its rows below", pane: .dictation) { fixture in
                change(fixture) { $0.enablePostProcessor = true }
            }.opening(scrolled(to: "When you stop")),
            page("27-settings-app-formatting", "App formatting with two apps that have their own style", pane: .dictation) { fixture in
                formatting(fixture, templates: [])
            }.opening(scrolled(to: "App formatting")),
            page("27-settings-app-formatting-template", "App formatting with a saved template in use and its My templates row", pane: .dictation) { fixture in
                formatting(fixture, templates: [savedTemplate])
            }.opening(scrolled(to: "App formatting")),
            page("28-settings-meetings-openai", "Meetings with OpenAI as the summary provider and no key yet", pane: .meetings) { summaries($0, .openAI) }
                .opening(scrolled(to: "Summaries")),
            page("28-settings-meetings-custom", "Meetings with a custom service and two request headers", pane: .meetings) { fixture in
                summaries(fixture, .customLLM)
                change(fixture) {
                    $0.customLLMURL = "https://models.example.test/v1"
                    $0.customLLMModel = "harbour-lantern-large"
                    $0.customLLMHeaders = [CustomLLMRequestHeader(id: "one", name: "X-Workspace", value: "harbour"),
                                           CustomLLMRequestHeader(id: "two", name: "X-Purpose", value: "meeting-notes")]
                }
            }.opening(scrolled(to: "Summaries")),
            page("28-settings-meetings-520", "Meetings settings in the smallest window", pane: .meetings, size: NSSize(width: 520, height: 600)) { fixture in
                fixture.sidebarPresentation.update(isCompact: true)
            },
            page("30-settings-local-planner", "Experimental with a model on this Mac as the planner", pane: .experimental) { fixture in
                change(fixture) { $0.computerUsePlannerModel = "local:gemma4-litert:" + Gemma4LiteRTModel.e2b.repoID }
            },
            page("23-settings-meetings-drawn", "Meetings as drawn: recording, before and after a meeting", pane: .meetings) { fixture in
                change(fixture) { config in
                    config.meetingAutoStopEnabled = true
                    config.meetingRecordingSavePolicy = .always
                    // The drawn menu reads 90 days. A real install starts at Off until a person confirms a time.
                    config.meetingAudioCleanupRetention = .days90
                    config.meetingAudioCleanupConfirmedRetention = .days90
                    config.writeMeetingSummaryAutomatically = true
                    config.showMeetingNowOverlay = true
                    config.meetingNowLeadTime = .oneMinute
                    config.customMeetingTemplates = [CustomMeetingTemplate(
                        id: "general-meeting-fixture", name: "General meeting", prompt: "## Summary")]
                    config.defaultMeetingTemplateID = "general-meeting-fixture"
                    // The drawn sidebar counts seven dictionary words.
                    config.customWords.append(CustomWord(
                        id: SampleLibrary.fixedID(7), word: "Halvik", replacement: nil,
                        addedAt: SampleLibrary.base.addingTimeInterval(60)))
                }
                seedDrawnCounts(fixture)
            },
            page("31-settings-meetings-defaults", "Meetings with the clean up off and automatic summaries on, as a new install starts", pane: .meetings) { fixture in
                change(fixture) { config in
                    config.meetingAudioCleanupRetention = .off
                    config.meetingAudioCleanupConfirmedRetention = nil
                    config.writeMeetingSummaryAutomatically = true
                }
            },
            page("23-settings-meetings-parents-off", "Meetings with every parent switch off and its rows disabled under it", pane: .meetings) { fixture in
                change(fixture) { config in
                    config.meetingAutoStopEnabled = false
                    config.meetingRecordingSavePolicy = .never
                    config.showMeetingNowOverlay = false
                    config.autoExportMarkdownEnabled = false
                    config.meetingHookEnabled = false
                }
            },
            page("23-settings-notifications", "Notifications when a meeting starts", pane: .notifications) { fixture in
                change(fixture) { config in
                    config.showScheduledMeetingNotifications = true
                    config.showMeetingDetectionNotification = true
                }
            },
            page("23-settings-calendar", "Calendar with upcoming meetings and your calendars", pane: .calendar) { fixture in
                change(fixture) { _ in }
            },
            page("23-settings-privacy", "Privacy with permissions and your history", pane: .privacy) { fixture in
                change(fixture) { _ in }
            },
            shortcutsPage("26-shortcuts-drawn", "Shortcuts as drawn: the dictation row waiting for new keys, the filters in the head and Reset all in the bar") { fixture in
                change(fixture) { config in
                    config.enableMeetingRecordingHotkey = true
                    config.enablePushToTalk = true
                }
                fixture.shortcutsPreview = ShortcutsRenderPreview(selection: "global-dictation", recording: .dictation)
                seedDrawnCounts(fixture)
            }.opening { fixture, _ in
                // Every grant held, so each row stands with its help line only.
                fixture.appState.interactionPermissionSnapshot = InteractionPermissionSnapshot(
                    microphone: true, accessibility: true, inputMonitoring: true, screenRecording: true)
            },
            shortcutsPage("26-shortcuts-clash", "Shortcuts with the computer use key on a fixed chat key: its sentence under the row") { fixture in
                change(fixture) { config in
                    config.enableComputerUseHotkey = true
                    config.computerUseHotkey = .combination(modifiers: [.command], keyCode: 38)
                }
                fixture.shortcutsPreview = ShortcutsRenderPreview(selection: "global-computerUse")
            },
            shortcutsPage("26-shortcuts-off", "Shortcuts with the meeting and computer use keys off: Add shortcut in their rows") { fixture in
                change(fixture) { _ in }
                fixture.shortcutsPreview = ShortcutsRenderPreview(selection: "global-computerUse")
            },
            shortcutsPage("26-shortcuts-changed", "Shortcuts under the Changed filter: the one global shortcut that differs from its default") { fixture in
                change(fixture) { config in
                    config.enableComputerUseHotkey = true
                }
                fixture.shortcutsPreview = ShortcutsRenderPreview(filter: .changed, selection: "global-computerUse")
            },
            shortcutsPage("26-shortcuts-fixed", "Shortcuts with the pointer over a fixed row: it draws no plate and takes no selection") { fixture in
                fixture.shortcutsPreview = ShortcutsRenderPreview(selection: "global-dictation",
                                                                  hover: "screen-Recording-Mark this moment")
            },
            shortcutsPage("26-shortcuts-free-empty", "Shortcuts under the Free filter with every global shortcut on: the empty text and Show all") { fixture in
                change(fixture) { config in
                    config.enableMeetingRecordingHotkey = true
                    config.enableComputerUseHotkey = true
                    config.enablePushToTalk = true
                }
                fixture.shortcutsPreview = ShortcutsRenderPreview(filter: .free)
            },
        ]
    }

    private static func mistral(_ fixture: Fixture, languages: [String]) {
        change(fixture) {
            $0.mistralAPIKey = "synthetic-key-for-pictures"
            $0.mistralAudioConsent = true
            $0.mistralLanguages = languages
        }
        fixture.controller.selectDictationProvider(.mistral)
        fixture.appState.meetingModels.connection = .connected
    }

    private static func summaries(_ fixture: Fixture, _ backend: MeetingSummaryBackendOption) {
        change(fixture) { $0.meetingSummaryBackend = backend.backend }
        fixture.appState.selectedMeetingSummaryBackend = backend
    }

    /// The drawn sidebar counts 37 meetings with 14 in Client projects. The seeded library
    /// holds 9 meetings with 2 in that folder, so this picture adds 28 meetings, 12 of them
    /// in the folder. Reset deletes them again.
    private static func seedDrawnCounts(_ fixture: Fixture) {
        guard drawnSeededMeetingIDs.isEmpty else { return }
        do {
            let clientID = try fixture.store.listFolders()
                .first { $0.name == SampleLibrary.clientFolderName }?.id
            for index in 0..<28 {
                let start = SampleLibrary.base.addingTimeInterval(-Double(10 + index) * 3_600 - 1_800)
                let id = try fixture.store.insertMeeting(
                    title: "\(SampleLibrary.meetingTitles[index % SampleLibrary.meetingTitles.count]) \(index + 1)",
                    calendarEventID: nil, startTime: start, endTime: start.addingTimeInterval(1_500),
                    rawTranscript: "", formattedNotes: "", micAudioPath: nil, systemAudioPath: nil,
                    savedRecordingPath: nil, folderID: index < 12 ? clientID : nil)
                drawnSeededMeetingIDs.append(id)
            }
            fixture.controller.syncAppState()
        } catch {
            Issue.record("the drawn counts were not seeded: \(error)")
        }
    }

    private static let savedTemplate = DictationFormattingTemplate(
        id: "saved_fixture", name: "Team messages", formatting: .lowercaseChat)

    /// Two apps with a style of their own. The first uses a saved template when there is one.
    private static func formatting(_ fixture: Fixture, templates: [DictationFormattingTemplate]) {
        change(fixture) {
            $0.dictationFormattingTemplates = templates
            $0.dictationAppFormattingRules = [
                DictationAppFormattingRule(bundleID: "com.apple.mail", appName: "Mail",
                                           formatting: .lowercaseChat, templateID: templates.first?.id),
                DictationAppFormattingRule(bundleID: "com.apple.Notes", appName: "Notes",
                                           formatting: .init(finalPeriod: .remove)),
            ]
        }
    }

    static func components() -> [Shot] {
        let rule = DictationAppFormattingRule(bundleID: "com.apple.mail", appName: "Mail", formatting: .lowercaseChat)
        let dialogDate = Date(timeIntervalSince1970: 1_796_000_000)
        return [
            .init(name: "27-settings-app-formatting-editor", state: "The sheet that saves an app's style as a template",
                  fitWidth: 440, view: { fixture in
                AnyView(DictationFormattingTemplateSheet(controller: fixture.controller, rule: rule))
            }),
            .init(name: "31-settings-cleanup-dialog", state: "The clean up dialog with its counts and the box for older meetings",
                  fitWidth: 430, view: { _ in
                AnyView(MeetingAudioCleanupConfirmationView(
                    retention: .days90,
                    preview: MeetingAudioCleanupPreview(
                        removalMeetingCount: 3, removalFileCount: 4, removalBytes: 128_000_000,
                        oldestEndedAt: dialogDate, unmarkedMeetingCount: 2, unmarkedBytes: 40_000_000),
                    includeUnmarked: .constant(false),
                    onCancel: {}, onConfirm: {}))
            }),
            .init(name: "31-settings-cleanup-dialog-empty", state: "The clean up dialog with nothing old enough to delete",
                  fitWidth: 430, view: { _ in
                AnyView(MeetingAudioCleanupConfirmationView(
                    retention: .days30, preview: MeetingAudioCleanupPreview(),
                    includeUnmarked: .constant(false),
                    onCancel: {}, onConfirm: {}))
            }),
            .init(name: "31-settings-cleanup-dialog-unreadable", state: "The clean up dialog when the library cannot be read: it says so and offers no confirmation",
                  fitWidth: 430, view: { _ in
                AnyView(MeetingAudioCleanupConfirmationView(
                    retention: .days90,
                    preview: MeetingAudioCleanupPreview(couldNotReadLibrary: true),
                    includeUnmarked: .constant(false),
                    onCancel: {}, onConfirm: {}))
            }),
        ]
    }
}
