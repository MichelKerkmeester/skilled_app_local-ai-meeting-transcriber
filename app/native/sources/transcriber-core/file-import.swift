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
    case otherTranscriptInNotes
    case brokenTranscript
    case unsureEncoding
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
    /// The hash of the text alone. Earlier imports are stored under it.
    public let contentHash: String
    public let usesFileNameTitle: Bool
    public let usesFileNameDate: Bool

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
        warnings: [FileImportWarning],
        contentHash: String? = nil,
        usesFileNameTitle: Bool = false,
        usesFileNameDate: Bool = false
    ) {
        self.contentHash = contentHash ?? identity
        self.usesFileNameTitle = usesFileNameTitle
        self.usesFileNameDate = usesFileNameDate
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

/// How one file, or one pair of files, is recognized when it comes again.
public struct FileImportKey: Sendable, Equatable {
    public let identity: String
    public let contentHash: String
    public let fileName: String
    public let usesFileNameTitle: Bool
    public let usesFileNameDate: Bool

    public init(
        identity: String,
        contentHash: String? = nil,
        fileName: String = "",
        usesFileNameTitle: Bool = false,
        usesFileNameDate: Bool = false
    ) {
        self.identity = identity
        self.contentHash = contentHash ?? identity
        self.fileName = fileName
        self.usesFileNameTitle = usesFileNameTitle
        self.usesFileNameDate = usesFileNameDate
    }
}

public struct FileImportLibrarySnapshot: Sendable, Equatable {
    public private(set) var importedIdentities: Set<String>
    public private(set) var identitiesByFileName: [String: Set<String>]

    public static let empty = FileImportLibrarySnapshot()

    public init(importedIdentities: Set<String> = [], identitiesByFileName: [String: Set<String>] = [:]) {
        self.importedIdentities = importedIdentities
        self.identitiesByFileName = identitiesByFileName
    }

    public func contains(_ key: FileImportKey) -> Bool {
        if importedIdentities.contains(key.identity) { return true }
        // Earlier imports are stored under the text alone. Where the file name now counts too,
        // such a row is the same meeting only if its file name says the same title and date.
        guard key.identity != key.contentHash, importedIdentities.contains(key.contentHash) else {
            return false
        }
        let names = identitiesByFileName.filter { $0.value.contains(key.contentHash) }.map(\.key)
        let facts = { (name: String) in
            FileImport.fileNameFacts(name, title: key.usesFileNameTitle, date: key.usesFileNameDate)
        }
        return names.isEmpty || names.contains { facts($0) == facts(key.fileName) }
    }

    public mutating func insert(_ key: FileImportKey) {
        importedIdentities.insert(key.identity)
        if !key.fileName.isEmpty { identitiesByFileName[key.fileName, default: []].insert(key.identity) }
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
    private let fileNotes: String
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
    private let fileWarnings: [FileImportWarning]
    /// The item's own key first, then one for each file of a pair.
    public let identityKeys: [FileImportKey]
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
        sameNameOtherContent: Bool = false,
        identityKeys: [FileImportKey] = []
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
        fileNotes = notes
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
        fileWarnings = warnings
        self.identityKeys = identityKeys.isEmpty
            ? [FileImportKey(identity: pairedIdentity ?? ownIdentity, fileName: sourceName)]
            : identityKeys
        self.alreadyImported = alreadyImported
        self.sameNameOtherContent = sameNameOtherContent
    }

    private var takesPairedTranscript: Bool {
        guard usePairedTranscript, let pairedTranscript else { return false }
        return !pairedTranscript.isEmpty || ownTranscript.isEmpty
    }

    public var transcript: String {
        takesPairedTranscript ? pairedTranscript ?? "" : ownTranscript
    }

    /// The transcript that was not chosen, with the file it came from.
    private var otherTranscript: (file: String, text: String)? {
        guard let pairedTranscript, let pairedTranscriptFile else { return nil }
        let other = takesPairedTranscript
            ? (sourceName, ownTranscript) : (pairedTranscriptFile, pairedTranscript)
        return other.1.isEmpty || other.1 == transcript ? nil : other
    }

    public var notes: String {
        guard let other = otherTranscript else { return fileNotes }
        // The heading is not plain "Transcript", or a later export would read it as the transcript.
        let section = "## Transcript from \(other.file)\n\n\(other.text)"
        return fileNotes.isEmpty ? section : fileNotes + "\n\n" + section
    }

    public var warnings: [FileImportWarning] {
        guard otherTranscript != nil else { return fileWarnings }
        return fileWarnings + [FileImportWarning(
            code: .otherTranscriptInNotes,
            message: "The other transcript is kept in the notes under its file name."
        )]
    }

    /// Fixed by what the files say, so no choice in the preview can make a later import differ.
    public var identity: String {
        pairedIdentity ?? ownIdentity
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
        decodeTextChecked(data)?.text
    }

    /// The text, and whether another encoding might have been meant.
    static func decodeTextChecked(_ data: Data) -> (text: String, unsure: Bool)? {
        if data.isEmpty { return ("", false) }
        let bytes = [UInt8](data.prefix(4))
        func marked(_ length: Int, _ encoding: String.Encoding) -> (text: String, unsure: Bool)? {
            String(data: data.dropFirst(length), encoding: encoding).map { (normalize($0), false) }
        }
        if bytes.count >= 3, bytes[0] == 0xEF, bytes[1] == 0xBB, bytes[2] == 0xBF {
            return marked(3, .utf8)
        }
        if bytes.count >= 2, bytes[0] == 0xFF, bytes[1] == 0xFE { return marked(2, .utf16LittleEndian) }
        if bytes.count >= 2, bytes[0] == 0xFE, bytes[1] == 0xFF { return marked(2, .utf16BigEndian) }
        let utf8 = String(data: data, encoding: .utf8)
        if let utf8, !hasControlCharacters(utf8) { return (normalize(utf8), false) }
        // Unmarked UTF-16 of many scripts is valid UTF-8 full of control characters.
        if let value = sureUTF16(data) { return (normalize(value), false) }
        guard let value = utf8 ?? decodeUTF16ByZeros(data)
            ?? String(data: data, encoding: .windowsCP1252) else { return nil }
        return (normalize(value), hasControlCharacters(value))
    }

    private static func hasControlCharacters(_ text: String) -> Bool {
        text.unicodeScalars.contains { scalar in
            switch scalar.value {
            case 0x09, 0x0A, 0x0C, 0x0D: return false
            case 0..<0x20, 0x7F...0x9F: return true
            default: return false
            }
        }
    }

    /// Text only when exactly one byte order reads as one alphabet beside punctuation.
    private static func sureUTF16(_ data: Data) -> String? {
        guard data.count >= 4, data.count % 2 == 0 else { return nil }
        let readings = [String.Encoding.utf16LittleEndian, .utf16BigEndian]
            .compactMap { String(data: data, encoding: $0) }
            .filter(readsAsOneScript)
        return readings.count == 1 ? readings[0] : nil
    }

    private static func readsAsOneScript(_ text: String) -> Bool {
        guard !hasControlCharacters(text) else { return false }
        // Latin, Greek, Cyrillic, Armenian and Hebrew, Arabic, then the Indic and Thai blocks.
        let alphabets: Set<UInt32> = [0x00, 0x01, 0x03, 0x04, 0x05, 0x06, 0x09, 0x0A, 0x0B, 0x0C, 0x0D, 0x0E]
        var pages: [UInt32: Int] = [:]
        var total = 0
        for scalar in text.unicodeScalars {
            if scalar.value == 0xFFFD || scalar.properties.generalCategory == .unassigned
                || scalar.properties.generalCategory == .privateUse { return false }
            pages[scalar.value >> 8, default: 0] += 1
            total += 1
        }
        let main = pages.filter { $0.key != 0x00 && $0.key != 0x20 }.max { $0.value < $1.value }
        if let main, !alphabets.contains(main.key) { return false }
        let fitting = (pages[0x00] ?? 0) + (pages[0x20] ?? 0) + (main?.value ?? 0)
        return total > 0 && fitting * 10 >= total * 9
    }

    private static func decodeUTF16ByZeros(_ data: Data) -> String? {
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

    /// What the name of a file says about the meeting, written the same in every time zone.
    static func fileNameFacts(_ name: String, title: Bool, date: Bool) -> String {
        var facts: [String] = []
        if title { facts.append("title " + titleFromFileName(name)) }
        if date, let utc = TimeZone(secondsFromGMT: 0) {
            switch findDateInFileName(name, timeZone: utc) {
            case .parsed(let day, let hasTime)?:
                let format = ISO8601DateFormatter()
                format.formatOptions = hasTime ? [.withInternetDateTime] : [.withFullDate]
                facts.append("date " + format.string(from: day))
            case .unclear?, nil:
                facts.append("date " + URL(fileURLWithPath: name).deletingPathExtension().lastPathComponent)
            }
        }
        return facts.joined(separator: "\n")
    }

    private static func identity(
        _ contentHash: String, fileName: String, title: Bool, date: Bool
    ) -> String {
        let facts = fileNameFacts(fileName, title: title, date: date)
        return facts.isEmpty ? contentHash : sha256Hex(contentHash + "\n" + facts)
    }

    // MARK: 8.2 Entry
    public static func parse(
        content: String,
        fileName: String,
        sourcePath: String = "",
        kind: FileImportKind? = nil,
        modifiedDate: Date? = nil,
        timeZone: TimeZone = .current,
        unsureEncoding: Bool = false
    ) -> FileImportRecord {
        let resolvedKind = kind ?? FileImportKind.from(fileName: fileName) ?? .text
        let normalized = normalize(content)
        let identity = sha256Hex(normalized)
        let warnings = unsureEncoding ? [FileImportWarning(
            code: .unsureEncoding,
            message: "The text encoding is unclear. Check the text before importing."
        )] : []
        if resolvedKind == .vtt || resolvedKind == .srt {
            return parseCueFile(
                normalized: normalized,
                fileName: fileName,
                sourcePath: sourcePath,
                kind: resolvedKind,
                modifiedDate: modifiedDate,
                timeZone: timeZone,
                contentHash: identity,
                warnings: warnings
            )
        }
        return parseTextFile(
            normalized: normalized,
            fileName: fileName,
            sourcePath: sourcePath,
            kind: resolvedKind,
            modifiedDate: modifiedDate,
            timeZone: timeZone,
            contentHash: identity,
            warnings: warnings
        )
    }

    // MARK: 8.3 Markdown and text
    private struct FrontmatterEntry {
        let key: String
        let lowered: String
        /// What follows the colon on the key's own line.
        let head: String
        /// The indented or wrapped lines that belong to the value.
        let continuation: [String]

        var isInlineList: Bool {
            head.hasPrefix("[") && joinedInline.hasSuffix("]")
        }
        var joinedInline: String { ([head] + continuation).joined(separator: " ") }
        /// A marker such as `>` or `|-` that says how the following lines read.
        var isBlockMarker: Bool {
            head.range(of: #"^[|>][+-]?\d*$"#, options: .regularExpression) != nil
        }

        var displayValue: String {
            if isInlineList { return splitList(String(joinedInline.dropFirst().dropLast())).joined(separator: ", ") }
            if continuation.isEmpty { return unquote(head) }
            if head.isEmpty, continuation.allSatisfy({ $0.hasPrefix("- ") }) {
                return continuation.map { unquote(String($0.dropFirst(2))) }.joined(separator: ", ")
            }
            let parts = (head.isEmpty || isBlockMarker ? [] : [head]) + continuation
            return unquote(parts.joined(separator: head.hasPrefix("|") ? "\n  " : " "))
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
        let titleFromName: Bool
    }

    private static func parseTextFile(
        normalized: String,
        fileName: String,
        sourcePath: String,
        kind: FileImportKind,
        modifiedDate: Date?,
        timeZone: TimeZone,
        contentHash: String,
        warnings initialWarnings: [FileImportWarning]
    ) -> FileImportRecord {
        var warnings = initialWarnings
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
        // Entries are tracked by place, so a key written twice keeps its second value in the notes.
        var usedEntries: Set<Int> = []
        let titleIndex = frontmatterEntries.firstIndex { $0.lowered == "title" }
        let frontmatterTitle = titleIndex.map {
            frontmatterEntries[$0].displayValue
                .replacingOccurrences(of: #"\s*\n\s*"#, with: " ", options: .regularExpression)
                .trimmingCharacters(in: .whitespacesAndNewlines)
        } ?? ""
        if let titleIndex, !frontmatterTitle.isEmpty { usedEntries.insert(titleIndex) }
        let extracted = extractMarkdown(
            body: body,
            fileName: fileName,
            frontmatterTitle: frontmatterTitle.isEmpty ? nil : frontmatterTitle,
            timeZone: timeZone
        )
        warnings.append(contentsOf: extracted.warnings)

        // Date priority: frontmatter, Date line, file name.
        var dateResult: DateResult?
        for key in dateKeys {
            guard let index = frontmatterEntries.firstIndex(where: { $0.lowered == key }) else { continue }
            let entry = frontmatterEntries[index]
            let onKeyLine = parseDateText(unquote(entry.head), timeZone: timeZone)
            if let parsed = onKeyLine ?? parseDateText(entry.displayValue, timeZone: timeZone) {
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
                        warning: FileImportWarning(code: .unclearDate, message: "The date in the file is unclear. Choose the date before importing.")
                    )
                }
                // A date followed by further lines stays in the notes with them.
                if onKeyLine == nil || entry.continuation.isEmpty { usedEntries.insert(index) }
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

        var people: [String] = []
        var tags: [String] = []
        for key in peopleKeys {
            for (index, entry) in frontmatterEntries.enumerated() where entry.lowered == key {
                let found = names(in: entry)
                people += found.names
                if found.complete, !found.names.isEmpty { usedEntries.insert(index) }
            }
        }
        // A meeting has no tags of its own, so the tags of a file also stay readable in the notes.
        for key in tagKeys {
            for entry in frontmatterEntries where entry.lowered == key {
                tags += listValues(of: entry)
            }
        }
        let fileDetails = frontmatterEntries.enumerated()
            .filter { !usedEntries.contains($0.offset) && !$0.element.displayValue.isEmpty }
            .map(\.element)
        let notesWithDetails = appendFileDetails(fileDetails, to: extracted.notes)
        if let pictureWarning = embeddedPictureWarning(in: notesWithDetails + "\n" + extracted.transcript) {
            warnings.append(pictureWarning)
        }
        let title = extracted.title.isEmpty ? titleFromFileName(fileName) : extracted.title
        let namesTitle = extracted.titleFromName
        let namesDate = finalSource == .fileName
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
            identity: identity(contentHash, fileName: fileName, title: namesTitle, date: namesDate),
            warnings: warnings,
            contentHash: contentHash,
            usesFileNameTitle: namesTitle,
            usesFileNameDate: namesDate
        )
    }

    private static func listValues(of entry: FrontmatterEntry) -> [String] {
        let values: [String]
        if entry.isInlineList {
            values = splitList(String(entry.joinedInline.dropFirst().dropLast()))
        } else if entry.continuation.isEmpty {
            values = [unquote(entry.head)]
        } else {
            values = entry.continuation.map {
                unquote(String($0.hasPrefix("- ") ? $0.dropFirst(2) : Substring($0)))
            }
        }
        return values.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    }

    /// The people an entry names. `complete` is false when a line says more than a name, and the
    /// entry then stays in the notes so that line is not lost.
    private static func names(in entry: FrontmatterEntry) -> (names: [String], complete: Bool) {
        if entry.isInlineList || entry.continuation.isEmpty {
            return (listValues(of: entry), true)
        }
        var names: [String] = []
        var complete = true
        var inList = false
        // The name on the key's line or a plain wrapped line each stand for one person.
        let first = entry.isBlockMarker || entry.head.isEmpty ? [] : [entry.head]
        for line in first + entry.continuation {
            var text = line
            if text.hasPrefix("#") { complete = false; continue }
            let isItem = text == "-" || text.hasPrefix("- ")
            if isItem {
                inList = true
                text = String(text.dropFirst()).trimmingCharacters(in: .whitespaces)
            }
            // A field is one word, so "Ada Synthetic: host" stays a person.
            if let field = text.range(of: #"^[A-Za-z_-]+:(\s+|$)"#, options: .regularExpression) {
                if text[field].lowercased().hasPrefix("name:") {
                    text = String(text[field.upperBound...])
                } else {
                    complete = false
                    continue
                }
            } else if !isItem, inList {
                // A wrapped line of the item above.
                if let last = names.popLast() { text = last + " " + text } else { complete = false; continue }
            }
            while text.hasSuffix(",") { text.removeLast() }
            let name = unquote(text)
            if !name.isEmpty { names.append(name) }
        }
        return (names, complete)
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
            // An indented rule is part of a value, not the end of the head.
            let indented = lines[index].hasPrefix(" ") || lines[index].hasPrefix("\t")
            if !indented, trimmed == "---" || trimmed == "..." {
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
            if trimmed.isEmpty { continue }
            if line.hasPrefix(" ") || line.hasPrefix("\t") {
                if currentKey != nil { currentRaw.append(line) } else if !trimmed.hasPrefix("#") { malformed = true }
                continue
            }
            if trimmed.hasPrefix("#") { continue }
            let isListItem = line.hasPrefix("- ")
            if !isListItem, let colon = line.firstIndex(of: ":") {
                let key = String(line[..<colon]).trimmingCharacters(in: .whitespaces)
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
        if entries.contains(where: { $0.head.hasPrefix("[") && !$0.isInlineList }) { malformed = true }
        if malformed {
            return FrontmatterResult(body: text, entries: [], broken: true)
        }
        return FrontmatterResult(body: body, entries: entries, broken: false)
    }

    private static func makeEntry(key: String, rawLines: [String]) -> FrontmatterEntry {
        let first = rawLines.first ?? ""
        let head = first.firstIndex(of: ":").map {
            String(first[first.index(after: $0)...]).trimmingCharacters(in: .whitespaces)
        } ?? ""
        let continuation = rawLines.dropFirst()
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        return FrontmatterEntry(
            key: key, lowered: key.lowercased(), head: head, continuation: continuation)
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
        var titleFromName = false
        if let frontmatterTitle {
            title = frontmatterTitle
        } else if let heading = firstTitleHeading(in: lines) {
            title = heading.title
            if exportHeader == nil {
                removedIndices.insert(heading.index)
            }
        } else {
            title = titleFromFileName(fileName)
            titleFromName = true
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
            dateLine: dateHit,
            titleFromName: titleFromName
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
        contentHash: String,
        warnings initialWarnings: [FileImportWarning]
    ) -> FileImportRecord {
        var warnings = initialWarnings
        if normalized.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            warnings.append(FileImportWarning(code: .emptyFile, message: "The file is empty."))
        }
        let parsed = kind == .vtt ? parseVTT(normalized) : parseSRT(normalized)
        let cues = parsed.cues
        let duration = cues.map(\.end).max() ?? 0
        var transcript = joinCues(cues).joined(separator: "\n")
        if parsed.unread {
            transcript = normalized.trimmingCharacters(in: .newlines)
            warnings.append(FileImportWarning(
                code: .brokenTranscript,
                message: "Parts of this subtitle file cannot be read, so its raw text is the transcript."
            ))
        }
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
            identity: identity(
                contentHash, fileName: fileName, title: true, date: finalSource == .fileName),
            warnings: warnings,
            contentHash: contentHash,
            usesFileNameTitle: true,
            usesFileNameDate: finalSource == .fileName
        )
    }

    /// `unread` says that some line with words is in none of the cues.
    private static func parseVTT(_ text: String) -> (cues: [Cue], unread: Bool) {
        let lines = text.components(separatedBy: "\n")
        var cues: [Cue] = []
        var index = 0
        var unread = false
        if let first = lines.first?.trimmingCharacters(in: .whitespaces), first.uppercased().hasPrefix("WEBVTT") {
            index = 1
            let metadata = #"^(Kind|Language|X-TIMESTAMP-MAP)\s*[:=]"#
            while index < lines.count,
                  lines[index].range(of: metadata, options: [.regularExpression, .caseInsensitive]) != nil {
                index += 1
            }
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
                cues.append(Cue(start: timeline.start, end: timeline.end, speaker: parsed.speaker, text: parsed.text))
                continue
            }
            // Only a cue identifier may stand on its own, right above a timeline.
            index += 1
            if index >= lines.count || parseTimeline(lines[index].trimmingCharacters(in: .whitespaces)) == nil {
                unread = true
            }
        }
        return (cues, unread)
    }

    private static func parseSRT(_ text: String) -> (cues: [Cue], unread: Bool) {
        let lines = text.components(separatedBy: "\n")
        var cues: [Cue] = []
        var index = 0
        var unread = false
        while index < lines.count {
            let trimmed = lines[index].trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty { index += 1; continue }
            // Skip a numeric cue index.
            if Int(trimmed) != nil, index + 1 < lines.count,
               parseTimeline(lines[index + 1].trimmingCharacters(in: .whitespaces)) != nil {
                index += 1
            }
            guard let timeline = parseTimeline(lines[index].trimmingCharacters(in: .whitespaces)) else {
                unread = true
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
        return (cues, unread)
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
        var known = library
        func add(_ record: FileImportRecord, _ paired: FileImportRecord?) {
            let item = makePreviewItem(record: record, paired: paired, known: known)
            items.append(item)
            item.identityKeys.forEach { known.insert($0) }
        }
        for record in records {
            if record.kind == .vtt || record.kind == .srt, consumed.contains(record.sourcePath) { continue }
            guard record.kind == .markdown, let paired = pairedTranscriptByMarkdown[record.sourcePath] else {
                add(record, nil)
                continue
            }
            // With one file of a pair already in the library, only the other one is new.
            if !known.contains(pairedKey(record, paired)),
               known.contains(key(for: record)) || known.contains(key(for: paired)) {
                add(record, nil)
                add(paired, nil)
            } else {
                add(record, paired)
            }
        }
        return FileImportPreview(items: items, skipped: skipped)
    }

    private static func key(for record: FileImportRecord) -> FileImportKey {
        FileImportKey(
            identity: record.identity,
            contentHash: record.contentHash,
            fileName: record.sourceName,
            usesFileNameTitle: record.usesFileNameTitle,
            usesFileNameDate: record.usesFileNameDate
        )
    }

    private static func pairedKey(_ record: FileImportRecord, _ paired: FileImportRecord) -> FileImportKey {
        FileImportKey(
            identity: combinedIdentity(record.identity, paired.identity),
            contentHash: combinedIdentity(record.contentHash, paired.contentHash),
            fileName: record.sourceName,
            usesFileNameTitle: record.usesFileNameTitle,
            usesFileNameDate: record.usesFileNameDate
        )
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
        known: FileImportLibrarySnapshot
    ) -> FileImportPreviewItem {
        var warnings = record.warnings
        var keys = [key(for: record)]
        if let paired {
            warnings.append(contentsOf: paired.warnings.filter {
                $0.code != .noDate && $0.code != .suggestedDate && $0.code != .unclearDate && $0.code != .noTime
            })
            warnings.append(FileImportWarning(
                code: .pairedTranscript,
                message: "A transcript file beside this markdown is included as one meeting."
            ))
            keys = [pairedKey(record, paired), key(for: record), key(for: paired)]
        }
        let identity = keys[0].identity
        let alreadyImported = known.contains(keys[0])
        if alreadyImported {
            warnings.append(FileImportWarning(code: .duplicate, message: "This file was imported before and is skipped."))
        }
        let sameNameOtherContent = !alreadyImported
            && !(known.identitiesByFileName[record.sourceName] ?? []).isEmpty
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
            pairedIdentity: paired == nil ? nil : identity,
            usePairedTranscript: paired != nil,
            isIncluded: true,
            people: record.people,
            tags: record.tags,
            warnings: warnings,
            alreadyImported: alreadyImported,
            sameNameOtherContent: sameNameOtherContent,
            identityKeys: keys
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
