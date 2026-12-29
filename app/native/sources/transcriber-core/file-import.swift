// ───────────────────────────────────────────────────────────────
// MODULE: File Import
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import CryptoKit
import Foundation

// MARK: - 2. ERRORS
public enum FileImportError: Error, LocalizedError {
    case invalid(String)

    public var errorDescription: String? {
        switch self {
        case .invalid(let message): return message
        }
    }
}

// MARK: - 3. KINDS AND WARNINGS
public enum FileImportKind: String, Codable, Sendable {
    case markdown
    case text
    case vtt
    case srt

    public static func from(fileName: String) -> FileImportKind? {
        switch URL(fileURLWithPath: fileName).pathExtension.lowercased() {
        case "md": return .markdown
        case "txt": return .text
        case "vtt": return .vtt
        case "srt": return .srt
        default: return nil
        }
    }
}

public enum FileImportDateSource: String, Codable, Sendable {
    case frontmatter
    case dateLine
    case fileName
    case none
}

public enum FileImportDateConfidence: String, Codable, Sendable {
    case exact
    case dateOnly
    case unclear
    case missing
}

public enum FileImportWarningCode: String, Codable, Sendable {
    case noTime
    case unclearDate
    case noDate
    case suggestedDate
    case brokenFrontmatter
    case embeddedPicture
    case pairedTranscript
    case duplicate
    case sameNameOtherContent
    case emptyFile
    case unreadable
    case skippedFile
    case outsideFolder
}

public struct FileImportWarning: Equatable, Sendable, Codable {
    public let code: FileImportWarningCode
    public let message: String

    public init(code: FileImportWarningCode, message: String) {
        self.code = code
        self.message = message
    }
}

// MARK: - 4. RECORD
public struct FileImportRecord: Sendable, Equatable {
    public let sourceName: String
    public let sourcePath: String
    public let kind: FileImportKind
    public let title: String
    public let date: Date?
    public let dateConfidence: FileImportDateConfidence
    public let dateSource: FileImportDateSource
    public let hasKnownTime: Bool
    public let suggestedDate: Date?
    public let notes: String
    public let transcript: String
    public let durationSeconds: Double
    public let people: [String]
    public let tags: [String]
    public let identity: String
    public let warnings: [FileImportWarning]

    public init(
        sourceName: String,
        sourcePath: String = "",
        kind: FileImportKind,
        title: String,
        date: Date?,
        dateConfidence: FileImportDateConfidence,
        dateSource: FileImportDateSource,
        hasKnownTime: Bool,
        suggestedDate: Date?,
        notes: String,
        transcript: String,
        durationSeconds: Double,
        people: [String],
        tags: [String],
        identity: String,
        warnings: [FileImportWarning]
    ) {
        self.sourceName = sourceName
        self.sourcePath = sourcePath
        self.kind = kind
        self.title = title
        self.date = date
        self.dateConfidence = dateConfidence
        self.dateSource = dateSource
        self.hasKnownTime = hasKnownTime
        self.suggestedDate = suggestedDate
        self.notes = notes
        self.transcript = transcript
        self.durationSeconds = durationSeconds
        self.people = people
        self.tags = tags
        self.identity = identity
        self.warnings = warnings
    }
}

// MARK: - 5. SKIPPED FILE AND LIBRARY SNAPSHOT
public struct FileImportSkippedFile: Sendable, Equatable {
    public let name: String
    public let code: FileImportWarningCode
    public let reason: String

    public init(name: String, code: FileImportWarningCode, reason: String) {
        self.name = name
        self.code = code
        self.reason = reason
    }
}

public struct FileImportLibrarySnapshot: Sendable, Equatable {
    public let importedIdentities: Set<String>
    public let identitiesByFileName: [String: Set<String>]

    public static let empty = FileImportLibrarySnapshot()

    public init(importedIdentities: Set<String> = [], identitiesByFileName: [String: Set<String>] = [:]) {
        self.importedIdentities = importedIdentities
        self.identitiesByFileName = identitiesByFileName
    }
}

// MARK: - 6. PREVIEW VALUE
public struct FileImportPreviewItem: Identifiable, Sendable, Equatable {
    public let id: String
    public let sourceName: String
    public let fileNames: [String]
    public let kind: FileImportKind
    public var title: String
    public var date: Date?
    public var dateConfidence: FileImportDateConfidence
    public let dateSource: FileImportDateSource
    public var hasKnownTime: Bool
    public let suggestedDate: Date?
    public let notes: String
    public let ownTranscript: String
    public let pairedTranscript: String?
    public let pairedTranscriptFile: String?
    public let pairedTranscriptDurationSeconds: Double?
    public let ownDurationSeconds: Double
    public let ownIdentity: String
    public let pairedIdentity: String?
    public var usePairedTranscript: Bool
    public var isIncluded: Bool
    public let people: [String]
    public let tags: [String]
    public let warnings: [FileImportWarning]
    public let alreadyImported: Bool
    public let sameNameOtherContent: Bool

    public init(
        id: String,
        sourceName: String,
        fileNames: [String],
        kind: FileImportKind,
        title: String,
        date: Date?,
        dateConfidence: FileImportDateConfidence,
        dateSource: FileImportDateSource,
        hasKnownTime: Bool,
        suggestedDate: Date? = nil,
        notes: String,
        ownTranscript: String,
        pairedTranscript: String? = nil,
        pairedTranscriptFile: String? = nil,
        pairedTranscriptDurationSeconds: Double? = nil,
        ownDurationSeconds: Double = 0,
        ownIdentity: String,
        pairedIdentity: String? = nil,
        usePairedTranscript: Bool = true,
        isIncluded: Bool = true,
        people: [String] = [],
        tags: [String] = [],
        warnings: [FileImportWarning] = [],
        alreadyImported: Bool = false,
        sameNameOtherContent: Bool = false
    ) {
        self.id = id
        self.sourceName = sourceName
        self.fileNames = fileNames
        self.kind = kind
        self.title = title
        self.date = date
        self.dateConfidence = dateConfidence
        self.dateSource = dateSource
        self.hasKnownTime = hasKnownTime
        self.suggestedDate = suggestedDate
        self.notes = notes
        self.ownTranscript = ownTranscript
        self.pairedTranscript = pairedTranscript
        self.pairedTranscriptFile = pairedTranscriptFile
        self.pairedTranscriptDurationSeconds = pairedTranscriptDurationSeconds
        self.ownDurationSeconds = ownDurationSeconds
        self.ownIdentity = ownIdentity
        self.pairedIdentity = pairedIdentity
        self.usePairedTranscript = usePairedTranscript
        self.isIncluded = isIncluded
        self.people = people
        self.tags = tags
        self.warnings = warnings
        self.alreadyImported = alreadyImported
        self.sameNameOtherContent = sameNameOtherContent
    }

    public var transcript: String {
        guard usePairedTranscript, let pairedTranscript else { return ownTranscript }
        return pairedTranscript
    }

    public var identity: String {
        guard usePairedTranscript, let pairedIdentity else { return ownIdentity }
        return pairedIdentity
    }

    public var durationSeconds: Double {
        guard usePairedTranscript, let pairedTranscriptDurationSeconds else { return ownDurationSeconds }
        return max(ownDurationSeconds, pairedTranscriptDurationSeconds)
    }

    public var isReadyToImport: Bool {
        isIncluded && !alreadyImported && !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && date != nil
    }

    public mutating func setDate(_ newDate: Date) {
        date = newDate
        dateConfidence = .exact
        hasKnownTime = true
    }
}

// MARK: - 7. PREVIEW
public struct FileImportPreview: Sendable, Equatable {
    public var items: [FileImportPreviewItem]
    public let skipped: [FileImportSkippedFile]

    public init(items: [FileImportPreviewItem], skipped: [FileImportSkippedFile] = []) {
        self.items = items
        self.skipped = skipped
    }

    public var skippedCount: Int { skipped.count }
    public var readyCount: Int { items.filter(\.isReadyToImport).count }
    public var newMeetingCount: Int { readyCount }
}

public struct FileImportReport: Sendable, Equatable {
    public let imported: Int
    public let skipped: Int
    public let meetingIDs: [Int64]
    public let folderName: String?

    public init(imported: Int, skipped: Int, meetingIDs: [Int64] = [], folderName: String? = nil) {
        self.imported = imported
        self.skipped = skipped
        self.meetingIDs = meetingIDs
        self.folderName = folderName
    }
}

// MARK: - 8. PURE FILE IMPORT
public enum FileImport {
    public static let maximumBytes = 50 * 1024 * 1024
    public static let maximumFiles = 10_000

    public static let supportedExtensions: Set<String> = ["md", "txt", "vtt", "srt"]

    private static let dateKeys = ["date", "created", "created_at", "start", "start_time", "started", "meeting_date"]
    private static let peopleKeys = ["people", "participants", "attendees"]
    private static let tagKeys = ["tags", "tag", "labels"]

    // MARK: 8.1 Decoding and normalization
    public static func normalize(_ text: String) -> String {
        var value = text
        if value.unicodeScalars.first == "\u{FEFF}" {
            value.removeFirst()
        }
        value = value.replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
        return value
    }

    public static func decodeText(_ data: Data) -> String? {
        if data.isEmpty { return "" }
        let bytes = [UInt8](data.prefix(4))
        if bytes.count >= 3, bytes[0] == 0xEF, bytes[1] == 0xBB, bytes[2] == 0xBF {
            guard let value = String(data: data.dropFirst(3), encoding: .utf8) else { return nil }
            return normalize(value)
        }
        if bytes.count >= 2, bytes[0] == 0xFF, bytes[1] == 0xFE {
            guard let value = String(data: data.dropFirst(2), encoding: .utf16LittleEndian) else { return nil }
            return normalize(value)
        }
        if bytes.count >= 2, bytes[0] == 0xFE, bytes[1] == 0xFF {
            guard let value = String(data: data.dropFirst(2), encoding: .utf16BigEndian) else { return nil }
            return normalize(value)
        }
        if let value = String(data: data, encoding: .utf8) {
            return normalize(value)
        }
        if let value = decodeUTF16WithoutBOM(data) {
            return normalize(value)
        }
        if let value = String(data: data, encoding: .windowsCP1252) {
            return normalize(value)
        }
        return nil
    }

    private static func decodeUTF16WithoutBOM(_ data: Data) -> String? {
        guard data.count >= 2, data.count % 2 == 0 else { return nil }
        var evenZero = 0
        var oddZero = 0
        let bytes = [UInt8](data.prefix(min(data.count, 512)))
        for (index, byte) in bytes.enumerated() where byte == 0 {
            if index % 2 == 0 { evenZero += 1 } else { oddZero += 1 }
        }
        let half = max(bytes.count / 2, 1)
        if oddZero * 2 > half {
            return String(data: data, encoding: .utf16LittleEndian)
        }
        if evenZero * 2 > half {
            return String(data: data, encoding: .utf16BigEndian)
        }
        return nil
    }

    public static func sha256Hex(_ text: String) -> String {
        SHA256.hash(data: Data(text.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    public static func combinedIdentity(_ first: String, _ second: String) -> String {
        sha256Hex(first + ":" + second)
    }

    // MARK: 8.2 Entry
    public static func parse(
        content: String,
        fileName: String,
        sourcePath: String = "",
        kind: FileImportKind? = nil,
        modifiedDate: Date? = nil,
        timeZone: TimeZone = .current
    ) -> FileImportRecord {
        let resolvedKind = kind ?? FileImportKind.from(fileName: fileName) ?? .text
        let normalized = normalize(content)
        let identity = sha256Hex(normalized)
        if resolvedKind == .vtt || resolvedKind == .srt {
            return parseCueFile(
                normalized: normalized,
                fileName: fileName,
                sourcePath: sourcePath,
                kind: resolvedKind,
                modifiedDate: modifiedDate,
                timeZone: timeZone,
                identity: identity
            )
        }
        return parseTextFile(
            normalized: normalized,
            fileName: fileName,
            sourcePath: sourcePath,
            kind: resolvedKind,
            modifiedDate: modifiedDate,
            timeZone: timeZone,
            identity: identity
        )
    }

    // MARK: 8.3 Markdown and text
    private struct FrontmatterEntry {
        let key: String
        let lowered: String
        let value: String
        let items: [String]
        let rawLines: [String]

        var displayValue: String {
            if items.count > 1 { return items.joined(separator: ", ") }
            if !value.isEmpty { return value }
            if !items.isEmpty { return items.joined(separator: ", ") }
            let rest = rawLines.dropFirst().map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
            return rest.isEmpty ? "" : rest.joined(separator: " ")
        }
    }

    private struct FrontmatterResult {
        let body: String
        let entries: [FrontmatterEntry]
        let broken: Bool
    }

    private struct DateResult {
        let date: Date?
        let confidence: FileImportDateConfidence
        let source: FileImportDateSource
        let hasKnownTime: Bool
        let warning: FileImportWarning?
    }

    private struct MarkdownExtraction {
        let title: String
        let notes: String
        let transcript: String
        let warnings: [FileImportWarning]
        let dateLine: DateLineHit?
    }

    private static func parseTextFile(
        normalized: String,
        fileName: String,
        sourcePath: String,
        kind: FileImportKind,
        modifiedDate: Date?,
        timeZone: TimeZone,
        identity: String
    ) -> FileImportRecord {
        var warnings: [FileImportWarning] = []
        if normalized.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            warnings.append(FileImportWarning(code: .emptyFile, message: "The file is empty."))
        }
        let frontmatter = parseFrontmatter(normalized)
        if frontmatter.broken {
            warnings.append(FileImportWarning(
                code: .brokenFrontmatter,
                message: "The frontmatter has no closing line, so the whole file is kept as notes."
            ))
        }
        var body = frontmatter.body
        let footerStripped = removingExportFooter(from: body)
        if footerStripped != body {
            body = footerStripped
        }

        let frontmatterEntries = frontmatter.entries
        let titleEntry = firstEntry(in: frontmatterEntries, keys: ["title"])
        let frontmatterTitle = titleEntry?.value.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let extracted = extractMarkdown(
            body: body,
            fileName: fileName,
            frontmatterTitle: frontmatterTitle.isEmpty ? nil : frontmatterTitle,
            timeZone: timeZone
        )
        warnings.append(contentsOf: extracted.warnings)

        // Date priority: frontmatter, Date line, file name.
        var usedKeys: Set<String> = []
        if let titleEntry { usedKeys.insert(titleEntry.key) }
        var dateResult: DateResult?
        for key in dateKeys {
            guard let entry = frontmatterEntries.first(where: { $0.lowered == key }) else { continue }
            if let parsed = parseDateText(entry.value, timeZone: timeZone) {
                switch parsed {
                case .parsed(let date, let hasTime):
                    dateResult = DateResult(
                        date: date,
                        confidence: hasTime ? .exact : .dateOnly,
                        source: .frontmatter,
                        hasKnownTime: hasTime,
                        warning: hasTime ? nil : FileImportWarning(code: .noTime, message: "No time known. The date is set to noon local time.")
                    )
                case .unclear:
                    dateResult = DateResult(
                        date: nil,
                        confidence: .unclear,
                        source: .frontmatter,
                        hasKnownTime: false,
                        warning: FileImportWarning(code: .unclearDate, message: "The date in the frontmatter is unclear. Choose the date before importing.")
                    )
                }
                usedKeys.insert(entry.key)
                break
            }
        }
        if dateResult == nil, let lineDate = extracted.dateLine {
            let parsed = parseDateText(lineDate.value, timeZone: timeZone, includeExportFormats: true)
            if let parsed {
                switch parsed {
                case .parsed(let date, let hasTime):
                    dateResult = DateResult(
                        date: date,
                        confidence: hasTime ? .exact : .dateOnly,
                        source: .dateLine,
                        hasKnownTime: hasTime,
                        warning: hasTime ? nil : FileImportWarning(code: .noTime, message: "No time known. The date is set to noon local time.")
                    )
                case .unclear:
                    dateResult = DateResult(
                        date: nil,
                        confidence: .unclear,
                        source: .dateLine,
                        hasKnownTime: false,
                        warning: FileImportWarning(code: .unclearDate, message: "The date is unclear. Choose the date before importing.")
                    )
                }
            }
        }
        if dateResult == nil, let fileDate = findDateInFileName(fileName, timeZone: timeZone) {
            switch fileDate {
            case .parsed(let date, let hasTime):
                dateResult = DateResult(
                    date: date,
                    confidence: hasTime ? .exact : .dateOnly,
                    source: .fileName,
                    hasKnownTime: hasTime,
                    warning: hasTime ? nil : FileImportWarning(code: .noTime, message: "No time known. The date is set to noon local time.")
                )
            case .unclear:
                dateResult = DateResult(
                    date: nil,
                    confidence: .unclear,
                    source: .fileName,
                    hasKnownTime: false,
                    warning: FileImportWarning(code: .unclearDate, message: "The date in the file name is unclear. Choose the date before importing.")
                )
            }
        }
        if let warning = dateResult?.warning { warnings.append(warning) }
        let finalDate: Date?
        let finalConfidence: FileImportDateConfidence
        let finalSource: FileImportDateSource
        let hasKnownTime: Bool
        var suggestedDate: Date?
        if let dateResult {
            finalDate = dateResult.date
            finalConfidence = dateResult.confidence
            finalSource = dateResult.source
            hasKnownTime = dateResult.hasKnownTime
        } else {
            finalDate = nil
            finalConfidence = .missing
            finalSource = .none
            hasKnownTime = false
            warnings.append(FileImportWarning(code: .noDate, message: "No date found. Choose a date before importing."))
            if let modifiedDate {
                suggestedDate = modifiedDate
                warnings.append(FileImportWarning(
                    code: .suggestedDate,
                    message: "The file change date is only a suggestion. It is not used as the meeting date."
                ))
            }
        }

        let people = knownValues(entries: frontmatterEntries, keys: peopleKeys, usedKeys: &usedKeys)
        // A meeting has no tags of its own, so the tags of a file also stay readable in the notes.
        var keysWithTags = usedKeys
        let tags = knownValues(entries: frontmatterEntries, keys: tagKeys, usedKeys: &keysWithTags)
        let fileDetails = frontmatterEntries.filter { !usedKeys.contains($0.key) && !$0.displayValue.isEmpty }
        let notesWithDetails = appendFileDetails(fileDetails, to: extracted.notes)
        if let pictureWarning = embeddedPictureWarning(in: notesWithDetails + "\n" + extracted.transcript) {
            warnings.append(pictureWarning)
        }
        let title = extracted.title.isEmpty ? titleFromFileName(fileName) : extracted.title
        return FileImportRecord(
            sourceName: fileName,
            sourcePath: sourcePath,
            kind: kind,
            title: title,
            date: finalDate,
            dateConfidence: finalConfidence,
            dateSource: finalSource,
            hasKnownTime: hasKnownTime,
            suggestedDate: suggestedDate,
            notes: notesWithDetails,
            transcript: extracted.transcript,
            durationSeconds: 0,
            people: people,
            tags: tags,
            identity: identity,
            warnings: warnings
        )
    }

    private static func firstEntry(in entries: [FrontmatterEntry], keys: [String]) -> FrontmatterEntry? {
        for key in keys {
            if let found = entries.first(where: { $0.lowered == key }) { return found }
        }
        return nil
    }

    private static func knownValues(entries: [FrontmatterEntry], keys: [String], usedKeys: inout Set<String>) -> [String] {
        var values: [String] = []
        for key in keys {
            guard let entry = entries.first(where: { $0.lowered == key }) else { continue }
            let items = entry.items.isEmpty ? [entry.value] : entry.items
            for item in items {
                let trimmed = item.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty { values.append(trimmed) }
            }
            usedKeys.insert(entry.key)
        }
        return values
    }

    private static func appendFileDetails(_ entries: [FrontmatterEntry], to notes: String) -> String {
        guard !entries.isEmpty else { return notes }
        let lines = entries.map { "- **\($0.key):** \($0.displayValue)" }.joined(separator: "\n")
        let details = "## File details\n\n\(lines)"
        let trimmed = notes.trimmingCharacters(in: .newlines)
        return trimmed.isEmpty ? details : trimmed + "\n\n" + details
    }

    private static func embeddedPictureWarning(in text: String) -> FileImportWarning? {
        let hasMarkdown = text.range(of: #"!\[[^\]]*\]\([^)]*\)"#, options: .regularExpression) != nil
        let hasHTML = text.range(of: #"<img\b"#, options: [.regularExpression, .caseInsensitive]) != nil
        guard hasMarkdown || hasHTML else { return nil }
        return FileImportWarning(code: .embeddedPicture, message: "An embedded picture stays as text and is not loaded.")
    }

    private static func parseFrontmatter(_ text: String) -> FrontmatterResult {
        let lines = text.components(separatedBy: "\n")
        guard let first = lines.first, first.trimmingCharacters(in: .whitespaces) == "---" else {
            return FrontmatterResult(body: text, entries: [], broken: false)
        }
        var closing: Int?
        for index in 1..<lines.count {
            let trimmed = lines[index].trimmingCharacters(in: .whitespaces)
            if trimmed == "---" || trimmed == "..." {
                closing = index
                break
            }
        }
        guard let closing else {
            return FrontmatterResult(body: text, entries: [], broken: true)
        }
        let fmLines = Array(lines[1..<closing])
        let body = lines[(closing + 1)...].joined(separator: "\n")
        var entries: [FrontmatterEntry] = []
        var currentKey: String?
        var currentRaw: [String] = []
        var malformed = false
        func flush() {
            guard let key = currentKey else { return }
            entries.append(makeEntry(key: key, rawLines: currentRaw))
            currentKey = nil
            currentRaw = []
        }
        for line in fmLines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty || trimmed.hasPrefix("#") { continue }
            if line.hasPrefix(" ") || line.hasPrefix("\t") {
                if currentKey != nil { currentRaw.append(line) } else { malformed = true }
                continue
            }
            if let colon = line.firstIndex(of: ":") {
                let key = String(line[..<colon]).trimmingCharacters(in: .whitespaces)
                let value = String(line[line.index(after: colon)...]).trimmingCharacters(in: .whitespaces)
                if !key.isEmpty, value.hasPrefix("[") && !value.hasSuffix("]") { malformed = true }
                if !key.isEmpty {
                    flush()
                    currentKey = key
                    currentRaw = [line]
                    continue
                }
            }
            if currentKey != nil {
                currentRaw.append(line)
            } else {
                malformed = true
            }
        }
        flush()
        if malformed {
            return FrontmatterResult(body: text, entries: [], broken: true)
        }
        return FrontmatterResult(body: body, entries: entries, broken: false)
    }

    private static func makeEntry(key: String, rawLines: [String]) -> FrontmatterEntry {
        let first = rawLines.first ?? ""
        let remainder: String
        if let colon = first.firstIndex(of: ":") {
            remainder = String(first[first.index(after: colon)...]).trimmingCharacters(in: .whitespaces)
        } else {
            remainder = ""
        }
        var items: [String] = []
        if remainder.hasPrefix("[") && remainder.hasSuffix("]") {
            let inside = remainder.dropFirst().dropLast()
            items = splitList(String(inside))
        } else if remainder.isEmpty {
            for line in rawLines.dropFirst() {
                let trimmed = line.trimmingCharacters(in: .whitespaces)
                if trimmed.hasPrefix("- ") {
                    items.append(unquote(String(trimmed.dropFirst(2))))
                }
            }
        }
        let scalar = items.isEmpty ? unquote(remainder) : ""
        return FrontmatterEntry(key: key, lowered: key.lowercased(), value: scalar, items: items, rawLines: rawLines)
    }

    private static func splitList(_ text: String) -> [String] {
        var values: [String] = []
        var current = ""
        var quote: Character?
        for character in text {
            if let active = quote {
                current.append(character)
                if character == active { quote = nil }
            } else if character == "\"" || character == "'" {
                quote = character
                current.append(character)
            } else if character == "," {
                values.append(unquote(current.trimmingCharacters(in: .whitespaces)))
                current = ""
            } else {
                current.append(character)
            }
        }
        if !current.trimmingCharacters(in: .whitespaces).isEmpty {
            values.append(unquote(current.trimmingCharacters(in: .whitespaces)))
        }
        return values.filter { !$0.isEmpty }
    }

    private static func unquote(_ value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 2 else { return trimmed }
        if (trimmed.hasPrefix("\"") && trimmed.hasSuffix("\"")) || (trimmed.hasPrefix("'") && trimmed.hasSuffix("'")) {
            let inner = String(trimmed.dropFirst().dropLast())
            return inner.replacingOccurrences(of: "\\\"", with: "\"").replacingOccurrences(of: "\\\\", with: "\\")
        }
        return trimmed
    }

    private static func removingExportFooter(from text: String) -> String {
        let marker = "\n\n---\n\n<img src=\"data:image/png;base64,"
        guard let rule = text.range(of: marker, options: .backwards) else { return text }
        let tail = String(text[rule.upperBound...])
        let parts = tail.components(separatedBy: "\n\n")
        guard parts.count == 2,
              parts[0].contains("\" alt=\""),
              parts[0].hasSuffix("logo\" width=\"24\" height=\"24\" />"),
              parts[1].hasPrefix("[Exported with "),
              parts[1].contains("](https://") else { return text }
        return String(text[..<rule.lowerBound])
    }

    private struct DateLineHit {
        let value: String
        let lineIndex: Int
    }

    private static func extractMarkdown(
        body: String,
        fileName: String,
        frontmatterTitle: String?,
        timeZone: TimeZone
    ) -> MarkdownExtraction {
        var lines = body.components(separatedBy: "\n")
        var warnings: [FileImportWarning] = []
        let dateHit = firstDateLine(in: lines)
        let exportHeader = exportHeaderEnd(in: lines)
        var removedIndices: Set<Int> = []
        var title: String?
        if let frontmatterTitle {
            title = frontmatterTitle
        } else if let heading = firstTitleHeading(in: lines) {
            title = heading.title
            if exportHeader == nil {
                removedIndices.insert(heading.index)
            }
        } else {
            title = titleFromFileName(fileName)
        }
        if let exportHeader {
            for index in 0..<exportHeader { removedIndices.insert(index) }
        }
        // Locate the transcript heading outside fenced code.
        let transcriptSection = findTranscriptSection(in: lines)
        var transcript = ""
        var transcriptHeadingIndex: Int?
        if let transcriptSection {
            transcriptHeadingIndex = transcriptSection.headingIndex
            let end = transcriptSection.endIndex
            for index in transcriptSection.headingIndex..<end { removedIndices.insert(index) }
            transcript = lines[(transcriptSection.headingIndex + 1)..<end]
                .joined(separator: "\n")
                .trimmingCharacters(in: .newlines)
        }
        if let transcriptHeadingIndex {
            // Remove a horizontal rule that separated notes from the transcript.
            var cursor = transcriptHeadingIndex - 1
            while cursor >= 0, lines[cursor].trimmingCharacters(in: .whitespaces).isEmpty { cursor -= 1 }
            if cursor >= 0, lines[cursor].trimmingCharacters(in: .whitespaces) == "---",
               exportHeader.map { cursor >= $0 } ?? true {
                removedIndices.insert(cursor)
            }
        }
        let remaining = lines.enumerated().filter { !removedIndices.contains($0.offset) }.map(\.element)
        var notes = remaining.joined(separator: "\n")
        notes = notes.trimmingCharacters(in: .newlines)
        return MarkdownExtraction(
            title: title ?? titleFromFileName(fileName),
            notes: notes,
            transcript: transcript,
            warnings: warnings,
            dateLine: dateHit
        )
    }

    private static func firstDateLine(in lines: [String]) -> DateLineHit? {
        for (index, line) in lines.prefix(20).enumerated() {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            let lower = trimmed.lowercased()
            var rest: String?
            if lower.hasPrefix("**date:**") {
                rest = String(trimmed.dropFirst("**date:**".count))
            } else if lower.hasPrefix("**date**:") {
                rest = String(trimmed.dropFirst("**date**:".count))
            } else if lower.hasPrefix("date:") {
                rest = String(trimmed.dropFirst("date:".count))
            }
            if let rest {
                let value = rest.trimmingCharacters(in: .whitespaces)
                if !value.isEmpty { return DateLineHit(value: value, lineIndex: index) }
            }
        }
        return nil
    }

    private static func firstTitleHeading(in lines: [String]) -> (index: Int, title: String)? {
        var inFence = false
        for (index, line) in lines.enumerated() {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("```") || trimmed.hasPrefix("~~~") {
                inFence.toggle()
                continue
            }
            guard !inFence else { continue }
            if trimmed.hasPrefix("# ") {
                var title = String(trimmed.dropFirst(2)).trimmingCharacters(in: .whitespaces)
                while title.hasSuffix("#") { title.removeLast() }
                title = title.trimmingCharacters(in: .whitespaces)
                if !title.isEmpty { return (index, title) }
            }
        }
        return nil
    }

    private static func exportHeaderEnd(in lines: [String]) -> Int? {
        guard let first = lines.first?.trimmingCharacters(in: .whitespaces), first.hasPrefix("# ") else { return nil }
        var cursor = 1
        while cursor < lines.count, lines[cursor].trimmingCharacters(in: .whitespaces).isEmpty { cursor += 1 }
        guard cursor < lines.count, lines[cursor].trimmingCharacters(in: .whitespaces).hasPrefix("**") else { return nil }
        var factCount = 0
        var hasWords = false
        while cursor < lines.count {
            let trimmed = lines[cursor].trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("**") && trimmed.contains(":**") {
                factCount += 1
                if trimmed.lowercased().hasPrefix("**words:**") { hasWords = true }
                cursor += 1
            } else {
                break
            }
        }
        guard factCount >= 2, hasWords else { return nil }
        while cursor < lines.count, lines[cursor].trimmingCharacters(in: .whitespaces).isEmpty { cursor += 1 }
        guard cursor < lines.count, lines[cursor].trimmingCharacters(in: .whitespaces) == "---" else { return nil }
        cursor += 1
        while cursor < lines.count, lines[cursor].trimmingCharacters(in: .whitespaces).isEmpty { cursor += 1 }
        return cursor
    }

    private struct TranscriptSection {
        let headingIndex: Int
        let endIndex: Int
    }

    private static func findTranscriptSection(in lines: [String]) -> TranscriptSection? {
        var inFence = false
        var heading: (index: Int, level: Int)?
        var index = 0
        while index < lines.count {
            let trimmed = lines[index].trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("```") || trimmed.hasPrefix("~~~") {
                inFence.toggle()
                index += 1
                continue
            }
            if !inFence, heading == nil, let parsed = transcriptHeading(trimmed) {
                heading = (index, parsed)
                index += 1
                continue
            }
            if let current = heading, !inFence, let level = headingLevel(trimmed), level <= current.level {
                return TranscriptSection(headingIndex: current.index, endIndex: index)
            }
            index += 1
        }
        if let current = heading {
            return TranscriptSection(headingIndex: current.index, endIndex: lines.count)
        }
        return nil
    }

    private static func headingLevel(_ line: String) -> Int? {
        var count = 0
        for character in line {
            if character == "#" { count += 1 } else { break }
        }
        guard count > 0, count <= 6 else { return nil }
        let remainder = line.dropFirst(count)
        guard remainder.first == " " else { return nil }
        return count
    }

    private static func transcriptHeading(_ line: String) -> Int? {
        guard let level = headingLevel(line) else { return nil }
        let text = line.dropFirst(level).trimmingCharacters(in: .whitespaces)
        var cleaned = text
        while cleaned.hasSuffix("#") { cleaned.removeLast() }
        cleaned = cleaned.trimmingCharacters(in: .whitespaces).lowercased()
        guard cleaned == "transcript" || cleaned == "raw transcript" else { return nil }
        return level
    }

    // MARK: 8.4 VTT and SRT
    private struct Cue {
        let start: Double
        let end: Double
        let speaker: String?
        let text: String
    }

    private static func parseCueFile(
        normalized: String,
        fileName: String,
        sourcePath: String,
        kind: FileImportKind,
        modifiedDate: Date?,
        timeZone: TimeZone,
        identity: String
    ) -> FileImportRecord {
        var warnings: [FileImportWarning] = []
        if normalized.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            warnings.append(FileImportWarning(code: .emptyFile, message: "The file is empty."))
        }
        let cues = kind == .vtt ? parseVTT(normalized) : parseSRT(normalized)
        let joined = joinCues(cues)
        let duration = cues.map(\.end).max() ?? 0
        let transcript = joined.joined(separator: "\n")
        if let pictureWarning = embeddedPictureWarning(in: transcript) { warnings.append(pictureWarning) }
        var dateResult: DateResult?
        if let fileDate = findDateInFileName(fileName, timeZone: timeZone) {
            switch fileDate {
            case .parsed(let date, let hasTime):
                dateResult = DateResult(
                    date: date,
                    confidence: hasTime ? .exact : .dateOnly,
                    source: .fileName,
                    hasKnownTime: hasTime,
                    warning: hasTime ? nil : FileImportWarning(code: .noTime, message: "No time known. The date is set to noon local time.")
                )
            case .unclear:
                dateResult = DateResult(
                    date: nil,
                    confidence: .unclear,
                    source: .fileName,
                    hasKnownTime: false,
                    warning: FileImportWarning(code: .unclearDate, message: "The date in the file name is unclear. Choose the date before importing.")
                )
            }
        }
        if let warning = dateResult?.warning { warnings.append(warning) }
        let finalDate: Date?
        let finalConfidence: FileImportDateConfidence
        let finalSource: FileImportDateSource
        let hasKnownTime: Bool
        var suggestedDate: Date?
        if let dateResult {
            finalDate = dateResult.date
            finalConfidence = dateResult.confidence
            finalSource = dateResult.source
            hasKnownTime = dateResult.hasKnownTime
        } else {
            finalDate = nil
            finalConfidence = .missing
            finalSource = .none
            hasKnownTime = false
            warnings.append(FileImportWarning(code: .noDate, message: "No date found. Choose a date before importing."))
            if let modifiedDate {
                suggestedDate = modifiedDate
                warnings.append(FileImportWarning(
                    code: .suggestedDate,
                    message: "The file change date is only a suggestion. It is not used as the meeting date."
                ))
            }
        }
        return FileImportRecord(
            sourceName: fileName,
            sourcePath: sourcePath,
            kind: kind,
            title: titleFromFileName(fileName),
            date: finalDate,
            dateConfidence: finalConfidence,
            dateSource: finalSource,
            hasKnownTime: hasKnownTime,
            suggestedDate: suggestedDate,
            notes: "",
            transcript: transcript,
            durationSeconds: duration,
            people: [],
            tags: [],
            identity: identity,
            warnings: warnings
        )
    }

    private static func parseVTT(_ text: String) -> [Cue] {
        let lines = text.components(separatedBy: "\n")
        var cues: [Cue] = []
        var index = 0
        if let first = lines.first?.trimmingCharacters(in: .whitespaces), first.uppercased().hasPrefix("WEBVTT") {
            index = 1
        }
        while index < lines.count {
            let trimmed = lines[index].trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty { index += 1; continue }
            let upper = trimmed.uppercased()
            if upper == "NOTE" || upper.hasPrefix("NOTE ") || upper == "STYLE" || upper == "REGION" || upper.hasPrefix("STYLE ") || upper.hasPrefix("REGION ") {
                index += 1
                while index < lines.count, !lines[index].trimmingCharacters(in: .whitespaces).isEmpty { index += 1 }
                continue
            }
            if let timeline = parseTimeline(trimmed) {
                index += 1
                var textLines: [String] = []
                while index < lines.count, !lines[index].trimmingCharacters(in: .whitespaces).isEmpty {
                    textLines.append(lines[index])
                    index += 1
                }
                let parsed = cueText(from: textLines)
                if !parsed.text.isEmpty {
                    cues.append(Cue(start: timeline.start, end: timeline.end, speaker: parsed.speaker, text: parsed.text))
                } else {
                    cues.append(Cue(start: timeline.start, end: timeline.end, speaker: parsed.speaker, text: ""))
                }
                continue
            }
            // Cue identifier or header metadata before a timeline.
            index += 1
        }
        return cues
    }

    private static func parseSRT(_ text: String) -> [Cue] {
        let lines = text.components(separatedBy: "\n")
        var cues: [Cue] = []
        var index = 0
        while index < lines.count {
            let trimmed = lines[index].trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty { index += 1; continue }
            // Skip a numeric cue index.
            if Int(trimmed) != nil {
                index += 1
                if index < lines.count, parseTimeline(lines[index].trimmingCharacters(in: .whitespaces)) == nil { continue }
            }
            guard index < lines.count, let timeline = parseTimeline(lines[index].trimmingCharacters(in: .whitespaces)) else {
                index += 1
                continue
            }
            index += 1
            var textLines: [String] = []
            while index < lines.count, !lines[index].trimmingCharacters(in: .whitespaces).isEmpty {
                textLines.append(lines[index])
                index += 1
            }
            let parsed = cueText(from: textLines)
            cues.append(Cue(start: timeline.start, end: timeline.end, speaker: parsed.speaker, text: parsed.text))
        }
        return cues
    }

    private static func parseTimeline(_ line: String) -> (start: Double, end: Double)? {
        guard let arrow = line.range(of: "-->") else { return nil }
        let left = line[..<arrow.lowerBound].trimmingCharacters(in: .whitespaces)
        let rightPart = line[arrow.upperBound...].trimmingCharacters(in: .whitespaces)
        let right = rightPart.split(separator: " ").first.map(String.init) ?? ""
        guard let start = parseCueTime(left), let end = parseCueTime(right) else { return nil }
        return (start, end)
    }

    private static func parseCueTime(_ text: String) -> Double? {
        let cleaned = text.replacingOccurrences(of: ",", with: ".")
        let parts = cleaned.split(separator: ":", omittingEmptySubsequences: false).map(String.init)
        guard parts.count == 2 || parts.count == 3 else { return nil }
        var hours = 0.0
        var minutes = 0.0
        var seconds = 0.0
        if parts.count == 3 {
            guard let h = Double(parts[0]), let m = Double(parts[1]) else { return nil }
            hours = h; minutes = m
            guard let s = Double(parts[2]) else { return nil }
            seconds = s
        } else {
            guard let m = Double(parts[0]), let s = Double(parts[1]) else { return nil }
            minutes = m; seconds = s
        }
        guard hours >= 0, minutes >= 0, minutes < 60, seconds >= 0, seconds < 60 else { return nil }
        return hours * 3_600 + minutes * 60 + seconds
    }

    private static func cueText(from lines: [String]) -> (speaker: String?, text: String) {
        var speaker: String?
        var parts: [String] = []
        for line in lines {
            let raw = line.trimmingCharacters(in: .whitespaces)
            if raw.isEmpty { continue }
            if let voice = voiceSpeaker(in: raw) {
                if speaker == nil { speaker = voice }
            }
            var cleaned = stripMarkup(raw).trimmingCharacters(in: .whitespaces)
            if let extracted = leadingSpeaker(in: cleaned) {
                if speaker == nil { speaker = extracted.speaker }
                cleaned = extracted.body
            }
            cleaned = decodeEntities(cleaned).trimmingCharacters(in: .whitespaces)
            if !cleaned.isEmpty { parts.append(cleaned) }
        }
        return (speaker, parts.joined(separator: " "))
    }

    private static func voiceSpeaker(in line: String) -> String? {
        let pattern = #"<v(?:\.[^\s>]+)?\s+([^>]+)>"#
        guard let match = firstMatch(pattern, in: line),
              let name = group(1, match, line)?.trimmingCharacters(in: .whitespaces),
              !name.isEmpty else { return nil }
        return name
    }

    private static func stripMarkup(_ text: String) -> String {
        text.replacingOccurrences(of: #"<[^>]+>"#, with: "", options: .regularExpression)
            .replacingOccurrences(of: #"</?v[^>]*>"#, with: "", options: [.regularExpression, .caseInsensitive])
    }

    private static func decodeEntities(_ text: String) -> String {
        text.replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&lt;", with: "<")
            .replacingOccurrences(of: "&gt;", with: ">")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'")
            .replacingOccurrences(of: "&nbsp;", with: " ")
    }

    private static func leadingSpeaker(in text: String) -> (speaker: String, body: String)? {
        guard let colon = text.range(of: ": ") else { return nil }
        let label = String(text[..<colon.lowerBound]).trimmingCharacters(in: .whitespaces)
        guard isSpeakerLabel(label) else { return nil }
        let body = String(text[colon.upperBound...]).trimmingCharacters(in: .whitespaces)
        guard !body.isEmpty else { return nil }
        return (label, body)
    }

    private static func isSpeakerLabel(_ label: String) -> Bool {
        guard !label.isEmpty, label.count <= 32 else { return false }
        let lowered = label.lowercased()
        if ["you", "others", "multiple speakers", "unknown speaker"].contains(lowered) { return true }
        if label.range(of: #"^(Speaker|Local speaker)\s+\d+$"#, options: [.regularExpression, .caseInsensitive]) != nil { return true }
        let words = label.split(separator: " ")
        guard !words.isEmpty, words.count <= 4 else { return false }
        let particles: Set<String> = ["al", "bin", "da", "de", "del", "den", "der", "di", "du", "la", "le", "ten", "ter", "van", "von"]
        for (index, word) in words.enumerated() {
            guard let first = word.first, word.allSatisfy({ $0.isLetter || $0.isNumber || $0 == "-" || $0 == "'" || $0 == "." || $0 == "\u{2019}" }) else { return false }
            if first.isUppercase { continue }
            if index > 0, index < words.count - 1, particles.contains(String(word)) { continue }
            return false
        }
        return true
    }

    private static func joinCues(_ cues: [Cue]) -> [String] {
        struct Line {
            var start: Double
            var speaker: String?
            var text: String
        }
        var lines: [Line] = []
        for cue in cues {
            let text = cue.text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty else { continue }
            if let last = lines.last, last.speaker == cue.speaker {
                lines[lines.count - 1].text += " " + text
            } else {
                lines.append(Line(start: cue.start, speaker: cue.speaker, text: text))
            }
        }
        return lines.map { line in
            let total = max(0, Int(line.start.rounded(.down)))
            let stamp = String(format: "%02d:%02d:%02d", total / 3_600, total % 3_600 / 60, total % 60)
            if let speaker = line.speaker {
                return "[\(stamp)] \(speaker): \(line.text)"
            }
            return "[\(stamp)] \(line.text)"
        }
    }

    // MARK: 8.5 Dates
    private enum ParsedDateValue {
        case parsed(Date, hasTime: Bool)
        case unclear
    }

    private static func parseDateText(
        _ raw: String,
        timeZone: TimeZone,
        includeExportFormats: Bool = false
    ) -> ParsedDateValue? {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return nil }
        if let iso = parseISODateTime(text, timeZone: timeZone) { return iso }
        if let date = parseDottedDate(text, timeZone: timeZone) { return date }
        if let date = parseSlashDate(text, timeZone: timeZone) { return date }
        if let date = parseMonthNameDate(text, timeZone: timeZone) { return date }
        if includeExportFormats, let date = parseLocalizedExportDate(text, timeZone: timeZone) { return date }
        return nil
    }

    private static func parseISODateTime(_ text: String, timeZone: TimeZone) -> ParsedDateValue? {
        let zonePattern = #"^\s*(\d{4})-(\d{1,2})-(\d{1,2})[T ](\d{1,2}):(\d{2})(?::(\d{2})(?:\.\d+)?)?\s*(Z|[+-]\d{2}:?\d{2})\s*$"#
        if let match = firstMatch(zonePattern, in: text) {
            let year = Int(group(1, match, text) ?? "") ?? 0
            let month = Int(group(2, match, text) ?? "") ?? 0
            let day = Int(group(3, match, text) ?? "") ?? 0
            let hour = Int(group(4, match, text) ?? "") ?? 0
            let minute = Int(group(5, match, text) ?? "") ?? 0
            let second = Int(group(6, match, text) ?? "") ?? 0
            let zoneText = group(7, match, text) ?? "Z"
            guard let zone = parsedTimeZone(from: zoneText) else { return nil }
            guard let date = makeDate(year: year, month: month, day: day, hour: hour, minute: minute, second: second, timeZone: zone) else { return nil }
            return .parsed(date, hasTime: true)
        }
        let localPattern = #"^\s*(\d{4})-(\d{1,2})-(\d{1,2})(?:[T ](\d{1,2}):(\d{2})(?::(\d{2}))?)?\s*$"#
        if let match = firstMatch(localPattern, in: text) {
            let year = Int(group(1, match, text) ?? "") ?? 0
            let month = Int(group(2, match, text) ?? "") ?? 0
            let day = Int(group(3, match, text) ?? "") ?? 0
            if let hourText = group(4, match, text) {
                let hour = Int(hourText) ?? 0
                let minute = Int(group(5, match, text) ?? "") ?? 0
                let second = Int(group(6, match, text) ?? "") ?? 0
                guard let date = makeDate(year: year, month: month, day: day, hour: hour, minute: minute, second: second, timeZone: timeZone) else { return nil }
                return .parsed(date, hasTime: true)
            }
            guard let date = makeDate(year: year, month: month, day: day, hour: 12, minute: 0, second: 0, timeZone: timeZone) else { return nil }
            return .parsed(date, hasTime: false)
        }
        // Compact ISO with zone where the space separates date and time was tried above.
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime]
        let isoFractional = ISO8601DateFormatter()
        isoFractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let candidate = text.replacingOccurrences(of: " ", with: "T")
        if let date = isoFractional.date(from: candidate) ?? isoFormatter.date(from: candidate) {
            return .parsed(date, hasTime: true)
        }
        return nil
    }

    private static func parseDottedDate(_ text: String, timeZone: TimeZone) -> ParsedDateValue? {
        let pattern = #"^\s*(\d{1,2})\.(\d{1,2})\.(\d{4})(?:[ T](\d{1,2}):(\d{2})(?::(\d{2}))?)?\s*$"#
        guard let match = firstMatch(pattern, in: text) else { return nil }
        let day = Int(group(1, match, text) ?? "") ?? 0
        let month = Int(group(2, match, text) ?? "") ?? 0
        let year = Int(group(3, match, text) ?? "") ?? 0
        return makeDateValue(day: day, month: month, year: year, match: match, text: text, timeZone: timeZone)
    }

    private static func parseSlashDate(_ text: String, timeZone: TimeZone) -> ParsedDateValue? {
        let pattern = #"^\s*(\d{1,2})/(\d{1,2})/(\d{4})(?:[ T](\d{1,2}):(\d{2})(?::(\d{2}))?)?\s*$"#
        guard let match = firstMatch(pattern, in: text) else { return nil }
        let first = Int(group(1, match, text) ?? "") ?? 0
        let second = Int(group(2, match, text) ?? "") ?? 0
        let year = Int(group(3, match, text) ?? "") ?? 0
        let day: Int
        let month: Int
        if first == second {
            day = first; month = second
        } else if first > 12 {
            day = first; month = second
        } else if second > 12 {
            month = first; day = second
        } else {
            return .unclear
        }
        return makeDateValue(day: day, month: month, year: year, match: match, text: text, timeZone: timeZone)
    }

    private static func makeDateValue(
        day: Int,
        month: Int,
        year: Int,
        match: NSTextCheckingResult,
        text: String,
        timeZone: TimeZone
    ) -> ParsedDateValue? {
        if let hourText = group(4, match, text) {
            let hour = Int(hourText) ?? 0
            let minute = Int(group(5, match, text) ?? "") ?? 0
            let second = Int(group(6, match, text) ?? "") ?? 0
            guard let date = makeDate(year: year, month: month, day: day, hour: hour, minute: minute, second: second, timeZone: timeZone) else { return nil }
            return .parsed(date, hasTime: true)
        }
        guard let date = makeDate(year: year, month: month, day: day, hour: 12, minute: 0, second: 0, timeZone: timeZone) else { return nil }
        return .parsed(date, hasTime: false)
    }

    private static func parseMonthNameDate(_ text: String, timeZone: TimeZone) -> ParsedDateValue? {
        let dayFirst = #"^\s*(\d{1,2})\s+([A-Za-z]{3,9})\.?,?\s+(\d{4})(?:[ T,]+(\d{1,2}):(\d{2})(?::(\d{2}))?\s*(AM|PM)?)?\s*$"#
        if let match = firstMatch(dayFirst, in: text),
           let month = monthNumber(group(2, match, text) ?? "") {
            let day = Int(group(1, match, text) ?? "") ?? 0
            let year = Int(group(3, match, text) ?? "") ?? 0
            return makeNamedDate(day: day, month: month, year: year, match: match, text: text, timeZone: timeZone)
        }
        let monthFirst = #"^\s*([A-Za-z]{3,9})\.?\s+(\d{1,2}),?\s+(\d{4})(?:(?:\s+at\s+|,?\s+)(\d{1,2}):(\d{2})(?::(\d{2}))?\s*(AM|PM)?)?\s*$"#
        if let match = firstMatch(monthFirst, in: text),
           let month = monthNumber(group(1, match, text) ?? "") {
            let day = Int(group(2, match, text) ?? "") ?? 0
            let year = Int(group(3, match, text) ?? "") ?? 0
            return makeNamedDate(day: day, month: month, year: year, match: match, text: text, timeZone: timeZone)
        }
        return nil
    }

    private static func makeNamedDate(
        day: Int,
        month: Int,
        year: Int,
        match: NSTextCheckingResult,
        text: String,
        timeZone: TimeZone
    ) -> ParsedDateValue? {
        if let hourText = group(4, match, text) {
            var hour = Int(hourText) ?? 0
            let minute = Int(group(5, match, text) ?? "") ?? 0
            let second = Int(group(6, match, text) ?? "") ?? 0
            if let meridiem = group(7, match, text)?.lowercased() {
                if meridiem == "pm", hour < 12 { hour += 12 }
                if meridiem == "am", hour == 12 { hour = 0 }
            }
            guard let date = makeDate(year: year, month: month, day: day, hour: hour, minute: minute, second: second, timeZone: timeZone) else { return nil }
            return .parsed(date, hasTime: true)
        }
        guard let date = makeDate(year: year, month: month, day: day, hour: 12, minute: 0, second: 0, timeZone: timeZone) else { return nil }
        return .parsed(date, hasTime: false)
    }

    private static func parseLocalizedExportDate(_ text: String, timeZone: TimeZone) -> ParsedDateValue? {
        let formatter = DateFormatter()
        formatter.locale = .current
        formatter.timeZone = timeZone
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        if let date = formatter.date(from: text) { return .parsed(date, hasTime: true) }
        let patterns = [
            "MMM d, yyyy 'at' h:mm a", "MMM d, yyyy, h:mm a", "MMM d, yyyy 'at' HH:mm", "MMM d, yyyy, HH:mm",
            "d MMM yyyy 'at' HH:mm", "d MMM yyyy, HH:mm", "d MMM yyyy 'at' h:mm a", "d MMM yyyy, h:mm a",
        ]
        for pattern in patterns {
            let parser = DateFormatter()
            parser.locale = Locale(identifier: "en_US_POSIX")
            parser.timeZone = timeZone
            parser.dateFormat = pattern
            if let date = parser.date(from: text) { return .parsed(date, hasTime: true) }
        }
        return nil
    }

    private static func monthNumber(_ name: String) -> Int? {
        let key = name.lowercased().replacingOccurrences(of: ".", with: "")
        let months: [String: Int] = [
            "jan": 1, "january": 1, "feb": 2, "february": 2, "mar": 3, "march": 3,
            "apr": 4, "april": 4, "may": 5, "jun": 6, "june": 6, "jul": 7, "july": 7,
            "aug": 8, "august": 8, "sep": 9, "sept": 9, "september": 9, "oct": 10, "october": 10,
            "nov": 11, "november": 11, "dec": 12, "december": 12,
        ]
        return months[key]
    }

    private static func parsedTimeZone(from text: String) -> TimeZone? {
        if text.uppercased() == "Z" { return TimeZone(secondsFromGMT: 0) }
        var value = text
        let sign = value.hasPrefix("-") ? -1 : 1
        value = String(value.dropFirst())
        value = value.replacingOccurrences(of: ":", with: "")
        guard value.count == 4, let hours = Int(value.prefix(2)), let minutes = Int(value.suffix(2)),
              hours <= 23, minutes <= 59 else { return nil }
        return TimeZone(secondsFromGMT: sign * (hours * 3_600 + minutes * 60))
    }

    private static func makeDate(year: Int, month: Int, day: Int, hour: Int, minute: Int, second: Int, timeZone: TimeZone) -> Date? {
        guard (1...12).contains(month), (1...31).contains(day), (0...23).contains(hour), (0...59).contains(minute), (0...59).contains(second) else { return nil }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = hour
        components.minute = minute
        components.second = second
        guard let date = calendar.date(from: components) else { return nil }
        let check = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        guard check.year == year, check.month == month, check.day == day, check.hour == hour, check.minute == minute, check.second == second else { return nil }
        return date
    }

    private static func findDateInFileName(_ fileName: String, timeZone: TimeZone) -> ParsedDateValue? {
        let stem = URL(fileURLWithPath: fileName).deletingPathExtension().lastPathComponent
        let patterns = [
            #"\d{4}-\d{2}-\d{2}(?:[T ]\d{1,2}:\d{2}(?::\d{2})?)?"#,
            #"\d{1,2}\.\d{1,2}\.\d{4}"#,
            #"\d{1,2}/\d{1,2}/\d{4}"#,
            #"\d{1,2}[\s_-]+[A-Za-z]{3,9}\.?,?[\s_-]+\d{4}"#,
        ]
        for pattern in patterns {
            guard let match = firstMatch(pattern, in: stem) else { continue }
            var token = (group(0, match, stem) ?? "").trimmingCharacters(in: .whitespaces)
            if pattern.contains("[A-Za-z]") {
                token = token.replacingOccurrences(of: "_", with: " ")
                    .replacingOccurrences(of: "-", with: " ")
                    .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            }
            if let parsed = parseDateText(token, timeZone: timeZone, includeExportFormats: false) {
                return parsed
            }
        }
        return nil
    }

    private static func titleFromFileName(_ fileName: String) -> String {
        let stem = URL(fileURLWithPath: fileName).deletingPathExtension().lastPathComponent
        var result = stem
        let patterns = [
            #"\d{4}-\d{2}-\d{2}(?:[T ]\d{1,2}:\d{2}(?::\d{2})?)?"#,
            #"\d{1,2}\.\d{1,2}\.\d{4}"#,
            #"\d{1,2}/\d{1,2}/\d{4}"#,
            #"\d{1,2}[\s_-]+[A-Za-z]{3,9}\.?,?[\s_-]+\d{4}"#,
        ]
        for pattern in patterns {
            result = result.replacingOccurrences(of: pattern, with: " ", options: .regularExpression)
        }
        result = result.replacingOccurrences(of: #"[\s_\-\.]+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespaces)
        return result.isEmpty ? "Imported meeting" : result
    }

    // MARK: 8.6 Preview and pairing
    public static func preview(
        records: [FileImportRecord],
        skipped: [FileImportSkippedFile] = [],
        library: FileImportLibrarySnapshot = .empty
    ) -> FileImportPreview {
        var transcriptCandidates: [String: [FileImportRecord]] = [:]
        for record in records where record.kind == .vtt || record.kind == .srt {
            transcriptCandidates[pairKey(for: record), default: []].append(record)
        }
        for key in transcriptCandidates.keys {
            transcriptCandidates[key]?.sort { lhs, rhs in
                if lhs.kind != rhs.kind { return lhs.kind == .vtt }
                return lhs.sourcePath < rhs.sourcePath
            }
        }
        var pairedTranscriptByMarkdown: [String: FileImportRecord] = [:]
        var consumed: Set<String> = []
        for record in records where record.kind == .markdown {
            let key = pairKey(for: record)
            guard let candidate = transcriptCandidates[key]?.first(where: { !consumed.contains($0.sourcePath) }) else { continue }
            consumed.insert(candidate.sourcePath)
            pairedTranscriptByMarkdown[record.sourcePath] = candidate
        }
        var items: [FileImportPreviewItem] = []
        var seenIdentities: Set<String> = []
        var seenFileNames: [String: Set<String>] = [:]
        for record in records {
            if record.kind == .vtt || record.kind == .srt, consumed.contains(record.sourcePath) { continue }
            if record.kind == .markdown, let paired = pairedTranscriptByMarkdown[record.sourcePath] {
                let identity = combinedIdentity(record.identity, paired.identity)
                let item = makePreviewItem(
                    record: record,
                    paired: paired,
                    identity: identity,
                    library: library,
                    seenIdentities: seenIdentities,
                    seenFileNames: seenFileNames
                )
                items.append(item)
                seenIdentities.insert(identity)
                seenFileNames[record.sourceName, default: []].insert(identity)
                seenFileNames[paired.sourceName, default: []].insert(identity)
                continue
            }
            let item = makePreviewItem(
                record: record,
                paired: nil,
                identity: record.identity,
                library: library,
                seenIdentities: seenIdentities,
                seenFileNames: seenFileNames
            )
            items.append(item)
            seenIdentities.insert(record.identity)
            seenFileNames[record.sourceName, default: []].insert(record.identity)
        }
        return FileImportPreview(items: items, skipped: skipped)
    }

    private static func pairKey(for record: FileImportRecord) -> String {
        let url = URL(fileURLWithPath: record.sourcePath.isEmpty ? "/\(record.sourceName)" : record.sourcePath)
        let directory = url.deletingLastPathComponent().standardizedFileURL.path
        let stem = url.deletingPathExtension().lastPathComponent.lowercased()
        return directory + "/" + stem
    }

    private static func makePreviewItem(
        record: FileImportRecord,
        paired: FileImportRecord?,
        identity: String,
        library: FileImportLibrarySnapshot,
        seenIdentities: Set<String>,
        seenFileNames: [String: Set<String>]
    ) -> FileImportPreviewItem {
        var warnings = record.warnings
        if let paired {
            warnings.append(contentsOf: paired.warnings.filter {
                $0.code != .noDate && $0.code != .suggestedDate && $0.code != .unclearDate && $0.code != .noTime
            })
            warnings.append(FileImportWarning(
                code: .pairedTranscript,
                message: "A transcript file beside this markdown is included as one meeting."
            ))
        }
        let alreadyImported = library.importedIdentities.contains(identity) || seenIdentities.contains(identity)
        if alreadyImported {
            warnings.append(FileImportWarning(code: .duplicate, message: "This file was imported before and is skipped."))
        }
        let knownIdentities = (library.identitiesByFileName[record.sourceName] ?? []).union(seenFileNames[record.sourceName] ?? [])
        let sameNameOtherContent = knownIdentities.contains(where: { $0 != identity })
        if sameNameOtherContent {
            warnings.append(FileImportWarning(
                code: .sameNameOtherContent,
                message: "A meeting with this file name was imported before with different text. This will be added as a new meeting."
            ))
        }
        let baseID = record.sourcePath.isEmpty ? record.sourceName : record.sourcePath
        return FileImportPreviewItem(
            id: baseID + "#" + identity,
            sourceName: record.sourceName,
            fileNames: [record.sourceName] + (paired.map { [$0.sourceName] } ?? []),
            kind: record.kind,
            title: record.title,
            date: record.date,
            dateConfidence: record.dateConfidence,
            dateSource: record.dateSource,
            hasKnownTime: record.hasKnownTime,
            suggestedDate: record.suggestedDate,
            notes: record.notes,
            ownTranscript: record.transcript,
            pairedTranscript: paired?.transcript,
            pairedTranscriptFile: paired?.sourceName,
            pairedTranscriptDurationSeconds: paired?.durationSeconds,
            ownDurationSeconds: record.durationSeconds,
            ownIdentity: record.identity,
            pairedIdentity: paired.map { combinedIdentity(record.identity, $0.identity) },
            usePairedTranscript: paired != nil,
            isIncluded: true,
            people: record.people,
            tags: record.tags,
            warnings: warnings,
            alreadyImported: alreadyImported,
            sameNameOtherContent: sameNameOtherContent
        )
    }

    // MARK: 8.7 Regex helpers
    private static func firstMatch(_ pattern: String, in text: String) -> NSTextCheckingResult? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return nil }
        let range = NSRange(text.startIndex..., in: text)
        return regex.firstMatch(in: text, options: [], range: range)
    }

    private static func group(_ index: Int, _ match: NSTextCheckingResult, _ text: String) -> String? {
        guard index < match.numberOfRanges, let range = Range(match.range(at: index), in: text) else { return nil }
        return String(text[range])
    }
}
