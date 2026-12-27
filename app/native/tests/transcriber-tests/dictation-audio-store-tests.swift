// ───────────────────────────────────────────────────────────────
// MODULE: Dictation Audio Store Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberApp

@Suite("Dictation audio store")
struct DictationAudioStoreTests {
    private func makeFolder() -> (DictationAudioStore, URL) {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("dictation-audio-\(UUID().uuidString)", isDirectory: true)
        return (DictationAudioStore(directory: root.appendingPathComponent("Dictation Sound", isDirectory: true)), root)
    }

    private func soundFile(in root: URL, bytes: Int = 1_000) throws -> URL {
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let url = root.appendingPathComponent("take-\(UUID().uuidString).wav")
        try Data(repeating: 7, count: bytes).write(to: url)
        return url
    }

    @Test("A finished recording is staged, then kept under its dictation id")
    func stageThenCommit() throws {
        let (store, root) = makeFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        let source = try soundFile(in: root)
        let staged = try store.stage(source)
        #expect(!FileManager.default.fileExists(atPath: source.path))
        #expect(FileManager.default.fileExists(atPath: staged.path))
        try store.commit(staged, dictationID: 42)
        #expect(store.presentURL(for: 42) == store.fileURL(for: 42))
        #expect(store.presentIDs() == [42])
        #expect(store.totalBytes() == 1_000)
    }

    @Test("One minute of kept sound is 1920044 bytes with its header")
    func minuteSize() throws {
        let (store, root) = makeFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        #expect(DictationAudioStore.bytesPerMinute == 1_920_000)
        #expect(DictationAudioStore.sizePerMinuteText == "1.9 MB")
        let source = try soundFile(in: root, bytes: 1_920_044)
        try store.keep(source, dictationID: 7)
        #expect(store.totalBytes() == 1_920_044)
    }

    @Test("The folder is private to the account and left out of backups")
    func folderPrivacy() throws {
        let (store, root) = makeFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        let source = try soundFile(in: root)
        try store.keep(source, dictationID: 3)
        let directory = store.directory
        let excluded = try directory.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup
        #expect(excluded == true)
        let attributes = try FileManager.default.attributesOfItem(atPath: directory.path)
        #expect((attributes[.posixPermissions] as? NSNumber)?.intValue == 0o700)
        let fileAttributes = try FileManager.default.attributesOfItem(atPath: store.fileURL(for: 3).path)
        #expect((fileAttributes[.posixPermissions] as? NSNumber)?.intValue == 0o600)
    }

    @Test("Clean up deletes sound past the kept time and keeps newer sound")
    func cleanupByAge() throws {
        let (store, root) = makeFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let old = try soundFile(in: root)
        try store.keep(old, dictationID: 1)
        let fresh = try soundFile(in: root)
        try store.keep(fresh, dictationID: 2)
        try FileManager.default.setAttributes(
            [.modificationDate: now.addingTimeInterval(-10 * 86_400)],
            ofItemAtPath: store.fileURL(for: 1).path)
        try FileManager.default.setAttributes(
            [.modificationDate: now.addingTimeInterval(-2 * 86_400)],
            ofItemAtPath: store.fileURL(for: 2).path)
        try store.cleanUp(now: now, retentionDays: 7, liveIDs: [1, 2])
        #expect(store.presentIDs() == [2])
    }

    @Test("Clean up with keeping off deletes every kept file and nothing else")
    func cleanupOffKeepsForeignFiles() throws {
        let (store, root) = makeFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        let source = try soundFile(in: root)
        try store.keep(source, dictationID: 9)
        let foreign = store.directory.appendingPathComponent("notes.txt")
        try FileManager.default.createDirectory(at: store.directory, withIntermediateDirectories: true)
        try Data("keep me".utf8).write(to: foreign)
        try store.cleanUp(now: Date(), retentionDays: nil, liveIDs: [9])
        #expect(store.presentIDs().isEmpty)
        #expect(FileManager.default.fileExists(atPath: foreign.path))
    }

    @Test("Clean up deletes sound whose dictation no longer lives and staged leftovers")
    func cleanupOrphansAndStaging() throws {
        let (store, root) = makeFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        let source = try soundFile(in: root)
        try store.keep(source, dictationID: 5)
        // A staged file no save in this run holds, as a quit between stage and commit
        // leaves it: written straight onto the staging shelf, never registered in flight.
        try store.ensureDirectories()
        let leftover = store.directory.appendingPathComponent(DictationAudioStore.stagingName, isDirectory: true)
            .appendingPathComponent("leftover.wav")
        try Data(repeating: 7, count: 1_000).write(to: leftover)
        try store.cleanUp(now: Date(), retentionDays: 90, liveIDs: [])
        #expect(store.presentIDs().isEmpty)
        #expect(!FileManager.default.fileExists(atPath: leftover.path))
    }

    @Test("Clean up between stage and commit keeps the staged sound to commit")
    func cleanupBetweenStageAndCommit() throws {
        let (store, root) = makeFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        let staged = try store.stage(try soundFile(in: root))
        try store.cleanUp(now: Date(), retentionDays: 90, liveIDs: [])
        #expect(FileManager.default.fileExists(atPath: staged.path))
        try store.commit(staged, dictationID: 21)
        #expect(store.presentURL(for: 21) == store.fileURL(for: 21))
    }

    @Test("Clean up with the living dictations unread deletes nothing")
    func cleanupWithUnreadLiveIDsDeletesNothing() throws {
        let (store, root) = makeFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        try store.keep(try soundFile(in: root), dictationID: 5)
        try store.ensureDirectories()
        let leftover = store.directory.appendingPathComponent(DictationAudioStore.stagingName, isDirectory: true)
            .appendingPathComponent("leftover.wav")
        try Data(repeating: 7, count: 1_000).write(to: leftover)
        // Keeping off and no living ids to read: not one file may go.
        try store.cleanUp(now: Date(), retentionDays: nil, liveIDs: nil)
        #expect(store.presentIDs() == [5])
        #expect(FileManager.default.fileExists(atPath: leftover.path))
    }

    @Test("Deleting one dictation deletes its sound, and clearing deletes the whole folder")
    func deleteOneAndAll() throws {
        let (store, root) = makeFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        try store.keep(try soundFile(in: root), dictationID: 1)
        try store.keep(try soundFile(in: root), dictationID: 2)
        store.delete(dictationID: 1)
        #expect(store.presentIDs() == [2])
        try store.deleteAll()
        #expect(store.presentIDs().isEmpty)
        #expect(store.totalBytes() == 0)
    }

    @Test("Clearing reports a kept sound file that cannot be removed")
    func deleteAllThrowsWhenAFileCannotBeRemoved() throws {
        let (store, root) = makeFolder()
        defer {
            try? FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: store.directory.path)
            try? FileManager.default.removeItem(at: root)
        }
        try store.keep(try soundFile(in: root), dictationID: 1)
        try FileManager.default.setAttributes([.posixPermissions: 0o500], ofItemAtPath: store.directory.path)
        var threw = false
        do {
            try store.deleteAll()
        } catch {
            threw = true
        }
        #expect(threw)
        #expect(FileManager.default.fileExists(atPath: store.fileURL(for: 1).path))
    }

    @Test("A recovered recording is copied in and the recovery copy stays")
    func copyInKeepsSource() throws {
        let (store, root) = makeFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        let source = try soundFile(in: root)
        try store.copyIn(source, dictationID: 11)
        #expect(FileManager.default.fileExists(atPath: source.path))
        #expect(store.presentURL(for: 11) != nil)
    }

    @Test("Private mode admits no keeping")
    func privateModeAdmitsNothing() {
        let privacy = ContentPrivacy(enabled: true)
        let session = privacy.capture()
        #expect(!privacy.permits(session))
        let open = ContentPrivacy(enabled: false)
        let openSession = open.capture()
        #expect(open.permits(openSession))
        #expect(!open.permits(session))
    }

    @Test("Sync and export sources never name the kept sound")
    func soundStaysOutOfSyncAndExport() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app")
        for name in ["ck-sync-engine.swift", "icloud-sync-engine.swift", "meeting-exporter.swift",
                     "meeting-markdown-auto-exporter.swift", "meeting-chat-exporter.swift"] {
            let source = try String(contentsOf: root.appendingPathComponent(name), encoding: .utf8)
            #expect(!source.contains("DictationAudioStore"))
            #expect(!source.contains("Dictation Sound"))
        }
    }

    @Test("Only numeric wav names belong to a dictation")
    func fileNames() {
        #expect(DictationAudioStore.dictationID(ofFileName: "42.wav") == 42)
        #expect(DictationAudioStore.dictationID(ofFileName: "take.wav") == nil)
        #expect(DictationAudioStore.dictationID(ofFileName: "42.txt") == nil)
        #expect(DictationAudioStore.dictationID(ofFileName: "-1.wav") == nil)
        #expect(DictationAudioStore.dictationID(ofFileName: ".wav") == nil)
    }
}
