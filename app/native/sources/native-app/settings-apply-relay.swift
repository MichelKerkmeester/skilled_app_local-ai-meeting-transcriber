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
    private var templateObserver: NSObjectProtocol?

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
        let templateHandler: @MainActor @Sendable (TemplateApplyRequest) -> Void = { [weak self] request in
            self?.handleTemplate(request)
        }
        templateObserver = distributed.addObserver(
            forName: TemplateApplyRelay.requestNotification,
            object: nil,
            queue: .main
        ) { note in
            guard let request = TemplateApplyRequest.decode(userInfo: note.userInfo) else { return }
            MainActor.assumeIsolated { templateHandler(request) }
        }
    }

    deinit {
        if let observer { cancellation(observer) }
        if let templateObserver { cancellation(templateObserver) }
    }

    func stop() {
        if let observer {
            cancellation(observer)
            self.observer = nil
        }
        if let templateObserver {
            cancellation(templateObserver)
            self.templateObserver = nil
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

    private func handleTemplate(_ request: TemplateApplyRequest) {
        guard SettingsApplyRelay.isAcceptableReplyPath(request.replyPath) else { return }
        Task { @MainActor [weak self] in
            guard let self, let controller = self.controller else { return }
            let reply = self.applyTemplate(request, controller: controller)
            _ = Self.writeTemplate(reply, to: request.replyPath)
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

    // MARK: - 3b. TEMPLATE APPLY
    /// Creates or updates one command line template, or refuses it with the reason the
    /// Templates page would give. A template the page holds as a kept draft is never
    /// overwritten, so an open edit keeps the words it stands with.
    func applyTemplate(_ request: TemplateApplyRequest, controller: TranscriberController) -> TemplateApplyReply {
        func refuse(_ message: String, fix: String? = nil) -> TemplateApplyReply {
            TemplateApplyReply(id: request.id, ok: false, message: message, fix: fix)
        }
        guard SettingsApplyRelay.isSameFolder(request.supportPath, supportDirectory.path) else {
            return refuse("\(AppIdentity.displayName) is open with another folder, so nothing changed.",
                          fix: "Close \(AppIdentity.displayName), then run the command again.")
        }
        let template = request.template
        guard template.origin == .commandLine else {
            return refuse("Only a template the command line made can arrive here.",
                          fix: "Run `transcriber-cli templates create --yes` or `transcriber-cli templates update --yes`.")
        }
        guard !template.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !template.prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return refuse("The template needs a name and instructions.",
                          fix: "Run `transcriber-cli templates check --file <path>` to see every fault.")
        }
        let custom = controller.config.customMeetingTemplates
        func sameName(_ lhs: String, _ rhs: String) -> Bool {
            lhs.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                == rhs.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        }
        switch request.action {
        case "create":
            if custom.contains(where: { sameName($0.name, template.name) }) {
                return refuse("A template named \(template.name) already exists.",
                              fix: "Pick another name, or update the one that stands with `transcriber-cli templates update`.")
            }
            let builtIns = [MeetingTemplates.auto] + MeetingTemplates.builtIns
            if builtIns.contains(where: { sameName($0.title, template.name) }) {
                return refuse("A built-in template is already named \(template.name).",
                              fix: "Pick another name.")
            }
            guard let newID = controller.createCustomMeetingTemplate(
                name: template.name, prompt: template.prompt, icon: template.icon,
                skeleton: template.skeleton, summary: template.summary,
                origin: template.origin, commandLineCreatedAt: template.commandLineCreatedAt,
                makeDefault: request.setDefault ? true : nil) else {
                return refuse("The template could not be saved.", fix: "Run the command again.")
            }
            return TemplateApplyReply(id: request.id, ok: true, templateID: newID)
        case "update":
            guard let old = custom.first(where: { $0.id == template.id }) else {
                return refuse("No template has the id \(template.id).",
                              fix: "Run `transcriber-cli templates list` to see every template.")
            }
            if let kept = TemplatesDraftKeeper.shared.kept,
               kept.id == old.id || (kept.id == nil && sameName(kept.name, old.name)) {
                return refuse("\(old.name) is being edited in \(AppIdentity.displayName), so nothing changed.",
                              fix: "Save or cancel the edit in the Templates page, then run the command again.")
            }
            if !sameName(template.name, old.name),
               custom.contains(where: { $0.id != old.id && sameName($0.name, template.name) }) {
                return refuse("A template named \(template.name) already exists.",
                              fix: "Pick another name for the updated template.")
            }
            let backupPath = (try? TemplateApplyRelay.writeBackup(old, beside: supportDirectory, now: Date())) ?? nil
            guard backupPath != nil else {
                return refuse("The copy of the old template could not be written, so nothing changed.",
                              fix: "Check the support folder is writable, then run the command again.")
            }
            let saved = controller.updateCustomMeetingTemplate(
                id: old.id, name: template.name, prompt: template.prompt, icon: template.icon,
                skeleton: template.skeleton, origin: template.origin,
                commandLineCreatedAt: template.commandLineCreatedAt,
                makeDefault: request.setDefault ? true : nil)
            guard saved else {
                return refuse("The template could not be saved.", fix: "Run the command again.")
            }
            return TemplateApplyReply(id: request.id, ok: true, templateID: old.id, backupPath: backupPath)
        default:
            return refuse("The action \(request.action) is not one this relay takes.",
                          fix: "Run `transcriber-cli templates create --yes` or `transcriber-cli templates update --yes`.")
        }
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

    private static func writeTemplate(_ reply: TemplateApplyReply, to path: String) -> Bool {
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
