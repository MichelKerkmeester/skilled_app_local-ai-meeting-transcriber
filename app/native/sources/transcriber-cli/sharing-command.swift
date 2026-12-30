// ───────────────────────────────────────────────────────────────
// MODULE: Sharing Command
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The mark "Do not share" as the command line carries it: beside every meeting it gives, before
// the text, and a command that sets it. No command removes it, so only a person can.
import ArgumentParser
import Foundation
import TranscriberCore
import TranscriberApp

// MARK: - 1. THE RULE IN WORDS
enum SharingCLI {
    /// Said once by `spec` and `info`, so any AI that reads the command line learns it.
    static let explanation = "A meeting marked \(MeetingSharing.label) carries \"sharing\": {\"allowed\": false, \"rule\": ...} before its text. "
        + "You may read its text. \(MeetingSharing.rule) Leave such a meeting out, and say that it was left out and why. "
        + "`meetings do-not-share <id>` sets the mark. No command removes it: only the person can, in the app."

    /// One row with the mark of its meeting, when it has one.
    static func marked<Row: Encodable>(_ rows: [Row], store: DictationStore, meetingID: (Row) -> Int64) -> [Marked<Row>] {
        let states = store.meetingSharingStates(ids: rows.map(meetingID))
        return rows.map { Marked($0, states[meetingID($0)] ?? .unknown) }
    }

    static func marked<Row: Encodable>(_ row: Row, store: DictationStore, meetingID: Int64) -> Marked<Row> {
        Marked(row, store.meetingSharingState(id: meetingID))
    }
}

/// A payload with its mark as one more key of the same object. The underscore sorts it first, and
/// `emitJSON` prints it as `sharing`.
struct Marked<Base: Encodable>: Encodable {
    let base: Base
    let sharing: MeetingSharingNote?

    init(_ base: Base, _ state: MeetingSharingState) {
        self.base = base
        sharing = MeetingSharingNote(state)
    }

    private enum CodingKeys: String, CodingKey { case sharing = "_sharing" }

    func encode(to encoder: Encoder) throws {
        try base.encode(to: encoder)
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(sharing, forKey: .sharing)
    }
}

// MARK: - 2. SET THE MARK
struct MeetingDoNotShareRow: Encodable {
    let id: Int64
    let title: String
    let changed: Bool
}

struct MeetingsDoNotShareCommand: ParsableCommand {
    static let configuration = CommandConfiguration(commandName: "do-not-share", abstract: "Mark meetings Do not share. Only the person can remove the mark, in the app.")
    @OptionGroup var global: GlobalOptions
    @Argument(help: "Meeting IDs") var ids: [Int64]

    static let specEntry = CommandSpecPayload.SpecCommand(
        name: "meetings do-not-share", usage: "transcriber-cli meetings do-not-share <id>... [--db-path <path>] [--support-dir <dir>]",
        summary: "Mark meetings Do not share, so export, the hook and this command line stop them. There is no command and no flag that removes the mark.",
        examples: ["transcriber-cli meetings do-not-share 42 43"])

    static func rows(context: CLIContext, ids: [Int64]) throws -> [MeetingDoNotShareRow] {
        let store = context.store
        let meetings = try ids.map { id in
            guard let meeting = try store.meeting(id: id) else {
                throw CLIError.notFound("No meeting exists with id \(id).", fix: "Run `transcriber-cli meetings list` to find a valid ID. Nothing was marked.")
            }
            return meeting
        }
        let changed = Set(try store.setDoNotShare(true, meetingIDs: ids))
        return meetings.map { MeetingDoNotShareRow(id: $0.id, title: $0.title, changed: changed.contains($0.id)) }
    }

    func run() throws {
        guard !ids.isEmpty else { throw CLIError.invalidInput("No meeting id was given.", fix: "Pass one or more ids.") }
        let context = CLIContext(options: global)
        try ensureDatabaseAvailable(context, command: "transcriber-cli meetings do-not-share")
        let (rows, warnings) = try withMigration(context) { try Self.rows(context: context, ids: ids) }
        if rows.contains(where: \.changed) { TranscriberNotifications.postDataDidChange() }
        emitSuccess(command: "transcriber-cli meetings do-not-share",
                    data: SharingCLI.marked(rows, store: context.store, meetingID: \.id),
                    dbPath: context.databaseURL, warnings: warnings)
    }
}
