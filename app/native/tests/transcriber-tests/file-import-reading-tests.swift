// ───────────────────────────────────────────────────────────────
// MODULE: File Import Reading Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import Testing
@testable import TranscriberCore
@testable import TranscriberApp

@Suite("File import reading")
struct FileImportReadingTests {
    private let utc = TimeZone(secondsFromGMT: 0)!

    private func temporaryDirectory() throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("transcriber-file-import-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    private func write(_ text: String, to url: URL) throws {
        try Data(text.utf8).write(to: url)
    }

    private func parse(_ text: String, name: String = "notes.md", modified: Date? = nil) -> FileImportRecord {
        FileImport.parse(content: text, fileName: name, modifiedDate: modified, timeZone: utc)
    }

    private func components(_ date: Date?, timeZone: TimeZone? = nil) -> DateComponents? {
        guard let date else { return nil }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone ?? utc
        return calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
    }

    @Test("Frontmatter dates win, accept the keys in any case and take noon for a date alone")
    func frontmatterDates() {
        let exact = parse("---\nDATE: 2026-12-28 14:30\n---\nBody")
        let exactParts = components(exact.date)
        #expect(exactParts?.year == 2026)
        #expect(exactParts?.month == 12)
        #expect(exactParts?.day == 28)
        #expect(exactParts?.hour == 14)
        #expect(exactParts?.minute == 30)
        #expect(exact.dateConfidence == .exact)
        #expect(exact.dateSource == .frontmatter)
        #expect(exact.hasKnownTime)

        let dateOnly = parse("---\ncreated_at: 2026-12-28\n---\nBody")
        let dateOnlyParts = components(dateOnly.date)
        #expect(dateOnlyParts?.hour == 12)
        #expect(dateOnlyParts?.minute == 0)
        #expect(dateOnly.dateConfidence == .dateOnly)
        #expect(!dateOnly.hasKnownTime)
        #expect(dateOnly.warnings.contains { $0.code == .noTime })

        let iso = parse("---\nstart_time: 2026-12-28T14:30:00+02:00\n---\nBody")
        let isoParts = components(iso.date)
        #expect(isoParts?.hour == 12)
        #expect(isoParts?.minute == 30)
        #expect(iso.dateConfidence == .exact)
    }

    @Test("A Date line and a file name supply dates in that order")
    func dateLineAndFileName() {
        let line = parse("# Planning\n\n**Date:** 28 Dec 2026\n\nBody", name: "2026-01-02 notes.md")
        let lineParts = components(line.date)
        #expect(lineParts?.year == 2026)
        #expect(lineParts?.month == 12)
        #expect(lineParts?.day == 28)
        #expect(line.dateSource == .dateLine)
        #expect(line.dateConfidence == .dateOnly)
        #expect(line.warnings.contains { $0.code == .noTime })

        let dotted = parse("Body", name: "Planning 28.12.2026.md")
        let dottedParts = components(dotted.date)
        #expect(dottedParts?.day == 28)
        #expect(dottedParts?.month == 12)
        #expect(dotted.dateSource == .fileName)
        #expect(dotted.title == "Planning")

        let isoName = parse("Body", name: "2026-12-28 Planning notes.md")
        #expect(isoName.title == "Planning notes")
        #expect(isoName.dateSource == .fileName)
    }

    @Test("Ambiguous slash dates are marked check and no date never uses the change date")
    func unclearAndMissingDates() {
        let unclear = parse("---\ndate: 03/04/2026\n---\nBody")
        #expect(unclear.date == nil)
        #expect(unclear.dateConfidence == .unclear)
        #expect(unclear.warnings.contains { $0.code == .unclearDate })

        let modified = Date(timeIntervalSince1970: 1_800_000_000)
        let missing = parse("Body", name: "notes.md", modified: modified)
        #expect(missing.date == nil)
        #expect(missing.dateConfidence == .missing)
        #expect(missing.suggestedDate == modified)
        #expect(missing.warnings.contains { $0.code == .noDate })
        #expect(missing.warnings.contains { $0.code == .suggestedDate })

        let disambiguated = parse("---\ndate: 28/12/2026\n---\nBody")
        let parts = components(disambiguated.date)
        #expect(parts?.day == 28)
        #expect(parts?.month == 12)
        #expect(disambiguated.dateConfidence == .dateOnly)
    }

    @Test("Title order and the heading leaves the notes only when it is the title")
    func titleOrder() {
        let frontmatter = parse("---\ntitle: From frontmatter\n---\n# Heading in body\n\nText")
        #expect(frontmatter.title == "From frontmatter")
        #expect(frontmatter.notes.contains("# Heading in body"))
        #expect(frontmatter.notes.contains("Text"))

        let heading = parse("# First heading\n\nText")
        #expect(heading.title == "First heading")
        #expect(!heading.notes.contains("# First heading"))
        #expect(heading.notes.contains("Text"))

        let fileName = parse("Just text", name: "2026-12-28 Planning notes.md")
        #expect(fileName.title == "Planning notes")
    }

    @Test("Notes keep links and unknown frontmatter under File details")
    func notesAndFrontmatter() {
        let record = parse("""
        ---
        title: Notes
        date: 2026-12-28
        people:
          - Ada Synthetic
          - Bo Sample
        tags: [work, planning]
        mood: calm
        meta:
          room: north
        ---
        See [the site](https://example.test/page).
        ![chart](chart.png)
        """)
        #expect(record.people == ["Ada Synthetic", "Bo Sample"])
        #expect(record.tags == ["work", "planning"])
        #expect(record.notes.contains("[the site](https://example.test/page)"))
        #expect(record.notes.contains("![chart](chart.png)"))
        #expect(record.notes.contains("## File details"))
        #expect(record.notes.contains("mood"))
        #expect(record.notes.contains("calm"))
        #expect(record.notes.contains("room"))
        #expect(record.notes.contains("north"))
        #expect(!record.notes.contains("Ada Synthetic"))
        #expect(record.notes.contains("- **tags:** work, planning"))
        #expect(record.warnings.contains { $0.code == .embeddedPicture })
    }

    @Test("Broken frontmatter stays as notes with a warning and an empty file is reported")
    func brokenAndEmpty() {
        let broken = parse("---\ntitle: Broken\nBody line")
        #expect(broken.warnings.contains { $0.code == .brokenFrontmatter })
        #expect(broken.notes.contains("title: Broken"))
        #expect(broken.notes.contains("Body line"))

        let empty = parse("")
        #expect(empty.warnings.contains { $0.code == .emptyFile })
        #expect(empty.notes.isEmpty)
    }

    @Test("Transcript sections leave the notes")
    func transcriptHeading() {
        let record = parse("""
        ## Notes

        Keep this line.

        ### Raw Transcript

        [00:00:05] You: Hello
        [00:00:10] Speaker 1: Hi
        """)
        #expect(record.notes.contains("Keep this line."))
        #expect(!record.notes.contains("Raw Transcript"))
        #expect(!record.notes.contains("Hello"))
        #expect(record.transcript == "[00:00:05] You: Hello\n[00:00:10] Speaker 1: Hi")

        let transcriptOnly = parse("# Weekly\n\n## Transcript\n\none line")
        #expect(transcriptOnly.title == "Weekly")
        #expect(transcriptOnly.notes.isEmpty)
        #expect(transcriptOnly.transcript == "one line")
    }

    @Test("VTT and SRT cues become stored lines, join one speaker and give the duration")
    func cueFiles() {
        let vtt = parse("""
        WEBVTT

        NOTE ignore this block

        STYLE
        ::cue { color: red }

        1
        00:00:01.000 --> 00:00:03.000
        <v Alice>Hello there

        2
        00:00:03.000 --> 00:00:05.500
        <v Alice>again

        3
        00:00:06.000 --> 00:00:08.000
        Bob: Bye
        """, name: "2026-12-28 call.vtt")
        #expect(vtt.transcript == "[00:00:01] Alice: Hello there again\n[00:00:06] Bob: Bye")
        #expect(vtt.durationSeconds == 8)
        #expect(!vtt.transcript.contains("NOTE"))
        #expect(!vtt.transcript.contains("STYLE"))
        #expect(vtt.notes.isEmpty)

        let srt = parse("""
        1
        00:00:01,000 --> 00:00:02,000
        Caro: First line

        2
        00:00:02,000 --> 00:00:04,000
        Caro: second line
        """, name: "Planning 28.12.2026.srt")
        #expect(srt.transcript == "[00:00:01] Caro: First line second line")
        #expect(srt.durationSeconds == 4)
        #expect(srt.title == "Planning")
    }

    @Test("A vtt beside an md of the same name pairs by default and can be unpaired")
    func pairing() throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        try write("# Notes\n\nBody text", to: directory.appendingPathComponent("notes.md"))
        try write("WEBVTT\n\n00:00:01.000 --> 00:00:04.000\n<v Ada>Spoken line", to: directory.appendingPathComponent("notes.vtt"))
        let preview = try FileImportReader.read(urls: [directory], timeZone: utc)
        #expect(preview.items.count == 1)
        let paired = try #require(preview.items.first)
        #expect(paired.pairedTranscriptFile == "notes.vtt")
        #expect(paired.usePairedTranscript)
        #expect(paired.transcript == "[00:00:01] Ada: Spoken line")
        #expect(paired.notes.contains("Body text"))
        #expect(paired.durationSeconds == 4)
        #expect(paired.fileNames == ["notes.md", "notes.vtt"])
        #expect(paired.warnings.contains { $0.code == .pairedTranscript })
        var unpaired = paired
        unpaired.usePairedTranscript = false
        #expect(unpaired.transcript.isEmpty)
        #expect(unpaired.durationSeconds == 0)
        // A preview choice must not change what a later import compares against.
        #expect(unpaired.identity == paired.identity)

        let onlyMarkdown = try FileImportReader.read(urls: [directory.appendingPathComponent("notes.md")], timeZone: utc)
        #expect(onlyMarkdown.items.count == 1)
        #expect(onlyMarkdown.items.first?.pairedTranscriptFile == "notes.vtt")
    }

    @Test("Text encodings, BOM, Windows line ends and folder skips")
    func encodingsAndFolder() throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        try (Data([0xEF, 0xBB, 0xBF]) + Data("Body".utf8)).write(to: directory.appendingPathComponent("bom.md"))

        let utf16 = "---\ntitle: UTF16\ndate: 2026-12-28\n---\nLine\r\nNext".data(using: .utf16LittleEndian)!
        try (Data([0xFF, 0xFE]) + utf16).write(to: directory.appendingPathComponent("utf16.md"))
        // Café encoded in Windows-1252.
        let cp1252 = Data([0x63, 0x61, 0x66, 0xE9])
        try (Data("---\ntitle: Windows\ndate: 2026-12-28\n---\n".utf8) + cp1252).write(to: directory.appendingPathComponent("windows.md"))
        try Data("ignored".utf8).write(to: directory.appendingPathComponent("picture.png"))
        let sub = directory.appendingPathComponent("sub", isDirectory: true)
        try FileManager.default.createDirectory(at: sub, withIntermediateDirectories: true)
        try write("Text file", to: sub.appendingPathComponent("plain.txt"))

        let preview = try FileImportReader.read(urls: [directory], timeZone: utc)
        #expect(preview.items.count == 4)
        #expect(preview.skipped.contains { $0.name == "picture.png" && $0.code == .skippedFile })
        let bom = try #require(preview.items.first { $0.sourceName == "bom.md" })
        #expect(bom.notes == "Body")
        let utf16Item = try #require(preview.items.first { $0.sourceName == "utf16.md" })
        #expect(utf16Item.title == "UTF16")
        #expect(utf16Item.notes == "Line\nNext")
        let cp = try #require(preview.items.first { $0.sourceName == "windows.md" })
        #expect(cp.title == "Windows")
        #expect(cp.notes.contains("café"))
    }

    @Test("Links out of a folder are not followed and one bad file never stops others")
    func linkAndBadFile() throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let outsideDirectory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: outsideDirectory) }
        let outside = outsideDirectory.appendingPathComponent("outside.md")
        try write("# Outside\n\nSecret", to: outside)
        try write("# Good\n\nKept", to: directory.appendingPathComponent("good.md"))
        let bad = directory.appendingPathComponent("bad.md")
        try write("# Bad", to: bad)
        try FileManager.default.setAttributes([.posixPermissions: 0], ofItemAtPath: bad.path)
        let link = directory.appendingPathComponent("link.md")
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: outside)

        let preview = try FileImportReader.read(urls: [directory], timeZone: utc)
        #expect(preview.items.map(\.sourceName).contains("good.md"))
        #expect(!preview.items.map(\.sourceName).contains("outside.md"))
        #expect(preview.skipped.contains { $0.code == .outsideFolder })
        #expect(preview.skipped.contains { $0.name == "bad.md" && $0.code == .unreadable })
    }

    @Test("Limits match Granola and reader checks cancellation off the main thread")
    func limitsAndCancellation() async throws {
        #expect(FileImport.maximumBytes == GranolaImport.maximumBytes)
        #expect(FileImport.maximumFiles == GranolaImport.maximumMeetings)

        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let huge = directory.appendingPathComponent("huge.md")
        try write("", to: huge)
        let handle = try FileHandle(forWritingTo: huge)
        try handle.truncate(atOffset: UInt64(FileImport.maximumBytes + 1))
        try handle.close()
        #expect(throws: FileImportError.self) {
            try FileImportReader.read(urls: [huge], timeZone: utc)
        }

        let small = directory.appendingPathComponent("small.md")
        try write("# Small\n\nBody", to: small)
        let cancelled = Task<Bool, Never> {
            withUnsafeCurrentTask { $0?.cancel() }
            do {
                _ = try FileImportReader.read(urls: [small], timeZone: utc)
                return false
            } catch is CancellationError {
                return true
            } catch {
                return false
            }
        }
        #expect(await cancelled.value)

        let preview = try await FileImportReader.readAsync(urls: [small], timeZone: utc)
        #expect(preview.items.count == 1)
    }
}

@Suite("File import export round trip")
struct FileImportExportTests {
    private func makeMeeting(
        title: String = "Lantern Orchard standup",
        startTime: String = "2026-04-14T10:00:00",
        rawTranscript: String = "[00:00:05] You: Hello everyone\n[00:00:10] Speaker 1: Hi there",
        formattedNotes: String = "## Key Points\n\n- Ship the lantern\n- Check [notes](https://example.test/notes)\n\n## Decisions\n\n1. Keep the frames.",
        status: MeetingStatus = .completed,
        manualNotes: String = ""
    ) -> MeetingRecord {
        MeetingRecord(
            id: 1,
            title: title,
            startTime: startTime,
            durationSeconds: 1800,
            rawTranscript: rawTranscript,
            formattedNotes: formattedNotes,
            wordCount: 42,
            folderID: nil,
            status: status,
            manualNotes: manualNotes,
            selectedTemplateName: "Default",
            selectedTemplateKind: .builtin
        )
    }

    private func readBack(_ markdown: String, content: MeetingExportContent) throws -> FileImportPreviewItem {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("transcriber-file-export-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("export.md")
        try Data(markdown.utf8).write(to: url)
        let preview = try FileImportReader.read(urls: [url])
        _ = content
        return try #require(preview.items.first)
    }

    @Test("A full meeting export comes back with equal title, date, notes and transcript")
    func fullMeetingRoundTrip() throws {
        let meeting = makeMeeting()
        let markdown = MeetingExporter.buildMarkdown(meeting: meeting, content: .fullMeeting)
        #expect(!markdown.hasPrefix("---"))
        let item = try readBack(markdown, content: .fullMeeting)
        let originalDate = try #require(MeetingBrowserLogic.parseDate(meeting.startTime))
        #expect(item.title == meeting.title)
        #expect(item.date == originalDate)
        #expect(item.notes == meeting.formattedNotes)
        #expect(item.transcript == meeting.rawTranscript)
    }

    @Test("Notes and transcript exports come back whole too")
    func singlePartRoundTrips() throws {
        let meeting = makeMeeting()
        let notes = MeetingExporter.buildMarkdown(meeting: meeting, content: .notes)
        let notesItem = try readBack(notes, content: .notes)
        #expect(notesItem.title == meeting.title)
        #expect(notesItem.notes == meeting.formattedNotes)
        #expect(notesItem.transcript.isEmpty)

        let transcript = MeetingExporter.buildMarkdown(meeting: meeting, content: .transcript)
        let transcriptItem = try readBack(transcript, content: .transcript)
        #expect(transcriptItem.title == meeting.title)
        #expect(transcriptItem.transcript == meeting.rawTranscript)
        #expect(transcriptItem.notes.isEmpty)
    }

    @Test("A note-only meeting export keeps its written notes")
    func noteOnlyRoundTrip() throws {
        let notes = "Written by hand in the meeting"
        let meeting = makeMeeting(formattedNotes: "", status: .noteOnly, manualNotes: notes)
        let markdown = MeetingExporter.buildMarkdown(meeting: meeting, content: .fullMeeting)
        let item = try readBack(markdown, content: .fullMeeting)
        #expect(item.notes == notes)
    }
}

// Each case below is one way a file's words or names could vanish or come in twice.
extension FileImportReadingTests {
    private func pairedItem(_ markdown: String, _ vtt: String) throws -> FileImportPreviewItem {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        try write(markdown, to: directory.appendingPathComponent("notes.md"))
        try write(vtt, to: directory.appendingPathComponent("notes.vtt"))
        return try #require(try FileImportReader.read(urls: [directory], timeZone: utc).items.first)
    }

    @Test("The transcript that is not chosen stays in the notes with a warning")
    func bothTranscriptsKept() throws {
        var item = try pairedItem(
            "Body\n\n## Transcript\n\n[00:00:01] Own line",
            "WEBVTT\n\n00:00:01.000 --> 00:00:04.000\n<v Ada>Paired line")
        #expect(item.transcript.contains("Paired line"))
        #expect(item.notes.contains("## Transcript from notes.md"))
        #expect(item.notes.contains("Own line"))
        #expect(item.warnings.contains { $0.code.rawValue == "otherTranscriptInNotes" })
        item.usePairedTranscript = false
        #expect(item.transcript.contains("Own line"))
        #expect(!item.notes.contains("Own line"))
        #expect(item.notes.contains("## Transcript from notes.vtt"))
        #expect(item.notes.contains("Paired line"))
    }

    @Test("Lines that continue a value in the head of the file are kept")
    func continuedValuesKept() {
        let record = parse("""
        ---
        title: >
          Folded title
        date: 2026-12-28
        summary: >
          first line
          second line
        plain: first
          second
        quoted: |
          # not a comment
          ---
          after the rule
        ---
        Body
        """)
        #expect(record.title == "Folded title")
        for words in ["first line", "second line", "first second", "# not a comment",
                      "after the rule"] {
            #expect(record.notes.contains(words), "\(words)")
        }
        #expect(record.notes.contains("Body"))
        #expect(!record.notes.contains("**summary:** >"))
    }

    @Test("A list or a continued value of people becomes people")
    func continuedPeople() {
        func people(_ head: String) -> FileImportRecord {
            parse("---\ntitle: T\ndate: 2026-12-28\n\(head)\n---\nBody")
        }
        #expect(people("people:\n  Ada Synthetic").people == ["Ada Synthetic"])
        #expect(people("people: Ada Synthetic,\n  Bo Sample").people
            == ["Ada Synthetic", "Bo Sample"])
        #expect(people("people: >\n  Ada Synthetic\n  Bo Sample").people
            == ["Ada Synthetic", "Bo Sample"])
        #expect(people("people: [Ada Synthetic,\n  Bo Sample]").people
            == ["Ada Synthetic", "Bo Sample"])
        #expect(people("people:\n- Ada Synthetic\n- Bo\n  Sample").people
            == ["Ada Synthetic", "Bo Sample"])
        let mapped = people("people:\n- name: Ada Synthetic\n  email: ada@example.test")
        #expect(mapped.people == ["Ada Synthetic"])
        #expect(mapped.notes.contains("ada@example.test"))
        #expect(people("people:\n  - Ada Synthetic: host").people == ["Ada Synthetic: host"])
        let unknown = people("people:\n  host: Ada Synthetic")
        #expect(unknown.notes.contains("Ada Synthetic"))
        let twice = people("people: Ada Synthetic\npeople: Bo Sample")
        #expect(twice.people == ["Ada Synthetic", "Bo Sample"])
    }

    @Test("A broken subtitle file keeps its raw text and says so")
    func brokenCueFiles() {
        for name in ["2026-12-28 call.srt", "2026-12-28 call.vtt"] {
            let broken = parse("not a cue\nstill text", name: name)
            #expect(broken.transcript == "not a cue\nstill text")
            #expect(broken.warnings.contains { $0.code.rawValue == "brokenTranscript" })
        }
        let half = parse(
            "1\n00:00:01,000 --> 00:00:02,000\nGood\n\n00:00:0x --> bad\nLost words",
            name: "call.srt")
        #expect(half.transcript.contains("Lost words"))
        #expect(half.transcript.contains("Good"))
        #expect(half.warnings.contains { $0.code.rawValue == "brokenTranscript" })
        let fine = parse(
            "WEBVTT\nKind: captions\nLanguage: en\n\nintro\n00:00:01.000 --> 00:00:02.000\nHi",
            name: "call.vtt")
        #expect(fine.transcript == "[00:00:01] Hi")
        #expect(!fine.warnings.contains { $0.code.rawValue == "brokenTranscript" })
    }

    @Test("UTF-16 without a mark is read when sure and warned about when not")
    func utf16WithoutMark() throws {
        for text in ["Привет", "Привет мир\nещё раз", "Plain words\nnext", "Καλημέρα σας"] {
            for encoding in [String.Encoding.utf16LittleEndian, .utf16BigEndian] {
                let data = try #require(text.data(using: encoding))
                #expect(FileImport.decodeText(data) == text, "\(text) \(encoding)")
            }
        }
        #expect(FileImport.decodeText(Data("café\n".data(using: .windowsCP1252)!)) == "café\n")
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let unsure = directory.appendingPathComponent("2026-12-28 unsure.txt")
        try #require("中文会议\n记录".data(using: .utf16LittleEndian)).write(to: unsure)
        let item = try #require(try FileImportReader.read(urls: [unsure], timeZone: utc).items.first)
        #expect(item.warnings.contains { $0.code.rawValue == "unsureEncoding" })
    }

    @Test("The same text under another name or date is another meeting")
    func sameTextOtherName() throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        for name in ["2026-12-28 A.md", "2026-12-29 B.md", "2026-12-29 A.md",
                     "2026-12-28 call.vtt", "2026-12-29 call.vtt"] {
            let body = name.hasSuffix("vtt")
                ? "WEBVTT\n\n00:00:01.000 --> 00:00:02.000\nHi" : "Body"
            try write(body, to: directory.appendingPathComponent(name))
        }
        let preview = try FileImportReader.read(urls: [directory], timeZone: utc)
        #expect(preview.items.count == 5)
        #expect(preview.readyCount == 5)
        #expect(Set(preview.items.map(\.identity)).count == 5)
    }

    @Test("A name that does not supply title or date does not change the identity")
    func contentDecidesIdentity() {
        let text = "---\ntitle: T\ndate: 2026-12-28\n---\nBody"
        #expect(parse(text, name: "one.md").identity == parse(text, name: "two.md").identity)
        #expect(parse(text).identity == FileImport.sha256Hex(text))
    }

    @Test("Preview edits never change the identity")
    func editsKeepIdentity() throws {
        var item = try pairedItem("Body", "WEBVTT\n\n00:00:01.000 --> 00:00:02.000\nHi")
        let identity = item.identity
        item.usePairedTranscript = false
        item.title = "Changed"
        item.setDate(Date(timeIntervalSince1970: 1_800_000_000))
        #expect(item.identity == identity)
    }

    @Test("Files of another kind do not count towards the file limit")
    func otherFilesDoNotCount() throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        for index in 0...FileImport.maximumFiles {
            try Data().write(to: directory.appendingPathComponent("picture-\(index).png"))
        }
        try write("Body", to: directory.appendingPathComponent("2026-12-28 notes.md"))
        let preview = try FileImportReader.read(urls: [directory], timeZone: utc)
        #expect(preview.items.count == 1)
        #expect(preview.skippedCount == FileImport.maximumFiles + 1)
    }
}

extension FileImportReadingTests {
    @Test("A walk stops at its own limit, whatever the files are")
    func walkHasALimit() throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        for index in 0..<4 { try write("", to: directory.appendingPathComponent("\(index).png")) }
        #expect(throws: FileImportError.self) {
            try FileImportReader.read(urls: [directory], library: .empty, timeZone: utc, walkLimit: 3)
        }
        #expect(try FileImportReader.read(
            urls: [directory], library: .empty, timeZone: utc, walkLimit: 4).skippedCount == 4)
    }
}
