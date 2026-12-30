// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Entry Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberApp

// Opening a meeting and coming back from it: the rail read must not run its store reads on
// the main thread, an equal-length notes change must not leave stale chapters, repeated
// editor frame measures at the same place must walk the text once, and a scroll must move
// the frames it asks for.

@Suite("MeetingEntry", .serialized)
@MainActor
struct MeetingEntryTests {
    private func record(formattedNotes: String, manualNotes: String = "", folderID: Int64? = 7) -> MeetingRecord {
        MeetingRecord(id: 42, title: "Invented meeting", startTime: "2026-01-01T10:00:00Z",
                      durationSeconds: 600, rawTranscript: "[00:00:05] Speaker 1: Words here.\n",
                      formattedNotes: formattedNotes, wordCount: 3, folderID: folderID,
                      manualNotes: manualNotes)
    }

    private func folder(_ name: String) -> MeetingFolder {
        MeetingFolder(id: 7, name: name, createdAt: "2026-01-01T00:00:00Z")
    }

    private func sibling(id: Int64, title: String) -> FolderMeetingRow {
        FolderMeetingRow(id: id, title: title, startTime: "2026-01-01T09:00:00Z",
                         durationSeconds: 300, folderID: 7)
    }

    @Test("an equal-length notes change makes a new rail key")
    func equalLengthNotesChangeKey() {
        let folders = [folder("Alpha")]
        let siblings = [sibling(id: 43, title: "Sibling")]
        func key(_ meeting: MeetingRecord) -> ContextRailLoadKey {
            ContextRailLoadKey(meeting: meeting, speakerNameChanges: 0, showsMyNotes: false,
                               folders: folders, folderMeetings: siblings)
        }
        let before = key(record(formattedNotes: "## Summary\n\nAAAA\n"))
        let replaced = key(record(formattedNotes: "## Summary\n\nBBBB\n"))
        #expect(before != replaced, "replacing the notes with text of the same length kept the old rail key")
        let manualBefore = key(record(formattedNotes: "", manualNotes: "AAAA"))
        let manualAfter = key(record(formattedNotes: "", manualNotes: "BBBB"))
        #expect(manualBefore != manualAfter, "replacing the manual notes with text of the same length kept the old rail key")
        #expect(key(record(formattedNotes: "## Summary\n\nAAAA\n")) == before,
                "unchanged inputs made a new rail key")
    }

    @Test("a folder rename and a sibling change make a new rail key")
    func folderAndSiblingChangeKey() {
        let meeting = record(formattedNotes: "## Summary\n")
        let renamed = ContextRailLoadKey(meeting: meeting, speakerNameChanges: 0, showsMyNotes: false,
                                         folders: [folder("Beta")],
                                         folderMeetings: [sibling(id: 43, title: "Sibling")])
        let same = ContextRailLoadKey(meeting: meeting, speakerNameChanges: 0, showsMyNotes: false,
                                      folders: [folder("Alpha")],
                                      folderMeetings: [sibling(id: 43, title: "Sibling")])
        #expect(renamed != same, "renaming the folder kept the old rail key, so the rail would name the old folder")
        let moved = ContextRailLoadKey(meeting: meeting, speakerNameChanges: 0, showsMyNotes: false,
                                       folders: [folder("Alpha")],
                                       folderMeetings: [sibling(id: 43, title: "Sibling"), sibling(id: 44, title: "Other")])
        #expect(moved != same, "a meeting joining the folder kept the old rail key, so the rail would miss it")
    }

    @Test("unchanged redraws over a library of 1000 build the siblings once")
    func unchangedRedrawsBuildSiblingsOnce() {
        let meeting = record(formattedNotes: "## Summary\n\nAAAA\n")
        let folders = [folder("Alpha")]
        var library = [sibling(id: 43, title: "Sibling"),
                       FolderMeetingRow(id: 42, title: "Invented meeting",
                                        startTime: "2026-01-01T10:00:00Z",
                                        durationSeconds: 600, folderID: 7)]
        for index in 0..<998 {
            library.append(FolderMeetingRow(id: 1000 + Int64(index), title: "Elsewhere \(index)",
                                            startTime: "2026-01-01T09:00:00Z",
                                            durationSeconds: 300, folderID: 9))
        }
        #expect(library.count == 1000, "the invented library held \(library.count) meetings, not 1000")
        let memo = ContextRailLoadKeyMemo()
        func key(_ meeting: MeetingRecord, _ folders: [MeetingFolder],
                 _ library: [FolderMeetingRow]) -> ContextRailLoadKey {
            memo.key(meeting: meeting, speakerNameChanges: 0, showsMyNotes: false,
                     folders: folders, folderMeetings: library)
        }
        let before = PerformanceCounters.value(.contextRailSiblingBuilds)
        let first = key(meeting, folders, library)
        for _ in 0..<19 { #expect(key(meeting, folders, library) == first, "an unchanged redraw made a new rail key") }
        var builds = PerformanceCounters.value(.contextRailSiblingBuilds) - before
        #expect(builds == 1, "20 unchanged redraws over 1000 meetings built the siblings \(builds) times")

        // Equal rows in a new array are the same inputs, so they hit the kept key and share its storage.
        #expect(key(meeting, folders, library.map { $0 }) == first,
                "equal rows in a new array made a new rail key")
        builds = PerformanceCounters.value(.contextRailSiblingBuilds) - before
        #expect(builds == 1, "equal rows in a new array rebuilt the siblings, \(builds) builds in all")

        // A folder rename, a sibling joining, a sibling leaving and an equal-length notes edit
        // each make a new key through the memo and build the siblings once for that change.
        let renamedFolders = [folder("Beta")]
        let renamed = key(meeting, renamedFolders, library)
        #expect(renamed != first, "renaming the folder kept the old rail key through the memo")
        let joinedLibrary = library + [sibling(id: 44, title: "Other")]
        let joined = key(meeting, renamedFolders, joinedLibrary)
        #expect(joined != renamed, "a meeting joining the folder kept the old rail key through the memo")
        let leftLibrary = joinedLibrary.filter { $0.id != 43 }
        let left = key(meeting, renamedFolders, leftLibrary)
        #expect(left != joined, "a meeting leaving the folder kept the old rail key through the memo")
        let edited = key(record(formattedNotes: "## Summary\n\nBBBB\n"), renamedFolders, leftLibrary)
        #expect(edited != left, "an equal-length notes edit kept the old rail key through the memo")
        builds = PerformanceCounters.value(.contextRailSiblingBuilds) - before
        #expect(builds == 5, "one build and four changed inputs built the siblings \(builds) times in all")
    }

    @Test("the rail read runs no store read on the main thread and finds its chapters")
    func railReadOffMain() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("meeting-entry-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = DictationStore(databaseURL: directory.appendingPathComponent("transcriber.db"))
        try store.migrateIfNeeded()
        let notes = "00:30 First chapter\n\n## Summary\n\nInvented words.\n\n01:45 Second chapter\n"
        let meetingID = try store.insertMeeting(
            title: "Invented meeting", calendarEventID: nil,
            startTime: Date(timeIntervalSince1970: 1_750_000_000),
            endTime: Date(timeIntervalSince1970: 1_750_003_600),
            rawTranscript: "[00:00:05] Speaker 1: Words here.\n[00:00:20] Speaker 2: More words.\n",
            formattedNotes: notes, micAudioPath: nil, systemAudioPath: nil,
            savedRecordingPath: nil, folderID: nil)
        let meeting = try #require(try store.meeting(id: meetingID))
        let before = PerformanceCounters.value(.contextRailMainReads)
        let snapshot = await MeetingContextRailLoader.load(MeetingContextRailLoader.Input(
            meeting: meeting, databaseURL: store.resolvedDatabaseURL,
            shownNames: nil, showsMyNotes: false))
        let mainReads = PerformanceCounters.value(.contextRailMainReads) - before
        #expect(mainReads == 0, "the rail read its store \(mainReads) times on the main thread")
        #expect(snapshot.chapters.map(\.title) == ["First chapter", "Second chapter"],
                "the rail chapters changed: \(snapshot.chapters.map(\.title))")
        #expect(snapshot.people.map(\.name).contains("Speaker 1"),
                "the rail people missed Speaker 1: \(snapshot.people.map(\.name))")
    }

    @Test("measuring the same editor frames twice walks the text once, and a scroll moves them")
    func identicalFramePassesWalkOnce() throws {
        _ = NSApplication.shared
        var source = ""
        for index in 0..<60 {
            source += "Invented paragraph \(index) with enough words to take its own line on the page.\n\n"
        }
        let controller = NotesBlockEditorController(document: NotesBlockDocument.parse(source),
                                                    width: 640, presentation: .rendered)
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 680, height: 420),
                              styleMask: [.borderless], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = controller.scrollView
        defer {
            window.contentView = nil
            window.close()
        }
        controller.scrollView.layoutSubtreeIfNeeded()
        let scope = controller.counterScope
        controller.measureBlockFrames()
        let settledFrames = controller.blockFrames
        #expect(!settledFrames.isEmpty, "no block frames were measured")

        let before = PerformanceCounters.value(.notesBlockFramePasses, scope: scope)
        controller.measureBlockFrames()
        controller.measureBlockFrames()
        let passes = PerformanceCounters.value(.notesBlockFramePasses, scope: scope) - before
        #expect(passes == 0, "two identical frame measures walked the text \(passes) more times")
        #expect(controller.blockFrames == settledFrames, "an identical measure moved the frames")

        // A scroll moves the visible frames by the scroll amount and measures again.
        let firstBlock = try #require(controller.document.blocks.first)
        let beforeScroll = try #require(settledFrames[firstBlock.id])
        let clip = controller.scrollView.contentView
        clip.scroll(to: NSPoint(x: clip.bounds.minX, y: clip.bounds.minY + 37))
        controller.scrollView.reflectScrolledClipView(clip)
        controller.measureBlockFrames()
        let afterScrollPasses = PerformanceCounters.value(.notesBlockFramePasses, scope: scope) - before
        #expect(afterScrollPasses == 1, "the scroll measure walked the text \(afterScrollPasses) times in all")
        let afterScroll = try #require(controller.blockFrames[firstBlock.id])
        #expect(abs((beforeScroll.minY - afterScroll.minY) - 37) < 1,
                "the first frame moved by \(beforeScroll.minY - afterScroll.minY), not the scroll of 37")
    }
}
