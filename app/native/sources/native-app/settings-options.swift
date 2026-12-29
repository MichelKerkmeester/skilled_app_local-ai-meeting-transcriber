// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Settings Options
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

struct MeetingDetectionAppOption: Identifiable {
    let bundleID: String
    let name: String
    let icon: String

    var id: String { bundleID }
}

enum OnDeviceCleanupModel: Identifiable {
    case gguf(PostProcessorOption)
    case gemma4(Gemma4LiteRTModel)

    var id: String {
        switch self {
        case let .gguf(option): option.id
        case let .gemma4(model): model.repoID
        }
    }

    var label: String {
        switch self {
        case let .gguf(option): option.label
        case let .gemma4(model): model.label
        }
    }

    var writingLabel: String {
        switch self {
        case let .gguf(option): option.writingLabel
        case let .gemma4(model): model.label
        }
    }

    var writingBackend: TranscriptCleanupBackendOption {
        switch self {
        case .gguf: .local
        case .gemma4: .gemma4LiteRT
        }
    }

    var writingModelID: String {
        switch self {
        case let .gguf(option): option.id
        case let .gemma4(model): model.repoID
        }
    }
}

extension TranscriberSettings {
    static let meetingDetectionAppOptions: [MeetingDetectionAppOption] = [
        MeetingDetectionAppOption(bundleID: "com.google.Chrome", name: "Chrome", icon: "globe"),
        MeetingDetectionAppOption(bundleID: "company.thebrowser.Browser", name: "Arc", icon: "globe"),
        MeetingDetectionAppOption(bundleID: "com.apple.Safari", name: "Safari", icon: "globe"),
        MeetingDetectionAppOption(bundleID: "com.microsoft.edgemac", name: "Edge", icon: "globe"),
        MeetingDetectionAppOption(bundleID: "com.brave.Browser", name: "Brave", icon: "globe"),
        MeetingDetectionAppOption(bundleID: "at.studio.AsideBrowser", name: "Aside", icon: "globe"),
        MeetingDetectionAppOption(bundleID: "com.tinyspeck.slackmacgap", name: "Slack", icon: "message.fill"),
        MeetingDetectionAppOption(bundleID: "us.zoom.xos", name: "Zoom", icon: "video.fill"),
        MeetingDetectionAppOption(bundleID: "com.microsoft.teams2", name: "Teams", icon: "person.2.fill"),
        MeetingDetectionAppOption(bundleID: "com.apple.FaceTime", name: "FaceTime", icon: "video.fill"),
        MeetingDetectionAppOption(bundleID: "net.whatsapp.WhatsApp", name: "WhatsApp", icon: "phone.fill"),
    ]
}

// MARK: - SETTINGS REVIEW COPY AND RULES
/// One permission row of the General settings page: the permission and which actions rely on it.
struct SettingsPermissionExplanation: Equatable {
    let permission: String
    let usedBy: String
}


/// The Meeting summaries disclosure: the provider named with the data that may leave this Mac and
/// the current screen context state, updated live when either changes.
struct SettingsSummaryDisclosure: Equatable {
    let title: String
    let message: String
    let provider: String
    let screenContextOn: Bool
}


/// The Appearance page's wrapping icon grid, shared hover-shortcut availability rule and margins.
struct SettingsHoverShortcutAvailability: Equatable {
    let isAvailable: Bool
    let reason: String?
}
