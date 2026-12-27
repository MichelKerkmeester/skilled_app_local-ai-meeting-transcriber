// ───────────────────────────────────────────────────────────────
// MODULE: Settings Apply Relay
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import Foundation
import TranscriberCore

// MARK: - 2. RELAY
/// Applies one setting the command line hands over, through the same executor a Settings click uses.
/// The command line never writes the settings file beside the running app. It posts one request and
/// waits for the reply file, so every side effect of the click happens here and only here.
@MainActor
final class SettingsApplyRelayServer {
    typealias Handler = @MainActor @Sendable (SettingsApplyRequest) -> Void
    typealias Subscription = (_ handler: @escaping Handler) -> NSObjectProtocol?
    typealias Cancellation = (NSObjectProtocol) -> Void

    private weak var controller: TranscriberController?
    private let distributed: DistributedNotificationCenter
    private let cancellation: Cancellation
    private let recordingCheck: () -> Bool
    private let supportDirectory: URL
    private var observer: NSObjectProtocol?

    init(
        controller: TranscriberController,
        distributed: DistributedNotificationCenter = .default(),
        subscription: Subscription? = nil,
        cancellation: Cancellation? = nil,
        recordingCheck: (() -> Bool)? = nil,
        supportDirectory: URL = AppIdentity.supportDirectoryURL
    ) {
        self.supportDirectory = supportDirectory
        self.controller = controller
        self.distributed = distributed
        self.recordingCheck = recordingCheck ?? { [weak controller] in controller?.isMeetingRecording() ?? false }
        if let cancellation {
            self.cancellation = cancellation
        } else if subscription == nil {
            self.cancellation = { distributed.removeObserver($0) }
        } else {
            self.cancellation = { _ in }
        }
        let handler: Handler = { [weak self] request in self?.handle(request) }
        let subscribe = subscription ?? { handler in
            distributed.addObserver(
                forName: SettingsApplyRelay.requestNotification,
                object: nil,
                queue: .main
            ) { note in
                guard let request = SettingsApplyRequest.decode(userInfo: note.userInfo) else { return }
                MainActor.assumeIsolated { handler(request) }
            }
        }
        observer = subscribe(handler)
    }

    deinit {
        if let observer { cancellation(observer) }
    }

    func stop() {
        if let observer {
            cancellation(observer)
            self.observer = nil
        }
    }

    private func handle(_ request: SettingsApplyRequest) {
        guard SettingsApplyRelay.isAcceptableReplyPath(request.replyPath) else { return }
        Task { @MainActor [weak self] in
            guard let self, let controller = self.controller else { return }
            let reply = await self.apply(request, controller: controller)
            _ = Self.write(reply, to: request.replyPath)
        }
    }

    // MARK: - 3. APPLY
    /// Applies one relayed change or refuses it with the reason Settings would give.
    /// The relay gate mirrors the catalog access rules, so a forged request gains nothing.
    func apply(_ request: SettingsApplyRequest, controller: TranscriberController) async -> SettingsApplyReply {
        func refuse(_ message: String, fix: String? = nil) -> SettingsApplyReply {
            SettingsApplyReply(id: request.id, ok: false, message: message, fix: fix)
        }
        guard SettingsApplyRelay.isSameFolder(request.supportPath, supportDirectory.path) else {
            return refuse("\(AppIdentity.displayName) is open with another folder, so nothing changed.",
                          fix: "Close \(AppIdentity.displayName), then run the command again.")
        }
        guard let entry = SettingsCatalog.entry(id: request.setting) else {
            return refuse("No setting has the id \(request.setting).", fix: "Run `transcriber-cli settings list` to see every setting id.")
        }
        switch entry.access {
        case .settable:
            break
        case .secret:
            return refuse("\(entry.label) is not settable here.", fix: "Set it in \(entry.access.place ?? "Settings"), where it stays private.")
        case .settingsOnly(let reason, let place):
            return refuse("\(entry.label) cannot be set here. \(reason).", fix: "Change it in \(place).")
        }
        if entry.recordingSensitive, recordingCheck() {
            return refuse("\(entry.label) cannot change while a meeting records.", fix: "Stop the recording, then run the command again.")
        }
        guard let definition = controller.settingsDefinitions().first(where: { $0.id == request.setting }) else {
            return refuse("\(entry.label) is not available in this build.", fix: "Change it in \(entry.access.place ?? "Settings").")
        }
        if definition.deletionConfirmation(controller.config, request.value) != nil {
            return refuse("\(entry.label) can delete data, so it stays in Settings.", fix: "Change it in \(entry.access.place ?? "Settings"), where deletion asks first.")
        }
        do {
            try await controller.applySetting(request.setting, value: request.value)
        } catch {
            return refuse(error.localizedDescription)
        }
        return SettingsApplyReply(id: request.id, ok: true, current: definition.read(controller.config))
    }

    // MARK: - 4. REPLY WRITE
    private static func write(_ reply: SettingsApplyReply, to path: String) -> Bool {
        guard SettingsApplyRelay.isAcceptableReplyPath(path) else { return false }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        guard let data = try? encoder.encode(reply) else { return false }
        let temporary = path + "." + UUID().uuidString + ".partial"
        guard FileManager.default.createFile(atPath: temporary, contents: data, attributes: [.posixPermissions: 0o600]) else { return false }
        guard rename(temporary, path) == 0 else {
            unlink(temporary)
            return false
        }
        return true
    }
}
