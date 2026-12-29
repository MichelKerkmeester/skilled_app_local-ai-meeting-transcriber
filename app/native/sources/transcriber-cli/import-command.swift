// ───────────────────────────────────────────────────────────────
// MODULE: Import Command
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import ArgumentParser
import Foundation
import TranscriberCore

// MARK: - 2. PAYLOADS
struct ImportWarningPayload: Encodable {
    let code: String
    let message: String
}

struct ImportSkippedFilePayload: Encodable {
    let name: String
    let code: String
    let reason: String
}

struct ImportPreviewItemPayload: Encodable {
    let id: String
    let sourceName: String
    let files: [String]
    let kind: String
    let title: String
    let date: String?
    let dateConfidence: String
    let dateSource: String
    let hasKnownTime: Bool
    let suggestedDate: String?
    let notes: String
    let transcript: String
    let durationSeconds: Double
    let people: [String]
    let tags: [String]
    let identity: String
    let warnings: [ImportWarningPayload]
    let alreadyImported: Bool
    let sameNameOtherContent: Bool
    let pairedTranscriptFile: String?
    let usePairedTranscript: Bool
    let ready: Bool
}

struct ImportPayload: Encodable {
    let action = "import"
    let written: Bool
    let confirmationRequired: Bool
    let confirmationCommand: String?
    let filesRead: Int
    let skippedFileCount: Int
    let skippedFiles: [ImportSkippedFilePayload]
    let items: [ImportPreviewItemPayload]
    let readyCount: Int
    let targetFolder: String
    let imported: Int?
    let skippedMeetings: Int?
    let meetingIDs: [Int64]?
    let verified: Bool?
}

// MARK: - 3. IMPORT CLI
enum ImportCLI {
    private static let isoFormatter = ISO8601DateFormatter()

    static func dateString(_ date: Date?) -> String? {
        date.map { isoFormatter.string(from: $0) }
    }

    static func itemPayload(_ item: FileImportPreviewItem) -> ImportPreviewItemPayload {
        ImportPreviewItemPayload(
            id: item.id,
            sourceName: item.sourceName,
            files: item.fileNames,
            kind: item.kind.rawValue,
            title: item.title,
            date: dateString(item.date),
            dateConfidence: item.dateConfidence.rawValue,
            dateSource: item.dateSource.rawValue,
            hasKnownTime: item.hasKnownTime,
            suggestedDate: dateString(item.suggestedDate),
            notes: item.notes,
            transcript: item.transcript,
            durationSeconds: item.durationSeconds,
            people: item.people,
            tags: item.tags,
            identity: item.identity,
            warnings: item.warnings.map { ImportWarningPayload(code: $0.code.rawValue, message: $0.message) },
            alreadyImported: item.alreadyImported,
            sameNameOtherContent: item.sameNameOtherContent,
            pairedTranscriptFile: item.pairedTranscriptFile,
            usePairedTranscript: item.usePairedTranscript,
            ready: item.isReadyToImport
        )
    }

    static func payload(
        preview: FileImportPreview,
        written: Bool,
        confirmationCommand: String?,
        report: FileImportReport?,
        verified: Bool?
    ) -> ImportPayload {
        ImportPayload(
            written: written,
            confirmationRequired: confirmationCommand != nil,
            confirmationCommand: confirmationCommand,
            filesRead: preview.items.count,
            skippedFileCount: preview.skippedCount,
            skippedFiles: preview.skipped.map {
                ImportSkippedFilePayload(name: $0.name, code: $0.code.rawValue, reason: $0.reason)
            },
            items: preview.items.map(itemPayload),
            readyCount: preview.readyCount,
            targetFolder: "Imported",
            imported: report?.imported,
            skippedMeetings: report?.skipped,
            meetingIDs: report?.meetingIDs,
            verified: verified
        )
    }

    static func pathURLs(_ paths: [String]) -> [URL] {
        let current = URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
        return paths.map { raw in
            let expanded = (raw as NSString).expandingTildeInPath
            if expanded.hasPrefix("/") { return URL(fileURLWithPath: expanded) }
            return URL(fileURLWithPath: expanded, relativeTo: current).standardizedFileURL
        }
    }

    static func confirmationCommand(paths: [String], context: CLIContext) -> String {
        let quoted = paths.map { SpeakerCLI.shellQuoted($0) }.joined(separator: " ")
        return "transcriber-cli import \(quoted) --yes\(context.storeArguments)"
    }

    static func run(
        context: CLIContext,
        paths: [String],
        yes: Bool
    ) throws -> (ImportPayload, [String]) {
        guard !paths.isEmpty else {
            throw CLIError.invalidInput(
                "Pass at least one file or folder to import.",
                fix: "Pass .md, .txt, .vtt or .srt files, or a folder that holds them."
            )
        }
        if yes {
            try ensureDatabaseAvailable(context, command: "transcriber-cli import")
        }
        var warnings: [String] = []
        let snapshot: FileImportLibrarySnapshot
        if context.store.databaseExists {
            let readingStore = DictationStore(databaseURL: context.databaseURL, readOnly: true)
            snapshot = (try? readingStore.fileImportLibrarySnapshot()) ?? .empty
        } else {
            snapshot = .empty
            if !yes { warnings.append("No Skilled Transcriber database exists at the resolved path, so earlier imports cannot be checked.") }
        }
        let preview: FileImportPreview
        do {
            preview = try FileImportReader.read(urls: pathURLs(paths), library: snapshot)
        } catch let error as FileImportError {
            throw CLIError.invalidInput(
                error.errorDescription ?? "The files could not be read.",
                fix: "Choose .md, .txt, .vtt or .srt files or a folder, no more than 50 MB and 10,000 files in all."
            )
        }
        let confirmation = confirmationCommand(paths: paths, context: context)
        guard yes else {
            return (payload(preview: preview, written: false, confirmationCommand: confirmation, report: nil, verified: nil), warnings)
        }
        let report: FileImportReport
        do {
            report = try context.store.importFiles(preview.items)
        } catch let error as FileImportError {
            throw CLIError.invalidInput(error.errorDescription ?? "The files could not be imported.")
        }
        var verified = true
        for id in report.meetingIDs {
            guard let meeting = try context.store.meeting(id: id), meeting.source == .fileImport else {
                verified = false
                continue
            }
        }
        if report.imported > 0 {
            TranscriberNotifications.postDataDidChange()
        }
        if preview.skippedCount > 0 {
            warnings.append("\(preview.skippedCount) other files were skipped.")
        }
        if report.skipped > 0 {
            warnings.append("\(report.skipped) meetings were skipped because they were already imported or not ready.")
        }
        return (
            payload(preview: preview, written: true, confirmationCommand: nil, report: report, verified: verified),
            warnings
        )
    }
}

// MARK: - 4. COMMAND
struct ImportCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "import",
        abstract: "Import markdown, text, VTT or SRT files as meetings. Preview first; write with --yes."
    )

    @OptionGroup var global: GlobalOptions
    @Argument(help: "Files or folders to import.") var paths: [String] = []
    @Flag(name: .long, help: "Write the meetings. Without it, only the preview is printed.") var yes = false

    static let usageFix = "Run `transcriber-cli spec` for valid usage."

    static func failureContext(arguments: [String]) -> (command: String, context: CLIContext)? {
        guard arguments.first == "import" else { return nil }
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
        return ("transcriber-cli import", CLIContext(dbPath: option("--db-path"), supportDir: option("--support-dir")))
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
            name: "import",
            usage: "transcriber-cli import <path>... [--yes] [--db-path <path>] [--support-dir <dir>]",
            summary: "Read .md, .txt, .vtt and .srt files or a folder into a preview of meetings with title, date confidence, notes, transcript, warnings and content identity. Without --yes it prints the preview and writes nothing. With --yes it stores the ready items in one transaction in the Imported folder, skips content already imported and reads the meetings back. No model summary is made and nothing is sent anywhere.",
            examples: ["transcriber-cli import notes.md transcript.vtt", "transcriber-cli import ./notes --yes"]
        ),
    ]

    func run() throws {
        let context = CLIContext(options: global, readOnly: !yes)
        let (payload, warnings) = try ImportCLI.run(context: context, paths: paths, yes: yes)
        emitSuccess(command: "transcriber-cli import", data: payload, dbPath: context.databaseURL, warnings: warnings)
    }
}
