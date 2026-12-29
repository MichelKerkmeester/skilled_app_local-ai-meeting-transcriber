// ───────────────────────────────────────────────────────────────
// MODULE: Import Meetings Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
@testable import TranscriberCore
@testable import TranscriberApp

/// The decisions of the sheet "Import meetings" and of a drop on the Meetings page.
@Suite("Import meetings sheet")
struct ImportMeetingsTests {
    private func temporary(_ files: [String: String] = [:], _ body: (URL) async throws -> Void) async throws {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("import-sheet-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        for (name, text) in files {
            try Data(text.utf8).write(to: folder.appendingPathComponent(name))
        }
        try await body(folder)
    }

    private func url(_ name: String) -> URL { URL(fileURLWithPath: "/tmp/fixture/\(name)") }

    private func preview(_ texts: [(String, String)]) -> ImportPreview {
        let records = texts.map { FileImport.parse(content: $0.1, fileName: $0.0) }
        return ImportPreview(files: FileImport.preview(records: records))
    }

    private let dated = "---\ndate: 2026-03-02 10:30\n---\n# Quillet sync\nNotes."
    private let undated = "# Silparth loop\nNotes."

    @Test func theSheetTakesSixKindsAndNamesAWrongFile() {
        var files = ImportChosenFiles()
        files.add(["a.zip", "b.CSV", "c.md", "d.txt", "e.vtt", "f.srt", "photo.png", "call.m4a"].map(url))
        #expect(files.urls.count == 6)
        #expect(files.refused == ["photo.png", "call.m4a"])
        #expect(files.refusedMessage == "2 files are not a ZIP, CSV, Markdown, text, VTT or SRT file.")
        #expect(files.granolaURLs.map(\.lastPathComponent) == ["a.zip", "b.CSV"])
        #expect(files.textURLs.count == 4)
        files.add([url("c.md")])
        #expect(files.urls.count == 6 && files.refused.isEmpty)
        files.remove(at: 0)
        #expect(files.urls.first?.lastPathComponent == "b.CSV")
    }

    @Test func previewWaitsForAFile() {
        let empty = ImportFooter.resolve(hasFiles: false, preview: nil, isDone: false, isBusy: false)
        #expect(empty.trailing.last?.title == "Preview meetings")
        #expect(empty.trailing.last?.isEnabled == false)
        let filled = ImportFooter.resolve(hasFiles: true, preview: nil, isDone: false, isBusy: false)
        #expect(filled.trailing.last?.isEnabled == true)
        #expect(filled.trailing.last?.key == .returnKey)
    }

    @Test func theButtonNamesWhatWillBeTakenAndAMissingDateIsNotTaken() {
        var value = preview([("one.md", dated), ("two.md", undated)])
        #expect(value.takenCount == 1 && value.waitingForDateCount == 1)
        let second = value.files.items[1].id
        #expect(value.dateText(for: value.files.items[1]) == "")
        value.type(date: "28.12.20", for: second)
        value.type(date: "not a day", for: second)
        #expect(value.badDates == [second] && value.takenCount == 1)
        #expect(value.itemsToImport.filter(\.isReadyToImport).count == 1)
        value.type(date: "28 Dec 2026", for: second)
        #expect(value.badDates.isEmpty && value.takenCount == 2)
        #expect(ImportFooter.resolve(hasFiles: true, preview: value, isDone: false, isBusy: false)
            .trailing.last?.title == "Import 2 meetings")
        value.update(second) { $0.isIncluded = false }
        #expect(value.takenCount == 1)
    }

    @Test func aTypedDateTakesThreeFormsAndKeepsAKnownTime() {
        var calendar = Calendar(identifier: .gregorian)
        // The shared parser reads in the time zone of the Mac, as the app calls it.
        calendar.timeZone = .current
        let days = ["2026-12-28", "28.12.2026", "28 Dec 2026"].map {
            ImportDateText.parse($0, calendar: calendar, locale: Locale(identifier: "en_GB"))
        }
        #expect(Set(days).count == 1 && days[0] != nil)
        #expect(ImportDateText.written(days[0], calendar: calendar) == "28 December 2026")
        var value = preview([("one.md", dated)])
        let id = value.files.items[0].id
        value.type(date: "2026-04-05", for: id)
        let time = Calendar.current.dateComponents([.month, .day, .hour, .minute],
                                                   from: value.files.items[0].date!)
        #expect([time.month, time.day, time.hour, time.minute] == [4, 5, 10, 30])
    }

    @Test func theFilesChangeDateIsOfferedAndNeverTaken() {
        let record = FileImport.parse(content: undated, fileName: "two.md",
                                      modifiedDate: Date(timeIntervalSince1970: 1_760_000_000))
        var value = ImportPreview(files: FileImport.preview(records: [record]))
        #expect(value.takenCount == 0 && value.files.items[0].date == nil)
        value.useSuggestedDate(value.files.items[0].id)
        #expect(value.takenCount == 1)
        #expect(value.files.items[0].shownWarnings.allSatisfy { $0.code != .noDate })
    }

    @Test func arrowsWalkTheRowsAndStopAtTheEnds() {
        let value = preview([("one.md", dated), ("two.md", undated)])
        let ids = value.files.items.map(\.id)
        #expect(value.neighbor(of: ids[0], by: 1) == ids[1])
        #expect(value.neighbor(of: ids[1], by: 1) == nil)
        #expect(value.neighbor(of: ids[0], by: -1) == nil)
    }

    @Test func returnStaysInTheFieldWhileARowIsTyped() {
        let value = preview([("one.md", dated)])
        let typing = ImportFooter.resolve(hasFiles: true, preview: value, isDone: false,
                                          isBusy: false, isEditing: true)
        #expect(typing.trailing.last?.key == nil)
        #expect(typing.leading?.title == "Change files")
    }

    @Test func theDestinationIsSaidBeforeTheClick() {
        #expect(MeetingsCopy.ImportCopy.landing(["Imported"]) == "Goes into the folder Imported.")
        #expect(MeetingsCopy.ImportCopy.landing(["Imported", "Granola"])
            == "Files go into the folder Imported, Granola meetings into Granola.")
    }

    @Test func aDropSortsRecordingsFromFilesForTheSheetAndNamesThePlace() {
        let drop = MeetingsDrop(["a.md", "call.m4a", "g.zip", "photo.png"].map(url))
        #expect(drop.sheetURLs.map(\.lastPathComponent) == ["a.md", "g.zip"])
        #expect(drop.audioURLs.map(\.lastPathComponent) == ["call.m4a"])
        func label(_ names: [String]) -> String {
            MeetingsDrop.outlineLabel(names.map(url), folderName: "Client projects")
        }
        #expect(label(["call.m4a"]) == "Drop to import into Client projects")
        #expect(label(["a.md", "b.vtt"]) == "Drop to import into Imported")
        #expect(label(["g.zip"]) == "Drop to import into Granola")
        #expect(label(["a.md", "call.m4a"]) == "Drop to import these files")
        #expect(label(["photo.png"]) == "This file cannot be imported")
    }

    @Test func readingAndLeavingWritesNothing() async throws {
        try await temporary(["one.md": dated, "two.md": undated]) { folder in
            let store = DictationStore(databaseURL: folder.appendingPathComponent("library.db"))
            try store.migrateIfNeeded()
            let urls = ["one.md", "two.md"].map { folder.appendingPathComponent($0) }
            let read = try await FileImportReader.readAsync(
                urls: urls, library: try store.fileImportLibrarySnapshot())
            #expect(read.items.count == 2)
            #expect(try store.recentMeetings().isEmpty)
            #expect(try store.listFolders().isEmpty)
        }
    }

    @Test func theButtonsNumberForGranolaLeavesOutWhatIsStored() throws {
        let csv = "document_id,user_email,document_title,workspace_name,document_created,summary,notes,transcript\n"
            + ["1", "2"].map {
                "00000000-0000-0000-0000-00000000000\($0),a@example.com,Sync \($0),Team,"
                    + "2026-03-0\($0)T10:00:00Z,## S,,Hello"
            }.joined(separator: "\n")
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("import-sheet-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let file = folder.appendingPathComponent("export.csv")
        try Data(csv.utf8).write(to: file)
        let store = DictationStore(databaseURL: folder.appendingPathComponent("library.db"))
        try store.migrateIfNeeded()
        let records = try GranolaImport.read(files: [file])
        #expect(try store.importedGranolaIDs(records).isEmpty)
        _ = try store.importGranola([records[0]])
        let known = try store.importedGranolaIDs(records)
        let value = ImportPreview(granola: records, importedGranola: known)
        #expect(value.takenCount == 1 && value.importedBeforeCount == 1)
        #expect(try store.importGranola(records).imported == value.takenCount)
    }
}
