// ───────────────────────────────────────────────────────────────
// MODULE: File Import Reader
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import Foundation

// MARK: - 2. FILE IMPORT READER
public enum FileImportReader {
    /// Folders and files of every kind a walk may look at, so a huge tree stops early.
    public static let maximumWalkEntries = 200_000

    public static func read(
        urls: [URL],
        library: FileImportLibrarySnapshot = .empty,
        timeZone: TimeZone = .current
    ) throws -> FileImportPreview {
        try read(urls: urls, library: library, timeZone: timeZone, walkLimit: maximumWalkEntries)
    }

    static func read(
        urls: [URL],
        library: FileImportLibrarySnapshot,
        timeZone: TimeZone,
        walkLimit: Int
    ) throws -> FileImportPreview {
        try checkCancellation()
        let fileManager = FileManager.default
        var records: [FileImportRecord] = []
        var skipped: [FileImportSkippedFile] = []
        var totalBytes = 0
        var fileCount = 0
        var walked = 0
        var seenPaths: Set<String> = []
        var visitedDirectories: Set<String> = []

        func addSkipped(_ url: URL, code: FileImportWarningCode, reason: String) {
            skipped.append(FileImportSkippedFile(name: url.lastPathComponent, code: code, reason: reason))
        }

        func readFile(_ url: URL) throws {
            try checkCancellation()
            let resolved = url.resolvingSymlinksInPath().standardizedFileURL
            guard seenPaths.insert(resolved.path).inserted else { return }
            let extensionName = url.pathExtension.lowercased()
            guard FileImport.supportedExtensions.contains(extensionName) else {
                addSkipped(url, code: .skippedFile, reason: "Unsupported file type.")
                return
            }
            fileCount += 1
            guard fileCount <= FileImport.maximumFiles else {
                throw FileImportError.invalid("Import up to 10,000 files at a time.")
            }
            let values = try? url.resourceValues(forKeys: [.fileSizeKey, .contentModificationDateKey])
            let size = values?.fileSize ?? 0
            guard size <= FileImport.maximumBytes - totalBytes else {
                throw FileImportError.invalid("Choose files totaling no more than 50 MB.")
            }
            let data: Data
            do {
                data = try Data(contentsOf: url)
            } catch {
                addSkipped(url, code: .unreadable, reason: "The file could not be read.")
                return
            }
            totalBytes += data.count
            guard totalBytes <= FileImport.maximumBytes else {
                throw FileImportError.invalid("Choose files totaling no more than 50 MB.")
            }
            guard let decoded = FileImport.decodeTextChecked(data) else {
                addSkipped(url, code: .unreadable, reason: "The file is not UTF-8, UTF-16 or Windows-1252 text.")
                return
            }
            let modifiedDate = values?.contentModificationDate
            let kind = FileImportKind.from(fileName: url.lastPathComponent)
            let record = FileImport.parse(
                content: decoded.text,
                fileName: url.lastPathComponent,
                sourcePath: url.standardizedFileURL.path,
                kind: kind,
                modifiedDate: modifiedDate,
                timeZone: timeZone,
                unsureEncoding: decoded.unsure
            )
            records.append(record)
        }

        func walk(_ directory: URL, rootResolved: String) throws {
            try checkCancellation()
            let resolvedDirectory = directory.resolvingSymlinksInPath().standardizedFileURL.path
            guard visitedDirectories.insert(resolvedDirectory).inserted else { return }
            let contents: [URL]
            do {
                contents = try fileManager.contentsOfDirectory(
                    at: directory,
                    includingPropertiesForKeys: [.isDirectoryKey, .isRegularFileKey, .isSymbolicLinkKey],
                    options: []
                )
            } catch {
                addSkipped(directory, code: .unreadable, reason: "The folder could not be read.")
                return
            }
            for entry in contents.sorted(by: { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }) {
                try checkCancellation()
                walked += 1
                guard walked <= walkLimit else {
                    throw FileImportError.invalid("This folder holds too much to look through. Choose a smaller one.")
                }
                let values = try? entry.resourceValues(forKeys: [.isDirectoryKey, .isRegularFileKey, .isSymbolicLinkKey])
                let attributes = try? fileManager.attributesOfItem(atPath: entry.path)
                let isLink = (values?.isSymbolicLink ?? false) || ((attributes?[.type] as? FileAttributeType) == .typeSymbolicLink)
                if isLink {
                    let resolved = entry.resolvingSymlinksInPath().standardizedFileURL.path
                    guard isInside(resolved, root: rootResolved) else {
                        addSkipped(entry, code: .outsideFolder, reason: "A link that points out of the folder was not followed.")
                        continue
                    }
                    let resolvedValues = try? URL(fileURLWithPath: resolved).resourceValues(forKeys: [.isDirectoryKey, .isRegularFileKey])
                    if resolvedValues?.isDirectory == true {
                        try walk(URL(fileURLWithPath: resolved, isDirectory: true), rootResolved: rootResolved)
                    } else if resolvedValues?.isRegularFile == true {
                        try readFile(entry)
                    }
                    continue
                }
                if values?.isDirectory == true {
                    try walk(entry, rootResolved: rootResolved)
                } else if values?.isRegularFile == true {
                    try readFile(entry)
                }
            }
        }

        for url in urls {
            try checkCancellation()
            let expanded = URL(fileURLWithPath: (url.path as NSString).expandingTildeInPath)
            var isDirectory: ObjCBool = false
            guard fileManager.fileExists(atPath: expanded.path, isDirectory: &isDirectory) else {
                throw FileImportError.invalid("The file could not be found: \(expanded.lastPathComponent).")
            }
            if isDirectory.boolValue {
                let rootResolved = expanded.resolvingSymlinksInPath().standardizedFileURL.path
                try walk(expanded, rootResolved: rootResolved)
            } else {
                try readFile(expanded)
            }
        }
        // A vtt or srt beside a directly chosen md joins it as one preview item.
        func pairKey(_ url: URL) -> String {
            url.deletingPathExtension().standardizedFileURL.path.lowercased()
        }
        var existingPairs = Set(records.compactMap { record -> String? in
            guard record.kind == .vtt || record.kind == .srt, !record.sourcePath.isEmpty else { return nil }
            return pairKey(URL(fileURLWithPath: record.sourcePath))
        })
        let markdownRecords = records.filter { $0.kind == .markdown && !$0.sourcePath.isEmpty }
        for record in markdownRecords {
            let url = URL(fileURLWithPath: record.sourcePath)
            let key = pairKey(url)
            guard !existingPairs.contains(key) else { continue }
            for extensionName in ["vtt", "srt"] {
                let sibling = url.deletingPathExtension().appendingPathExtension(extensionName)
                var isDirectory: ObjCBool = false
                guard fileManager.fileExists(atPath: sibling.path, isDirectory: &isDirectory), !isDirectory.boolValue else { continue }
                let before = records.count
                try readFile(sibling)
                if records.count > before { existingPairs.insert(key) }
                break
            }
        }
        try checkCancellation()
        return FileImport.preview(records: records, skipped: skipped, library: library)
    }

    public static func readAsync(
        urls: [URL],
        library: FileImportLibrarySnapshot = .empty,
        timeZone: TimeZone = .current
    ) async throws -> FileImportPreview {
        let task = Task.detached(priority: .userInitiated) {
            try read(urls: urls, library: library, timeZone: timeZone)
        }
        return try await withTaskCancellationHandler {
            try await task.value
        } onCancel: {
            task.cancel()
        }
    }

    private static func checkCancellation() throws {
        if Task.isCancelled { throw CancellationError() }
    }

    private static func isInside(_ path: String, root: String) -> Bool {
        let rootPath = root.hasSuffix("/") ? root : root + "/"
        return path == root || path.hasPrefix(rootPath)
    }
}
