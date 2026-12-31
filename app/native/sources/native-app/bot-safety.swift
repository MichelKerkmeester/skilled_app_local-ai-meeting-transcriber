// ───────────────────────────────────────────────────────────────
// MODULE: Bot Safety
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// External effects in bot mode are recorded as invented descriptions, never performed.
// The gate installs one choke point per kind before the application object exists; every
// selector below was probed on this macOS to exist and to intercept Swift callers.
#if DEBUG
import AppKit
import Foundation
import ObjectiveC
import TranscriberCore

// MARK: - 1. CLICK DECISIONS
enum BotClickDecision: Equatable {
    case allow
    case standIn(BotSafetyEvent)
    case refuse(BotSafetyEvent)
}

// MARK: - 2. INSTALL STATE
private final class BotSafetyInstallState: @unchecked Sendable {
    private let lock = NSLock()
    private var installed = false

    var isInstalled: Bool {
        lock.lock()
        defer { lock.unlock() }
        return installed
    }

    func markInstalled() {
        lock.lock()
        installed = true
        lock.unlock()
    }
}

// MARK: - 3. GATE
enum BotSafetyGate {
    private static let installState = BotSafetyInstallState()

    /// Install the process-wide backstops before the application object or controller exists.
    /// A missing selector is a failed start, not a silent fall-back to the real API.
    /// Process is deliberately not swizzled: its run() is a Swift overlay that never messages
    /// the Objective-C runtime, so the shell choke point sits at the call sites instead.
    static func install() throws {
        guard !installState.isInstalled else { return }
        URLProtocol.registerClass(BotURLProtocol.self)
        try swizzle(NSWorkspace.self, "openURL:", "bot_openURL:")
        try swizzle(NSWorkspace.self, "openFile:", "bot_openFile:")
        try swizzle(NSWorkspace.self, "activateFileViewerSelectingURLs:", "bot_activateFileViewerSelectingURLs:")
        try swizzle(NSWorkspace.self, "selectFile:inFileViewerRootedAtPath:", "bot_selectFile:inFileViewerRootedAtPath:")
        try swizzle(NSWorkspace.self, "openApplicationAtURL:configuration:completionHandler:",
                    "bot_openApplicationAtURL:configuration:completionHandler:")
        try swizzle(NSPasteboard.self, "clearContents", "bot_clearContents")
        try swizzle(NSPasteboard.self, "setString:forType:", "bot_setString:forType:")
        try swizzle(NSPasteboard.self, "stringForType:", "bot_stringForType:")
        try swizzle(NSPasteboard.self, "dataForType:", "bot_dataForType:")
        try swizzle(NSPasteboard.self, "setData:forType:", "bot_setData:forType:")
        try swizzle(NSPasteboard.self, "changeCount", "bot_changeCount")
        try swizzle(NSPasteboard.self, "prepareForNewContentsWithOptions:", "bot_prepareForNewContentsWithOptions:")
        try swizzle(NSPasteboard.self, "writeObjects:", "bot_writeObjects:")
        try swizzle(NSSavePanel.self, "runModal", "bot_runModal")
        try swizzle(NSSavePanel.self, "beginWithCompletionHandler:", "bot_beginWithCompletionHandler:")
        try swizzle(NSAlert.self, "runModal", "bot_runModal")
        installState.markInstalled()
    }

    private static func swizzle(_ type: AnyClass, _ original: String, _ replacement: String) throws {
        guard let before = class_getInstanceMethod(type, NSSelectorFromString(original)),
              let after = class_getInstanceMethod(type, NSSelectorFromString(replacement)) else {
            throw BotSafetyError(kind: .unknown,
                                 message: "The bot safety choke point \(original) is unavailable; the session refuses to start.")
        }
        method_exchangeImplementations(before, after)
    }

    static func record(_ kind: BotSafetyKind, _ detail: String, action: String? = nil,
                       refused: Bool = true) -> BotSafetyEvent {
        BotSafetyCore.record(kind, detail, action: action, refused: refused)
    }

    static func standIn(_ kind: BotSafetyKind, _ detail: String, action: String? = nil) -> BotClickDecision {
        .standIn(BotSafetyEvent(kind: kind, detail: detail,
                                action: action ?? "would \(detail)", refused: false))
    }

    static func refusal(_ kind: BotSafetyKind, _ detail: String, reason: String? = nil) -> BotClickDecision {
        let message = reason ?? "Bot mode refuses \(kind.rawValue): \(detail). Nothing external was touched."
        return .refuse(BotSafetyEvent(kind: kind, detail: detail, action: message, refused: true))
    }

    /// The default for a kind without a specific stand-in is refusal. Only these kinds have a
    /// recording stand-in; every other external effect stays refused until its own stand-in exists.
    static func decision(for kind: BotSafetyKind, detail: String, action: String? = nil) -> BotClickDecision {
        switch kind {
        case .link, .browser, .systemSettings, .clipboard, .paste, .notification, .terminal:
            return standIn(kind, detail, action: action)
        default:
            return refusal(kind, detail, reason: action)
        }
    }

    /// Classify before looking for a press route. Unknown controls refuse too: a new control
    /// must not inherit permission to reach the world merely because it has no catalog entry yet.
    static func decision(identifier: String, label: String? = nil, value: String? = nil) -> BotClickDecision {
        let identifier = identifier.trimmingCharacters(in: .whitespacesAndNewlines)
        let label = label?.trimmingCharacters(in: .whitespacesAndNewlines)
        let value = value?.trimmingCharacters(in: .whitespacesAndNewlines)
        let lower = [identifier, label, value].compactMap { $0 }.joined(separator: " ").lowercased()
        if identifier == "dashboard.sidebar.toggle" || identifier == "probe.ask" {
            return .allow
        }
        if identifier.hasPrefix("Invented meeting") || identifier.hasPrefix("Invented folder")
            || label?.hasPrefix("Invented meeting") == true || label?.hasPrefix("Invented folder") == true {
            return .allow
        }
        if lower.contains("applescript") || lower.contains("apple script") {
            return refusal(.appleScript, identifier, reason: "AppleScript and browser automation are refused in bot mode; no script ran.")
        }
        if lower.contains("startmeeting") || lower.contains("start meeting")
            || lower.contains("startrecording") || lower.contains("start recording")
            || lower.contains("transcribe only") || lower.contains("join & transcribe")
            || lower.contains("record screen") || lower.contains("start screen recording") {
            return refusal(.recording, identifier, reason: "Starting a meeting or recording is refused in bot mode; no recorder or microphone was started.")
        }
        if lower.contains("screen recording") || lower.contains("screen capture")
            || lower.contains("screen source") {
            return refusal(.screenCapture, identifier, reason: "Screen capture is refused in bot mode; no screen stream was created.")
        }
        if lower.contains("system audio") || lower.contains("core audio") || lower.contains("audio capture") {
            return refusal(.systemAudio, identifier, reason: "System-audio capture is refused in bot mode; no audio tap was created.")
        }
        if lower.contains("dictation") || lower.contains("microphone") || lower.contains("push to talk")
            || lower.contains("voice note") {
            return refusal(.dictation, identifier, reason: "Dictation and microphone capture are refused in bot mode; no audio input was opened.")
        }
        if lower.contains("shortcut") || lower.contains("hotkey") || lower.contains("key binding") {
            return refusal(.globalShortcuts, identifier, reason: "Global shortcuts are refused in bot mode; no event tap or carbon hotkey was registered.")
        }
        if lower.contains("terminal") || lower.contains("shell") {
            return standIn(.terminal, identifier, action: "would start the terminal or shell for \(identifier); no process was started")
        }
        if lower.contains("system settings") || lower.contains("system preferences") {
            return standIn(.systemSettings, identifier, action: "would open System Settings for \(identifier); no settings pane was opened")
        }
        if lower.contains("browser") || lower.contains("safari") || lower.contains("chrome") {
            return standIn(.browser, identifier, action: "would open a browser for \(identifier); no browser was opened")
        }
        if lower.contains("keychain") || lower.contains("sign in") || lower.contains("signin") {
            return refusal(.keychain, identifier, reason: "Keychain and account sign-in are refused in bot mode; the in-memory vault answers instead.")
        }
        if lower.contains("google") {
            return refusal(.google, identifier, reason: "Google is refused in bot mode; no account, browser or network request was made.")
        }
        if lower.contains("microsoft") || lower.contains("graph") {
            return refusal(.microsoft, identifier, reason: "Microsoft and Graph are refused in bot mode; no account or network request was made.")
        }
        if lower.contains("icloud") || lower.contains("cloudkit") {
            return refusal(.iCloud, identifier, reason: "iCloud and CloudKit are refused in bot mode; sync is off and no container was opened.")
        }
        if lower.contains("download") || lower.contains("model update") {
            return refusal(.modelDownload, identifier, reason: "Model downloads and update checks are refused in bot mode; no file or network request was made.")
        }
        if lower.contains("hook") || lower.contains("script") {
            return refusal(.hook, identifier, reason: "Hooks and shell commands are refused in bot mode; no process was started.")
        }
        if lower.contains("login item") || lower.contains("launch at login") {
            return refusal(.loginItems, identifier, reason: "Login items are refused in bot mode; no machine-global registration was made.")
        }
        if lower.contains("dock") {
            return refusal(.dock, identifier, reason: "Dock changes are refused in bot mode; no Dock item was changed.")
        }
        if lower.contains("menu bar") || lower.contains("status item") {
            return refusal(.menuBar, identifier, reason: "Menu-bar changes are refused in bot mode; no status item was created.")
        }
        if lower.contains("notification") || lower.contains("notify") {
            return standIn(.notification, identifier, action: "would deliver a notification for \(identifier); no notification was delivered")
        }
        if lower.contains("clipboard") || lower.contains("copy") {
            return standIn(.clipboard, identifier, action: "would copy \(identifier) to the clipboard; the real clipboard was not read or written")
        }
        if lower.contains("paste") {
            return standIn(.paste, identifier, action: "would paste \(identifier) into another app; no key event or clipboard write was made")
        }
        if lower.contains("file panel") || lower.contains("open panel") || lower.contains("save panel")
            || lower.contains("choose file") || lower.contains("import") || lower.contains("export") {
            return refusal(.filePanel, identifier, reason: "File panels and exports outside the home are refused in bot mode; no panel or file write was made.")
        }
        if lower.contains("network") || lower.contains("summary backend") {
            return refusal(.network, identifier, reason: "Network access is refused in bot mode; no request was sent.")
        }
        if let url = Self.url(in: lower) ?? (lower.contains("join") || lower.contains("link") ? URL(string: "https://invented.invalid/meeting") : nil) {
            return standIn(.link, url.absoluteString, action: "would open \(url.absoluteString); no browser or workspace call was made")
        }
        if lower.contains("join") || lower.contains("link") {
            return standIn(.link, identifier, action: "would open the meeting link for \(identifier); no browser was opened")
        }
        return refusal(.unknown, identifier, reason: "No bot stand-in exists for \(identifier); the control was not clicked.")
    }

    static func reply(for decision: BotClickDecision, id: String) -> BotReply? {
        switch decision {
        case .allow:
            return nil
        case .standIn(let event):
            BotSafetyCore.recorder.append(event)
            return BotReply(id: id, lines: [event.action], action: event.action, safetyEvent: event)
        case .refuse(let event):
            BotSafetyCore.recorder.append(event)
            return BotReply(id: id, ok: false, failure: .init(
                code: BotReply.safetyCode, message: event.action,
                fix: "The control was not clicked. Use an invented local control or a documented stand-in."), safetyEvent: event)
        }
    }

    static func kind(for url: URL) -> BotSafetyKind {
        let text = url.absoluteString.lowercased()
        if text.contains("systempreferences") || text.contains("x-apple.systempreferences") { return .systemSettings }
        if text.contains("safari") || text.contains("chrome") { return .browser }
        return .link
    }

    private static func url(in text: String) -> URL? {
        for token in text.split(whereSeparator: { $0.isWhitespace || $0 == "\"" || $0 == "'" }) {
            let candidate = token.trimmingCharacters(in: .punctuationCharacters)
            guard candidate.hasPrefix("http://") || candidate.hasPrefix("https://") else { continue }
            if let url = URL(string: candidate), url.host != nil { return url }
        }
        return nil
    }
}

// MARK: - 4. NETWORK CHOKE POINT
final class BotURLProtocol: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool {
        BotSafetyCore.isActive
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        let url = request.url?.absoluteString ?? "unknown URL"
        let error = BotSafetyCore.refuse(.network, url,
                                         reason: "Network access is refused in bot mode; no request was sent for \(url).")
        client?.urlProtocol(self, didFailWithError: error)
    }

    override func stopLoading() {}
}

// MARK: - 5. WORKSPACE BACKSTOPS
extension NSWorkspace {
    @objc func bot_openURL(_ url: URL) -> Bool {
        BotSafetyGate.record(BotSafetyGate.kind(for: url), url.absoluteString,
                             action: "would open \(url.absoluteString); refused in bot mode")
        return false
    }

    @objc func bot_openFile(_ path: String) -> Bool {
        BotSafetyGate.record(.link, path, action: "would open file \(path); refused in bot mode")
        return false
    }

    @objc func bot_activateFileViewerSelectingURLs(_ urls: [URL]) {
        BotSafetyGate.record(.filePanel, urls.map(\.path).joined(separator: ", "),
                             action: "would reveal files in Finder; refused in bot mode")
    }

    @objc func bot_selectFile(_ path: String?, inFileViewerRootedAtPath rootPath: String?) {
        BotSafetyGate.record(.filePanel, path ?? rootPath ?? "unknown path",
                             action: "would select a file in Finder; refused in bot mode")
    }

    @objc func bot_openApplicationAtURL(_ url: URL, configuration: NSWorkspace.OpenConfiguration,
                                        completionHandler: @escaping (NSRunningApplication?, Error?) -> Void) {
        BotSafetyGate.record(.link, url.path,
                             action: "would open the application at \(url.path); refused in bot mode")
        completionHandler(nil, BotSafetyCore.refuse(.link, url.path,
            reason: "Opening another application is refused in bot mode; no application was launched."))
    }
}

// MARK: - 6. CLIPBOARD BACKSTOPS
extension NSPasteboard {
    @objc func bot_clearContents() -> Int {
        BotSafetyGate.record(.clipboard, "clear", action: "would clear the clipboard; refused in bot mode")
        return 0
    }

    @objc func bot_setString(_ string: String, forType type: NSPasteboard.PasteboardType) -> Bool {
        BotSafetyGate.record(.clipboard, type.rawValue,
                             action: "would write text to the clipboard; refused in bot mode")
        return false
    }

    @objc func bot_setData(_ data: Data, forType type: NSPasteboard.PasteboardType) -> Bool {
        BotSafetyGate.record(.clipboard, type.rawValue,
                             action: "would write data to the clipboard; refused in bot mode")
        return false
    }

    @objc func bot_stringForType(_ type: NSPasteboard.PasteboardType) -> String? {
        BotSafetyGate.record(.clipboard, type.rawValue,
                             action: "would read text from the clipboard; refused in bot mode")
        return nil
    }

    @objc func bot_dataForType(_ type: NSPasteboard.PasteboardType) -> Data? {
        BotSafetyGate.record(.clipboard, type.rawValue,
                             action: "would read data from the clipboard; refused in bot mode")
        return nil
    }

    @objc func bot_changeCount() -> Int {
        BotSafetyGate.record(.clipboard, "changeCount",
                             action: "would read the clipboard change count; refused in bot mode")
        return 0
    }

    @objc func bot_prepareForNewContentsWithOptions(_ options: NSPasteboard.ContentsOptions) -> Int {
        BotSafetyGate.record(.clipboard, "prepareForNewContents",
                             action: "would prepare the clipboard; refused in bot mode")
        return 0
    }

    @objc func bot_writeObjects(_ objects: [NSPasteboardWriting]) -> Bool {
        BotSafetyGate.record(.clipboard, "writeObjects",
                             action: "would write objects to the clipboard; refused in bot mode")
        return false
    }
}

// MARK: - 7. PANEL AND ALERT BACKSTOPS
extension NSSavePanel {
    @objc func bot_runModal() -> Int {
        BotSafetyGate.record(.filePanel, "runModal", action: "would open a file panel; refused in bot mode")
        return NSApplication.ModalResponse.cancel.rawValue
    }

    @objc func bot_beginWithCompletionHandler(_ handler: @escaping (NSApplication.ModalResponse) -> Void) {
        BotSafetyGate.record(.filePanel, "begin", action: "would open a file panel; refused in bot mode")
        handler(.cancel)
    }
}

extension NSAlert {
    @objc func bot_runModal() -> Int {
        BotSafetyGate.record(.notification, "alert",
                             action: "would show a modal alert; refused in bot mode, no window was shown")
        return NSApplication.ModalResponse.cancel.rawValue
    }
}
#endif
