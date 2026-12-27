// ───────────────────────────────────────────────────────────────
// MODULE: Settings Command
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import ArgumentParser
import Foundation
import TranscriberCore

// MARK: - 2. PAYLOADS
struct SettingsChoiceRow: Encodable, Equatable {
    let id: String
    let label: String
}

extension SettingsChoiceRow {
    init(_ choice: SettingsCatalogChoice) {
        self.init(id: choice.id, label: choice.label)
    }
}

/// One setting row as the commands print it. A secret row carries only the words set or not set.
struct SettingsRowPayload: Encodable {
    let id: String
    let label: String
    let section: String
    let sectionTitle: String
    let kind: String
    let value: String?
    let defaultValue: String?
    let choices: [SettingsChoiceRow]
    let access: String
    let reason: String?
    let place: String?
    let recordingSensitive: Bool
    let changed: Bool?
}

struct SettingsListPayload: Encodable {
    let settings: [SettingsRowPayload]
    let shown: Int
    let total: Int
}

/// The answer of `set` and `reset`. Without `--yes` nothing is written and `confirmationCommand` names the confirming call.
struct SettingsWritePayload: Encodable {
    let action: String
    let setting: String
    let label: String
    let before: String?
    let after: String?
    let written: Bool
    let verified: Bool?
    let transcriberRunning: Bool?
    let appliedThrough: String?
    let configPath: String
    let backupPath: String?
    let confirmationRequired: Bool
    let confirmationCommand: String?
}

// MARK: - 3. WRITE ENVIRONMENT
/// What a write needs from the world around it. The live values look for a running app and post the
/// relay request. A test passes its own, so no test touches a real app or the real settings file.
struct SettingsWriteEnvironment {
    var now: () -> Date = { Date() }
    var isTranscriberRunning: () -> Bool = DictionaryCLI.transcriberIsRunning
    var relayTimeout: TimeInterval = 10
    /// Nil means the live relay to the running app.
    var sendRelay: ((_ setting: String, _ value: String, _ timeout: TimeInterval) throws -> SettingsApplyReply)? = nil
}

// MARK: - 4. SETTINGS CLI
enum SettingsCLI {
    static func configURL(_ context: CLIContext) -> URL {
        context.supportDirectory.appendingPathComponent("config.json")
    }

    static func readObject(_ context: CLIContext) throws -> (object: [String: Any], snapshot: JSONConfigSnapshot?, warnings: [String]) {
        let url = configURL(context)
        guard FileManager.default.fileExists(atPath: url.path) else {
            return ([:], nil, ["No config.json stands in the support folder yet, so every value here is the default."])
        }
        do {
            let snapshot = try DictionaryConfigFile.readBytes(url)
            let object = (try? JSONSerialization.jsonObject(with: snapshot.bytes) as? [String: Any]) ?? [:]
            return (object, snapshot, [])
        } catch let error as DictionaryConfigFileError {
            throw DictionaryCLI.cliError(error)
        }
    }

    /// The value of one row as a word. A missing key reads as the default the app decodes.
    static func valueString(for entry: SettingsCatalogEntry, in object: [String: Any]) -> String? {
        if entry.kind == .secret {
            return secretIsSet(entry, in: object) ? "set" : "not set"
        }
        guard entry.valueFromConfig, let key = entry.configKey else { return nil }
        guard let stored = object[key], !(stored is NSNull) else { return entry.defaultValue }
        switch entry.kind {
        case .toggle:
            guard let flag = stored as? Bool else { return nil }
            return flag ? "on" : "off"
        case .menu:
            return stored as? String
        case .number:
            guard let number = stored as? NSNumber else { return nil }
            let double = number.doubleValue
            return double == double.rounded() && abs(double) < 1e15 ? String(Int(double)) : String(double)
        case .secret:
            return nil
        }
    }

    private static func secretIsSet(_ entry: SettingsCatalogEntry, in object: [String: Any]) -> Bool {
        guard let key = entry.configKey, let stored = object[key], !(stored is NSNull) else { return false }
        if let text = stored as? String { return !text.isEmpty }
        if let list = stored as? [Any] { return !list.isEmpty }
        if let flag = stored as? Bool { return flag }
        return true
    }

    static func row(for entry: SettingsCatalogEntry, in object: [String: Any]) -> SettingsRowPayload {
        let value = valueString(for: entry, in: object)
        let changed: Bool?
        if let value, let defaultValue = entry.defaultValue, entry.kind != .secret {
            changed = value != defaultValue
        } else {
            changed = nil
        }
        return SettingsRowPayload(
            id: entry.id, label: entry.label, section: entry.section.rawValue, sectionTitle: entry.section.title,
            kind: entry.kind.rawValue, value: value, defaultValue: entry.defaultValue,
            choices: entry.choices.map(SettingsChoiceRow.init), access: entry.access.name,
            reason: entry.access.reason, place: entry.access.place,
            recordingSensitive: entry.recordingSensitive, changed: changed)
    }

    /// Rows grouped in Settings section order, stable within a section.
    static func orderedEntries() -> [SettingsCatalogEntry] {
        let order = SettingsCatalogSection.allCases
        return SettingsCatalog.entries.enumerated().sorted { lhs, rhs in
            let leftSection = order.firstIndex(of: lhs.element.section) ?? 0
            let rightSection = order.firstIndex(of: rhs.element.section) ?? 0
            if leftSection != rightSection { return leftSection < rightSection }
            return lhs.offset < rhs.offset
        }.map(\.element)
    }

    static func list(context: CLIContext, changedOnly: Bool) throws -> (SettingsListPayload, [String]) {
        let (object, _, warnings) = try readObject(context)
        var rows = orderedEntries().map { row(for: $0, in: object) }
        let total = rows.count
        if changedOnly { rows = rows.filter { $0.changed == true } }
        return (SettingsListPayload(settings: rows, shown: rows.count, total: total), warnings)
    }

    static func get(context: CLIContext, id: String) throws -> (SettingsRowPayload, [String]) {
        let entry = try resolve(id)
        let (object, _, warnings) = try readObject(context)
        return (row(for: entry, in: object), warnings)
    }

    static func resolve(_ id: String) throws -> SettingsCatalogEntry {
        let needle = id.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !needle.isEmpty else {
            throw CLIError.invalidInput("No setting id was given.", fix: "Run `transcriber-cli settings list` to see every setting id.")
        }
        if let entry = SettingsCatalog.entry(id: needle) { return entry }
        if let group = SettingsCatalog.groupEntry(forSettingID: needle) { return group }
        let nearest = nearestIDs(needle)
        throw CLIError.notFound(
            "No setting has the id \(needle).",
            fix: nearest.isEmpty
                ? "Run `transcriber-cli settings list` to see every setting id."
                : "Run `transcriber-cli settings list` to see every setting id. Nearest: \(nearest.joined(separator: ", ")).")
    }

    static func nearestIDs(_ id: String, limit: Int = 3) -> [String] {
        let needle = id.lowercased()
        return SettingsCatalog.entries
            .map { entry -> (String, Int, Int) in
                let candidate = entry.id.lowercased()
                var common = 0
                for (left, right) in zip(needle, candidate) {
                    guard left == right else { break }
                    common += 1
                }
                return (entry.id, common, editDistance(needle, candidate))
            }
            .filter { $0.1 > 0 || $0.2 <= 3 }
            .sorted { lhs, rhs in
                if lhs.1 != rhs.1 { return lhs.1 > rhs.1 }
                if lhs.2 != rhs.2 { return lhs.2 < rhs.2 }
                return lhs.0 < rhs.0
            }
            .prefix(limit)
            .map(\.0)
    }

    private static func editDistance(_ lhs: String, _ rhs: String) -> Int {
        let left = Array(lhs)
        let right = Array(rhs)
        if left.isEmpty { return right.count }
        if right.isEmpty { return left.count }
        var row = Array(0...right.count)
        for (leftIndex, leftChar) in left.enumerated() {
            var next = [leftIndex + 1]
            next.reserveCapacity(right.count + 1)
            for (rightIndex, rightChar) in right.enumerated() {
                let substitution = row[rightIndex] + (leftChar == rightChar ? 0 : 1)
                next.append(min(row[rightIndex + 1] + 1, next[rightIndex] + 1, substitution))
            }
            row = next
        }
        return row[right.count]
    }
}

// MARK: - 5. SET AND RESET
extension SettingsCLI {
    static func set(
        context: CLIContext, id: String, value: String, yes: Bool,
        environment: SettingsWriteEnvironment
    ) throws -> (SettingsWritePayload, [String]) {
        try applySetting(context: context, id: id, value: value, action: "set", yes: yes, environment: environment)
    }

    static func reset(
        context: CLIContext, id: String, yes: Bool,
        environment: SettingsWriteEnvironment
    ) throws -> (SettingsWritePayload, [String]) {
        let entry = try resolve(id)
        guard let defaultValue = entry.defaultValue, entry.kind != .secret else {
            throw refused(entry, actionVerb: "reset")
        }
        return try applySetting(context: context, id: id, value: defaultValue, action: "reset", yes: yes, environment: environment)
    }

    private static func refused(_ entry: SettingsCatalogEntry, actionVerb: String) -> CLIError {
        switch entry.access {
        case .secret:
            return .invalidInput("\(entry.label) is not settable here.", fix: "Manage it in Settings, where it stays private.")
        case .settingsOnly(let reason, let place):
            return .invalidInput("\(entry.label) cannot be set here. \(reason).", fix: "Change it in \(place).")
        case .settable:
            return .invalidInput("\(entry.label) has no default to \(actionVerb) to.", fix: "Run `transcriber-cli settings get \(entry.id)` to see its choices.")
        }
    }

    private static func verbalCommand(action: String, id: String, value: String, context: CLIContext) -> String {
        if action == "reset" {
            return "transcriber-cli settings reset \(id) --yes\(context.storeArguments)"
        }
        return "transcriber-cli settings set \(id) \(value) --yes\(context.storeArguments)"
    }

    private static func applySetting(
        context: CLIContext, id: String, value: String, action: String, yes: Bool,
        environment: SettingsWriteEnvironment
    ) throws -> (SettingsWritePayload, [String]) {
        let entry = try resolve(id)
        switch entry.access {
        case .settable:
            break
        case .secret, .settingsOnly:
            throw refused(entry, actionVerb: action)
        }
        let wanted = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard entry.choices.contains(where: { $0.id == wanted }) else {
            let names = entry.choices.map(\.id).joined(separator: ", ")
            throw CLIError.invalidInput(
                "\(entry.label) has no choice \(wanted).",
                fix: "Pass one of: \(names). Run `transcriber-cli settings get \(entry.id)` to see them with their labels.")
        }
        let (object, snapshot, warnings) = try readObject(context)
        let before = valueString(for: entry, in: object) ?? entry.defaultValue
        let configPath = configURL(context).path
        func payload(written: Bool, verified: Bool?, running: Bool?, through: String?, backup: String?, after: String?) -> SettingsWritePayload {
            SettingsWritePayload(
                action: action, setting: entry.id, label: entry.label, before: before, after: after,
                written: written, verified: verified, transcriberRunning: running, appliedThrough: through,
                configPath: configPath, backupPath: backup, confirmationRequired: !written,
                confirmationCommand: written ? nil : verbalCommand(action: action, id: entry.id, value: wanted, context: context))
        }
        guard yes else {
            return (payload(written: false, verified: nil, running: nil, through: nil, backup: nil, after: wanted), warnings)
        }
        if environment.isTranscriberRunning() {
            let reply: SettingsApplyReply
            if let sendRelay = environment.sendRelay {
                reply = try sendRelay(entry.id, wanted, environment.relayTimeout)
            } else {
                reply = try liveRelay(context: context, entry: entry, value: wanted, timeout: environment.relayTimeout)
            }
            guard reply.ok else {
                throw CLIError.invalidInput(reply.message ?? "\(entry.label) could not be changed by Skilled Transcriber.", fix: reply.fix)
            }
            let (afterObject, _, _) = try readObject(context)
            let after = valueString(for: entry, in: afterObject)
            guard after == wanted || reply.current == wanted else {
                throw CLIError.databaseError("\(entry.label) was applied but could not be verified by reading the settings file back.", fix: "Run `transcriber-cli settings get \(entry.id)` to see its value.")
            }
            return (payload(written: true, verified: true, running: true, through: "relay", backup: nil, after: after ?? reply.current), warnings)
        }
        return try writeClosed(
            context: context, entry: entry, value: wanted, object: object, snapshot: snapshot,
            warnings: warnings, payload: payload, environment: environment)
    }

    private static func writeClosed(
        context: CLIContext, entry: SettingsCatalogEntry, value: String,
        object: [String: Any], snapshot: JSONConfigSnapshot?, warnings: [String],
        payload: (_ written: Bool, _ verified: Bool?, _ running: Bool?, _ through: String?, _ backup: String?, _ after: String?) -> SettingsWritePayload,
        environment: SettingsWriteEnvironment
    ) throws -> (SettingsWritePayload, [String]) {
        guard let key = entry.configKey else {
            throw refused(entry, actionVerb: "set")
        }
        let url = configURL(context)
        let baseSnapshot: JSONConfigSnapshot
        if let snapshot {
            baseSnapshot = snapshot
        } else {
            try FileManager.default.createDirectory(at: context.supportDirectory, withIntermediateDirectories: true)
            // The writer compares the file with what was read, so an empty object stands there first.
            let empty = Data("{}".utf8)
            do {
                try empty.write(to: url, options: .withoutOverwriting)
            } catch {
                throw CLIError.databaseError("config.json could not be created.", fix: "Open Skilled Transcriber once, then run the command again.")
            }
            try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: url.path)
            baseSnapshot = JSONConfigSnapshot(url: url, bytes: empty)
        }
        let modeBefore = (try? FileManager.default.attributesOfItem(atPath: url.path))?[.posixPermissions] as? NSNumber
        let renderedValue: Data
        do {
            switch entry.kind {
            case .toggle:
                renderedValue = try JSONEncoder().encode(value == "on")
            case .number:
                renderedValue = value.contains(".")
                    ? try JSONEncoder().encode(Double(value) ?? 0)
                    : try JSONEncoder().encode(Int(value) ?? 0)
            case .menu, .secret:
                renderedValue = try JSONEncoder().encode(value)
            }
        } catch {
            throw CLIError.databaseError("\(entry.label) could not be written as a JSON value.")
        }
        let write: JSONConfigWrite
        do {
            write = try DictionaryConfigFile.writeValue(renderedValue, key: key, over: baseSnapshot, now: environment.now())
        } catch let error as DictionaryConfigFileError {
            throw DictionaryCLI.cliError(error)
        }
        if let modeBefore {
            try? FileManager.default.setAttributes([.posixPermissions: modeBefore.intValue], ofItemAtPath: url.path)
        }
        let readBackObject: [String: Any]
        if let readBack = write.readBack,
           let parsed = (try? JSONSerialization.jsonObject(with: readBack)) as? [String: Any] {
            readBackObject = parsed
        } else {
            readBackObject = (try? readObject(context).object) ?? object
        }
        let after = valueString(for: entry, in: readBackObject)
        guard after == value else {
            throw CLIError.databaseError("\(entry.label) was written but could not be verified by reading the settings file back.", fix: "Run `transcriber-cli settings get \(entry.id)` to see its value. The backup stands in backupPath.")
        }
        return (payload(true, true, false, "config", write.backupURL.path, after), warnings)
    }

    // MARK: - 6. LIVE RELAY
    /// Posts one request to the running app and waits for its reply file in a private folder.
    static func liveRelay(
        context: CLIContext, entry: SettingsCatalogEntry, value: String, timeout: TimeInterval
    ) throws -> SettingsApplyReply {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(SettingsApplyRelay.replyFolderPrefix + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        defer { try? FileManager.default.removeItem(at: folder) }
        let replyURL = folder.appendingPathComponent(SettingsApplyRelay.replyFileName)
        let request = SettingsApplyRequest(
            setting: entry.id, value: value, replyPath: replyURL.path, supportPath: context.supportDirectory.path)
        do {
            DistributedNotificationCenter.default().postNotificationName(
                SettingsApplyRelay.requestNotification, object: nil, userInfo: try request.userInfo(), deliverImmediately: true)
        } catch {
            throw CLIError.databaseError("The settings request could not be posted.", fix: "Close Skilled Transcriber, then run the command again.")
        }
        let deadline = Date().addingTimeInterval(timeout)
        repeat {
            if let data = try? Data(contentsOf: replyURL) {
                guard let reply = try? JSONDecoder().decode(SettingsApplyReply.self, from: data), reply.id == request.id else {
                    throw CLIError.databaseError("Skilled Transcriber wrote a reply this command cannot read.", fix: "Update transcriber-cli and Skilled Transcriber to the same build.")
                }
                return reply
            }
            Thread.sleep(forTimeInterval: 0.05)
        } while Date() < deadline
        throw CLIError.databaseUnavailable(
            "Skilled Transcriber did not answer within \(Int(timeout)) seconds.",
            fix: "Close Skilled Transcriber, then run the command again. The command never writes the settings file beside a running app.")
    }
}

// MARK: - 7. COMMANDS
struct SettingsCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "settings",
        abstract: "List, read, change and reset app settings.",
        subcommands: [
            SettingsListCommand.self,
            SettingsGetCommand.self,
            SettingsSetCommand.self,
            SettingsResetCommand.self,
        ]
    )

    static let usageFix = "Run `transcriber-cli spec` for valid usage."

    static func failureContext(arguments: [String]) -> (command: String, context: CLIContext)? {
        guard arguments.first == "settings" else { return nil }
        let known = Set(configuration.subcommands.compactMap { $0.configuration.commandName })
        var command = "transcriber-cli settings"
        if arguments.count > 1, known.contains(arguments[1]) { command += " " + arguments[1] }
        func option(_ name: String) -> String? {
            var value: String?
            for (index, argument) in arguments.enumerated() {
                if argument == name, index + 1 < arguments.count, !arguments[index + 1].hasPrefix("-") {
                    value = arguments[index + 1]
                }
                if argument.hasPrefix(name + "=") { value = String(argument.dropFirst(name.count + 1)) }
            }
            return value
        }
        return (command, CLIContext(dbPath: option("--db-path"), supportDir: option("--support-dir")))
    }

    static func failureError(_ error: Error) -> CLIError {
        if let error = error as? CLIError { return error }
        if TranscriberCLI.exitCode(for: error).rawValue == ExitCode.validationFailure.rawValue {
            return .invalidInput(TranscriberCLI.message(for: error), fix: usageFix)
        }
        return .databaseError(error.localizedDescription)
    }

    static let specEntries: [CommandSpecPayload.SpecCommand] = [
        .init(
            name: "settings list",
            usage: "transcriber-cli settings list [--changed] [--json] [--support-dir <dir>]",
            summary: "List every setting Settings shows by section, with id, label, value now, default and choices. Keys and paths show as set or not set. --changed shows only values that differ from the default. Read-only.",
            examples: ["transcriber-cli settings list", "transcriber-cli settings list --changed --json"]),
        .init(
            name: "settings get",
            usage: "transcriber-cli settings get <id> [--json] [--support-dir <dir>]",
            summary: "Show one setting with its value now, default, choices and access. Read-only.",
            examples: ["transcriber-cli settings get call_end_countdown_seconds", "transcriber-cli settings get sound --json"]),
        .init(
            name: "settings set",
            usage: "transcriber-cli settings set <id> <value> [--yes] [--support-dir <dir>]",
            summary: "Change one settable setting. Without --yes it prints the old and the new value and writes nothing. With --yes the running app applies it through the relay, or the command writes one key of config.json with a dated backup when the app is closed, and reads it back. Secrets, paths, deletion, permission and download settings are refused with the place in Settings.",
            examples: ["transcriber-cli settings set call_end_countdown_seconds 15", "transcriber-cli settings set call_end_countdown_seconds 15 --yes"]),
        .init(
            name: "settings reset",
            usage: "transcriber-cli settings reset <id> [--yes] [--support-dir <dir>]",
            summary: "Return one settable setting to its default, under the same --yes rule as set.",
            examples: ["transcriber-cli settings reset call_end_countdown_seconds --yes"]),
    ]
}

struct SettingsListCommand: ParsableCommand {
    static let configuration = CommandConfiguration(commandName: "list", abstract: "List every setting Settings shows, by section. Read-only.")
    @OptionGroup var global: GlobalOptions
    @Flag(name: .long, help: "Show only values that differ from the default.") var changed = false
    @Flag(name: .long, help: "Print the JSON envelope instead of text.") var json = false

    func output() throws -> (SettingsListPayload, [String]) {
        try SettingsCLI.list(context: CLIContext(options: global), changedOnly: changed)
    }

    func run() throws {
        let (payload, warnings) = try output()
        if json {
            emitSuccess(command: "transcriber-cli settings list", data: payload, dbPath: CLIContext(options: global).databaseURL, warnings: warnings)
            return
        }
        var currentSection = ""
        for row in payload.settings {
            if row.sectionTitle != currentSection {
                currentSection = row.sectionTitle
                print(row.sectionTitle)
            }
            let value = row.value ?? "-"
            let fallback = row.defaultValue ?? "-"
            print("  \(row.id)  \(row.label) = \(value) (default \(fallback))")
        }
        for warning in warnings { print(warning) }
    }
}

struct SettingsGetCommand: ParsableCommand {
    static let configuration = CommandConfiguration(commandName: "get", abstract: "Show one setting. Read-only.")
    @OptionGroup var global: GlobalOptions
    @Argument(help: "Setting id.") var id: String
    @Flag(name: .long, help: "Print the JSON envelope instead of text.") var json = false

    func output() throws -> (SettingsRowPayload, [String]) {
        try SettingsCLI.get(context: CLIContext(options: global), id: id)
    }

    func run() throws {
        let (payload, warnings) = try output()
        if json {
            emitSuccess(command: "transcriber-cli settings get", data: payload, dbPath: CLIContext(options: global).databaseURL, warnings: warnings)
            return
        }
        print("\(payload.id)  \(payload.label) = \(payload.value ?? "-") (default \(payload.defaultValue ?? "-"))")
        if !payload.choices.isEmpty {
            print("Choices: \(payload.choices.map { "\($0.id) (\($0.label))" }.joined(separator: ", "))")
        }
        if let reason = payload.reason { print("Not settable here. \(reason).") }
        if let place = payload.place { print("Change it in \(place).") }
        for warning in warnings { print(warning) }
    }
}

struct SettingsSetCommand: ParsableCommand {
    static let configuration = CommandConfiguration(commandName: "set", abstract: "Change one settable setting. Needs --yes to write.")
    @OptionGroup var global: GlobalOptions
    @Argument(help: "Setting id.") var id: String
    @Argument(help: "New value, one of the choices from settings get.") var value: String
    @Flag(name: .long, help: "Write the change. Without it, nothing is written.") var yes = false

    func output(environment: SettingsWriteEnvironment = SettingsWriteEnvironment()) throws -> (SettingsWritePayload, [String]) {
        try SettingsCLI.set(context: CLIContext(options: global), id: id, value: value, yes: yes, environment: environment)
    }

    func run() throws {
        let (payload, warnings) = try output()
        emitSuccess(command: "transcriber-cli settings set", data: payload, dbPath: CLIContext(options: global).databaseURL, warnings: warnings)
    }
}

struct SettingsResetCommand: ParsableCommand {
    static let configuration = CommandConfiguration(commandName: "reset", abstract: "Return one settable setting to its default. Needs --yes to write.")
    @OptionGroup var global: GlobalOptions
    @Argument(help: "Setting id.") var id: String
    @Flag(name: .long, help: "Write the change. Without it, nothing is written.") var yes = false

    func output(environment: SettingsWriteEnvironment = SettingsWriteEnvironment()) throws -> (SettingsWritePayload, [String]) {
        try SettingsCLI.reset(context: CLIContext(options: global), id: id, yes: yes, environment: environment)
    }

    func run() throws {
        let (payload, warnings) = try output()
        emitSuccess(command: "transcriber-cli settings reset", data: payload, dbPath: CLIContext(options: global).databaseURL, warnings: warnings)
    }
}
