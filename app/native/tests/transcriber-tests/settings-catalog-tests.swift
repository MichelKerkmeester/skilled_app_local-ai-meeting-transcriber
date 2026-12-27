// ───────────────────────────────────────────────────────────────
// MODULE: Settings Catalog Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import TranscriberCore
import Testing
@testable import TranscriberApp

@Suite("Settings catalog")
@MainActor
struct SettingsCatalogTests {
    private func makeController() throws -> (TranscriberController, URL) {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let store = DictationStore(databaseURL: directory.appendingPathComponent("transcriber.db"))
        try store.migrateIfNeeded()
        let configStore = makeTestConfigStore(supportDirectory: directory)
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: directory, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: configStore)
        return (controller, directory)
    }

    @Test("A setting stands in the catalog or behind a group row, and a catalog row stands in the definitions")
    func parityOfIDsAndLabels() throws {
        let (controller, directory) = try makeController()
        defer { try? FileManager.default.removeItem(at: directory) }
        let definitions = controller.settingsDefinitions() + controller.cleanupModelDefinitions()
        var failures: [String] = []

        let catalogIDs = Set(SettingsCatalog.entries.map(\.id))
        if catalogIDs.count != SettingsCatalog.entries.count {
            failures.append("The catalog holds a setting id more than once.")
        }
        for definition in definitions {
            let covered = SettingsCatalog.entry(id: definition.id) != nil
                || SettingsCatalog.groupEntry(forSettingID: definition.id) != nil
            if !covered {
                failures.append("\(definition.id) stands in the app definitions and not in the catalog.")
            }
        }
        // These rows stand in the definitions only behind a gate the test config may leave closed.
        let conditionalIDs = ["marauders_audio", "cua_thinking", "cleanup_thinking", "summary_thinking"]
        for entry in SettingsCatalog.entries where entry.access != .secret && !entry.isGroup {
            guard let definition = definitions.first(where: { $0.id == entry.id }) else {
                if !conditionalIDs.contains(entry.id) {
                    failures.append("\(entry.id) stands in the catalog and not in the app definitions.")
                }
                continue
            }
            if definition.label != entry.label {
                failures.append("\(entry.id): label differs between catalog and definitions.")
            }
        }
        for failure in failures { Issue.record(Comment(rawValue: failure)) }
        #expect(failures.isEmpty)
    }

    @Test("Shared choices and settable defaults match between catalog and definitions")
    func parityOfChoicesAndDefaults() throws {
        let (controller, directory) = try makeController()
        defer { try? FileManager.default.removeItem(at: directory) }
        let definitions = controller.settingsDefinitions() + controller.cleanupModelDefinitions()
        var failures: [String] = []

        for entry in SettingsCatalog.entries where !entry.isGroup && entry.access != .secret {
            guard let definition = definitions.first(where: { $0.id == entry.id }) else { continue }
            if !entry.choices.isEmpty {
                let snapshot = definition.snapshot(config: AppConfig(), source: .manualUI)
                let actual = snapshot.choices.map { "\($0.id)|\($0.label)" }
                let expected = entry.choices.map { "\($0.id)|\($0.label)" }
                if actual != expected {
                    failures.append("\(entry.id): choices differ. Catalog \(expected), definitions \(actual).")
                }
            }
            if entry.access == .settable {
                let actual = definition.read(AppConfig())
                if actual != entry.defaultValue {
                    failures.append("\(entry.id): default differs. Catalog \(entry.defaultValue ?? "-"), definitions \(actual).")
                }
            }
        }
        for failure in failures { Issue.record(Comment(rawValue: failure)) }
        #expect(failures.isEmpty)
    }

    @Test("The countdown default is 30 in the catalog")
    func countdownDefault() {
        #expect(SettingsCatalog.entry(id: "call_end_countdown_seconds")?.defaultValue == "30")
    }

    @Test("The relay refuses a secret, a settings-only row and a recording change, and applies a plain row")
    func relayRules() async throws {
        let (controller, directory) = try makeController()
        defer { try? FileManager.default.removeItem(at: directory) }
        let relay = SettingsApplyRelayServer(controller: controller, supportDirectory: directory)
        defer { relay.stop() }

        let secret = await relay.apply(
            SettingsApplyRequest(setting: "openai_api_key", value: "on", replyPath: "/tmp/reply.json", supportPath: directory.path),
            controller: controller)
        #expect(!secret.ok)
        #expect(secret.message?.contains("not settable") == true)

        let deletion = await relay.apply(
            SettingsApplyRequest(setting: "keep_dictation_sound", value: "off", replyPath: "/tmp/reply.json", supportPath: directory.path),
            controller: controller)
        #expect(!deletion.ok)

        let recordingRelay = SettingsApplyRelayServer(controller: controller, recordingCheck: { true }, supportDirectory: directory)
        defer { recordingRelay.stop() }
        let whileRecording = await recordingRelay.apply(
            SettingsApplyRequest(setting: "call_end_countdown_seconds", value: "15", replyPath: "/tmp/reply.json", supportPath: directory.path),
            controller: controller)
        #expect(!whileRecording.ok)
        #expect(whileRecording.message?.contains("while a meeting records") == true)
        #expect(controller.config.callEndCountdownSeconds == 30)

        let otherFolder = await relay.apply(
            SettingsApplyRequest(setting: "sound", value: "off", replyPath: "/tmp/reply.json", supportPath: directory.path + "-other"),
            controller: controller)
        #expect(!otherFolder.ok)
        #expect(otherFolder.message?.contains("another folder") == true)
        #expect(controller.config.soundEnabled)

        let applied = await relay.apply(
            SettingsApplyRequest(setting: "sound", value: "off", replyPath: "/tmp/reply.json", supportPath: directory.path),
            controller: controller)
        #expect(applied.ok)
        #expect(applied.current == "off")
        #expect(controller.config.soundEnabled == false)
    }
}
