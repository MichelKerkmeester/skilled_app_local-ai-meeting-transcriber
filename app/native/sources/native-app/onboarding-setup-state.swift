// ───────────────────────────────────────────────────────────────
// MODULE: Onboarding Setup State
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import AppKit
import Foundation
import TranscriberCore

// MARK: - 2. MEETING CHOICE
enum OnboardingMeetingStartChoice: String, Codable, CaseIterable, Hashable, Sendable {
    case askMe = "ask_me"
    case manual = "manual"

    var label: String {
        switch self {
        case .askMe: return "Ask me"
        case .manual: return "Manual"
        }
    }

    /// The existing detected-meeting prompt preference this choice persists to.
    var showsMeetingPrompt: Bool {
        self == .askMe
    }

    static func resolved(_ rawValue: String?) -> OnboardingMeetingStartChoice {
        guard let rawValue, let choice = OnboardingMeetingStartChoice(rawValue: rawValue) else {
            return .askMe
        }
        return choice
    }
}

// MARK: - 3. WELCOME
struct OnboardingWelcomeCard: Equatable, Identifiable {
    enum Kind: String, CaseIterable, Equatable {
        case voiceNotes = "voice_notes"
        case dictation
        case meetings
        case everything
    }

    let kind: Kind

    var id: String { kind.rawValue }

    var title: String {
        switch kind {
        case .voiceNotes: return "Voice notes"
        case .dictation: return "Dictation"
        case .meetings: return "Meetings"
        case .everything: return "Everything"
        }
    }

    var subtitle: String {
        switch kind {
        case .voiceNotes: return "Record a thought in the app"
        case .dictation: return "Speak into any text field"
        case .meetings: return "Get transcripts and summaries"
        case .everything: return "Set up all three workflows"
        }
    }

    var icon: TranscriberPhosphorName {
        switch kind {
        case .voiceNotes: return .waveform
        case .dictation: return .keyboard
        case .meetings: return .users
        case .everything: return .squaresFour
        }
    }

    func isSelected(for useCase: OnboardingUseCase) -> Bool {
        switch kind {
        case .voiceNotes: return useCase.includesVoiceNotes
        case .dictation: return useCase.includesDictation
        case .meetings: return useCase.includesMeetings
        case .everything: return useCase == .everything
        }
    }
}

// MARK: - 4. SPEECH MODEL
struct OnboardingModelFeature: Equatable {
    let icon: TranscriberPhosphorName
    let text: String
}

struct OnboardingModelCardPresentation: Equatable {
    let option: BackendOption
    let name: String
    let sizeLabel: String
    let features: [OnboardingModelFeature]
    let badge: String?
    let footnote: String?
    let isSelected: Bool
    let incompatibilityReason: String?
}

struct OnboardingModelDownloadPresentation: Equatable {
    enum Phase: Equatable {
        case downloading
        case preparing
        case ready
        case paused
        case failed
    }

    let phase: Phase
    let modelName: String
    let title: String
    let percentageText: String?
    let fraction: Double?
    let byteProgressLine: String?
    let timeLeftLine: String?
    let detailLine: String?
    let primaryActionTitle: String?
    let showsPauseControl: Bool
    let isPaused: Bool

    static let downloadContinuation = "The download will continue while you finish setup."

    var continueMessage: String? {
        phase == .downloading ? Self.downloadContinuation : nil
    }
}

// MARK: - 5. SHORTCUT PREVIEW
struct OnboardingShortcutCap: Equatable {
    enum Kind: String, Equatable {
        case commandLeft, space, commandRight, option, control, function, shift
    }

    let kind: Kind
    let glyph: String
    let name: String
    let width: CGFloat
}

struct OnboardingShortcutPreviewState: Equatable {
    var pressedKeyCode: UInt16?
    var isRecording = true

    var pressedCapIndex: Int? {
        OnboardingSetupState.pressedCapIndex(for: pressedKeyCode)
    }

    var pressedKeyName: String? {
        OnboardingSetupState.shortcutKeyName(for: pressedKeyCode)
    }
}

/// The three faces of the shortcut panel. Only a held key is being recorded, so only that face
/// shows the live dot and offers Escape.
struct OnboardingShortcutFace: Equatable {
    enum Phase: Equatable {
        case waiting, holding, saved
    }

    let phase: Phase
    let title: String
    let keyName: String
    let detail: String

    var showsRecordingDot: Bool { phase == .holding }
    var showsCheck: Bool { phase == .saved }
    var showsEscapeHint: Bool { phase == .holding }
    /// What VoiceOver hears once a key is stored.
    var announcement: String? { phase == .saved ? "\(title), \(keyName)" : nil }
}

// MARK: - 6. PERMISSIONS AND MEETING SETUP
struct OnboardingPermissionRowModel: Equatable, Identifiable {
    enum Kind: String, CaseIterable, Equatable, Hashable {
        case microphone, accessibility, inputMonitoring, systemAudio, screenRecording
    }

    let kind: Kind
    let title: String
    let purpose: String
    let icon: String
    let granted: Bool
    let isWaiting: Bool

    var id: String { kind.rawValue }

    var statusText: String? {
        if granted { return "Allowed" }
        return isWaiting ? "Waiting" : "Off"
    }

    var actionTitle: String? {
        if granted { return nil }
        return isWaiting ? "Open Settings" : "Allow access"
    }

    var showsWaitingState: Bool {
        isWaiting && !granted
    }
}

/// The calendar access row of the Calendar step: what it says and what its button does.
struct OnboardingCalendarAccessRow: Equatable {
    let statusText: String
    let granted: Bool
    let actionTitle: String?
}

// MARK: - 7. PRACTICE
enum OnboardingPracticePhase: Equatable {
    case idle
    case listening
    case processing
    case success(String)
    case unavailable(String)
    case failure(String)
}

struct OnboardingPracticePresentation: Equatable {
    let phase: OnboardingPracticePhase
    let statusLabel: String
    let elapsedText: String
    let transcript: String
    let heldKeyLabel: String?
    let showsHeld: Bool
    let showsCancel: Bool
    let showsListeningRow: Bool
    let canRetry: Bool
    let canSkip: Bool
    let discardNotice: String
    let waveformActive: Bool
}

/// The one button that leaves the Try it step, so a test that has not begun is never offered as
/// finished.
struct OnboardingPracticeFooter: Equatable {
    let label: String
    let kind: TranscriberButtonStyle.Kind
}

// MARK: - 8. FINISH
struct OnboardingQuickReferenceRow: Equatable, Identifiable {
    enum Kind: String, Equatable {
        case dictate
        case joinAndTranscribe
        case askAboutMeeting
        case openActions
    }

    let kind: Kind
    let icon: String
    let title: String
    let detail: String
    let hint: String?
    let capLabel: String
    let shortcut: TranscriberShortcut?

    var id: String { kind.rawValue }
}

// MARK: - 9. FIXTURE
/// Deterministic values for the six reference renders so the harness never needs a real
/// microphone, a prior grant or a live download.
struct OnboardingRenderFixture {
    var userName: String = "Avery"
    var useCase: OnboardingUseCase = .dictationAndMeetings
    var backend: BackendOption = .parakeetUnified
    var cohereLanguage: CohereTranscribeLanguage = .defaultLanguage
    var hotkey: HotkeyConfig = .default
    var permissions = OnboardingPermissionSnapshot(
        microphone: true,
        accessibility: true,
        inputMonitoring: true,
        systemAudio: false,
        screenRecording: false
    )
    var useCoreAudioTap = true
    var permissionRowsOverride: [OnboardingPermissionRowModel]? = nil
    var permissionContinueEnabled: Bool = true
    var meetingStartChoice: OnboardingMeetingStartChoice = .askMe
    var modelDownloadSnapshot: ModelDownloadProgress? = nil
    var modelDownloadFallbackProgress: Double? = nil
    var modelDownloadFallbackStatus: String? = nil
    var modelDownloadError: String? = nil
    var isModelPaused = false
    var modelReady = true
    var pressedShortcutKeyCode: UInt16? = nil
    var shortcutCaptured = false
    var practicePhase: OnboardingPracticePhase? = nil
    var practiceElapsedSeconds = 0
    var practiceTranscript = ""
    var microphoneDeviceName = "MacBook Pro Microphone"
    var calendarGranted = false
    var waveformLevels: [Double]? = nil
    var isWaitingForPermission: OnboardingPermissionRowModel.Kind? = nil
    var voiceTestPresentation: VoiceTestPresentation? = nil
    /// The macOS version the speech model step answers to, so it can be drawn on an older Mac.
    var osVersion: OperatingSystemVersion = BackendOption.currentOSVersion
    /// The checklist marks a picture starts from. Nil derives them from the step it opens at.
    var checklistDoneSteps: Set<TranscriberSetupChecklistStep>? = nil
    var checklistSkippedSteps: Set<TranscriberSetupChecklistStep> = []
    var checklistOpenStep: TranscriberSetupChecklistStep? = nil
    var checklistWelcomeOpen = false
    var isReopening = false
    var microphoneRefused = false
}

// MARK: - 10. STATE RULES
enum OnboardingSetupState {
    static let welcomeCards: [OnboardingWelcomeCard] = OnboardingWelcomeCard.Kind.allCases.map {
        OnboardingWelcomeCard(kind: $0)
    }

    static func canContinueFromWelcome(name: String) -> Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// A name stored by an earlier run wins. A first run takes the Mac user's first name.
    static func initialName(stored: String, macFullName: String) -> String {
        let kept = stored.trimmingCharacters(in: .whitespacesAndNewlines)
        if !kept.isEmpty { return kept }
        return macFullName.split(whereSeparator: \.isWhitespace).first.map(String.init) ?? ""
    }

    /// Return runs the main button on every step. The shortcut step gives it up while a key is
    /// held, because that step is listening to key presses.
    static func returnRunsPrimary(view: OnboardingFlow.ViewKind, holdingShortcutKey: Bool) -> Bool {
        view != .hotkey || !holdingShortcutKey
    }

    static let onboardingModels: [BackendOption] = [.parakeetUnified, .parakeetMultilingual]

    /// The model a first run offers. Keeping the live selection leaves a model outside the
    /// offered models chosen, because a reopened setup writes only what the person changes.
    static func resolvedOnboardingModel(
        _ backend: BackendOption,
        keepsLiveSelection: Bool = false
    ) -> BackendOption {
        if keepsLiveSelection { return backend }
        return onboardingModels.contains(backend) ? backend : BackendOption.onboardingDefault
    }

    static func modelCards(
        selected: BackendOption,
        currentOSVersion: OperatingSystemVersion = BackendOption.currentOSVersion
    ) -> [OnboardingModelCardPresentation] {
        onboardingModels.map { option in
            let features: [OnboardingModelFeature]
            let badge: String?
            let footnote: String?
            if option == .parakeetUnified {
                features = [
                    OnboardingModelFeature(icon: .globe, text: "English"),
                    OnboardingModelFeature(icon: .lightning, text: "Instant dictation"),
                ]
                badge = "Recommended"
                footnote = nil
            } else {
                features = [
                    OnboardingModelFeature(icon: .globe, text: "25 languages"),
                    OnboardingModelFeature(icon: .lightning, text: "Fast dictation"),
                ]
                badge = nil
                footnote = "For multilingual meetings"
            }
            return OnboardingModelCardPresentation(
                option: option,
                name: option.label,
                sizeLabel: option.sizeLabel,
                features: features,
                badge: badge,
                footnote: footnote,
                isSelected: option == selected,
                incompatibilityReason: option.incompatibilityReason(currentOSVersion: currentOSVersion)
            )
        }
    }

    static func downloadPresentation(
        modelName: String,
        snapshot: ModelDownloadProgress?,
        fallbackProgress: Double? = nil,
        fallbackStatus: String? = nil,
        error: String? = nil,
        isReady: Bool = false,
        isPaused: Bool = false,
        isPreparing: Bool = false
    ) -> OnboardingModelDownloadPresentation {
        if let error, !error.isEmpty {
            return OnboardingModelDownloadPresentation(
                phase: .failed,
                modelName: modelName,
                title: "Download failed",
                percentageText: nil,
                fraction: nil,
                byteProgressLine: nil,
                timeLeftLine: nil,
                detailLine: error,
                primaryActionTitle: "Try again",
                showsPauseControl: false,
                isPaused: false
            )
        }
        if isReady {
            return OnboardingModelDownloadPresentation(
                phase: .ready,
                modelName: modelName,
                title: "\(modelName) is ready",
                percentageText: "100%",
                fraction: 1,
                byteProgressLine: nil,
                timeLeftLine: nil,
                detailLine: "Ready to use on this Mac.",
                primaryActionTitle: nil,
                showsPauseControl: false,
                isPaused: false
            )
        }
        if let snapshot {
            switch snapshot.phase {
            case .ready:
                return downloadPresentation(modelName: modelName, snapshot: nil, error: nil, isReady: true)
            case .failed:
                return downloadPresentation(
                    modelName: modelName,
                    snapshot: nil,
                    error: snapshot.message ?? "Download failed. Check your connection and retry."
                )
            case .preparing:
                return preparingPresentation(modelName: modelName, message: snapshot.message)
            case .paused:
                return downloadingPresentation(modelName: modelName, snapshot: snapshot,
                                                isPaused: true, fallbackProgress: nil, fallbackStatus: snapshot.message ?? fallbackStatus)
            case .downloading:
                return downloadingPresentation(modelName: modelName, snapshot: snapshot,
                                                isPaused: isPaused, fallbackProgress: nil, fallbackStatus: fallbackStatus)
            }
        }
        if isPreparing {
            return preparingPresentation(modelName: modelName, message: fallbackStatus)
        }
        if isPaused {
            return downloadingPresentation(modelName: modelName, snapshot: nil, isPaused: true,
                                            fallbackProgress: fallbackProgress, fallbackStatus: fallbackStatus)
        }
        if let fallbackProgress {
            return downloadingPresentation(modelName: modelName, snapshot: nil, isPaused: false,
                                            fallbackProgress: fallbackProgress, fallbackStatus: fallbackStatus)
        }
        return OnboardingModelDownloadPresentation(
            phase: .downloading,
            modelName: modelName,
            title: "Downloading \(modelName)",
            percentageText: nil,
            fraction: nil,
            byteProgressLine: nil,
            timeLeftLine: nil,
            detailLine: fallbackStatus ?? "Starting \(modelName) download",
            primaryActionTitle: nil,
            showsPauseControl: true,
            isPaused: false
        )
    }

    private static func preparingPresentation(
        modelName: String,
        message: String?
    ) -> OnboardingModelDownloadPresentation {
        OnboardingModelDownloadPresentation(
            phase: .preparing,
            modelName: modelName,
            title: "Preparing \(modelName)",
            percentageText: nil,
            fraction: nil,
            byteProgressLine: nil,
            timeLeftLine: nil,
            detailLine: message ?? "Optimizing \(modelName) for this Mac",
            primaryActionTitle: nil,
            showsPauseControl: false,
            isPaused: false
        )
    }

    private static func downloadingPresentation(
        modelName: String,
        snapshot: ModelDownloadProgress?,
        isPaused: Bool,
        fallbackProgress: Double?,
        fallbackStatus: String?
    ) -> OnboardingModelDownloadPresentation {
        let fraction: Double? = {
            if let snapshot, let value = snapshot.fractionCompleted { return clampFraction(value) }
            if let fallbackProgress { return clampFraction(fallbackProgress) }
            return nil
        }()
        let percentage = fraction.map { "\(Int(($0 * 100).rounded()))%" }
        var byteLine: String?
        if let snapshot, let total = snapshot.totalBytes, total > 0 {
            byteLine = byteProgressLine(completedBytes: snapshot.completedBytes, totalBytes: total)
        }
        let timeLeft = isPaused ? nil : snapshot?.estimatedSecondsRemaining.flatMap(timeLeftLabel)
        let pausedStatus = fallbackStatus?.trimmingCharacters(in: .whitespacesAndNewlines)
        let pausedDetail: String
        if let pausedStatus, !pausedStatus.isEmpty,
           pausedStatus.caseInsensitiveCompare("Download paused") != .orderedSame {
            pausedDetail = pausedStatus
        } else {
            pausedDetail = "Resume to finish the download."
        }
        let detail = isPaused ? pausedDetail : (fallbackStatus ?? OnboardingModelDownloadPresentation.downloadContinuation)
        return OnboardingModelDownloadPresentation(
            phase: isPaused ? .paused : .downloading,
            modelName: modelName,
            title: isPaused ? "Download paused" : "Downloading \(modelName)",
            percentageText: percentage,
            fraction: fraction,
            byteProgressLine: byteLine,
            timeLeftLine: timeLeft,
            detailLine: detail,
            primaryActionTitle: isPaused ? "Resume" : nil,
            showsPauseControl: true,
            isPaused: isPaused
        )
    }

    static func clampFraction(_ value: Double) -> Double {
        min(max(value, 0), 1)
    }

    static func byteLabel(_ bytes: Int64) -> String {
        let value = Double(max(bytes, 0))
        if value >= 1_000_000_000 {
            return String(format: "%.1f GB", value / 1_000_000_000)
        }
        if value >= 1_000_000 {
            return "\(Int((value / 1_000_000).rounded())) MB"
        }
        if value >= 1_000 {
            return "\(Int((value / 1_000).rounded())) KB"
        }
        return "\(bytes) B"
    }

    /// One unit after both figures keeps the byte progress line compact, as in "350 of 565 MB".
    static func byteProgressLine(completedBytes: Int64, totalBytes: Int64) -> String? {
        guard totalBytes > 0 else { return nil }
        let completed = Double(max(completedBytes, 0))
        let total = Double(totalBytes)
        if total >= 1_000_000_000 {
            return String(format: "%.1f of %.1f GB", completed / 1_000_000_000, total / 1_000_000_000)
        }
        if total >= 1_000_000 {
            return "\(Int((completed / 1_000_000).rounded())) of \(Int((total / 1_000_000).rounded())) MB"
        }
        if total >= 1_000 {
            return "\(Int((completed / 1_000).rounded())) of \(Int((total / 1_000).rounded())) KB"
        }
        return "\(Int(completed)) of \(Int(total)) B"
    }

    static func timeLeftLabel(_ seconds: Double) -> String? {
        guard seconds.isFinite, seconds >= 0 else { return nil }
        let rounded = Int(seconds.rounded())
        if rounded < 60 {
            return rounded == 1 ? "About 1 second left" : "About \(rounded) seconds left"
        }
        let minutes = Int((seconds / 60).rounded())
        if minutes < 60 {
            return minutes == 1 ? "About 1 minute left" : "About \(minutes) minutes left"
        }
        let hours = Int((seconds / 3_600).rounded())
        return hours == 1 ? "About 1 hour left" : "About \(hours) hours left"
    }

    static let shortcutCaps: [OnboardingShortcutCap] = [
        OnboardingShortcutCap(kind: .commandLeft, glyph: "⌘", name: "command", width: 76),
        OnboardingShortcutCap(kind: .space, glyph: "", name: "", width: 188),
        OnboardingShortcutCap(kind: .commandRight, glyph: "⌘", name: "command", width: 76),
        OnboardingShortcutCap(kind: .option, glyph: "⌥", name: "option", width: 64),
        OnboardingShortcutCap(kind: .control, glyph: "⌃", name: "control", width: 60),
    ]

    /// The same five caps and the same width for the left side of the keyboard.
    static let leftShortcutCaps: [OnboardingShortcutCap] = [
        OnboardingShortcutCap(kind: .function, glyph: "fn", name: "", width: 60),
        OnboardingShortcutCap(kind: .control, glyph: "⌃", name: "control", width: 64),
        OnboardingShortcutCap(kind: .option, glyph: "⌥", name: "option", width: 76),
        OnboardingShortcutCap(kind: .commandLeft, glyph: "⌘", name: "command", width: 76),
        OnboardingShortcutCap(kind: .space, glyph: "", name: "", width: 188),
    ]

    /// The row that holds the key: its side decides the set, and a Shift key takes the outer cap.
    static func shortcutCaps(for keyCode: UInt16?) -> [OnboardingShortcutCap] {
        guard let keyCode else { return shortcutCaps }
        var caps = [55, 56, 58, 59, 63].contains(keyCode) ? leftShortcutCaps : shortcutCaps
        if keyCode == 56 || keyCode == 60 {
            let outer = keyCode == 56 ? 0 : caps.count - 1
            caps[outer] = OnboardingShortcutCap(kind: .shift, glyph: "⇧", name: "shift", width: caps[outer].width)
        }
        return caps
    }

    static let supportedKeyChips = ["fn", "⌃ Control", "⌥ Option", "⇧ Shift", "⌘ Command"]

    /// Prefers a modifier that fills a preview cap, falling back to the first held key.
    static func preferredPreviewKeyCode(in pressedKeyCodes: Set<UInt16>) -> UInt16? {
        let ordered = pressedKeyCodes.sorted()
        return ordered.first { pressedCapIndex(for: $0) != nil } ?? ordered.first
    }

    /// Keeps the tracked modifier codes matching the current flags and holds the shown key
    /// while it stays held, so a combination key press cannot rename a left modifier.
    static func reconciledShortcutPreview(
        pressedKeyCodes: Set<UInt16>,
        previewKeyCode: UInt16?,
        flags: NSEvent.ModifierFlags
    ) -> (pressedKeyCodes: Set<UInt16>, previewKeyCode: UInt16?) {
        let pressed = HotkeyConfig.reconciledModifierKeyCodes(pressedKeyCodes, flags: flags)
        if let previewKeyCode, pressed.contains(previewKeyCode) {
            return (pressed, previewKeyCode)
        }
        return (pressed, preferredPreviewKeyCode(in: pressed))
    }

    /// The cap of the key in the set `shortcutCaps(for:)` draws for it.
    static func pressedCapIndex(for keyCode: UInt16?) -> Int? {
        switch keyCode {
        case 63, 56: return 0
        case 59: return 1
        case 58, 54: return 2
        case 55, 61: return 3
        case 62, 60: return 4
        default: return nil
        }
    }

    static func shortcutKeyName(for keyCode: UInt16?) -> String? {
        guard let keyCode else { return nil }
        // The fn key is written here as its cap and chip write it.
        if keyCode == 63 { return HotkeyConfig.symbolLabel(for: keyCode) }
        return HotkeyConfig.label(for: keyCode)
    }

    /// The name of the current or saved key as one word of a sentence, with its first word
    /// lowered like the words around it. A key cap or a standing label keeps the other form.
    static func sentenceShortcutName(of hotkey: HotkeyConfig) -> String {
        sentenceCasedKeyName(shortcutName(of: hotkey))
    }

    static func sentenceCasedKeyName(_ name: String) -> String {
        guard let first = name.first else { return name }
        return String(first).lowercased() + name.dropFirst()
    }

    /// The name of the current or saved key. A combination and any other key keep their stored label.
    static func shortcutName(of hotkey: HotkeyConfig) -> String {
        guard !hotkey.isCombination, hotkey.keyCode == 63 else { return hotkey.label }
        return shortcutKeyName(for: hotkey.keyCode) ?? hotkey.label
    }

    /// A held key wins over a stored one, so changing the key shows what is being pressed.
    static func shortcutFace(
        previewKeyCode: UInt16?,
        hasCapturedShortcut: Bool,
        hotkey: HotkeyConfig
    ) -> OnboardingShortcutFace {
        if let previewKeyCode {
            return OnboardingShortcutFace(
                phase: .holding,
                title: "Recording shortcut",
                keyName: shortcutKeyName(for: previewKeyCode) ?? hotkey.label,
                detail: "Release to set this key"
            )
        }
        if hasCapturedShortcut {
            return OnboardingShortcutFace(
                phase: .saved,
                title: "Shortcut set",
                keyName: shortcutName(of: hotkey),
                detail: "Press another key to change it"
            )
        }
        return OnboardingShortcutFace(
            phase: .waiting,
            title: "Press the key you want",
            keyName: shortcutName(of: hotkey),
            detail: "Current key"
        )
    }

    static func shortcutCapLabel(for hotkey: HotkeyConfig) -> String {
        if hotkey.isCombination { return hotkey.label }
        if hotkey.keyCode == 63 { return shortcutName(of: hotkey) }
        guard let label = HotkeyConfig.label(for: hotkey.keyCode),
              let symbol = HotkeyConfig.symbolLabel(for: hotkey.keyCode),
              let glyph = symbol.split(separator: " ").last.map(String.init),
              glyph.count == 1, "⌘⌥⌃⇧".contains(glyph) else {
            return HotkeyConfig.label(for: hotkey.keyCode) ?? hotkey.label
        }
        return "\(glyph) \(label)"
    }

    static func practiceSubtitle(for hotkey: HotkeyConfig) -> String {
        if hotkey.isCombination {
            return "Press \(hotkey.label) and say a sentence. Release to finish."
        }
        return "Hold \(sentenceShortcutName(of: hotkey)) and say a sentence. Release the key to finish."
    }

    /// The access step takes the shorter gaps only where the usual ones would push a row under
    /// the fold. Nothing is measured yet on the first pass, which keeps the usual ones.
    static func accessTakesCompactRhythm(regularHeight: CGFloat, availableHeight: CGFloat) -> Bool {
        availableHeight > 0 && regularHeight > availableHeight + 0.5
    }

    static func permissionRows(
        for useCase: OnboardingUseCase,
        useCoreAudioTap: Bool,
        snapshot: OnboardingPermissionSnapshot,
        waitingKinds: Set<OnboardingPermissionRowModel.Kind> = []
    ) -> [OnboardingPermissionRowModel] {
        var kinds: [OnboardingPermissionRowModel.Kind] = [.microphone]
        if useCase.includesDictation {
            kinds.append(.accessibility)
        }
        if useCase.includesMeetings {
            kinds.append(useCoreAudioTap ? .systemAudio : .screenRecording)
        }
        if useCase.includesPushToTalk {
            kinds.append(.inputMonitoring)
        }
        return kinds.map { kind in
            permissionRow(kind: kind, granted: isGranted(kind, in: snapshot), isWaiting: waitingKinds.contains(kind))
        }
    }

    static func permissionRow(
        kind: OnboardingPermissionRowModel.Kind,
        granted: Bool,
        isWaiting: Bool = false
    ) -> OnboardingPermissionRowModel {
        OnboardingPermissionRowModel(
            kind: kind,
            title: permissionTitle(kind),
            purpose: permissionPurpose(kind),
            icon: permissionIcon(kind),
            granted: granted,
            isWaiting: isWaiting
        )
    }

    static func isGranted(
        _ kind: OnboardingPermissionRowModel.Kind,
        in snapshot: OnboardingPermissionSnapshot
    ) -> Bool {
        switch kind {
        case .microphone: return snapshot.microphone
        case .accessibility: return snapshot.accessibility
        case .inputMonitoring: return snapshot.inputMonitoring
        case .systemAudio: return snapshot.systemAudio
        case .screenRecording: return snapshot.screenRecording
        }
    }

    static func permissionTitle(_ kind: OnboardingPermissionRowModel.Kind) -> String {
        switch kind {
        case .microphone: return "Microphone"
        case .accessibility: return "Accessibility"
        case .inputMonitoring: return "Input Monitoring"
        case .systemAudio: return "System Audio"
        case .screenRecording: return "Screen Recording"
        }
    }

    static func permissionPurpose(_ kind: OnboardingPermissionRowModel.Kind) -> String {
        switch kind {
        case .microphone: return "Hear your voice for dictation and meetings."
        case .accessibility: return "Insert dictated text into other apps."
        case .inputMonitoring: return "Notice your dictation shortcut in any app."
        case .systemAudio, .screenRecording: return "Capture other speakers’ audio in calls."
        }
    }

    static func permissionIcon(_ kind: OnboardingPermissionRowModel.Kind) -> String {
        switch kind {
        case .microphone: return "mic"
        case .accessibility: return "figure.stand"
        case .inputMonitoring: return "keyboard"
        case .systemAudio: return "speaker.wave.2"
        case .screenRecording: return "display"
        }
    }

    static let calendarTitle = "Bring in your calendar"
    static let calendarSubtitle = "See upcoming meetings and get a reminder before they start."

    /// macOS asks only once. After a refusal the row leads to System Settings.
    static func calendarAccessRow(granted: Bool, canRequest: Bool, requesting: Bool) -> OnboardingCalendarAccessRow {
        if granted {
            return OnboardingCalendarAccessRow(statusText: "Allowed", granted: true, actionTitle: nil)
        }
        if requesting {
            return OnboardingCalendarAccessRow(statusText: "Waiting for macOS", granted: false, actionTitle: nil)
        }
        return OnboardingCalendarAccessRow(statusText: "Off", granted: false,
                                           actionTitle: canRequest ? "Allow access" : "Open Settings")
    }

    static let meetingSetupOptions = OnboardingMeetingStartChoice.allCases
    static let meetingSetupTitle = "Meeting setup"
    static let meetingSetupRowTitle = "When a call starts"
    static let meetingSetupRowDetail = "Choose when to start taking notes."

    static func practicePresentation(
        phase: OnboardingPracticePhase,
        elapsedSeconds: Int,
        provisionalTranscript: String,
        finalTranscript: String,
        hotkey: HotkeyConfig
    ) -> OnboardingPracticePresentation {
        let capLabel = shortcutCapLabel(for: hotkey)
        let elapsed = formatElapsed(elapsedSeconds)
        switch phase {
        case .idle:
            return OnboardingPracticePresentation(
                phase: phase,
                statusLabel: "Ready",
                elapsedText: elapsed,
                transcript: "",
                heldKeyLabel: capLabel,
                showsHeld: false,
                showsCancel: false,
                showsListeningRow: false,
                canRetry: false,
                canSkip: false,
                discardNotice: Self.discardNotice,
                waveformActive: false
            )
        case .listening:
            return OnboardingPracticePresentation(
                phase: phase,
                statusLabel: "Listening",
                elapsedText: elapsed,
                transcript: provisionalTranscript,
                heldKeyLabel: capLabel,
                showsHeld: true,
                showsCancel: true,
                showsListeningRow: true,
                canRetry: false,
                canSkip: false,
                discardNotice: Self.discardNotice,
                waveformActive: true
            )
        case .processing:
            return OnboardingPracticePresentation(
                phase: phase,
                statusLabel: "Processing",
                elapsedText: elapsed,
                transcript: provisionalTranscript,
                heldKeyLabel: capLabel,
                showsHeld: false,
                showsCancel: true,
                showsListeningRow: false,
                canRetry: false,
                canSkip: false,
                discardNotice: Self.discardNotice,
                waveformActive: false
            )
        case .success(let text):
            let resolved = text.isEmpty ? finalTranscript : text
            return OnboardingPracticePresentation(
                phase: phase,
                statusLabel: "It works",
                elapsedText: elapsed,
                transcript: resolved,
                heldKeyLabel: capLabel,
                showsHeld: false,
                showsCancel: false,
                showsListeningRow: false,
                canRetry: false,
                canSkip: false,
                discardNotice: Self.discardNotice,
                waveformActive: false
            )
        case .unavailable(let message):
            return OnboardingPracticePresentation(
                phase: phase,
                statusLabel: "Unavailable",
                elapsedText: elapsed,
                transcript: message,
                heldKeyLabel: capLabel,
                showsHeld: false,
                showsCancel: false,
                showsListeningRow: false,
                canRetry: true,
                canSkip: true,
                discardNotice: Self.discardNotice,
                waveformActive: false
            )
        case .failure(let message):
            return OnboardingPracticePresentation(
                phase: phase,
                statusLabel: "Error",
                elapsedText: elapsed,
                transcript: message,
                heldKeyLabel: capLabel,
                showsHeld: false,
                showsCancel: false,
                showsListeningRow: false,
                canRetry: true,
                canSkip: true,
                discardNotice: Self.discardNotice,
                waveformActive: false
            )
        }
    }

    static let discardNotice = "This practice recording and transcript won’t be saved."

    static func practiceFooter(for phase: OnboardingPracticePhase) -> OnboardingPracticeFooter {
        switch phase {
        case .idle, .unavailable(_), .failure(_):
            return OnboardingPracticeFooter(label: "Skip test", kind: .secondary)
        case .listening, .processing:
            return OnboardingPracticeFooter(label: "Finish test", kind: .primary)
        case .success(_):
            return OnboardingPracticeFooter(label: "Continue", kind: .primary)
        }
    }

    /// Calendar is optional, so its one forward button is a quiet Skip until access is allowed.
    static func calendarFooter(granted: Bool) -> OnboardingPracticeFooter {
        granted ? OnboardingPracticeFooter(label: "Continue", kind: .primary)
            : OnboardingPracticeFooter(label: "Skip", kind: .secondary)
    }

    /// Whether the Try it card shows the model's download, so its wait has a visible end.
    static func practiceShowsDownload(
        phase: OnboardingPracticePhase,
        modelReady: Bool,
        download: OnboardingModelDownloadPresentation.Phase
    ) -> Bool {
        guard case .unavailable(_) = phase, !modelReady else { return false }
        return download == .downloading || download == .paused
    }

    static func formatElapsed(_ seconds: Int) -> String {
        let clamped = max(seconds, 0)
        return String(format: "%02d:%02d", clamped / 60, clamped % 60)
    }

    static func normalizedPowerLevel(_ power: Float) -> Double {
        guard power.isFinite else { return 0 }
        return min(max((Double(power) + 60) / 60, 0), 1)
    }

    static let fixtureWaveformHeights: [Double] = [
        4, 6, 8, 14, 22, 12, 8, 24, 44, 56, 28, 42, 18, 10, 6, 4, 8, 14, 26, 38,
        22, 14, 10, 18, 34, 52, 60, 44, 26, 34, 14, 8, 4, 6, 4, 6, 10, 22, 18, 8,
        14, 36, 54, 30, 18, 24, 12, 8, 6, 4, 6, 6, 8, 24, 10, 4, 24, 32, 68, 26,
        26, 20, 8, 4, 4, 6, 8, 26, 28, 26, 12, 6, 20, 30, 30, 64, 34, 12, 34, 10,
        10, 4, 4, 4, 6, 6, 24, 14, 4, 14, 26, 66, 28, 12, 28, 10, 4, 6,
    ]

    static func fixtureWaveformLevels() -> [Double] {
        fixtureWaveformHeights.map { min(max($0 / 68, 0), 1) }
    }

    static func finishTitle(name: String) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "You’re ready" : "You’re ready, \(trimmed)"
    }

    /// The closing sentence names the page the main button opens.
    static func finishSubtitle(for useCase: OnboardingUseCase) -> String {
        if useCase.includesMeetings {
            // Only a setup that turned dictation on invites the person to dictate.
            return useCase.includesDictation
                ? "Open Meetings to take notes, or switch to another app and start dictating."
                : "Open Meetings to take notes."
        }
        if useCase.includesDictation {
            return "Switch to any app and start dictating. Your dictations are kept in Dictations."
        }
        return "Record a thought in Dictations."
    }
    static let quickReferenceHeader = "Quick reference"
    static let quickReferenceTrailing = "Shortcuts"

    static func summaryLine(serviceName: String) -> String {
        "\(serviceName) writes summaries"
    }

    static let summaryHint = "Sign in or choose another service in Settings."

    /// The line a closed checklist row shows: its result once done, or what the step waits for.
    /// A skipped step says so in the row, because its card stays one open away.
    static func checklistRowDetail(
        step: TranscriberSetupChecklistStep,
        isDone: Bool,
        isSkipped: Bool,
        modelLabel: String,
        modelIsDownloading: Bool,
        modelDownloadFailed: Bool,
        hotkeyName: String
    ) -> String {
        if isSkipped { return "Skipped" }
        switch step {
        case .speechModel:
            if modelDownloadFailed && !isDone { return "Download failed. Open to retry." }
            if isDone { return "\(modelLabel) is ready. Other models are optional." }
            if modelIsDownloading { return "Downloading \(modelLabel)..." }
            return "\(modelLabel) is not ready yet."
        case .microphone:
            return isDone ? "Microphone access allowed" : "Record your side of the meeting"
        case .tryVoice:
            return isDone ? "Voice test passed" : "Say one sentence to check the microphone"
        case .soundOfCall:
            return isDone ? "Call audio enabled" : "Record the other speakers"
        case .dictationKey:
            return "Hold \(sentenceCasedKeyName(hotkeyName)) to dictate"
        case .writeInApps:
            return isDone ? "Dictation inserts text at the cursor" : "Insert text at the cursor"
        case .calendar:
            return isDone ? "Meeting titles and participants synced" : "Add meeting titles and participants"
        }
    }

    /// The microphone card asks once, with the reason beside the button that asks.
    static let microphoneCardTitle = "Record your voice"
    static let microphoneCardBody = "Transcriber uses the microphone to write down your side of the meeting. Your audio stays on this Mac."
    static let microphoneCardHint = "When macOS asks for microphone access, choose Allow."
    static let microphoneRefusedMessage = "Microphone access was refused. Open Settings to turn it on, or skip this step."

    static func modelReadyLine(for option: BackendOption) -> String {
        "\(option.label) is ready on this Mac."
    }

    static func quickReferenceRows(
        for useCase: OnboardingUseCase,
        hotkey: HotkeyConfig
    ) -> [OnboardingQuickReferenceRow] {
        var rows: [OnboardingQuickReferenceRow] = []
        if useCase.includesPushToTalk {
            // Without dictation the same key records a note and pastes nothing.
            let pastes = useCase.includesDictation
            rows.append(OnboardingQuickReferenceRow(
                kind: .dictate,
                icon: "keyboard",
                title: pastes ? "Dictate into any app" : "Record a thought",
                detail: pastes ? "Hold to speak, then release to paste." : "Hold to speak, then find it in Dictations.",
                hint: "Hold",
                capLabel: shortcutCapLabel(for: hotkey),
                shortcut: nil
            ))
        }
        if useCase.includesMeetings {
            let join = MeetingsBottomEdge.todayShortcut
            let ask = MeetingsBottomEdge.askShortcut
            let actions = MeetingsBottomEdge.actionsShortcut
            rows.append(OnboardingQuickReferenceRow(
                kind: .joinAndTranscribe,
                icon: "person.2",
                title: "Join and transcribe",
                detail: "Start your next scheduled meeting.",
                hint: nil,
                capLabel: join.glyphs.joined(separator: " "),
                shortcut: join
            ))
            rows.append(OnboardingQuickReferenceRow(
                kind: .askAboutMeeting,
                icon: "text.bubble",
                title: "Ask about a meeting",
                detail: "Find answers in the transcript.",
                hint: nil,
                capLabel: ask.glyphs.joined(separator: " "),
                shortcut: ask
            ))
            rows.append(OnboardingQuickReferenceRow(
                kind: .openActions,
                icon: "ellipsis",
                title: "Open actions",
                detail: "See what you can do on the current page.",
                hint: nil,
                capLabel: actions.glyphs.joined(separator: " "),
                shortcut: actions
            ))
        }
        return rows
    }

    /// The reason a model outside the live families and Apple Speech cannot run the voice test.
    static let voiceTestUnsupportedMessage = "This model cannot run the voice test. Choose a live model in the Speech model step."

    /// The reason the voice test names when the microphone step has not allowed it yet.
    static let voiceTestMicrophoneMissingMessage = "Microphone access is needed for the voice test. Open the Microphone step to allow it."
}

// MARK: - 11. VOICE TEST SENTENCES

/// One plain sentence per language a supported model can be set to, keyed by language code.
/// Automatic detection reads the English sentence, because the person still has to say one.
enum VoiceTestSentences {
    static func code(backend: BackendOption, config: AppConfig) -> String {
        if BackendOption.whisperFamily.contains(backend) {
            return config.resolvedWhisperLanguage.rawValue
        }
        if BackendOption.bodhanFamily.contains(backend) {
            return config.resolvedBodhanLanguage.rawValue
        }
        if backend.backend == "apple-speech" {
            return config.resolvedAppleSpeechLanguage
        }
        return config.resolvedParakeetLanguage.rawValue
    }

    static func sentence(forCode code: String) -> String {
        let lowered = code.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let language = lowered.split(whereSeparator: { $0 == "-" || $0 == "_" }).first.map(String.init) ?? lowered
        if language.isEmpty || language == "auto" || language == "system" {
            return sentences["en"] ?? ""
        }
        return sentences[language] ?? sentences["en"] ?? ""
    }

    static let sentences: [String: String] = [
        "af": "Avery stuur Vrydag die notas vir Jordan.",
        "am": "አቨሪ ማስታወሻዎቹን ለጆርዳን አርብ ዕለት ይልካል።",
        "ar": "ترسل أفيري الملاحظات إلى جوردان يوم الجمعة.",
        "as": "এভাৰীয়ে শুকুৰবাৰে জৰ্ডানলৈ টোকা পঠায়।",
        "az": "Avery cümə günü qeydləri Jordana göndərir.",
        "ba": "Эйвери йома көндө яҙмаларҙы Джорданға ебәрә.",
        "be": "Эйверы дасылае нататкі Джордану ў пятніцу.",
        "bg": "Ейвъри изпраща бележки на Джордан в петък.",
        "bhb": "एवरी शुक्रवारे जोर्डनने नोट मोकले छे।",
        "bho": "एवरी शुक्र के जोर्डन के नोट भेजत बा।",
        "bgc": "एवरी शुक्रवार ने जोर्डन ने नोट भेजै सै।",
        "bo": "ཨེ་ཝེ་རིསི་བཟའ་ཉིན་ལ་ཇོར་དན་ལ་དྲན་རྟེན་བཏང་ཡོད།",
        "br": "Avery a gas an notennoù da Jordan d'ar Gwener.",
        "bn": "অ্যাভেরি শুক্রবারে জর্ডানকে নোট পাঠায়।",
        "bs": "Avery šalje bilješke Jordanu u petak.",
        "brx": "एभरी शुक्रबाराव जर्दननो थांखि हरबायो।",
        "ca": "L'Avery envia les notes a Jordan el divendres.",
        "cs": "Avery posílá poznámky Jordanovi v pátek.",
        "cy": "Mae Avery yn anfon y nodiadau at Jordan ddydd Gwener.",
        "da": "Avery sender noterne til Jordan om fredagen.",
        "de": "Avery sendet die Notizen am Freitag an Jordan.",
        "doi": "ऐवरी शुक्रवार की जॉर्डन गी नोट्स भेजदी ऐ।",
        "el": "Η Έιβερι στέλνει τις σημειώσεις στον Τζόρνταν την Παρασκευή.",
        "en": "Avery sends the notes to Jordan on Friday.",
        "es": "Avery envía las notas a Jordan el viernes.",
        "et": "Avery saadab märkmed Jordanile reedel.",
        "eu": "Averyk ostiraleko oharrak Jordani bidaltzen dizkio.",
        "fa": "ایوری روز جمعه یادداشت‌ها را برای جردن ارسال می‌کند.",
        "fi": "Avery lähettää muistiinpanot Jordanille perjantaina.",
        "fo": "Avery sendir seðlarnar til Jordanar fríggjadag.",
        "fr": "Avery envoie les notes à Jordan vendredi.",
        "gl": "Avery envía as notas a Jordan o venres.",
        "gu": "એવરી શુક્રવારે જોર્ડનને નોંધો મોકલે છે.",
        "ha": "Avery na aika rubuce-rubucen ga Jordan a ranar Juma'a.",
        "haw": "Hoʻouna ʻo Avery i nā memo iā Jordan i ka Pōʻalima.",
        "he": "אייברי שולחת את ההערות לג׳ורדן ביום שישי.",
        "hi": "एवरी शुक्रवार को जॉर्डन को नोट्स भेजती है।",
        "hne": "एवरी सुक्रवार के जोर्डन ला नोट भेजथे।",
        "hr": "Avery šalje bilješke Jordanu u petak.",
        "ht": "Avery voye nòt yo bay Jordan vandredi.",
        "hu": "Avery pénteken elküldi a jegyzeteket Jordannak.",
        "hy": "Էյվերին Ջորդանին նոտաներ է ուղարկում ուրբաթ օրը։",
        "id": "Avery mengirim catatan ke Jordan pada hari Jumat.",
        "is": "Avery sendir glósurnar til Jordan á föstudag.",
        "it": "Avery invia gli appunti a Jordan venerdì.",
        "ja": "エイブリーは金曜日にジョーダンにメモを送ります。",
        "jw": "Avery ngirim cathetan menyang Jordan ing dina Jumuah.",
        "ka": "ეივერი პარასკევს შენიშვნებს ჯორდანს უგზავნის.",
        "kk": "Эйвери жұма күні жазбаларды Джорданға жібереді.",
        "km": "អាវេរីផ្ញើកំណត់ចំណាំទៅចូរដិននៅថ្ងៃសុក្រ។",
        "kn": "ಏವರಿ ಶುಕ್ರವಾರ ಜೋರ್ಡನ್‌ಗೆ ಟಿಪ್ಪಣಿಗಳನ್ನು ಕಳುಹಿಸುತ್ತಾರೆ.",
        "ko": "에이버리는 금요일에 조던에게 메모를 보냅니다.",
        "kok": "एव्हरी शुक्रारा जोर्डनाक नोटा धाडटा।",
        "ks": "एवरी जुम्मेवारे जोर्डनस नोट्स भेजान छु।",
        "la": "Avery notas ad Jordanem die Veneris mittit.",
        "lb": "Avery schéckt d'Notizen freides un de Jordan.",
        "ln": "Avery abotela buku ya Jordan na mukolo ya mitano.",
        "lo": "ເອເວີຣີສົ່ງບັນທຶກໃຫ້ຈໍແດນໃນວັນສຸກ",
        "lt": "Avery siunčia užrašus Jordanui penktadienį.",
        "lv": "Avery nosūta piezīmes Jordanam piektdien.",
        "mai": "एवरी शुक्रके जॉर्डन के नोट पठबैत अछि।",
        "mg": "Mandefa ny naoty ho an'i Jordan i Avery amin'ny zoma.",
        "mi": "Ka tukuna e Avery ngā tuhinga ki a Jordan i te Rāmere.",
        "mk": "Ејвери во петок ѝ ги праќа белешките на Џордан.",
        "ml": "ഏവരി വെള്ളിയാഴ്ച ജോർദനു കുറിപ്പുകൾ അയയ്ക്കുന്നു.",
        "mn": "Эйвери баасан гарагт Жорданд тэмдэглэл илгээдэг.",
        "mni": "ꯑꯦꯚꯔꯤ ꯁꯨꯛꯀꯨꯔꯕꯥꯔꯗꯥ ꯖꯣꯔꯗꯅꯗꯥ ꯅꯣꯠꯁꯤꯡ ꯊꯥꯔꯀꯀꯅꯤ꯫",
        "mr": "एव्हरी शुक्रवारी जॉर्डनला नोट्स पाठवते.",
        "ms": "Avery menghantar nota kepada Jordan pada hari Jumaat.",
        "mt": "Avery jibgħat in-noti lil Jordan nhar il-Ġimgħa.",
        "my": "အဲဗရီက သောကြာနေ့တွင် ဂျော်ဒန်ထံ မှတ်စုများကို ပို့သည်။",
        "ne": "एभरी शुक्रबार जोर्डनलाई नोटस पठाउँछ।",
        "nl": "Avery stuurt de notities op vrijdag naar Jordan.",
        "nn": "Avery sender notata til Jordan på fredag.",
        "no": "Avery sender notatene til Jordan på fredag.",
        "oc": "Avery manda las nòtas a Jordan lo divendre.",
        "or": "ଏଭରି ଶୁକ୍ରବାର ଜର୍ଡନଙ୍କୁ ନୋଟ୍ ପଠାଇଥାଏ।",
        "pa": "ਐਵਰੀ ਸ਼ੁੱਕਰਵਾਰ ਨੂੰ ਜਾਰਡਨ ਨੂੰ ਨੋਟਸ ਭੇਜਦੀ ਹੈ।",
        "pl": "Avery wysyła notatki do Jordana w piątek.",
        "ps": "ایوری د جمعې په ورځ یادښتونه جورډن ته لیږي۔",
        "pt": "Avery envia as notas para Jordan na sexta-feira.",
        "ro": "Avery îi trimite notițele lui Jordan vineri.",
        "ru": "Эйвери отправляет заметки Джордану в пятницу.",
        "sa": "एवरी शुक्रवासरे जॉर्डनाय टिप्पणीं प्रेषयति।",
        "sat": "ᱮᱵᱦᱨᱤ ᱥᱩᱠᱨᱚᱵᱟᱨ ᱨᱮ ᱡᱚᱨᱰᱟᱱ ᱴᱷᱮᱱ ᱱᱳᱴ ᱮ ᱦᱚᱨᱟᱜᱼᱟ᱾",
        "sd": "ايوري جمعي تي جارڊن کي نوٽس موڪلي ٿي۔",
        "si": "ඇවරී සිකුරාදා ජෝර්ඩන් වෙත සටහන් යවයි.",
        "sk": "Avery posiela poznámky Jordanovi v piatok.",
        "sl": "Avery pošilja zapiske Jordanu v petek.",
        "sn": "Avery anotumira manotsi kuna Jordan neChishanu.",
        "so": "Avery waxay Jimcaha u dirtaa qoraallada Jordan.",
        "sq": "Avery i dërgon shënimet Jordanit të premten.",
        "sr": "Ејвери шаље забелешке Џордану у петак.",
        "su": "Avery ngirimkeun catetan ka Jordan poé Jumaah.",
        "sv": "Avery skickar anteckningarna till Jordan på fredag.",
        "sw": "Avery anawatuma madokezo kwa Jordan siku ya Ijumaa.",
        "ta": "ஏவரி வெள்ளிக்கிழமை ஜோர்டனுக்கு குறிப்புகளை அனுப்புகிறார்.",
        "te": "ఏవరీ శుక్రవారం జోర్డాన్‌కు నోట్స్ పంపుతుంది.",
        "tg": "Эйвери рӯзи ҷумъа ёддоштҳоро ба Ҷордан мефиристад.",
        "th": "เอเวอรี่ส่งโน้ตให้จอร์แดนในวันศุกร์",
        "tk": "Avery jumma güni bellikleri Jordan'a iberýär.",
        "tl": "Ipinapadala ni Avery ang mga tala kay Jordan sa Biyernes.",
        "tr": "Avery notları cuma günü Jordan'a gönderir.",
        "tt": "Эвери җомга көнне язмаларны Джорданга җибәрә.",
        "uk": "Ейвері надсилає нотатки Джордану в п'ятницю.",
        "ur": "ایوری جمعہ کو جورڈن کو نوٹس بھیجتی ہے۔",
        "uz": "Eyvri juma kuni yozuvlarni Jordanga yuboradi.",
        "vi": "Avery gửi ghi chú cho Jordan vào Thứ Sáu.",
        "yi": "אברי שיקט די נאטיצן צו דזשארדאן פרייטאג.",
        "yo": "Avery n fi awọn akọsilẹ ranṣẹ sí Jordan ní ọjọ́ Ẹtì.",
        "yue": "艾弗里星期五把筆記送給佐敦。",
        "zh": "艾弗里星期五把笔记发给乔丹。",
    ]
}
