// ───────────────────────────────────────────────────────────────
// MODULE: Import Cost Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// What reading a preview costs: nothing once the person has left, and no library read on the
// main thread.
import Foundation
import Testing
@testable import TranscriberApp
import TranscriberCore

@Suite("ImportCost", .serialized)
@MainActor
struct ImportCostTests {
    private func folder() throws -> URL {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("import-cost-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }

    private func controller(_ folder: URL, store: DictationStore) -> TranscriberController {
        TranscriberController(
            runtime: RuntimePaths(repoRoot: folder, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: makeTestConfigStore(supportDirectory: folder),
            downloadedBackendOptions: { [] })
    }

    @Test("a preview of both kinds opens no library connection on the main thread")
    func previewReadsOffTheMainThread() async throws {
        let folder = try folder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = DictationStore(databaseURL: folder.appendingPathComponent("library.db"))
        try store.migrateIfNeeded()
        let zip = folder.appendingPathComponent("export.zip")
        try SpeedFixtures.granolaZip(meetings: 3, at: zip)
        _ = try store.importGranola([try GranolaImport.read(files: [zip])[0]])
        let note = folder.appendingPathComponent("2026-12-28 Note.md")
        try Data("---\ntitle: Invented note\ndate: 2026-12-28\n---\n\nA line.".utf8).write(to: note)
        #expect(try store.importFiles(try await FileImportReader.readAsync(urls: [note]).items).imported == 1)
        var chosen = ImportChosenFiles()
        chosen.add([zip, note])
        let app = controller(folder, store: store)
        let scope = store.resolvedDatabaseURL.path
        let before = PerformanceCounters.value(.mainThreadConnection, scope: scope)

        let preview = try await ImportPreview.read(chosen, controller: app)

        #expect(PerformanceCounters.value(.mainThreadConnection, scope: scope) - before == 0)
        #expect(preview.granola.count == 3)
        #expect(preview.importedGranola.count == 1)
        #expect(preview.files.items.map(\.alreadyImported) == [true])
    }

    @Test("a cancelled export read stops with a cancellation and no warning")
    func cancelledExportStops() async throws {
        let folder = try folder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let zip = folder.appendingPathComponent("export.zip")
        try SpeedFixtures.granolaZip(meetings: 50, at: zip)
        let reading = Task.detached {
            withUnsafeCurrentTask { $0?.cancel() }
            return try GranolaImport.read(files: [zip])
        }

        await #expect(throws: CancellationError.self) { _ = try await reading.value }
        #expect(try GranolaImport.read(files: [zip]).count == 50)
    }

    @Test("Cancel reaches the export read behind the preview")
    func cancelReachesTheWorker() async throws {
        let folder = try folder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = DictationStore(databaseURL: folder.appendingPathComponent("library.db"))
        try store.migrateIfNeeded()
        let zip = folder.appendingPathComponent("export.zip")
        try SpeedFixtures.granolaZip(meetings: 4_000, at: zip)
        var chosen = ImportChosenFiles()
        chosen.add([zip])
        let app = controller(folder, store: store)
        let reading = Task { @MainActor in try await ImportPreview.read(chosen, controller: app) }
        try await Task.sleep(for: .milliseconds(30))
        reading.cancel()

        await #expect(throws: CancellationError.self) { _ = try await reading.value }
    }

    @Test("the two library reads of a preview over 10,000 earlier imports, timed")
    func lookupCost() throws {
        let folder = try folder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = DictationStore(databaseURL: folder.appendingPathComponent("library.db"))
        try store.migrateIfNeeded()
        let zip = folder.appendingPathComponent("export.zip")
        try SpeedFixtures.granolaZip(meetings: 10_000, at: zip)
        let records = try GranolaImport.read(files: [zip])
        _ = try store.importGranola(records)
        let start = Date()
        #expect(try store.importedGranolaIDs(records).count == 10_000)
        let ids = Date().timeIntervalSince(start)
        _ = try store.fileImportLibrarySnapshot()
        let all = Date().timeIntervalSince(start)
        print("IMPORT COST ids \(Int(ids * 1_000)) ms, snapshot \(Int((all - ids) * 1_000)) ms")
    }
}
