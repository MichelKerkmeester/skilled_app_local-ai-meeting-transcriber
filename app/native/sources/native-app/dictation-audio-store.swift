// ───────────────────────────────────────────────────────────────
// MODULE: Dictation Audio Store
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

/// The sound kept for dictations spoken on this Mac: one WAV file per dictation, named after
/// its history row, in a folder only this Mac account can read and backups leave out. Nothing
/// here syncs, exports or logs a path with text, and clean up only ever removes the numeric
/// files this store named.
struct DictationAudioStore: Sendable {
    let directory: URL

    static let folderName = "Dictation Sound"
    static let stagingName = "Staging"

    /// Bytes one minute of kept sound takes, from the recorder format: 16000 samples a second,
    /// one channel and 16 bits a sample come to 1920000 bytes a minute.
    static var bytesPerMinute: Int64 {
        Int64(WavWriter.sampleRate) * 60 * Int64(WavWriter.channels) * Int64(WavWriter.bitsPerSample / 8)
    }

    /// What a minute takes, as the setting says it: about 1.9 MB.
    static var sizePerMinuteText: String {
        String(format: "%.1f MB", locale: Locale(identifier: "en_US"), Double(bytesPerMinute) / 1_000_000)
    }

    func fileURL(for dictationID: Int64) -> URL {
        directory.appendingPathComponent("\(dictationID).wav")
    }

    private var stagingDirectory: URL {
        directory.appendingPathComponent(Self.stagingName, isDirectory: true)
    }

    /// Creates the folder and its staging shelf for a sound still being saved, private to this
    /// account and left out of backups, so no copy outlives the kept time.
    func ensureDirectories() throws {
        let files = FileManager.default
        for folder in [directory, stagingDirectory] {
            try files.createDirectory(at: folder, withIntermediateDirectories: true,
                                      attributes: [.posixPermissions: 0o700])
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            var writableFolder = folder
            try? writableFolder.setResourceValues(values)
        }
    }

    /// Moves a finished recording onto the staging shelf until its history row has its id.
    /// A quit in between leaves the file here for the next launch clean up. While this run
    /// holds the file in flight, no clean up may take it.
    func stage(_ source: URL) throws -> URL {
        try ensureDirectories()
        let staged = stagingDirectory.appendingPathComponent("\(UUID().uuidString).wav")
        StagedSoundRegistry.shared.register(staged)
        do {
            try move(source, to: staged)
        } catch {
            StagedSoundRegistry.shared.unregister(staged)
            throw error
        }
        return staged
    }

    /// Names a staged sound after its dictation, replacing a file an earlier save kept.
    func commit(_ staged: URL, dictationID: Int64) throws {
        try move(staged, to: fileURL(for: dictationID))
        StagedSoundRegistry.shared.unregister(staged)
    }

    /// Keeps a finished recording under its dictation id in one move.
    func keep(_ source: URL, dictationID: Int64) throws {
        try ensureDirectories()
        try move(source, to: fileURL(for: dictationID))
    }

    /// Copies a recovered recording under its dictation id. The recovery copy stays until the
    /// retry clears it.
    func copyIn(_ source: URL, dictationID: Int64) throws {
        try ensureDirectories()
        let destination = fileURL(for: dictationID)
        try replaceCopy(from: source, to: destination)
    }

    /// The kept file of a dictation, when one is present and holds sound.
    func presentURL(for dictationID: Int64) -> URL? {
        let url = fileURL(for: dictationID)
        let attributes = try? FileManager.default.attributesOfItem(atPath: url.path)
        guard (attributes?[.type] as? FileAttributeType) == .typeRegular,
              ((attributes?[.size] as? NSNumber)?.intValue ?? 0) > WavWriter.headerSize else { return nil }
        return url
    }

    /// The dictations that have kept sound, read once per load and never per draw.
    func presentIDs() -> Set<Int64> {
        Set(keptFiles().compactMap(\.dictationID))
    }

    /// The size of all kept sound on disk.
    func totalBytes() -> Int64 {
        keptFiles().reduce(0) { $0 + $1.size }
    }

    /// Drops the kept sound file of one dictation after its history row is deleted.
    func delete(dictationID: Int64) {
        try? FileManager.default.removeItem(at: fileURL(for: dictationID))
    }

    /// Deletes every kept and staged file this store named. An explicit clear takes staged
    /// sound too, in flight or not, because the person asked for the whole shelf to go.
    func deleteAll() throws {
        try ensureDirectories()
        var firstError: Error?
        for file in keptFiles() {
            do { try FileManager.default.removeItem(at: file.url) } catch { firstError = firstError ?? error }
        }
        for url in stagedFiles() {
            do { try FileManager.default.removeItem(at: url) } catch { firstError = firstError ?? error }
            StagedSoundRegistry.shared.unregister(url)
        }
        if let firstError { throw firstError }
    }

    /// How long a staged file may stay registered in flight before a clean up treats it as
    /// left behind. A save in flight takes minutes at most, so a day is a generous backstop
    /// for a commit that failed and left its registration behind. A restart clears every
    /// registration, so a quit's leftovers go at the next launch either way.
    static let stagedGraceInterval: TimeInterval = 86_400

    /// Deletes sound that is past its kept time, sound of dictations that no longer live, and
    /// staged sound a quit left behind. Files this store did not name are never touched, and
    /// a staged file a save in this run still holds is never touched. A nil `liveIDs` means
    /// the living dictations could not be read whole, so nothing is deleted at all.
    func cleanUp(now: Date, retentionDays: Int?, liveIDs: Set<Int64>?) throws {
        guard let liveIDs else { return }
        try ensureDirectories()
        let cutoff = retentionDays.map { now.addingTimeInterval(-Double($0) * 86_400) }
        for file in keptFiles() {
            let pastKeptTime = cutoff.map { file.modifiedAt < $0 } ?? true
            if pastKeptTime || !liveIDs.contains(file.dictationID) {
                try? FileManager.default.removeItem(at: file.url)
            }
        }
        for url in stagedFiles() {
            guard !StagedSoundRegistry.shared.isProtected(url, at: now, grace: Self.stagedGraceInterval) else { continue }
            try? FileManager.default.removeItem(at: url)
            StagedSoundRegistry.shared.unregister(url)
        }
    }

    private struct KeptFile {
        let url: URL
        let dictationID: Int64
        let size: Int64
        let modifiedAt: Date
    }

    private func keptFiles() -> [KeptFile] {
        let files = FileManager.default
        guard let items = try? files.contentsOfDirectory(
            at: directory, includingPropertiesForKeys: [.fileSizeKey, .contentModificationDateKey]) else { return [] }
        return items.compactMap { url in
            guard let dictationID = Self.dictationID(ofFileName: url.lastPathComponent) else { return nil }
            let values = try? url.resourceValues(forKeys: [.fileSizeKey, .contentModificationDateKey])
            return KeptFile(url: url, dictationID: dictationID,
                            size: Int64(values?.fileSize ?? 0),
                            modifiedAt: values?.contentModificationDate ?? .distantPast)
        }
    }

    private func stagedFiles() -> [URL] {
        (try? FileManager.default.contentsOfDirectory(at: stagingDirectory, includingPropertiesForKeys: nil)) ?? []
    }

    /// The dictation a kept file belongs to, from its `"<id>.wav"` name.
    static func dictationID(ofFileName name: String) -> Int64? {
        guard name.hasSuffix(".wav") else { return nil }
        let stem = String(name.dropLast(4))
        guard !stem.isEmpty, stem.allSatisfy({ $0.isNumber }) else { return nil }
        return Int64(stem)
    }

    private func move(_ source: URL, to destination: URL) throws {
        let files = FileManager.default
        if files.fileExists(atPath: destination.path) {
            try files.removeItem(at: destination)
        }
        do {
            try files.moveItem(at: source, to: destination)
        } catch {
            try replaceCopy(from: source, to: destination)
            try? files.removeItem(at: source)
        }
        try? files.setAttributes([.posixPermissions: 0o600], ofItemAtPath: destination.path)
    }

    private func replaceCopy(from source: URL, to destination: URL) throws {
        let files = FileManager.default
        if files.fileExists(atPath: destination.path) {
            try files.removeItem(at: destination)
        }
        try files.copyItem(at: source, to: destination)
        try? files.setAttributes([.posixPermissions: 0o600], ofItemAtPath: destination.path)
    }
}

/// The staged files a save in this run still holds, between staging and committing their
/// sound. The store is a value type made fresh at every access, so the registry is shared:
/// a clean up spares every file registered here and deletes the rest, which only a quit
/// can have left behind, because a quit clears the registry with the run.
private final class StagedSoundRegistry: @unchecked Sendable {
    static let shared = StagedSoundRegistry()

    private let lock = NSLock()
    private var inFlight: [URL: Date] = [:]

    func register(_ url: URL) {
        lock.lock()
        inFlight[url.standardizedFileURL] = Date()
        lock.unlock()
    }

    func unregister(_ url: URL) {
        lock.lock()
        inFlight.removeValue(forKey: url.standardizedFileURL)
        lock.unlock()
    }

    /// Whether a clean up must spare this file: registered, and registered within the grace.
    func isProtected(_ url: URL, at now: Date, grace: TimeInterval) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard let stagedAt = inFlight[url.standardizedFileURL] else { return false }
        return now.timeIntervalSince(stagedAt) < grace
    }
}
