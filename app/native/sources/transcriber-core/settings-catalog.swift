// ───────────────────────────────────────────────────────────────
// MODULE: Settings Catalog
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import Foundation

// MARK: - 2. CATALOG TYPES
/// A Settings section by the id SettingsTab uses for it.
/// The title matches the section name Settings draws.
public enum SettingsCatalogSection: String, CaseIterable, Sendable {
    case general, meetings, dictation, models, shortcuts, notifications, calendar, privacy, appearance, experimental, about

    public var title: String {
        switch self {
        case .general: return "General"
        case .meetings: return "Meetings"
        case .dictation: return "Dictation"
        case .models: return "Models"
        case .shortcuts: return "Shortcuts"
        case .notifications: return "Notifications"
        case .calendar: return "Calendar"
        case .privacy: return "Privacy"
        case .appearance: return "Appearance"
        case .experimental: return "Experimental"
        case .about: return "About"
        }
    }
}

/// How a value stands in `config.json`.
/// A secret never carries a value out of the file, only its presence.
public enum SettingsCatalogKind: String, Sendable {
    case toggle, menu, number, secret
}

/// Whether the command line may change a setting here.
/// A settings-only row names the place in Settings that changes it.
public enum SettingsCatalogAccess: Equatable, Sendable {
    case settable
    case secret
    case settingsOnly(reason: String, place: String)

    public var name: String {
        switch self {
        case .settable: return "settable"
        case .secret: return "secret"
        case .settingsOnly: return "settings_only"
        }
    }

    public var reason: String? {
        if case .settingsOnly(let reason, _) = self { return reason }
        return nil
    }

    public var place: String? {
        if case .settingsOnly(_, let place) = self { return place }
        return nil
    }
}

/// One choice of a setting, with the id Settings stores or applies.
public struct SettingsCatalogChoice: Codable, Equatable, Sendable {
    public let id: String
    public let label: String

    public init(id: String, label: String) {
        self.id = id
        self.label = label
    }
}

/// The pure data of one setting row.
/// The app keeps the applier for each row. This table holds no behavior.
public struct SettingsCatalogEntry: Equatable, Sendable {
    public let id: String
    public let label: String
    public let section: SettingsCatalogSection
    public let configKey: String?
    public let kind: SettingsCatalogKind
    public let choices: [SettingsCatalogChoice]
    public let defaultValue: String?
    public let access: SettingsCatalogAccess
    /// True when a change alters a meeting that records at that moment.
    public let recordingSensitive: Bool
    /// True when the value reads straight from its config key.
    /// A derived value stays readable only in the app.
    public let valueFromConfig: Bool
    /// The id prefix a group row covers, one row per thing behind the prefix.
    public let groupPrefix: String?

    public init(
        id: String, label: String, section: SettingsCatalogSection, configKey: String?,
        kind: SettingsCatalogKind, choices: [SettingsCatalogChoice], defaultValue: String?,
        access: SettingsCatalogAccess, recordingSensitive: Bool = false,
        valueFromConfig: Bool = false, groupPrefix: String? = nil
    ) {
        self.id = id
        self.label = label
        self.section = section
        self.configKey = configKey
        self.kind = kind
        self.choices = choices
        self.defaultValue = defaultValue
        self.access = access
        self.recordingSensitive = recordingSensitive
        self.valueFromConfig = valueFromConfig
        self.groupPrefix = groupPrefix
    }

    public var isGroup: Bool { groupPrefix != nil }
}

// MARK: - 3. TABLE
private func catalogChoice(_ id: String, _ label: String) -> SettingsCatalogChoice {
    SettingsCatalogChoice(id: id, label: label)
}

private func onOffChoices() -> [SettingsCatalogChoice] {
    [catalogChoice("on", "On"), catalogChoice("off", "Off")]
}

private func catalogRow(
    _ id: String, _ label: String, _ section: SettingsCatalogSection, _ configKey: String?,
    kind: SettingsCatalogKind = .menu, choices: [SettingsCatalogChoice] = [],
    default defaultValue: String? = nil, access: SettingsCatalogAccess = .settingsOnly(reason: "", place: ""),
    recordingSensitive: Bool = false, valueFromConfig: Bool = false, groupPrefix: String? = nil
) -> SettingsCatalogEntry {
    SettingsCatalogEntry(
        id: id, label: label, section: section, configKey: configKey, kind: kind,
        choices: choices, defaultValue: defaultValue, access: access,
        recordingSensitive: recordingSensitive, valueFromConfig: valueFromConfig, groupPrefix: groupPrefix)
}

private func settingsOnlyRow(
    _ id: String, _ label: String, _ section: SettingsCatalogSection, _ configKey: String?,
    reason: String, place: String, kind: SettingsCatalogKind = .menu,
    choices: [SettingsCatalogChoice] = [], default defaultValue: String? = nil,
    recordingSensitive: Bool = false, valueFromConfig: Bool = false, groupPrefix: String? = nil
) -> SettingsCatalogEntry {
    catalogRow(id, label, section, configKey, kind: kind, choices: choices, default: defaultValue,
               access: .settingsOnly(reason: reason, place: place),
               recordingSensitive: recordingSensitive, valueFromConfig: valueFromConfig, groupPrefix: groupPrefix)
}

/// The one table of setting rows.
public enum SettingsCatalog {
    public static func entry(id: String) -> SettingsCatalogEntry? {
        entries.first { $0.id == id }
    }

    public static func groupEntry(forSettingID id: String) -> SettingsCatalogEntry? {
        entries.first { entry in
            guard let prefix = entry.groupPrefix else { return false }
            return id.hasPrefix(prefix)
        }
    }

    public static let entries: [SettingsCatalogEntry] = [
        // General
        settingsOnlyRow("launch_at_login", "Launch at login", .general, "launch_at_login",
            reason: "It registers a login item with macOS", place: "Settings / General",
            kind: .toggle, choices: onOffChoices(), default: "off", valueFromConfig: true),
        catalogRow("open_dashboard", "Open dashboard on launch", .general, "open_dashboard_on_launch", kind: .toggle, choices: onOffChoices(), default: "on", access: .settable, valueFromConfig: true),
        catalogRow("sound", "Sound effects", .general, "sound_enabled", kind: .toggle, choices: onOffChoices(), default: "on", access: .settable, valueFromConfig: true),
        catalogRow("show_hotkey_menu", "Show shortcut in menu bar", .general, "show_hotkey_in_menu_bar", kind: .toggle, choices: onOffChoices(), default: "on", access: .settable, valueFromConfig: true),
        catalogRow("show_next_meeting", "Show next meeting in menu bar", .general, "show_next_meeting_in_menu_bar", kind: .toggle, choices: onOffChoices(), default: "on", access: .settable, valueFromConfig: true),
        // Meetings
        catalogRow("meeting_hover_transcript", "Show meeting transcript on hover", .meetings, "show_meeting_transcript_on_indicator_hover", kind: .toggle, choices: onOffChoices(), default: "on", access: .settable, valueFromConfig: true),
        catalogRow("auto_record_meetings", "Auto-record calendar meetings", .meetings, "auto_record_meetings", kind: .toggle, choices: onOffChoices(), default: "off", access: .settable, valueFromConfig: true),
        catalogRow("auto_export_meetings", "Auto-export meetings", .meetings, "auto_export_markdown_enabled", kind: .toggle, choices: onOffChoices(), default: "off", access: .settable, valueFromConfig: true),
        settingsOnlyRow("meeting_microphone", "Meeting microphone", .meetings, "meeting_input_device_uid",
            reason: "The microphone list comes from this Mac", place: "Settings / Meetings", default: "automatic", recordingSensitive: true),
        catalogRow("meeting_auto_stop", "Stop recording when a meeting ends", .meetings, "meeting_auto_stop_enabled", kind: .toggle, choices: onOffChoices(), default: "on", access: .settable, recordingSensitive: true, valueFromConfig: true),
        catalogRow("call_end_grace_seconds", "Wait before stopping", .meetings, "call_end_grace_seconds", kind: .number,
            choices: [catalogChoice("1", "1 s"), catalogChoice("2", "2 s"), catalogChoice("3", "3 s"), catalogChoice("5", "5 s"), catalogChoice("10", "10 s")],
            default: "3", access: .settable, recordingSensitive: true, valueFromConfig: true),
        catalogRow("call_end_countdown_seconds", "Countdown before stopping", .meetings, "call_end_countdown_seconds", kind: .number,
            choices: [catalogChoice("5", "5 s"), catalogChoice("10", "10 s"), catalogChoice("15", "15 s"), catalogChoice("20", "20 s"), catalogChoice("30", "30 s")],
            default: "30", access: .settable, recordingSensitive: true, valueFromConfig: true),
        settingsOnlyRow("call_end_class_override", "Call-end class override", .meetings, "call_end_class_override",
            reason: "Each source and class pair needs its own row in Settings", place: "Settings / Meetings", default: "", recordingSensitive: true, valueFromConfig: true),
        catalogRow("call_end_merge_floor_seconds", "Merge short gaps", .meetings, "call_end_merge_floor_seconds", kind: .number,
            choices: [catalogChoice("5", "5 s"), catalogChoice("10", "10 s"), catalogChoice("20", "20 s")],
            default: "10", access: .settable, recordingSensitive: true, valueFromConfig: true),
        catalogRow("call_end_split_threshold_seconds", "Start a new meeting after a gap", .meetings, "call_end_split_threshold_seconds", kind: .number,
            choices: [catalogChoice("30", "30 s"), catalogChoice("60", "60 s"), catalogChoice("120", "120 s")],
            default: "60", access: .settable, recordingSensitive: true, valueFromConfig: true),
        catalogRow("call_end_silence_threshold_seconds", "Silence safety net", .meetings, "call_end_silence_threshold_seconds", kind: .number,
            choices: [catalogChoice("300", "5 min"), catalogChoice("420", "7 min"), catalogChoice("600", "10 min"), catalogChoice("900", "15 min"), catalogChoice("1200", "20 min"), catalogChoice("1800", "30 min")],
            default: "600", access: .settable, recordingSensitive: true, valueFromConfig: true),
        catalogRow("meeting_hook", "Post-meeting hook", .meetings, "meeting_hook_enabled", kind: .toggle, choices: onOffChoices(), default: "off", access: .settable, valueFromConfig: true),
        catalogRow("diarize_microphone", "Identify in-room speakers", .meetings, "diarize_microphone_audio", kind: .toggle, choices: onOffChoices(), default: "off", access: .settable, recordingSensitive: true, valueFromConfig: true),
        catalogRow("microphone_bleed_filter", "Filter speaker bleed from mic lines", .meetings, "microphone_bleed_filter_enabled", kind: .toggle, choices: onOffChoices(), default: "on", access: .settable, recordingSensitive: true, valueFromConfig: true),
        catalogRow("microphone_bleed_filter_threshold", "Mic bleed overlap threshold", .meetings, "microphone_bleed_filter_threshold", kind: .number,
            choices: [catalogChoice("0.4", "40%"), catalogChoice("0.5", "50%"), catalogChoice("0.6", "60%"), catalogChoice("0.7", "70%"), catalogChoice("0.8", "80%"), catalogChoice("0.9", "90%")],
            default: "0.6", access: .settable, recordingSensitive: true, valueFromConfig: true),
        catalogRow("speaker_auto_naming", "Name speakers automatically", .meetings, "speaker_auto_naming_enabled", kind: .toggle, choices: onOffChoices(), default: "on", access: .settable, valueFromConfig: true),
        catalogRow("speaker_live_names", "Show live speaker names", .meetings, "speaker_live_names_enabled", kind: .toggle, choices: onOffChoices(), default: "on", access: .settable, recordingSensitive: true, valueFromConfig: true),
        catalogRow("recording_policy", "Save meeting recordings", .meetings, "meeting_recording_save_policy",
            choices: [catalogChoice("never", "Never"), catalogChoice("prompt", "Ask every time"), catalogChoice("always", "Always")],
            default: "never", access: .settable, recordingSensitive: true, valueFromConfig: true),
        catalogRow("meeting_join_action", "Default meeting join action", .meetings, "meeting_join_default_action",
            choices: [catalogChoice("join_and_record", "Join & transcribe"), catalogChoice("join_only", "Join only"), catalogChoice("record_only", "Transcribe only")],
            default: "join_and_record", access: .settable, valueFromConfig: true),
        catalogRow("meeting_capture_mode", "Default capture mode", .meetings, "meeting_capture_mode_default",
            choices: [catalogChoice("automatic", "Automatic"), catalogChoice("call", "Live meeting"), catalogChoice("in_person", "In person")],
            default: "automatic", access: .settable, recordingSensitive: true, valueFromConfig: true),
        catalogRow("recording_format", "Meeting recording format", .meetings, "meeting_recording_file_format",
            choices: [catalogChoice("m4a", "M4A (AAC, smaller)"), catalogChoice("wav", "WAV (lossless)")],
            default: "wav", access: .settable, recordingSensitive: true, valueFromConfig: true),
        catalogRow("auto_full_pass", "Re-transcribe the recording after each meeting", .meetings, "auto_retranscribe_after_meeting", kind: .toggle, choices: onOffChoices(), default: "on", access: .settable, valueFromConfig: true),
        catalogRow("meeting_summary_automatic", "Write a summary automatically", .meetings, "write_meeting_summary_automatically", kind: .toggle, choices: onOffChoices(), default: "on", access: .settable, valueFromConfig: true),
        catalogRow("export_content", "Meeting export content", .meetings, "auto_export_markdown_content",
            choices: [catalogChoice("notes", "Notes"), catalogChoice("transcript", "Transcript"), catalogChoice("full_meeting", "Full Meeting")],
            default: "notes", access: .settable, valueFromConfig: true),
        catalogRow("export_format", "Meeting export format", .meetings, "auto_export_file_format",
            choices: [catalogChoice("markdown", "Markdown"), catalogChoice("pdf", "PDF"), catalogChoice("markdown_and_pdf", "Markdown and PDF")],
            default: "markdown", access: .settable, valueFromConfig: true),
        settingsOnlyRow("meeting_template", "Default meeting template", .meetings, "default_meeting_template_id",
            reason: "The template list holds built-in and custom templates", place: "Settings / Meetings", valueFromConfig: true),
        settingsOnlyRow("mute_meeting_detection_", "Mute meeting detection for an app", .meetings, nil,
            reason: "One row stands per app in Settings", place: "Settings / Meetings", kind: .toggle, choices: onOffChoices(), groupPrefix: "mute_meeting_detection_"),
        // Dictation
        catalogRow("pause_media", "Pause media during dictation", .dictation, "pause_media_during_dictation", kind: .toggle, choices: onOffChoices(), default: "off", access: .settable, valueFromConfig: true),
        catalogRow("mute_audio", "Mute system audio during dictation", .dictation, "mute_system_audio_during_dictation", kind: .toggle, choices: onOffChoices(), default: "off", access: .settable, valueFromConfig: true),
        catalogRow("quill_sound", "Quill sounds", .dictation, "quil_sound_enabled", kind: .toggle, choices: onOffChoices(), default: "on", access: .settable, valueFromConfig: true),
        catalogRow("double_tap_dictation", "Double tap dictation", .dictation, "enable_double_tap_dictation", kind: .toggle, choices: onOffChoices(), default: "on", access: .settable, valueFromConfig: true),
        catalogRow("transcript_cleanup", "AI transcript cleanup", .dictation, "enable_post_processor", kind: .toggle, choices: onOffChoices(), default: "off", access: .settable, valueFromConfig: true),
        settingsOnlyRow("dictation_provider", "Dictation provider", .dictation, "dictation_provider",
            reason: "A hosted provider needs consent in Settings", place: "Settings / Dictation", default: "local", valueFromConfig: true),
        settingsOnlyRow("dictation_model", "Dictation model", .dictation, nil,
            reason: "A model that is not downloaded needs Models first", place: "Settings / Dictation"),
        settingsOnlyRow("openai_dictation_model", "OpenAI dictation model", .dictation, "openai_dictation_model",
            reason: "The model list belongs to the hosted connection in Settings", place: "Settings / Dictation"),
        settingsOnlyRow("dictation_fallback_model", "Hosted dictation fallback model", .dictation, nil,
            reason: "A model that is not downloaded needs Models first", place: "Models"),
        settingsOnlyRow("parakeet_language", "Parakeet language", .dictation, "parakeet_language",
            reason: "A language variant needs its model in Models", place: "Settings / Dictation"),
        settingsOnlyRow("qwen_language", "Qwen language", .dictation, "qwen3_asr_language",
            reason: "A language variant needs its model in Models", place: "Settings / Dictation"),
        settingsOnlyRow("cohere_language", "Cohere language", .dictation, "cohere_language",
            reason: "A language variant needs its model in Models", place: "Settings / Dictation"),
        settingsOnlyRow("whisper_language", "Whisper language", .dictation, "whisper_language",
            reason: "A language variant needs its model in Models", place: "Settings / Dictation"),
        settingsOnlyRow("bodhan_language", "Bodhan language", .dictation, "indic_asr_language",
            reason: "A language variant needs its model in Models", place: "Settings / Dictation"),
        settingsOnlyRow("bodhan_output", "Bodhan Flex output script", .dictation, "bodhan_output_mode",
            reason: "The script choice belongs to the Bodhan model in Models", place: "Settings / Dictation"),
        settingsOnlyRow("nemotron_language", "Nemotron language", .dictation, "nemotron35_language",
            reason: "A language variant needs its model in Models", place: "Settings / Dictation"),
        settingsOnlyRow("apple_speech_language", "Apple Speech language", .dictation, "apple_speech_language",
            reason: "The language list comes from this Mac", place: "Settings / Dictation"),
        settingsOnlyRow("dictation_microphone", "Dictation microphone", .dictation, "dictation_input_device_uid",
            reason: "The microphone list comes from this Mac", place: "Settings / Dictation", default: "automatic"),
        settingsOnlyRow("buffered_live_dictation", "Watch text appear during hands-free mode", .dictation, "enable_buffered_live_dictation",
            reason: "It needs a downloaded local model", place: "Settings / Dictation", kind: .toggle, choices: onOffChoices(), default: "off", valueFromConfig: true),
        settingsOnlyRow("dictionary_suggestions", "Dictionary correction suggestions", .dictation, "enable_dictionary_correction_prompts",
            reason: "It asks macOS for Accessibility", place: "Settings / Privacy", kind: .toggle, choices: onOffChoices(), default: "off", valueFromConfig: true),
        settingsOnlyRow("quill", "Quill rewrite selected text", .dictation, "enable_quil_mode",
            reason: "It asks macOS for permission for its shortcut", place: "Settings / Dictation", kind: .toggle, choices: onOffChoices(), default: "off", valueFromConfig: true),
        settingsOnlyRow("cleanup_source", "Cleanup source", .dictation, "post_processor_backend",
            reason: "The source applies through its model row in Settings", place: "Settings / Dictation"),
        settingsOnlyRow("cleanup_preset", "Cleanup prompt preset", .dictation, "active_transcript_cleanup_prompt_id",
            reason: "Prompt choices stay manual in Settings", place: "Settings / Dictation"),
        settingsOnlyRow("cleanup_chatgpt_model", "ChatGPT cleanup model", .dictation, "post_processor_chatgpt_model",
            reason: "The model list belongs to the hosted connection in Settings", place: "Settings / Dictation"),
        settingsOnlyRow("cleanup_openai_model", "OpenAI cleanup model", .dictation, "post_processor_openai_model",
            reason: "The model list belongs to the hosted connection in Settings", place: "Settings / Dictation"),
        settingsOnlyRow("cleanup_anthropic_model", "Anthropic cleanup model", .dictation, "post_processor_anthropic_model",
            reason: "The model list belongs to the hosted connection in Settings", place: "Settings / Dictation"),
        settingsOnlyRow("cleanup_on_device_model", "On-device cleanup model", .dictation, nil,
            reason: "A model that is not downloaded needs Models first", place: "Models"),
        settingsOnlyRow("cleanup_thinking", "Transcript cleanup thinking", .dictation, "transcript_cleanup_reasoning_effort",
            reason: "The available levels depend on the selected model", place: "Settings / Dictation"),
        settingsOnlyRow("keep_dictation_sound", "Keep dictation sound", .dictation, "dictation_sound_retention",
            reason: "A shorter or off choice deletes dictation sound", place: "Settings / Dictation",
            choices: [catalogChoice("off", "Off"), catalogChoice("1", "1 day"), catalogChoice("7", "7 days"), catalogChoice("30", "30 days"), catalogChoice("90", "90 days")],
            default: "7", valueFromConfig: true),
        settingsOnlyRow("dictation_format_preset_", "Template for an app", .dictation, nil,
            reason: "One row stands per app in Settings", place: "Settings / Dictation", groupPrefix: "dictation_format_preset_"),
        settingsOnlyRow("dictation_format_case_", "Capitalization in an app", .dictation, nil,
            reason: "One row stands per app in Settings", place: "Settings / Dictation", groupPrefix: "dictation_format_case_"),
        settingsOnlyRow("dictation_format_period_", "Final period in an app", .dictation, nil,
            reason: "One row stands per app in Settings", place: "Settings / Dictation", groupPrefix: "dictation_format_period_"),
        // Models
        settingsOnlyRow("meeting_model", "Final meeting transcript model", .models, nil,
            reason: "A model that is not downloaded needs Models first", place: "Models"),
        settingsOnlyRow("live_transcript", "Meeting live transcript model", .models, nil,
            reason: "A model that is not downloaded needs Models first", place: "Models", recordingSensitive: true),
        settingsOnlyRow("summary_source", "Meeting summary provider", .models, "meeting_summary_backend",
            reason: "The provider applies through its model rows in Settings", place: "Settings / Meetings", valueFromConfig: true),
        settingsOnlyRow("summary_gemma_model", "On-device Gemma chat and summary model", .models, "gemma_chat_model",
            reason: "A model that is not downloaded needs Models first", place: "Models"),
        settingsOnlyRow("summary_chatgpt_model", "ChatGPT meeting summary model", .models, "chatgpt_model",
            reason: "The model list belongs to the hosted connection in Settings", place: "Settings / Meetings"),
        settingsOnlyRow("summary_openai_model", "OpenAI meeting summary model", .models, "openai_model",
            reason: "The model list belongs to the hosted connection in Settings", place: "Settings / Meetings"),
        settingsOnlyRow("summary_anthropic_model", "Anthropic meeting summary model", .models, "anthropic_model",
            reason: "The model list belongs to the hosted connection in Settings", place: "Settings / Meetings"),
        settingsOnlyRow("summary_claude_code_model", "Claude Code meeting summary model", .models, "claude_code_model",
            reason: "The model list belongs to the Claude Code connection in Settings", place: "Settings / Meetings", valueFromConfig: true),
        catalogRow("custom_llm_format", "Custom LLM API format", .models, "custom_llm_format",
            choices: [catalogChoice("openai", "OpenAI-compatible"), catalogChoice("anthropic", "Anthropic Messages")],
            default: "openai", access: .settable, valueFromConfig: true),
        settingsOnlyRow("quill_source", "Quill writing model source", .models, nil,
            reason: "The source applies through its model row in Settings", place: "Settings / Dictation"),
        settingsOnlyRow("quill_local_model", "Local Quill writing model", .models, "quil_model",
            reason: "A model that is not downloaded needs Models first", place: "Models", valueFromConfig: true),
        settingsOnlyRow("summary_thinking", "Meeting summary thinking", .models, "meeting_summary_reasoning_effort",
            reason: "The available levels depend on the selected model", place: "Settings / Meetings"),
        settingsOnlyRow("summary_output_limit", "Meeting summary output token limit", .models, "meeting_summary_max_output_tokens",
            reason: "The limit list depends on the selected provider in Settings", place: "Settings / Meetings", kind: .number),
        // Shortcuts
        settingsOnlyRow("dictation_activation", "Dictation recording mode", .shortcuts, "dictation_combination_activation",
            reason: "Press to toggle needs a shortcut chord recorded in Settings", place: "Settings / Shortcuts",
            choices: [catalogChoice("push_to_talk", "Hold to talk"), catalogChoice("toggle", "Press to toggle")],
            default: "push_to_talk", valueFromConfig: true),
        settingsOnlyRow("paste_shortcut", "Paste shortcut", .shortcuts, "paste_shortcut",
            reason: "A custom chord records in Settings", place: "Settings / Shortcuts", default: "automatic"),
        settingsOnlyRow("dictation_hotkey", "Dictation shortcut key", .shortcuts, "dictation_hotkey",
            reason: "A shortcut key records in Settings", place: "Settings / Shortcuts"),
        settingsOnlyRow("cua_hotkey", "Computer use shortcut key", .shortcuts, "computer_use_hotkey",
            reason: "A shortcut key records in Settings", place: "Settings / Shortcuts"),
        settingsOnlyRow("quill_hotkey", "Quill shortcut key", .shortcuts, "quil_hotkey",
            reason: "A shortcut key records in Settings", place: "Settings / Shortcuts"),
        settingsOnlyRow("meeting_hotkey", "Meeting recording shortcut key", .shortcuts, "meeting_recording_hotkey",
            reason: "A shortcut key records in Settings", place: "Settings / Shortcuts"),
        settingsOnlyRow("cua_shortcut", "Computer use shortcut enabled", .shortcuts, "enable_computer_use_hotkey",
            reason: "It asks macOS for permission for its shortcut", place: "Settings / Shortcuts", kind: .toggle, choices: onOffChoices(), default: "off", valueFromConfig: true),
        settingsOnlyRow("meeting_shortcut", "Meeting recording shortcut enabled", .shortcuts, "enable_meeting_recording_hotkey",
            reason: "It asks macOS for permission for its shortcut", place: "Settings / Shortcuts", kind: .toggle, choices: onOffChoices(), default: "off", valueFromConfig: true),
        settingsOnlyRow("push_to_talk", "Push to talk dictation", .shortcuts, "enable_push_to_talk",
            reason: "It asks macOS for permission for dictation", place: "Settings / Shortcuts", kind: .toggle, choices: onOffChoices(), default: "on", valueFromConfig: true),
        // Notifications
        catalogRow("meeting_reminders", "Scheduled meeting notifications", .notifications, "show_scheduled_meeting_notifications", kind: .toggle, choices: onOffChoices(), default: "on", access: .settable, valueFromConfig: true),
        catalogRow("meeting_reminder_time", "Meeting reminder timing", .notifications, "scheduled_meeting_notification_lead_time",
            choices: [catalogChoice("at_start", "At start"), catalogChoice("one_minute", "1 minutes before"), catalogChoice("three_minutes", "3 minutes before"), catalogChoice("five_minutes", "5 minutes before")],
            default: "at_start", access: .settable, valueFromConfig: true),
        catalogRow("meeting_now_overlay", "Meeting overlay", .notifications, "show_meeting_now_overlay", kind: .toggle, choices: onOffChoices(), default: "on", access: .settable, valueFromConfig: true),
        catalogRow("meeting_now_lead_time", "Meeting overlay lead time", .notifications, "meeting_now_lead_time",
            choices: [catalogChoice("at_start", "At start"), catalogChoice("one_minute", "1 minute before"), catalogChoice("three_minutes", "3 minutes before"), catalogChoice("five_minutes", "5 minutes before")],
            default: "one_minute", access: .settable, valueFromConfig: true),
        catalogRow("meeting_detection", "Detected meeting notifications", .notifications, "show_meeting_detection_notification", kind: .toggle, choices: onOffChoices(), default: "on", access: .settable, valueFromConfig: true),
        catalogRow("calendar_access_row", "Calendar reminder on Meetings", .notifications, "show_calendar_access_row", kind: .toggle, choices: onOffChoices(), default: "on", access: .settable, valueFromConfig: true),
        // Calendar
        catalogRow("calendar_meeting_links_only", "Only show events with a meeting link", .calendar, "calendar_meeting_links_only", kind: .toggle, choices: onOffChoices(), default: "on", access: .settable, valueFromConfig: true),
        settingsOnlyRow("upcoming_meetings", "Upcoming meetings window", .calendar, nil,
            reason: "The window stores two config keys in Settings", place: "Settings / Calendar",
            choices: [catalogChoice("hours_6", "Next 6 hours"), catalogChoice("hours_12", "Next 12 hours"), catalogChoice("1", "Today only"), catalogChoice("2", "Two days"), catalogChoice("3", "Three days")],
            default: "1"),
        settingsOnlyRow("calendar_", "Include calendar", .calendar, nil,
            reason: "One row stands per calendar in Settings", place: "Settings / Calendar", kind: .toggle, choices: onOffChoices(), groupPrefix: "calendar_"),
        // Privacy
        settingsOnlyRow("private_mode", "Privacy mode", .privacy, nil,
            reason: "The app stores it outside config.json", place: "Settings / Privacy", kind: .toggle, choices: onOffChoices(), default: "off"),
        settingsOnlyRow("app_context", "App context", .privacy, "enable_screen_context",
            reason: "It asks macOS for Accessibility", place: "Settings / Privacy", kind: .toggle, choices: onOffChoices(), default: "off", valueFromConfig: true),
        settingsOnlyRow("ocr_context", "Screen OCR context for dictation", .privacy, "enable_dictation_ocr_context",
            reason: "It asks macOS for Screen Recording", place: "Settings / Privacy", kind: .toggle, choices: onOffChoices(), default: "off", valueFromConfig: true),
        catalogRow("speaker_voice_memory", "Remember voices", .privacy, "speaker_voice_memory_enabled", kind: .toggle, choices: onOffChoices(), default: "on", access: .settable, valueFromConfig: true),
        // Appearance
        catalogRow("show_floating_indicator", "Always show floating indicator", .appearance, "show_floating_indicator", kind: .toggle, choices: onOffChoices(), default: "off", access: .settable, valueFromConfig: true),
        catalogRow("show_hotkey_hover", "Show shortcut on floating indicator hover", .appearance, "show_hotkey_on_floating_indicator", kind: .toggle, choices: onOffChoices(), default: "off", access: .settable, valueFromConfig: true),
        settingsOnlyRow("indicator_style", "Recording indicator style", .appearance, nil,
            reason: "The style derives from the floating position and hover settings", place: "Settings / Appearance",
            choices: [catalogChoice("classic", "Classic floating pill"), catalogChoice("minimal", "Minimal"), catalogChoice("notch", "Notch")],
            default: "classic"),
        catalogRow("indicator_position", "Floating indicator position", .appearance, "indicator_anchor",
            choices: [catalogChoice("top_leading", "Top left"), catalogChoice("top_center", "Top center"), catalogChoice("top_trailing", "Top right"), catalogChoice("mid_leading", "Middle left"), catalogChoice("mid_trailing", "Middle right"), catalogChoice("bottom_leading", "Bottom left"), catalogChoice("bottom_center", "Bottom center"), catalogChoice("bottom_trailing", "Bottom right")],
            default: "mid_trailing", access: .settable, valueFromConfig: true),
        catalogRow("notch_style", "Notch style", .appearance, "notch_meeting_style",
            choices: [catalogChoice("line", "Line"), catalogChoice("wings", "Wings")],
            default: "line", access: .settable, valueFromConfig: true),
        catalogRow("menu_icon", "Menu bar icon", .appearance, "menu_bar_icon",
            choices: [catalogChoice("transcriber", "Transcriber Logo"), catalogChoice("mic.fill", "Microphone"), catalogChoice("waveform", "Waveform"), catalogChoice("bubble.left.fill", "Bubble"), catalogChoice("text.bubble", "Speech Bubble"), catalogChoice("pencil.line", "Pencil"), catalogChoice("brain.head.profile", "Brain"), catalogChoice("sparkles", "Sparkles"), catalogChoice("headphones", "Headphones"), catalogChoice("person.wave.2", "Meeting"), catalogChoice("character.bubble", "Character"), catalogChoice("doc.text", "Document")],
            default: "transcriber", access: .settable, valueFromConfig: true),
        // Experimental
        catalogRow("cua_planner", "Computer use model planner", .experimental, "enable_computer_use_planner", kind: .toggle, choices: onOffChoices(), default: "on", access: .settable, valueFromConfig: true),
        settingsOnlyRow("cua_backend", "Computer use planner provider", .experimental, "computer_use_planner_model",
            reason: "An on-device planner needs its model in Models", place: "Settings / Experimental",
            choices: [catalogChoice("chatgpt", "ChatGPT"), catalogChoice("local", "On-device")], default: "chatgpt"),
        settingsOnlyRow("cua_model", "Computer use planner model", .experimental, "computer_use_planner_model",
            reason: "A model that is not downloaded needs Models first", place: "Settings / Experimental"),
        settingsOnlyRow("cua_thinking", "Computer use thinking", .experimental, "computer_use_reasoning_effort",
            reason: "The available levels depend on the selected model", place: "Settings / Experimental"),
        settingsOnlyRow("cotypist_enabled", "Cotypist typeahead suggestions", .experimental, nil,
            reason: "It turns on through the input source in Keyboard settings", place: "Settings / Experimental", kind: .toggle, choices: onOffChoices(), default: "off"),
        settingsOnlyRow("cotypist_model", "Cotypist model", .experimental, "cotypist_model",
            reason: "Selecting a model downloads it", place: "Settings / Experimental"),
        catalogRow("cotypist_length", "Cotypist suggestion length", .experimental, "cotypist_suggestion_length",
            choices: [catalogChoice("word", "One word"), catalogChoice("phrase", "Short phrase"), catalogChoice("sentence", "Up to a sentence")],
            default: "sentence", access: .settable, valueFromConfig: true),
        catalogRow("cotypist_frequency", "Cotypist suggestion frequency", .experimental, "cotypist_frequency",
            choices: [catalogChoice("fewer", "Fewer, more accurate"), catalogChoice("balanced", "Balanced"), catalogChoice("more", "More often")],
            default: "balanced", access: .settable, valueFromConfig: true),
        catalogRow("cotypist_complete_words", "Cotypist finishes half-typed words", .experimental, "cotypist_complete_words", kind: .toggle, choices: onOffChoices(), default: "on", access: .settable, valueFromConfig: true),
        catalogRow("cotypist_word_pause", "Cotypist pause before completing a word", .experimental, "cotypist_word_pause",
            choices: [catalogChoice("fast", "Short (0.3 s)"), catalogChoice("normal", "Normal (0.5 s)"), catalogChoice("relaxed", "Long (0.8 s)")],
            default: "normal", access: .settable, valueFromConfig: true),
        settingsOnlyRow("cotypist_screen_context", "Cotypist uses on-screen text", .experimental, "cotypist_use_screen_context",
            reason: "It asks macOS for Screen Recording", place: "Settings / Experimental", kind: .toggle, choices: onOffChoices(), default: "on", valueFromConfig: true),
        settingsOnlyRow("cotypist_quiet_app.", "Cotypist quiet in an app", .experimental, nil,
            reason: "One row stands per app in Settings", place: "Settings / Experimental", kind: .toggle, choices: onOffChoices(), groupPrefix: "cotypist_quiet_app."),
        // About
        settingsOnlyRow("marauders_audio", "Meeting countdown audio", .about, "marauders_map_audio_clip",
            reason: "The clip list belongs to the hidden countdown in Settings", place: "Settings / About", valueFromConfig: true),
        // Secrets and paths. Presence only. No value leaves the file.
        catalogRow("openai_api_key", "OpenAI API key", .models, "openai_api_key", kind: .secret, access: .secret, valueFromConfig: true),
        catalogRow("anthropic_api_key", "Anthropic API key", .models, "anthropic_api_key", kind: .secret, access: .secret, valueFromConfig: true),
        catalogRow("mistral_api_key", "Mistral API key", .models, "mistral_api_key", kind: .secret, access: .secret, valueFromConfig: true),
        catalogRow("custom_llm_api_key", "Custom LLM API key", .models, "custom_llm_api_key", kind: .secret, access: .secret, valueFromConfig: true),
        catalogRow("custom_llm_api_key_command", "Custom LLM API key command", .models, "custom_llm_api_key_command", kind: .secret, access: .secret, valueFromConfig: true),
        catalogRow("custom_llm_headers", "Custom LLM request headers", .models, "custom_llm_headers", kind: .secret, access: .secret, valueFromConfig: true),
        catalogRow("claude_code_executable_path", "Claude Code executable path", .models, "claude_code_executable_path", kind: .secret, access: .secret, valueFromConfig: true),
        catalogRow("meeting_hook_path", "Post-meeting hook script path", .meetings, "meeting_hook_path", kind: .secret, access: .secret, valueFromConfig: true),
        catalogRow("auto_export_folder_path", "Auto-export folder path", .meetings, "auto_export_markdown_folder_path", kind: .secret, access: .secret, valueFromConfig: true),
        catalogRow("agent_terminal_folder", "Agent terminal folder path", .general, "agent_terminal_folder", kind: .secret, access: .secret, valueFromConfig: true),
        catalogRow("agent_terminal_skill_folder", "Agent terminal skill folder path", .general, "agent_terminal_skill_folder", kind: .secret, access: .secret, valueFromConfig: true),
        catalogRow("marauders_custom_audio_path", "Countdown custom audio path", .about, "marauders_map_custom_audio_path", kind: .secret, access: .secret, valueFromConfig: true),
    ]
}

// MARK: - 4. APPLY RELAY
/// The shared contract of a settings change handed to the running app.
/// The request travels in a distributed notice. The reply travels in a file in a private folder.
/// A reply beside a notice can name a setting value, so it never travels in the notice itself.
public enum SettingsApplyRelay {
    public static let requestNotification = Notification.Name("com.skilled.transcriber.settingsApply.request")
    public static let payloadKey = "payload"
    public static let replyFolderPrefix = "transcriber-settings-"
    public static let replyFileName = "reply.json"

    /// Whether two paths name the same folder, also through a link.
    public static func isSameFolder(_ lhs: String, _ rhs: String) -> Bool {
        URL(fileURLWithPath: lhs).resolvingSymlinksInPath().standardizedFileURL.path
            == URL(fileURLWithPath: rhs).resolvingSymlinksInPath().standardizedFileURL.path
    }

    /// A reply path the app accepts.
    /// It stands absolute in an existing private folder and names the reply file.
    public static func isAcceptableReplyPath(_ path: String, fileManager: FileManager = .default) -> Bool {
        guard path.hasPrefix("/") else { return false }
        let url = URL(fileURLWithPath: path).standardizedFileURL
        guard url.lastPathComponent == replyFileName else { return false }
        let folder = url.deletingLastPathComponent()
        guard folder.lastPathComponent.hasPrefix(replyFolderPrefix),
              let attributes = try? fileManager.attributesOfItem(atPath: folder.path),
              attributes[.type] as? FileAttributeType == .typeDirectory else { return false }
        return true
    }
}

/// One settings change the command line hands to the running app.
public struct SettingsApplyRequest: Codable, Equatable, Sendable {
    public var id: String
    public var setting: String
    public var value: String
    public var replyPath: String
    /// The support folder the command was asked to change. The app refuses a folder that is not its own.
    public var supportPath: String

    public init(id: String = UUID().uuidString, setting: String, value: String, replyPath: String, supportPath: String) {
        self.id = id
        self.setting = setting
        self.value = value
        self.replyPath = replyPath
        self.supportPath = supportPath
    }

    public func userInfo() throws -> [String: String] {
        let data = try JSONEncoder().encode(self)
        return [SettingsApplyRelay.payloadKey: String(decoding: data, as: UTF8.self)]
    }

    public static func decode(userInfo: [AnyHashable: Any]?) -> SettingsApplyRequest? {
        guard let text = userInfo?[SettingsApplyRelay.payloadKey] as? String else { return nil }
        return try? JSONDecoder().decode(SettingsApplyRequest.self, from: Data(text.utf8))
    }
}

/// The answer of the running app to one relayed change.
public struct SettingsApplyReply: Codable, Equatable, Sendable {
    public var id: String
    public var ok: Bool
    public var current: String?
    public var message: String?
    public var fix: String?

    public init(id: String, ok: Bool, current: String? = nil, message: String? = nil, fix: String? = nil) {
        self.id = id
        self.ok = ok
        self.current = current
        self.message = message
        self.fix = fix
    }
}
