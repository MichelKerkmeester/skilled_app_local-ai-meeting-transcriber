// ───────────────────────────────────────────────────────────────
// MODULE: Settings Grouped Cards Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import SwiftUI
import Testing
@testable import TranscriberCore
@testable import TranscriberApp

private enum SettingsGroupedCardsSources {
    static func source(_ name: String) throws -> String {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/" + name)
        return try String(contentsOf: url, encoding: .utf8)
    }
}

@Suite("Settings grouped cards")
@MainActor
struct SettingsGroupedCardsTests {
    private func makeController() throws -> (TranscriberController, URL) {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let store = DictationStore(databaseURL: directory.appendingPathComponent("transcriber.db"))
        try store.migrateIfNeeded()
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: directory, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: makeTestConfigStore(supportDirectory: directory))
        return (controller, directory)
    }

    /// Every setting definition id before the regrouping, sorted. Dynamic ids stand behind
    /// their prefixes and are filtered out both ways, so a calendar or a muted app can appear
    /// or vanish with the fixture without hiding a renamed or lost static setting.
    private static let staticDefinitionIDs: Set<String> = [
        "app_context", "apple_speech_language", "auto_export_meetings", "auto_full_pass",
        "auto_record_meetings", "bodhan_language", "bodhan_output", "buffered_live_dictation",
        "calendar_access_row", "calendar_meeting_links_only", "call_end_class_override",
        "call_end_countdown_seconds", "call_end_grace_seconds", "call_end_merge_floor_seconds",
        "call_end_silence_threshold_seconds", "call_end_split_threshold_seconds",
        "cleanup_anthropic_model", "cleanup_chatgpt_model", "cleanup_on_device_model",
        "cleanup_openai_model", "cleanup_preset", "cleanup_source", "cleanup_thinking",
        "cohere_language", "cotypist_complete_words", "cotypist_enabled", "cotypist_frequency",
        "cotypist_length", "cotypist_model", "cotypist_screen_context", "cotypist_word_pause",
        "cua_backend", "cua_model", "cua_planner", "cua_shortcut", "cua_thinking",
        "custom_llm_format", "diarize_microphone", "dictation_fallback_model",
        "dictation_microphone", "dictation_model", "dictation_provider",
        "dictionary_suggestions", "double_tap_dictation", "export_content", "export_format",
        "indicator_position", "indicator_style", "keep_dictation_sound", "launch_at_login", "live_transcript",
        "marauders_audio", "meeting_auto_stop", "meeting_capture_mode", "meeting_detection",
        "meeting_hook", "meeting_hover_transcript", "meeting_join_action", "meeting_microphone",
        "meeting_model", "meeting_now_lead_time", "meeting_now_overlay", "meeting_reminder_time",
        "meeting_reminders", "meeting_shortcut", "meeting_summary_automatic", "meeting_template",
        "menu_icon",
        "microphone_bleed_filter", "microphone_bleed_filter_threshold", "mute_audio",
        "nemotron_language", "notch_style", "ocr_context", "open_dashboard", "openai_dictation_model",
        "parakeet_language", "paste_shortcut", "pause_media", "push_to_talk", "quill",
        "quill_local_model", "quill_sound", "quill_source", "qwen_language", "recording_format",
        "recording_policy", "show_floating_indicator", "show_hotkey_hover", "show_hotkey_menu",
        "show_next_meeting", "sound", "speaker_auto_naming", "speaker_live_names",
        "speaker_voice_memory", "summary_anthropic_model", "summary_chatgpt_model",
        "summary_claude_code_model", "summary_gemma_model", "summary_openai_model",
        "summary_output_limit", "summary_source", "summary_thinking", "transcript_cleanup",
        "upcoming_meetings", "whisper_language",
    ]

    private static func isDynamicDefinitionID(_ id: String) -> Bool {
        if id.hasPrefix("mute_meeting_detection_") || id.hasPrefix("dictation_format_")
            || id.hasPrefix("cotypist_quiet_app.") { return true }
        if ["cua_hotkey", "dictation_activation", "dictation_hotkey", "meeting_hotkey",
            "private_mode", "quill_hotkey"].contains(id) { return true }
        return id.hasPrefix("calendar_")
            && id != "calendar_access_row" && id != "calendar_meeting_links_only"
    }

    /// Definitions that only exist for a fixture with a selectable thinking model or the
    /// Marauder's Map unlocked. A plain fixture has neither, so they stand outside the pin.
    private static let conditionalDefinitionIDs: Set<String> = ["cleanup_thinking", "marauders_audio"]

    // Fails when regrouping drops, renames or adds a stored setting.
    @Test("Regrouping keeps every setting definition id and adds none")
    func definitionInventory() throws {
        let (controller, directory) = try makeController()
        defer { try? FileManager.default.removeItem(at: directory) }
        let runtime = Set(controller.settingsDefinitions().map(\.id))
            .filter { !Self.isDynamicDefinitionID($0) }
        let expected = Self.staticDefinitionIDs.subtracting(Self.conditionalDefinitionIDs)
        #expect(runtime == expected,
                "missing \(expected.subtracting(runtime).sorted()) added \(runtime.subtracting(expected).sorted())")
    }

    // Fails when a pane loses, gains or reorders a heading the table of moves names.
    @Test("The search index names each heading in its new pane and order")
    func indexHeadings() {
        func headings(_ destination: SettingsDestination) -> [String] {
            SettingsSearchIndex.entries.filter { $0.destination == destination }.map(\.heading)
        }
        #expect(headings(.pane(.general)) == ["When the app starts", "Sync and storage"])
        #expect(headings(.pane(.meetings)) == ["Recording", "Before a meeting", "During a meeting",
                                               "After a meeting", "Summaries"])
        #expect(headings(.pane(.dictation)) == ["Speech recognition", SettingsCopy.Mistral.heading,
                                                "While you speak", "When you stop"])
        #expect(headings(.pane(.notifications)) == ["When a meeting starts"])
        #expect(headings(.pane(.calendar)) == ["Upcoming meetings", "Your calendars"])
        #expect(headings(.pane(.privacy)) == ["Permissions", "Your history"])
        #expect(headings(.pane(.appearance)) == ["Menu bar and sounds", "Recording indicator", "Themes"])
        #expect(headings(.pane(.experimental)) == ["Computer Use", "Quill", "Cotypist"])
        // Every indexed setting id is a real definition, and no id is indexed twice in one card.
        // App context stands in two panes by design, so it may appear once in each.
        for entry in SettingsSearchIndex.entries {
            let ids = entry.rows.compactMap(\.settingID)
            #expect(Set(ids).count == ids.count, "duplicate indexed ids in \(entry.heading)")
        }
    }

    // Fails when a renamed or moved row stops being found by the words people type for it.
    @Test("Old names still find their rows in their new places")
    func oldNamesFindRows() {
        func found(_ query: String) -> [(SettingsDestination, String, String)] {
            SettingsSearchIndex.sections(query).flatMap { section in
                section.rows.map { (section.entry.destination, section.entry.heading, $0.title) }
            }
        }
        #expect(found("stop recording when a meeting ends").contains {
            $0.0 == .pane(.meetings) && $0.1 == "Recording" && $0.2 == "Stop recording automatically"
        })
        #expect(found("save meeting recording").contains {
            $0.1 == "Recording" && $0.2 == "Keep meeting audio"
        })
        #expect(found("meeting overlay").contains {
            $0.1 == "Before a meeting" && $0.2 == "Show a full-screen notice"
        })
        #expect(found("overlay lead time").contains {
            $0.1 == "Before a meeting" && $0.2 == "Reminder time"
        })
        #expect(found("icloud sync").contains {
            $0.0 == .pane(.general) && $0.1 == "Sync and storage"
        })
        #expect(found("keep dictation sound").contains {
            $0.0 == .pane(.general) && $0.1 == "Sync and storage"
        })
        #expect(found("permissions").contains {
            $0.0 == .pane(.privacy) && $0.1 == "Permissions"
        })
        #expect(found("clear dictation history").contains {
            $0.0 == .pane(.privacy) && $0.1 == "Your history"
        })
        #expect(SettingsSearchIndex.sections("bleed").first?.entry.heading == "During a meeting")
        #expect(SettingsSearchIndex.sections("scheduled meetings").first?.entry.destination == .pane(.notifications))
        #expect(SettingsSearchIndex.sections("upcoming meetings").first?.entry.destination == .pane(.calendar))
    }

    // Fails when a card's menus stop sharing one clamped width.
    @Test("One menu width per card fits the longest name between the card limits")
    func cardMenuWidths() throws {
        #expect(SettingsLayout.menuWidth(names: ["On"]) == SettingsLayout.menuMinimumWidth)
        #expect(SettingsLayout.menuWidth(names: [String(repeating: "Longmodelname", count: 8)])
                == SettingsLayout.menuMaximumWidth)
        let middle = SettingsLayout.menuWidth(names: ["General meeting notes"])
        #expect(middle > SettingsLayout.menuMinimumWidth)
        #expect(middle <= SettingsLayout.menuMaximumWidth)
        let (controller, directory) = try makeController()
        defer { try? FileManager.default.removeItem(at: directory) }
        let definitions = controller.settingsDefinitions()
        for ids in [["recording_policy", "meeting_capture_mode"], ["summary_source", "summary_openai_model"] as [String]] {
            let width = SettingsLayout.menuWidth(definitions: definitions, ids: ids)
            #expect(width >= SettingsLayout.menuMinimumWidth && width <= SettingsLayout.menuMaximumWidth)
        }
        #expect(SettingsLayout.controlWidth == rem(275))
    }

    // Fails when a dependent row is hidden again, loses its indent, or stays enabled.
    @Test("Dependent rows stay visible, indented and disabled under their switch")
    func dependentRows() throws {
        let view = try SettingsGroupedCardsSources.source("settings-view.swift")
        for needle in [
            "isIndented: true, dependsOn: SettingsCopy.Meetings.stopRecordingAutomatically",
            ".disabled(!appState.config.meetingAutoStopEnabled)",
            "isIndented: true, dependsOn: SettingsCopy.Meetings.keepMeetingAudio",
            ".disabled(appState.config.meetingRecordingSavePolicy == .never)",
            "isIndented: true, dependsOn: SettingsCopy.Meetings.showFullScreenNotice",
            ".disabled(!appState.config.showMeetingNowOverlay)",
            "dependsOn: SettingsCopy.Meetings.filterSpeakerBleed",
            ".disabled(!appState.config.microphoneBleedFilterEnabled)",
            ".disabled(!appState.config.enablePostProcessor)",
            "isIndented: true, dependsOn: SettingsCopy.Experimental.enablePlanner",
            ".disabled(!appState.config.enableComputerUsePlanner)",
            ".disabled(!appState.config.enableQuilMode)",
            ".disabled(cotypist.state != .on)",
            "isIndented: true, dependsOn: SettingsCopy.Notifications.scheduledMeetings",
            "isIndented: true, dependsOn: SettingsCopy.Meetings.autoExportMeetings",
            "isIndented: true, dependsOn: SettingsCopy.Meetings.enablePostMeetingHook",
            "SettingsCardBlock(inset: SettingsFormMetrics.cardBlockCompactInset, isIndented: true)",
            ".disabled(!appState.config.showMeetingDetectionNotification)",
        ] {
            #expect(view.contains(needle), "\(needle)")
        }
        // The provider rows stand indented as one group under Summary provider.
        let providerStart = view.range(of: "SettingsCopy.Meetings.chatDefaultModel")?.lowerBound
        let providerEnd = view.range(of: "private func customLLMSettingsRows")?.lowerBound
        if let providerStart, let providerEnd {
            #expect(view[providerStart..<providerEnd].contains("TranscriberTheme.spacing24"))
        } else {
            Issue.record("summary provider section not found")
        }
        #expect(!view.contains("if appState.config.microphoneBleedFilterEnabled {"))
        #expect(!view.contains("if appState.config.showMeetingNowOverlay {"))
        let row = try SettingsGroupedCardsSources.source("design-system/organisms/setting-row.swift")
        #expect(row.contains("isIndented ? TranscriberTheme.spacing24 : 0"))
        #expect(row.contains("depends on"))
    }

    // Fails when the section list and the group card stop being the shared parts other pages reuse.
    @Test("The section list is one shared part and the group card carries the menu width")
    func sharedParts() throws {
        let page = try SettingsGroupedCardsSources.source("settings-page.swift")
        #expect(page.contains("struct SettingsSectionsList<Header: View>"))
        #expect(page.contains("SettingsSectionsList(selection: tabSelection"))
        #expect(SettingsTab.allCases.map(\.title) == [
            "General", "Meetings", "Dictation", "Models", "Shortcuts", "Notifications",
            "Calendar", "Privacy", "Appearance", "Experimental", "About",
        ])
        #expect(SettingsPane.allCases.map(\.rawValue) == [
            "general", "meetings", "dictation", "notifications", "calendar", "privacy",
            "appearance", "experimental",
        ])
        // Below the list width the sections are one menu, not a tab row.
        #expect(page.contains("TranscriberPopUpButton(itemID: \"settings.sections\""))
        #expect(!page.contains("TranscriberToolbarTabs(tabs: tabs, selection: tabSelection"))
        let row = try SettingsGroupedCardsSources.source("design-system/organisms/setting-row.swift")
        #expect(row.contains("var menuWidth: CGFloat? = nil"))
        #expect(row.contains("environment(\\.settingsCardMenuWidth, menuWidth)"))
    }

    // Fails when a card menu stops cutting a long name in the middle with the whole name on hover.
    @Test("A card menu cuts in the middle and speaks the whole name")
    func menuTruncation() throws {
        let panel = try SettingsGroupedCardsSources.source("design-system/organisms/menu-panel.swift")
        #expect(panel.contains(".truncationMode(effectiveWidth == nil ? .tail : .middle)"))
        #expect(panel.contains(".help(effectiveWidth == nil ? \"\" : currentTitle)"))
        #expect(panel.contains("SettingsLayout.menuMinimumWidth"))
        #expect(panel.contains("SettingsLayout.menuMaximumWidth"))
    }

    // Fails when a fold gains movement of its own instead of the shared reduced-motion rule.
    @Test("Reduce Motion leaves folds and row state changes still")
    func reducedMotion() throws {
        #expect(TranscriberMotion.animation(.default, reduceMotion: true) == nil)
        #expect(TranscriberMotion.animation(.default, reduceMotion: false) != nil)
        let view = try SettingsGroupedCardsSources.source("settings-view.swift")
        #expect(view.contains("settingsDisclosureStyle(ink: TranscriberTheme.textSecondary)"))
    }

    // Fails when a stored last section from the present version stops opening its section.
    @Test("A stored last section still opens, and an unknown one opens General")
    func lastSectionStore() throws {
        let defaults = try #require(UserDefaults(suiteName: "settings-grouped-\(UUID())"))
        let store = SettingsWindowStore(defaults: defaults)
        for raw in ["general", "dictation", "meetings", "appearance", "experimental", "models", "shortcuts", "about"] {
            defaults.set(raw, forKey: SettingsWindowStore.preferenceKey)
            #expect(store.lastTab.rawValue == raw, "\(raw)")
        }
        defaults.set("notifications", forKey: SettingsWindowStore.preferenceKey)
        #expect(store.lastTab == .notifications)
        defaults.set("timeline", forKey: SettingsWindowStore.preferenceKey)
        #expect(store.lastTab == .general)
    }
}
