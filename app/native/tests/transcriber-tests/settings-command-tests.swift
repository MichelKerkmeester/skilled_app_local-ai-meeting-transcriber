// ───────────────────────────────────────────────────────────────
// MODULE: Settings Command Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberCLI

@Suite("Settings command", .serialized)
struct SettingsCommandTests {
    private struct Fixture {
        let root: URL
        let context: CLIContext
        let configURL: URL
        let now = Date(timeIntervalSince1970: 1_800_000_700)

        init() throws {
            root = FileManager.default.temporaryDirectory
                .appendingPathComponent("transcriber-settings-cli-\(UUID().uuidString)", isDirectory: true)
            try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
            context = CLIContext(dbPath: nil, supportDir: root.path)
            configURL = root.appendingPathComponent("config.json")
            let object: [String: Any] = [
                "custom_unknown_key": ["keep": [1, 2]],
                "sound_enabled": false,
                "call_end_countdown_seconds": 10,
                "folder_order": [3, 1],
                "openai_api_key": "invented-secret-value",
                "meeting_hook_path": "/invented/private/hook.sh",
            ]
            let data = try JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys])
            try data.write(to: configURL, options: .atomic)
            try FileManager.default.setAttributes([.posixPermissions: 0o644], ofItemAtPath: configURL.path)
        }

        func remove() { try? FileManager.default.removeItem(at: root) }

        func object() throws -> [String: Any] {
            let data = try Data(contentsOf: configURL)
            return try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
        }

        func environment(running: Bool = false) -> SettingsWriteEnvironment {
            SettingsWriteEnvironment(
                now: { now },
                isTranscriberRunning: { running })
        }
    }

    private func encoded<T: Encodable>(_ value: T) throws -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return String(decoding: try encoder.encode(value), as: UTF8.self)
    }

    @Test("List shows values, defaults and sections, and secrets only as set")
    func listShowsRows() throws {
        let fixture = try Fixture()
        defer { fixture.remove() }
        let (payload, _) = try SettingsCLI.list(context: fixture.context, changedOnly: false)
        let sound = try #require(payload.settings.first { $0.id == "sound" })
        #expect(sound.value == "off")
        #expect(sound.defaultValue == "on")
        #expect(sound.changed == true)
        #expect(sound.sectionTitle == "General")
        let countdown = try #require(payload.settings.first { $0.id == "call_end_countdown_seconds" })
        #expect(countdown.value == "10")
        #expect(countdown.defaultValue == "30")
        let secret = try #require(payload.settings.first { $0.id == "openai_api_key" })
        #expect(secret.value == "set")
        #expect(secret.access == "secret")
        let hookPath = try #require(payload.settings.first { $0.id == "meeting_hook_path" })
        #expect(hookPath.value == "set")
        let printed = try encoded(payload)
        #expect(!printed.contains("invented-secret-value"))
        #expect(!printed.contains("/invented/private/hook.sh"))
    }

    @Test("List with changed shows only rows that differ from the default")
    func listChangedOnly() throws {
        let fixture = try Fixture()
        defer { fixture.remove() }
        let (payload, _) = try SettingsCLI.list(context: fixture.context, changedOnly: true)
        let ids = payload.settings.map(\.id)
        #expect(ids.contains("sound"))
        #expect(ids.contains("call_end_countdown_seconds"))
        #expect(!ids.contains("open_dashboard"))
        #expect(!ids.contains("openai_api_key"))
    }

    @Test("Get reads a default row and names nearest ids for a wrong id")
    func getAndNearest() throws {
        let fixture = try Fixture()
        defer { fixture.remove() }
        let (row, _) = try SettingsCLI.get(context: fixture.context, id: "open_dashboard")
        #expect(row.value == "on")
        #expect(row.changed == false)
        do {
            _ = try SettingsCLI.get(context: fixture.context, id: "snd")
            Issue.record("A wrong id must be refused.")
        } catch let error as CLIError {
            #expect(error.errorBody.code == "not_found")
            #expect(error.errorBody.fix?.contains("sound") == true)
        }
    }

    @Test("Set without yes writes nothing, with yes writes one key and keeps the rest and the mode")
    func setClosed() throws {
        let fixture = try Fixture()
        defer { fixture.remove() }
        let dryRun = try SettingsCLI.set(context: fixture.context, id: "call_end_countdown_seconds", value: "15", yes: false, environment: fixture.environment())
        #expect(!dryRun.0.written)
        #expect(dryRun.0.before == "10")
        #expect(dryRun.0.after == "15")
        #expect(dryRun.0.confirmationCommand?.contains("--yes") == true)
        #expect(try fixture.object()["call_end_countdown_seconds"] as? Int == 10)

        let written = try SettingsCLI.set(context: fixture.context, id: "call_end_countdown_seconds", value: "15", yes: true, environment: fixture.environment())
        #expect(written.0.written)
        #expect(written.0.verified == true)
        #expect(written.0.appliedThrough == "config")
        #expect(written.0.after == "15")
        let backup = try #require(written.0.backupPath)
        #expect(FileManager.default.fileExists(atPath: backup))
        let object = try fixture.object()
        #expect(object["call_end_countdown_seconds"] as? Int == 15)
        #expect((object["custom_unknown_key"] as? [String: Any])?["keep"] as? [Int] == [1, 2])
        #expect(object["folder_order"] as? [Int] == [3, 1])
        let mode = (try? FileManager.default.attributesOfItem(atPath: fixture.configURL.path))?[.posixPermissions] as? NSNumber
        #expect(mode?.intValue == 0o644)

        let reset = try SettingsCLI.reset(context: fixture.context, id: "call_end_countdown_seconds", yes: true, environment: fixture.environment())
        #expect(reset.0.after == "30")
        #expect(try fixture.object()["call_end_countdown_seconds"] as? Int == 30)
    }

    @Test("Wrong values, secrets and settings-only rows are refused without a write")
    func refusals() throws {
        let fixture = try Fixture()
        defer { fixture.remove() }
        do {
            _ = try SettingsCLI.set(context: fixture.context, id: "call_end_countdown_seconds", value: "99", yes: true, environment: fixture.environment())
            Issue.record("A wrong value must be refused.")
        } catch let error as CLIError {
            #expect(error.errorBody.code == "invalid_input")
            #expect(error.errorBody.fix?.contains("Pass one of") == true)
            #expect(error.errorBody.fix?.contains("30") == true)
        }
        do {
            _ = try SettingsCLI.set(context: fixture.context, id: "openai_api_key", value: "on", yes: true, environment: fixture.environment())
            Issue.record("A secret must be refused.")
        } catch let error as CLIError {
            #expect(error.errorBody.code == "invalid_input")
            #expect(!(error.errorBody.message + (error.errorBody.fix ?? "")).contains("invented-secret-value"))
        }
        do {
            _ = try SettingsCLI.set(context: fixture.context, id: "keep_dictation_sound", value: "off", yes: true, environment: fixture.environment())
            Issue.record("A deletion setting must be refused.")
        } catch let error as CLIError {
            #expect(error.errorBody.fix?.contains("Settings / Dictation") == true)
        }
        #expect(try fixture.object()["call_end_countdown_seconds"] as? Int == 10)
    }

    @Test("A running app goes through the relay, and a refused or unanswered relay writes nothing")
    func relayPaths() throws {
        let fixture = try Fixture()
        defer { fixture.remove() }

        var environment = fixture.environment(running: true)
        environment.sendRelay = { setting, value, _ in
            #expect(setting == "sound")
            #expect(value == "on")
            let data = try JSONEncoder().encode(true)
            let snapshot = try DictionaryConfigFile.readBytes(fixture.configURL)
            _ = try DictionaryConfigFile.writeValue(data, key: "sound_enabled", over: snapshot, now: fixture.now)
            return SettingsApplyReply(id: "test", ok: true, current: "on")
        }
        let written = try SettingsCLI.set(context: fixture.context, id: "sound", value: "on", yes: true, environment: environment)
        #expect(written.0.appliedThrough == "relay")
        #expect(written.0.backupPath == nil)
        #expect(written.0.after == "on")

        var refusing = fixture.environment(running: true)
        refusing.sendRelay = { _, _, _ in
            SettingsApplyReply(id: "test", ok: false, message: "Countdown before stopping cannot change while a meeting records.", fix: "Stop the recording, then run the command again.")
        }
        do {
            _ = try SettingsCLI.set(context: fixture.context, id: "call_end_countdown_seconds", value: "15", yes: true, environment: refusing)
            Issue.record("A relay refusal must refuse the command.")
        } catch let error as CLIError {
            #expect(error.errorBody.code == "invalid_input")
            #expect(error.errorBody.message.contains("while a meeting records"))
        }
        #expect(try fixture.object()["call_end_countdown_seconds"] as? Int == 10)

        var silent = fixture.environment(running: true)
        silent.sendRelay = { _, _, _ in
            throw CLIError.databaseUnavailable("Skilled Transcriber did not answer within 10 seconds.", fix: "Close Skilled Transcriber, then run the command again.")
        }
        do {
            _ = try SettingsCLI.set(context: fixture.context, id: "sound", value: "off", yes: true, environment: silent)
            Issue.record("A silent relay must refuse the command.")
        } catch let error as CLIError {
            #expect(error.errorBody.code == "database_unavailable")
        }
        #expect(try fixture.object()["sound_enabled"] as? Bool == true)
    }

    @Test("A missing settings file reads defaults and a first write creates it")
    func missingFile() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("transcriber-settings-missing-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let context = CLIContext(dbPath: nil, supportDir: root.path)
        let (row, warnings) = try SettingsCLI.get(context: context, id: "sound")
        #expect(row.value == "on")
        #expect(warnings.contains { $0.contains("No config.json") })
        let now = Date(timeIntervalSince1970: 1_800_000_700)
        let environment = SettingsWriteEnvironment(now: { now }, isTranscriberRunning: { false })
        let written = try SettingsCLI.set(context: context, id: "sound", value: "off", yes: true, environment: environment)
        #expect(written.0.written)
        let object = try JSONSerialization.jsonObject(with: Data(contentsOf: root.appendingPathComponent("config.json"))) as? [String: Any] ?? [:]
        #expect(object["sound_enabled"] as? Bool == false)
    }
}
