// ───────────────────────────────────────────────────────────────
// MODULE: Controller External Services
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import CoreAudio
import Foundation
import TranscriberCore

/// The normal app keeps its existing services. Debug's isolated session selects the stand-ins
/// in this one factory before any stored controller property is initialized. The members that
/// touch MainActor-isolated types carry that isolation themselves, so the init's default
/// parameters stay referenceable from their nonisolated context.
enum ControllerExternalServices {
    static var calendarReader: CalendarReader {
        #if DEBUG
        if BotSafetyCore.isActive { return BotControllerStandIns.calendarReader }
        #endif
        return .eventKit
    }

    static var calendarMonitor: CalendarMonitor {
        #if DEBUG
        if BotSafetyCore.isActive { return BotControllerStandIns.calendarMonitor }
        #endif
        return CalendarMonitor()
    }

    static var calendarAccountStore: CalendarAccountStore {
        #if DEBUG
        if BotSafetyCore.isActive { return CalendarAccountStore(defaults: nil, initialAccounts: []) }
        #endif
        return .shared
    }

    static var calendarWriteConsentStore: CalendarWriteConsentStore {
        #if DEBUG
        if BotSafetyCore.isActive { return CalendarWriteConsentStore(defaults: nil) }
        #endif
        return .shared
    }

    static var calendarHTTPTransport: CalendarHTTPTransport {
        #if DEBUG
        if BotSafetyCore.isActive { return BotControllerStandIns.calendarHTTPTransport }
        #endif
        return CalendarHTTP.urlSession
    }

    static var calendarAccountFetcher: CalendarAccountLoop.AccountFetcher? {
        #if DEBUG
        if BotSafetyCore.isActive { return BotControllerStandIns.calendarAccountFetcher }
        #endif
        return nil
    }

    static var calendarEventLookup: (@MainActor (CalendarAccount, UnifiedCalendarEvent) async throws -> UnifiedCalendarEvent?)? {
        #if DEBUG
        if BotSafetyCore.isActive { return BotControllerStandIns.calendarEventLookup }
        #endif
        return nil
    }

    static var meetingHookDispatcher: MeetingHookDispatching {
        #if DEBUG
        if BotSafetyCore.isActive { return BotControllerStandIns.hookDispatcher }
        #endif
        return MeetingHookRunner()
    }

    static var meetingMarkdownAutoExporter: MeetingMarkdownAutoExporting {
        #if DEBUG
        if BotSafetyCore.isActive { return BotControllerStandIns.autoExporter }
        #endif
        return MeetingMarkdownAutoExporter()
    }

    static var launchAtLoginManager: LaunchAtLoginManaging {
        #if DEBUG
        if BotSafetyCore.isActive { return BotControllerStandIns.launchAtLoginManager }
        #endif
        return SystemLaunchAtLoginManager()
    }

    static var audioDuckingController: AudioDuckingManaging {
        #if DEBUG
        if BotSafetyCore.isActive { return BotControllerStandIns.audioDuckingController }
        #endif
        return AudioDuckingController()
    }

    static var dictationAudioRoutingController: DictationAudioRouting {
        #if DEBUG
        if BotSafetyCore.isActive { return BotControllerStandIns.audioRoutingController }
        #endif
        return DictationAudioRouteController()
    }

    static var dictationRecorder: RouteAwareDictationRecorder {
        #if DEBUG
        if BotSafetyCore.isActive { return BotControllerStandIns.dictationRecorder }
        #endif
        return RouteAwareDictationRecorder()
    }

    static var computerUseRecorder: RouteAwareDictationRecorder {
        #if DEBUG
        if BotSafetyCore.isActive { return BotControllerStandIns.dictationRecorder }
        #endif
        return RouteAwareDictationRecorder()
    }

    static var downloadedBackendOptions: () -> [BackendOption] {
        #if DEBUG
        if BotSafetyCore.isActive { return { [] } }
        #endif
        return { BackendOption.downloaded }
    }

    static var hotkeyMonitor: HotkeyMonitor {
        HotkeyMonitor()
    }

    @MainActor
    static func makeIndicator(configStore: ConfigStore) -> FloatingIndicatorController {
        #if DEBUG
        if BotSafetyCore.isActive { return BotControllerStandIns.makeIndicator(configStore: configStore) }
        #endif
        return FloatingIndicatorController(configStore: configStore)
    }

    @MainActor
    static func attachIndicator(_ indicator: FloatingIndicatorController) {
        #if DEBUG
        if BotSafetyCore.isActive { return }
        #endif
        ComputerUseCursorOverlay.shared.attachIndicator(indicator)
    }

    static var openMeetingURL: (URL) -> Void {
        #if DEBUG
        if BotSafetyCore.isActive {
            return { url in
                BotSafetyGate.record(.link, url.absoluteString,
                                     action: "would open \(url.absoluteString); no browser was opened",
                                     refused: false)
            }
        }
        #endif
        return { NSWorkspace.shared.open($0) }
    }

    static var openCalendarPrivacy: () -> Void {
        #if DEBUG
        if BotSafetyCore.isActive {
            return {
                BotSafetyGate.record(.systemSettings, "calendar privacy",
                                     action: "would open System Settings for calendar privacy; no pane was opened",
                                     refused: false)
            }
        }
        #endif
        return { @MainActor in CalendarIntegration.openPrivacy() }
    }

    static var microsoftCalendarConfiguredProvider: () -> Bool {
        #if DEBUG
        if BotSafetyCore.isActive { return { false } }
        #endif
        return { MicrosoftCalendarAuthSettings.load().isConfigured }
    }

    static var microsoftCalendarClientIDProvider: () -> String {
        #if DEBUG
        if BotSafetyCore.isActive { return { "" } }
        #endif
        return { MicrosoftCalendarAuthSettings.load().clientID }
    }

    static func refuseControllerStart() -> Bool {
        #if DEBUG
        if BotSafetyCore.isActive {
            BotSafetyGate.record(.globalShortcuts, "controller start",
                                 action: "would start global shortcuts, login items, notifications and sync; refused in bot mode")
            return true
        }
        #endif
        return false
    }

    static func refuseMeetingStart(title: String) -> Bool {
        #if DEBUG
        if BotSafetyCore.isActive {
            BotSafetyGate.record(.recording, title,
                                 action: "would start meeting \(title); no recorder or microphone was started")
            return true
        }
        #endif
        return false
    }

    static func refuseDictationStart() -> Bool {
        #if DEBUG
        if BotSafetyCore.isActive {
            BotSafetyGate.record(.dictation, "dictation start",
                                 action: "would start dictation; no microphone was opened")
            return true
        }
        #endif
        return false
    }

    static func refuseScreenCapture() -> Bool {
        #if DEBUG
        if BotSafetyCore.isActive {
            BotSafetyGate.record(.screenCapture, "screen recording",
                                 action: "would start screen capture; no screen stream was created")
            return true
        }
        #endif
        return false
    }
}

#if DEBUG
// MARK: - Stand-ins

private final class BotDictationRecorder: DictationAudioRecording {
    var preferredInputDeviceID: AudioObjectID?
    var keepsAudioGraphWarm = false
    var onFirstCapturedAudioBuffer: ((Date) -> Void)?
    var onFirstSpeechDetected: ((Date) -> Void)?
    var onNoAudioTimeout: ((Date) -> Void)?
    var onRecordingFailed: ((Error, UUID) -> Void)?
    var onLatencyEvent: ((String, Date) -> Void)?
    var onAudioBuffer: (([Float]) -> Void)?

    func prepare() throws { throw BotSafetyCore.refuse(.microphone, "prepare") }
    func beginExplicitWarmup(preferredInputDeviceID: AudioObjectID?) {
        _ = BotSafetyCore.record(.microphone, "warmup", refused: true)
    }
    func warmUp(preferredInputDeviceID: AudioObjectID?) throws {
        throw BotSafetyCore.refuse(.microphone, "warmUp")
    }
    func activateWarmEngine(preferredInputDeviceID: AudioObjectID?) throws {
        throw BotSafetyCore.refuse(.microphone, "activateWarmEngine")
    }
    func coolDown() {}
    func start() throws -> UUID { throw BotSafetyCore.refuse(.microphone, "start") }
    func stop() -> URL? { nil }
    func cancel() {}
    func currentPower() -> Float { -160 }
}

private final class BotAudioRouting: DictationAudioRouting {
    var onPreferredInputDeviceChanged: ((AudioObjectID?) -> Void)?
    var onMeetingPreferredInputDeviceChanged: ((AudioObjectID?) -> Void)?
    var selectedInputDeviceUID: String?
    var selectedMeetingInputDeviceUID: String?

    func refreshRouteCache() { _ = BotSafetyCore.record(.microphone, "route refresh", refused: true) }
    func preferredInputDeviceIDForDictation() -> AudioObjectID? { nil }
    func preferredInputDeviceIDForMeeting() -> AudioObjectID? { nil }
    func cachedPreferredInputDeviceIDForDictation() -> AudioObjectID? { nil }
    func availableInputDevices() -> [AudioInputDeviceInfo] { [] }
    func cachedAvailableInputDevices() -> [AudioInputDeviceInfo] { [] }
    func isDefaultOutputHeadphoneLike() -> Bool { false }
    func currentOutputRouteKindForDebug() -> AudioOutputRouteKind { .unknown }
    func currentRouteDebugDescription() -> String { "invented route" }
    func systemDefaultInputIsBuiltInForDictation() -> Bool { false }
    func refreshRouteAfterDictationSession() {}
}

private final class BotAudioDucking: AudioDuckingManaging {
    func beginDictationDucking(enabled: Bool) {
        _ = BotSafetyCore.record(.systemAudio, "ducking", refused: true)
    }
    func ensureCurrentDefaultDucked() {
        _ = BotSafetyCore.record(.systemAudio, "ducking", refused: true)
    }
    func restoreDictationDucking(completion: (() -> Void)?) { completion?() }
}

private final class BotLaunchAtLogin: LaunchAtLoginManaging {
    var registrationState: LaunchAtLoginRegistrationState { .disabled }
    func setEnabled(_ enabled: Bool) throws {
        throw BotSafetyCore.refuse(.loginItems, "setEnabled",
                                   reason: "Login items are refused in bot mode; no registration was changed.")
    }
    func openSystemSettingsLoginItems() {
        _ = BotSafetyCore.record(.systemSettings, "login items", refused: false)
    }
}

private final class BotHookDispatcher: MeetingHookDispatching {
    func dispatchCompletedMeetingHook(meetingID: Int64, completedAt: Date,
                                      details: MeetingHookDetails?, config: AppConfig) {
        _ = BotSafetyCore.record(.hook, "completed meeting \(meetingID)", refused: true)
    }
}

private final class BotAutoExporter: MeetingMarkdownAutoExporting {
    func earlierExport(meetingID: Int64) -> URL? { nil }
    func exportIfConfigured(meeting: MeetingRecord, config: AppConfig) {
        _ = BotSafetyCore.record(.export, "meeting \(meeting.id)", refused: true)
    }
    func exportIfConfigured(meeting: MeetingRecord, config: AppConfig, speakerNames: [String: String]) {
        exportIfConfigured(meeting: meeting, config: config)
    }
    func recordMeetingLookupFailure(meetingID: Int64, error: Error?) {
        _ = BotSafetyCore.record(.export, "lookup \(meetingID)", refused: true)
    }
}

private final class BotFloatingPanel: InteractiveFloatingPanel {
    override func orderFront(_ sender: Any?) {
        _ = BotSafetyCore.record(.menuBar, "floating panel", refused: true)
    }
    override func makeKeyAndOrderFront(_ sender: Any?) {
        _ = BotSafetyCore.record(.menuBar, "floating panel", refused: true)
    }
}

enum BotControllerStandIns {
    static var dictationRecorder: RouteAwareDictationRecorder {
        RouteAwareDictationRecorder(systemDefaultRecorder: BotDictationRecorder(),
                                    appScopedRecorder: BotDictationRecorder())
    }

    static var audioRoutingController: DictationAudioRouting { BotAudioRouting() }
    static var audioDuckingController: AudioDuckingManaging { BotAudioDucking() }
    static var launchAtLoginManager: LaunchAtLoginManaging { BotLaunchAtLogin() }
    static var hookDispatcher: MeetingHookDispatching { BotHookDispatcher() }
    static var autoExporter: MeetingMarkdownAutoExporting { BotAutoExporter() }

    static var calendarMonitor: CalendarMonitor {
        CalendarMonitor(store: nil, authorizationStatus: { .notDetermined }, requestAccess: { completion in
            _ = BotSafetyCore.record(.calendarRead, "request access", refused: true)
            completion(false, nil)
        }, notificationCenter: NotificationCenter())
    }

    static var calendarReader: CalendarReader {
        // Dated against the session's own clock, so the event falls inside the day and week the
        // page shows wherever the session runs; the invented URL below is what join would open.
        let start = Date().addingTimeInterval(3_600)
        let event = UnifiedCalendarEvent(
            id: "invented-calendar-event", title: "Invented calendar event",
            startDate: start, endDate: start.addingTimeInterval(1_800),
            isAllDay: false, source: .eventKit,
            meetingURL: URL(string: "https://invented.invalid/meeting"))
        let calendar = AvailableCalendar(id: "invented-calendar", title: "Invented calendar",
                                         sourceTitle: "Invented", colorHex: nil, typeLabel: "Local")
        return CalendarReader(
            availableCalendars: { [calendar] },
            upcomingEvents: { _, _, _, _ in [event] },
            currentEvents: { missing, _ in missing },
            eventsInRange: { _, _ in [event] },
            accessStatus: { .notDetermined },
            requestAccess: {
                _ = BotSafetyCore.record(.calendarRead, "request access", refused: true)
                return false
            })
    }

    static var calendarHTTPTransport: CalendarHTTPTransport {
        { request in
            let url = request.url?.absoluteString ?? "calendar request"
            let host = request.url?.host?.lowercased() ?? ""
            let kind: BotSafetyKind = host.contains("google") ? .google
                : host.contains("microsoft") || host.contains("graph") ? .microsoft : .network
            throw BotSafetyCore.refuse(kind, url,
                                       reason: "Calendar network access is refused in bot mode; no request was sent.")
        }
    }

    static var calendarAccountFetcher: CalendarAccountLoop.AccountFetcher {
        { account, _, _ in
            _ = BotSafetyCore.record(account.provider == .google ? .google : .microsoft,
                                     "account read", refused: false)
            return CalendarAccountFetchResult()
        }
    }

    static var calendarEventLookup: @MainActor (CalendarAccount, UnifiedCalendarEvent) async throws -> UnifiedCalendarEvent? {
        { _, event in
            _ = BotSafetyCore.record(.calendarRead, event.id, refused: false)
            return event
        }
    }

    @MainActor
    static func makeIndicator(configStore: ConfigStore) -> FloatingIndicatorController {
        let notch = NotchIndicatorController(resolveGeometry: { _ in nil }, pointerLocation: { .zero })
        return FloatingIndicatorController(
            configStore: configStore,
            pointerLocation: { .zero },
            notchIndicator: notch,
            makePanel: { rect in
                let panel = BotFloatingPanel(contentRect: rect, styleMask: .borderless,
                                             backing: .buffered, defer: false)
                panel.alphaValue = 0
                panel.setFrameOrigin(NSPoint(x: -100_000, y: -100_000))
                return panel
            })
    }
}
#endif
