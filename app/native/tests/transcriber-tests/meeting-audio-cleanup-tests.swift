// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Audio Cleanup Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

/// Holds one handed-in step until the test opens the gate, so the step ends exactly
/// when the test says so and never on a time.
private actor StepSignalGate {
    private var entered = false
    private var opened = false
    private var enteredWaiters: [CheckedContinuation<Void, Never>] = []
    private var openWaiters: [CheckedContinuation<Void, Never>] = []

    func wait() async {
        entered = true
        let waiting = enteredWaiters
        enteredWaiters.removeAll()
        for waiter in waiting { waiter.resume() }
        guard !opened else { return }
        await withCheckedContinuation { openWaiters.append($0) }
    }

    func awaitEntered() async {
        guard !entered else { return }
        await withCheckedContinuation { enteredWaiters.append($0) }
    }

    func open() {
        opened = true
        let waiting = openWaiters
        openWaiters.removeAll()
        for waiter in waiting { waiter.resume() }
    }
}

@Suite("Meeting audio cleanup")
struct MeetingAudioCleanupTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    /// One temporary library: its own folder, its own store, synthetic files only.
    private final class Fixture {
        let root: URL
        let recordings: URL
        let store: DictationStore
        let now: Date

        init(now: Date) throws {
            self.now = now
            root = FileManager.default.temporaryDirectory
                .appendingPathComponent("meeting-audio-cleanup-" + UUID().uuidString, isDirectory: true)
            recordings = root.appendingPathComponent("meeting-recordings", isDirectory: true)
            try FileManager.default.createDirectory(at: recordings, withIntermediateDirectories: true)
            store = DictationStore(databaseURL: root.appendingPathComponent("library.sqlite"))
            try store.migrateIfNeeded()
        }

        deinit {
            try? FileManager.default.removeItem(at: root)
        }

        func makeFile(_ name: String, modifiedDaysAgo: Double, in folder: URL? = nil) throws -> String {
            let folder = folder ?? recordings
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let url = folder.appendingPathComponent(name)
            try Data("synthetic audio".utf8).write(to: url)
            try FileManager.default.setAttributes(
                [.modificationDate: now.addingTimeInterval(-modifiedDaysAgo * 86_400)], ofItemAtPath: url.path)
            return url.path
        }

        @discardableResult
        func addMeeting(
            transcript: String = "Synthetic transcript words.",
            endedDaysAgo: Double = 200,
            path: String?,
            gap: MeetingAudioGapState? = .clear,
            keep: Bool = false,
            status: MeetingStatus = .completed
        ) throws -> Int64 {
            let end = now.addingTimeInterval(-endedDaysAgo * 86_400)
            let id = try store.insertMeeting(
                title: "Synthetic meeting", calendarEventID: nil,
                startTime: end.addingTimeInterval(-1_800), endTime: end,
                rawTranscript: transcript, formattedNotes: "Synthetic notes.",
                micAudioPath: nil, systemAudioPath: nil, savedRecordingPath: path)
            if status != .completed { try store.updateMeetingStatus(id: id, status: status) }
            if let gap { try store.setMeetingAudioGapState(id: id, state: gap) }
            if keep { try store.setMeetingKeepAudio(id: id, keep: true) }
            return id
        }

        func meetings() throws -> [DictationStore.MeetingAudioCleanupMeetingSource] {
            try store.meetingAudioCleanupMeetings()
        }

        func plan(
            stored: MeetingAudioCleanupRetention = .days90,
            confirmed: MeetingAudioCleanupRetention? = .days90,
            allowUnmarked: Bool = false,
            busy: Set<Int64> = [],
            resumePaths: Set<String> = [],
            counted: Set<String>? = nil,
            lastRunAt: Date? = nil
        ) throws -> MeetingAudioCleanupPlan {
            MeetingAudioCleanupPlanner.makePlan(
                meetings: try meetings(), folderURL: recordings, now: now, lastRunAt: lastRunAt,
                stored: stored, confirmed: confirmed, allowUnmarked: allowUnmarked,
                busyMeetingIDs: busy, resumeSnapshotPaths: resumePaths,
                countedResolvedPaths: counted, facts: MeetingAudioCleanupFileFacts.live)
        }

        func resolved(_ path: String) -> String {
            URL(fileURLWithPath: path).resolvingSymlinksInPath().path
        }

        func keptGuard(_ plan: MeetingAudioCleanupPlan, path: String) -> MeetingAudioCleanupGuard? {
            plan.kept.first { $0.path == resolved(path) }?.guardHeard
        }
    }

    private final class PendingBox {
        var pending: [MeetingAudioCleanupPendingRemoval] = []
    }

    private final class EventBox {
        private let lock = NSLock()
        private var values: [String] = []

        func append(_ value: String) {
            lock.withLock { values.append(value) }
        }

        func snapshot() -> [String] {
            lock.withLock { values }
        }
    }

    private final class RunOutcomeBox {
        var result: MeetingAudioCleanupRunResult?
    }

    private func runner(
        fixture: Fixture,
        box: PendingBox,
        folderURL: URL? = nil,
        meetingsProvider: (() throws -> [DictationStore.MeetingAudioCleanupMeetingSource])? = nil,
        resumePathsProvider: (() throws -> Set<String>)? = nil,
        allowUnmarked: Bool = false,
        busy: @escaping () -> Set<Int64> = { [] },
        counted: Set<String>? = nil,
        removeFile: ((URL) throws -> Void)? = nil,
        recordRemoval: ((Int64, String, Date, Int64) throws -> Void)? = nil,
        waveformRemoved: ((URL) -> Void)? = nil,
        busyRegistry: MeetingAudioCleanupBusyRegistry? = nil,
        persistPending: (([MeetingAudioCleanupPendingRemoval]) throws -> Void)? = nil,
        initialChoice: MeetingAudioCleanupChoice? = nil,
        choiceProvider: (() -> MeetingAudioCleanupChoice)? = nil
    ) -> MeetingAudioCleanupRunner {
        let initial = initialChoice ?? MeetingAudioCleanupChoice(
            stored: .days90, confirmed: .days90, allowUnmarked: allowUnmarked,
            countedResolvedPaths: counted)
        return MeetingAudioCleanupRunner(
            folderURL: folderURL ?? fixture.recordings,
            meetingsProvider: meetingsProvider ?? { try fixture.store.meetingAudioCleanupMeetings() },
            busyProvider: busy,
            resumePathsProvider: resumePathsProvider ?? { try fixture.store.meetingResumeSnapshotRecordingPaths() },
            initialChoice: initial,
            choiceProvider: choiceProvider ?? { initial },
            now: { fixture.now }, lastRunAt: nil,
            facts: MeetingAudioCleanupFileFacts.live,
            removeFile: removeFile ?? { url in try FileManager.default.removeItem(at: url) },
            removeWaveform: waveformRemoved ?? { _ in },
            recordRemoval: recordRemoval ?? { meetingID, path, date, size in
                try fixture.store.recordMeetingAudioRemoval(meetingID: meetingID, path: path, removedAt: date, sizeBytes: size)
            },
            persistPending: persistPending ?? { box.pending = $0 },
            busyRegistry: busyRegistry)
    }

    // MARK: - The positive case and the off states

    @Test("A file is removed when every guard holds, with its waveform and one record")
    func removesTheFileWhenEveryGuardHolds() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        let id = try fixture.addMeeting(path: path)
        var waveformURLs: [URL] = []
        let box = PendingBox()
        let result = try runner(fixture: fixture, box: box, waveformRemoved: { waveformURLs.append($0) }).run()

        #expect(result.removedFileCount == 1)
        #expect(result.failedFileCount == 0)
        #expect(!FileManager.default.fileExists(atPath: path))
        #expect(waveformURLs == [URL(fileURLWithPath: fixture.resolved(path))])
        let records = try fixture.store.meetingAudioRemovals()
        #expect(records.count == 1)
        #expect(records.first?.meetingID == id)
        #expect(records.first?.path == path)
        // The stored path and the words stay, so the page can still say what was removed.
        let meeting = try fixture.store.meeting(id: id)
        #expect(meeting?.savedRecordingPath == path)
        #expect(meeting?.rawTranscript == "Synthetic transcript words.")
        #expect(meeting?.formattedNotes == "Synthetic notes.")
        #expect(box.pending.isEmpty)
    }

    @Test("An off clean up keeps every file")
    func keepsTheFileWhenTheRetentionIsOff() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        try fixture.addMeeting(path: path)
        let plan = try fixture.plan(stored: .off, confirmed: .off)
        #expect(plan.removals.isEmpty)
        #expect(fixture.keptGuard(plan, path: path) == .retentionOff)
    }

    @Test("A stored time with no confirmation keeps every file")
    func keepsTheFileWhenNoTimeWasConfirmed() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        try fixture.addMeeting(path: path)
        let plan = try fixture.plan(confirmed: nil)
        #expect(plan.removals.isEmpty)
        #expect(fixture.keptGuard(plan, path: path) == .confirmedMismatch)
    }

    @Test("A different confirmed time keeps every file")
    func keepsTheFileWhenTheConfirmedTimeDiffers() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        try fixture.addMeeting(path: path)
        let plan = try fixture.plan(confirmed: .days30)
        #expect(plan.removals.isEmpty)
        #expect(fixture.keptGuard(plan, path: path) == .confirmedMismatch)
    }

    @Test("A clock before the last run keeps every file")
    func keepsEveryFileWhenTheClockIsBeforeTheLastRun() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        try fixture.addMeeting(path: path)
        let plan = try fixture.plan(lastRunAt: now.addingTimeInterval(3_600))
        #expect(plan.removals.isEmpty)
        #expect(fixture.keptGuard(plan, path: path) == .clockBeforeLastRun)
    }

    // MARK: - The folder guards

    @Test("A file outside the recordings folder is kept")
    func keepsAFileOutsideTheRecordingsFolder() throws {
        let fixture = try Fixture(now: now)
        let outside = fixture.root.appendingPathComponent("elsewhere", isDirectory: true)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200, in: outside)
        try fixture.addMeeting(path: path)
        let plan = try fixture.plan()
        #expect(plan.removals.isEmpty)
        #expect(fixture.keptGuard(plan, path: path) == .outsideFolder)
    }

    @Test("A link out of the recordings folder is kept and its target stays")
    func keepsAFileBehindALinkThatLeavesTheFolder() throws {
        let fixture = try Fixture(now: now)
        let outside = fixture.root.appendingPathComponent("elsewhere", isDirectory: true)
        let target = try fixture.makeFile("real.wav", modifiedDaysAgo: 200, in: outside)
        let link = fixture.recordings.appendingPathComponent("linked.wav")
        try FileManager.default.createSymbolicLink(atPath: link.path, withDestinationPath: target)
        try fixture.addMeeting(path: link.path)
        let box = PendingBox()
        let result = try runner(fixture: fixture, box: box).run()
        #expect(result.removedFileCount == 0)
        #expect(FileManager.default.fileExists(atPath: target))
    }

    @Test("A file in the videos folder is kept")
    func keepsAFileInTheVideosFolder() throws {
        let fixture = try Fixture(now: now)
        let videos = fixture.recordings.appendingPathComponent("videos", isDirectory: true)
        let path = try fixture.makeFile("screen.mov", modifiedDaysAgo: 200, in: videos)
        try fixture.addMeeting(path: path)
        let plan = try fixture.plan()
        #expect(plan.removals.isEmpty)
        #expect(fixture.keptGuard(plan, path: path) == .inVideosFolder)
    }

    @Test("A missing file is kept without a record")
    func keepsAMissingFileWithoutARecord() throws {
        let fixture = try Fixture(now: now)
        let path = fixture.recordings.appendingPathComponent("gone.wav").path
        try fixture.addMeeting(path: path)
        let box = PendingBox()
        let result = try runner(fixture: fixture, box: box).run()
        #expect(result.removedFileCount == 0)
        #expect(try fixture.store.meetingAudioRemovals().isEmpty)
    }

    @Test("The recordings folder itself is never removed")
    func keepsADirectoryWhereARecordingWasNamed() throws {
        let fixture = try Fixture(now: now)
        try fixture.addMeeting(path: fixture.recordings.path)
        let box = PendingBox()
        let result = try runner(fixture: fixture, box: box).run()
        #expect(result.removedFileCount == 0)
        #expect(FileManager.default.fileExists(atPath: fixture.recordings.path))
    }

    @Test("A file with a recovery file beside it is kept")
    func keepsAFileWithARecoveryFileBesideIt() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        try Data("{}".utf8).write(to: URL(fileURLWithPath: path + ".recovery.json"))
        try fixture.addMeeting(path: path)
        let plan = try fixture.plan()
        #expect(plan.removals.isEmpty)
        #expect(fixture.keptGuard(plan, path: path) == .recoveryBeside)
    }

    @Test("A file a resume snapshot names is kept")
    func keepsAFileAResumeSnapshotNames() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        try fixture.addMeeting(path: path)
        let plan = try fixture.plan(resumePaths: [path])
        #expect(plan.removals.isEmpty)
        #expect(fixture.keptGuard(plan, path: path) == .resumeSnapshot)
    }

    // MARK: - The meeting guards

    @Test("A meeting that is not completed keeps its audio")
    func keepsTheAudioOfANotCompletedMeeting() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        try fixture.addMeeting(path: path, status: .processing)
        let plan = try fixture.plan()
        #expect(plan.removals.isEmpty)
        #expect(fixture.keptGuard(plan, path: path) == .meetingNotCompleted)
    }

    @Test("A meeting without transcript text keeps its audio")
    func keepsTheAudioOfAMeetingWithoutTranscriptText() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        try fixture.addMeeting(transcript: "   ", path: path)
        let plan = try fixture.plan()
        #expect(plan.removals.isEmpty)
        #expect(fixture.keptGuard(plan, path: path) == .transcriptEmpty)
    }

    @Test("A meeting with a known gap keeps its audio")
    func keepsTheAudioOfAMeetingWithAKnownGap() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        try fixture.addMeeting(path: path, gap: .gap)
        let plan = try fixture.plan(allowUnmarked: true)
        #expect(plan.removals.isEmpty)
        #expect(fixture.keptGuard(plan, path: path) == .knownGap)
    }

    @Test("An unchecked older meeting goes only with the box on")
    func keepsAnUncheckedOlderMeetingWhileTheBoxIsOffAndRemovesItWhenOn() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        try fixture.addMeeting(path: path, gap: nil)
        let offPlan = try fixture.plan(allowUnmarked: false)
        #expect(offPlan.removals.isEmpty)
        #expect(fixture.keptGuard(offPlan, path: path) == .gapUnchecked)
        let onPlan = try fixture.plan(allowUnmarked: true)
        #expect(onPlan.removals.count == 1)
    }

    @Test("A meeting marked to keep its audio keeps it")
    func keepsAllAudioOfAMeetingMarkedToKeep() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        try fixture.addMeeting(path: path, keep: true)
        let plan = try fixture.plan()
        #expect(plan.removals.isEmpty)
        #expect(fixture.keptGuard(plan, path: path) == .keepAudio)
    }

    @Test("A shared file stays while one of its meetings keeps its audio")
    func keepsASharedFileWhenOneMeetingKeepsItsAudio() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("shared.wav", modifiedDaysAgo: 200)
        try fixture.addMeeting(path: path)
        try fixture.addMeeting(path: path, keep: true)
        let plan = try fixture.plan()
        #expect(plan.removals.isEmpty)
        #expect(FileManager.default.fileExists(atPath: path))
    }

    @Test("A busy meeting keeps its audio")
    func keepsAFileWhoseMeetingIsBusy() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        let id = try fixture.addMeeting(path: path)
        let plan = try fixture.plan(busy: [id])
        #expect(plan.removals.isEmpty)
        #expect(fixture.keptGuard(plan, path: path) == .inUse)
    }

    @Test("A meeting that starts working during the run keeps its file at the recheck")
    func keepsAFileWhoseMeetingStartsWorkingDuringTheRun() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        let id = try fixture.addMeeting(path: path)
        final class BusyBox { var calls = 0 }
        let busyBox = BusyBox()
        let box = PendingBox()
        let result = try runner(fixture: fixture, box: box, busy: {
            busyBox.calls += 1
            return busyBox.calls > 1 ? [id] : []
        }).run()
        #expect(result.removedFileCount == 0)
        #expect(result.keptBackCount == 1)
        #expect(FileManager.default.fileExists(atPath: path))
        #expect(try fixture.store.meetingAudioRemovals().isEmpty)
    }

    @Test("A file younger than the chosen time is kept")
    func keepsAFileThatIsTooNew() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 10)
        try fixture.addMeeting(endedDaysAgo: 10, path: path)
        let plan = try fixture.plan()
        #expect(plan.removals.isEmpty)
        #expect(fixture.keptGuard(plan, path: path) == .dateMissingOrTooNew)
    }

    @Test("A meeting without an end date keeps its audio")
    func keepsAFileWhenTheMeetingEndIsMissing() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        let source = DictationStore.MeetingAudioCleanupMeetingSource(
            id: 99, status: .completed, hasTranscriptText: true, endedAt: nil,
            keepAudio: false, gapState: .clear, recordingPaths: [path])
        let plan = MeetingAudioCleanupPlanner.makePlan(
            meetings: [source], folderURL: fixture.recordings, now: now, lastRunAt: nil,
            stored: .days90, confirmed: .days90, allowUnmarked: false,
            busyMeetingIDs: [], resumeSnapshotPaths: [], countedResolvedPaths: nil,
            facts: MeetingAudioCleanupFileFacts.live)
        #expect(plan.removals.isEmpty)
        #expect(fixture.keptGuard(plan, path: path) == .dateMissingOrTooNew)
    }

    // MARK: - The dialog, the first run and failures

    @Test("A preview count that ends for an earlier tick does not replace the shown tick")
    @MainActor func stalePreviewCountIsDropped() async {
        var generation = ModelDownloadGenerationState()
        var shownCount: Int?
        var ticked = false

        let firstToken = generation.begin()
        let firstGate = StepSignalGate()
        let firstTick = ticked
        let firstCount = Task {
            await CurrentStepGate.run(
                stillCurrent: { generation.contains(firstToken) && ticked == firstTick },
                step: { await firstGate.wait(); return 1 },
                onResult: { shownCount = $0 })
        }
        await firstGate.awaitEntered()
        ticked = true
        let secondToken = generation.begin()
        let secondGate = StepSignalGate()
        let secondTick = ticked
        let secondCount = Task {
            await CurrentStepGate.run(
                stillCurrent: { generation.contains(secondToken) && ticked == secondTick },
                step: { await secondGate.wait(); return 3 },
                onResult: { shownCount = $0 })
        }
        await secondGate.awaitEntered()
        await firstGate.open()
        #expect(await firstCount.value == false)
        #expect(shownCount == nil)
        await secondGate.open()
        #expect(await secondCount.value == true)
        #expect(shownCount == 3)
    }

    @Test("The preview counts meetings, size, the oldest date and the unchecked apart")
    func previewCountsMeetingsBytesOldestAndUnmarkedApart() throws {
        let fixture = try Fixture(now: now)
        let checkedPath = try fixture.makeFile("checked.wav", modifiedDaysAgo: 300)
        let oldPath = try fixture.makeFile("old.wav", modifiedDaysAgo: 400)
        try fixture.addMeeting(endedDaysAgo: 300, path: checkedPath)
        try fixture.addMeeting(endedDaysAgo: 400, path: oldPath, gap: nil)
        let preview = MeetingAudioCleanupPlanner.preview(
            meetings: try fixture.meetings(), folderURL: fixture.recordings, now: now,
            retention: .days90, allowUnmarked: false, busyMeetingIDs: [], resumeSnapshotPaths: [],
            facts: MeetingAudioCleanupFileFacts.live)
        #expect(preview.removalMeetingCount == 1)
        #expect(preview.removalFileCount == 1)
        #expect(preview.unmarkedMeetingCount == 1)
        #expect(preview.oldestEndedAt == now.addingTimeInterval(-300 * 86_400))
    }

    @Test("The first run removes only the files the dialog counted")
    func firstRunRemovesOnlyTheFilesTheDialogCounted() throws {
        let fixture = try Fixture(now: now)
        let countedPath = try fixture.makeFile("counted.wav", modifiedDaysAgo: 200)
        try fixture.addMeeting(path: countedPath)
        let counted = Set(try fixture.plan().removals.map(\.resolvedPath))
        // A recording that becomes eligible only after the dialog was confirmed.
        let laterPath = try fixture.makeFile("later.wav", modifiedDaysAgo: 200)
        try fixture.addMeeting(path: laterPath)
        let box = PendingBox()
        let first = try runner(fixture: fixture, box: box, counted: counted).run()
        #expect(first.removedFileCount == 1)
        #expect(!FileManager.default.fileExists(atPath: countedPath))
        #expect(FileManager.default.fileExists(atPath: laterPath))
        let second = try runner(fixture: fixture, box: box).run()
        #expect(second.removedFileCount == 1)
        #expect(!FileManager.default.fileExists(atPath: laterPath))
    }

    @Test("A failed removal writes no record and is tried again")
    func failedRemovalWritesNoRecordAndIsTriedAgain() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        try fixture.addMeeting(path: path)
        let box = PendingBox()
        struct RemovalFailed: Error {}
        let failed = try runner(fixture: fixture, box: box, removeFile: { _ in throw RemovalFailed() }).run()
        #expect(failed.failedFileCount == 1)
        #expect(failed.removedFileCount == 0)
        #expect(FileManager.default.fileExists(atPath: path))
        #expect(try fixture.store.meetingAudioRemovals().isEmpty)
        let retried = try runner(fixture: fixture, box: box).run()
        #expect(retried.removedFileCount == 1)
        #expect(try fixture.store.meetingAudioRemovals().count == 1)
    }

    @Test("A crash between removal and record is recorded by the next run")
    func crashBetweenRemovalAndRecordIsRecordedByTheNextRun() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        let id = try fixture.addMeeting(path: path)
        let box = PendingBox()
        struct RecordFailed: Error {}
        let crashed = try runner(fixture: fixture, box: box, recordRemoval: { _, _, _, _ in throw RecordFailed() }).run()
        #expect(!FileManager.default.fileExists(atPath: path))
        #expect(try fixture.store.meetingAudioRemovals().isEmpty)
        #expect(box.pending.count == 1)

        let healthy = runner(fixture: fixture, box: box)
        let reconciled = healthy.reconcilePending(box.pending)
        #expect(reconciled.isEmpty)
        let records = try fixture.store.meetingAudioRemovals()
        #expect(records.count == 1)
        #expect(records.first?.meetingID == id)
        #expect(records.first?.path == path)
    }

    @Test("A shared file writes one removal record per meeting")
    func sharedFileRecordsOneRemovalPerMeeting() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("shared.wav", modifiedDaysAgo: 200)
        let first = try fixture.addMeeting(path: path)
        let second = try fixture.addMeeting(path: path)
        let box = PendingBox()
        let result = try runner(fixture: fixture, box: box).run()
        #expect(result.removedFileCount == 1)
        let records = try fixture.store.meetingAudioRemovals()
        #expect(Set(records.map(\.meetingID)) == [first, second])
    }

    // MARK: - Boundaries

    @Test("Dictation sound beside the meetings is never touched")
    func dictationSoundBesideTheMeetingsIsNeverTouched() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        try fixture.addMeeting(path: path)
        let dictationFolder = fixture.root.appendingPathComponent("Dictation Sound", isDirectory: true)
        let dictationPath = try fixture.makeFile("1.wav", modifiedDaysAgo: 400, in: dictationFolder)
        let stagedPath = try fixture.makeFile("staged.wav", modifiedDaysAgo: 400, in: dictationFolder.appendingPathComponent("Staging", isDirectory: true))
        let box = PendingBox()
        let result = try runner(fixture: fixture, box: box).run()
        #expect(result.removedFileCount == 1)
        #expect(FileManager.default.fileExists(atPath: dictationPath))
        #expect(FileManager.default.fileExists(atPath: stagedPath))
    }

    @Test("A recordings folder that is itself a link keeps every file")
    func keepsEveryFileWhenTheRecordingsFolderIsALink() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        try fixture.addMeeting(path: path)
        let linked = fixture.root.appendingPathComponent("linked-recordings")
        try FileManager.default.createSymbolicLink(atPath: linked.path, withDestinationPath: fixture.recordings.path)
        let plan = MeetingAudioCleanupPlanner.makePlan(
            meetings: try fixture.meetings(), folderURL: linked, now: now, lastRunAt: nil,
            stored: .days90, confirmed: .days90, allowUnmarked: false,
            busyMeetingIDs: [], resumeSnapshotPaths: [], countedResolvedPaths: nil,
            facts: MeetingAudioCleanupFileFacts.live)
        #expect(plan.removals.isEmpty)
        #expect(fixture.keptGuard(plan, path: path) == .folderIsALink)
        let box = PendingBox()
        let result = try runner(fixture: fixture, box: box, folderURL: linked).run()
        #expect(result.removedFileCount == 0)
        #expect(FileManager.default.fileExists(atPath: path))
        #expect(try fixture.store.meetingAudioRemovals().isEmpty)
    }

    @Test("A store that cannot be read removes nothing")
    func unreadableStoreRemovesNothing() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        try fixture.addMeeting(path: path)
        let box = PendingBox()

        func attempt(_ candidate: MeetingAudioCleanupRunner) -> Bool {
            do {
                _ = try candidate.run()
                return false
            } catch {
                return true
            }
        }

        // A library file that is not a library at all.
        let garbageURL = fixture.root.appendingPathComponent("garbage.sqlite")
        try Data("not a library".utf8).write(to: garbageURL)
        let garbageStore = DictationStore(databaseURL: garbageURL)
        #expect(attempt(runner(fixture: fixture, box: box, meetingsProvider: {
            try garbageStore.meetingAudioCleanupMeetings()
        })))
        #expect(FileManager.default.fileExists(atPath: path))

        // A meetings read that fails outright.
        struct MeetingsUnreadable: Error {}
        #expect(attempt(runner(fixture: fixture, box: box, meetingsProvider: {
            throw MeetingsUnreadable()
        })))
        #expect(FileManager.default.fileExists(atPath: path))

        // A resume snapshot read that fails while the meetings read succeeds.
        struct ResumeUnreadable: Error {}
        #expect(attempt(runner(fixture: fixture, box: box, resumePathsProvider: {
            throw ResumeUnreadable()
        })))
        #expect(FileManager.default.fileExists(atPath: path))
        #expect(try fixture.store.meetingAudioRemovals().isEmpty)
    }

    @Test("A library on another path removes nothing")
    func libraryOnAnotherPathRemovesNothing() throws {
        let fixture = try Fixture(now: now)
        let ownPath = try fixture.makeFile("own.wav", modifiedDaysAgo: 200)
        try fixture.addMeeting(path: ownPath)

        let otherRoot = fixture.root.appendingPathComponent("other-library", isDirectory: true)
        let otherRecordings = otherRoot.appendingPathComponent("meeting-recordings", isDirectory: true)
        let otherStore = DictationStore(databaseURL: otherRoot.appendingPathComponent("library.sqlite"))
        try otherStore.migrateIfNeeded()
        let otherPath = try fixture.makeFile("other.wav", modifiedDaysAgo: 200, in: otherRecordings)
        let end = now.addingTimeInterval(-200 * 86_400)
        let otherID = try otherStore.insertMeeting(
            title: "Synthetic meeting", calendarEventID: nil,
            startTime: end.addingTimeInterval(-1_800), endTime: end,
            rawTranscript: "Synthetic transcript words.", formattedNotes: "Synthetic notes.",
            micAudioPath: nil, systemAudioPath: nil, savedRecordingPath: otherPath)
        try otherStore.setMeetingAudioGapState(id: otherID, state: .clear)

        let box = PendingBox()
        let result = try runner(
            fixture: fixture, box: box,
            meetingsProvider: { try otherStore.meetingAudioCleanupMeetings() },
            resumePathsProvider: { try otherStore.meetingResumeSnapshotRecordingPaths() },
            recordRemoval: { meetingID, path, date, size in
                try otherStore.recordMeetingAudioRemoval(
                    meetingID: meetingID, path: path, removedAt: date, sizeBytes: size)
            }).run()
        #expect(result.removedFileCount == 0)
        #expect(FileManager.default.fileExists(atPath: otherPath))
        #expect(FileManager.default.fileExists(atPath: ownPath))
        #expect(try otherStore.meetingAudioRemovals().isEmpty)
        #expect(try fixture.store.meetingAudioRemovals().isEmpty)
    }

    @Test("Automatic runs never start in a test process")
    func automaticRunsNeverStartInATestProcess() {
        #expect(!MeetingAudioCleanupRuntimeGate.automaticRunsAllowed(environment: [:], isTestHostBundle: true))
        #expect(!MeetingAudioCleanupRuntimeGate.automaticRunsAllowed(
            environment: ["XCTestConfigurationFilePath": "/synthetic/Tests.xctest"], isTestHostBundle: false))
        #expect(!MeetingAudioCleanupRuntimeGate.automaticRunsAllowed(
            environment: ["TRANSCRIBER_SCREENSHOT_RENDER": "1"], isTestHostBundle: false))
        #expect(MeetingAudioCleanupRuntimeGate.automaticRunsAllowed(environment: [:], isTestHostBundle: false))
    }

    @Test("A meeting without a written summary offers to write one")
    func meetingWithoutSummaryOffersWriteSummary() {
        var state = MeetingDetailChromeState(status: .completed, documentMode: .notes)
        state.hasSavedRecording = true
        state.hasWrittenSummary = false
        let items = MeetingDetailActionLogic.groups(state).flatMap(\.items)
        let regenerate = items.first { $0.id == .regenerate }
        #expect(regenerate?.title == "Write summary")
    }

    @Test("Removed audio disables the audio actions with the reason and the keep row carries its state")
    func removedAudioDisablesAudioActionsWithReason() {
        var state = MeetingDetailChromeState(status: .completed, documentMode: .notes)
        state.audioRemovedDate = now
        let items = MeetingDetailActionLogic.groups(state).flatMap(\.items)
        let retranscribe = items.first { $0.id == .retranscribe }
        #expect(retranscribe?.isEnabled == false)
        #expect(retranscribe?.subtitle == "The audio was deleted by the clean up in Settings")
        let split = items.first { $0.id == .splitRecording }
        #expect(split?.isEnabled == false)
        #expect(split?.subtitle == "The audio was deleted by the clean up in Settings")

        var kept = MeetingDetailChromeState(status: .completed, documentMode: .notes)
        kept.hasSavedRecording = true
        kept.keepsAudio = true
        let keepItems = MeetingDetailActionLogic.groups(kept).flatMap(\.items)
        let keep = keepItems.first { $0.id == .keepAudio }
        #expect(keep?.title == "Keep this meeting's audio")
        #expect(keep?.isChecked == true)
    }

    @Test("The retention needs confirmation only when it turns on or shortens")
    func retentionNeedsConfirmationOnlyWhenItTurnsOnOrShortens() {
        #expect(MeetingAudioCleanupRetention.days90.needsConfirmation(from: .off))
        #expect(MeetingAudioCleanupRetention.days30.needsConfirmation(from: .days90))
        #expect(!MeetingAudioCleanupRetention.year.needsConfirmation(from: .days90))
        #expect(!MeetingAudioCleanupRetention.off.needsConfirmation(from: .days90))
        #expect(!MeetingAudioCleanupRetention.days90.needsConfirmation(from: .days90))
    }

    // MARK: - The dialog and the keep button

    private func cleanupSource(_ file: String) throws -> String {
        try String(contentsOf: URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/\(file)"), encoding: .utf8)
    }

    @Test("Return cancels the clean up dialog, the counted recordings go at once and the box is the shared check box")
    func dialogReturnCancels() throws {
        let source = try cleanupSource("meeting-audio-cleanup-dialog.swift")
        let footer = source.components(separatedBy: "private var footer").last ?? ""
        let cancelPart = footer.components(separatedBy: "onConfirm").first ?? ""
        let confirmPart = footer.components(separatedBy: "onConfirm").last ?? ""
        #expect(cancelPart.contains(".keyboardShortcut(.cancelAction)"))
        #expect(cancelPart.contains(".keyboardShortcut(.defaultAction)"))
        #expect(!confirmPart.contains(".keyboardShortcut(.defaultAction)"))
        #expect(source.contains(".toggleStyle(ZoomedCheckboxStyle(showsLabel: true))"))
        #expect(!source.contains(".toggleStyle(.checkbox)"))
        let copy = try cleanupSource("meeting-copy.swift")
        #expect(copy.contains("deletes the recordings counted below at once"))
        #expect(copy.contains("when they reach"))
        #expect(!copy.contains("This turns on deleting"))
        #expect(source.contains("MeetingAudioCleanupDialogMetrics.footerHeight"))
    }

    @Test("The keep button takes the padded shared label at the folder chip height and stands on the date line")
    @MainActor
    func keepButtonIsPaddedAndOnTheDateLine() throws {
        func frame(_ view: some View) -> NSSize {
            NSHostingView(rootView: view.fixedSize()).fittingSize
        }
        let kept = frame(MeetingKeepAudioButton(keepsAudio: true) {})
        let words = frame(Text("Keeping this meeting's audio").font(TranscriberTheme.captionMedium()))
        // The words alone leave out the side padding a label needs inside its edge. A bare
        // label draws its glyph and words against that edge and falls short of this width.
        #expect(kept.width > words.width + 2 * TranscriberTheme.spacing10 + 8)
        #expect(abs(kept.height - rem(TranscriberControlSize.regular.height)) < 0.5)
        let source = try cleanupSource("meeting-detail-view.swift")
        let metaPlace = source.components(separatedBy: "func headerMetaPlace").last?
            .components(separatedBy: "func headerPeopleControl").first ?? ""
        #expect(metaPlace.contains("MeetingKeepAudioButton"))
        let media = source.components(separatedBy: "func mediaContent").last?
            .components(separatedBy: "screenVideoContent").first ?? ""
        #expect(!media.contains("MeetingKeepAudioButton"))
        #expect(!media.contains("Keeping this meeting"))
    }

    @Test("Delete kept sound takes the padded shared label")
    func deleteKeptSoundIsPadded() throws {
        let source = try cleanupSource("dictation-sound-settings-view.swift")
        let copy = try cleanupSource("dictations-copy.swift")
        #expect(source.contains("TranscriberButtonLabel(DictationsCopy.Sound.deleteKept)"))
        #expect(copy.contains("static let deleteKept = \"Delete kept sound\""))
        #expect(!source.contains("Button(\"Delete kept sound\")"))
    }

    // MARK: - Live busy set and the removal claim

    @Test("A meeting that registers as busy during the run keeps its file at the recheck")
    func liveBusyRegistrationKeepsTheFileAtTheRecheck() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        let id = try fixture.addMeeting(path: path)
        let registry = MeetingAudioCleanupBusyRegistry()
        final class Calls { var count = 0 }
        let calls = Calls()
        let box = PendingBox()
        let candidate = runner(
            fixture: fixture, box: box,
            meetingsProvider: {
                calls.count += 1
                if calls.count == 2 { registry.acquire(id) }
                return try fixture.store.meetingAudioCleanupMeetings()
            },
            busy: { registry.readerBusyMeetingIDs() },
            busyRegistry: registry)
        let result = try candidate.run()
        registry.release(id)
        #expect(result.removedFileCount == 0)
        #expect(result.keptBackCount == 1)
        #expect(FileManager.default.fileExists(atPath: path))
        #expect(try fixture.store.meetingAudioRemovals().isEmpty)
    }

    @Test("A meeting that registers after the recheck snapshot keeps its file at the claim")
    func registrationAfterTheRecheckSnapshotKeepsTheFileAtTheClaim() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        let id = try fixture.addMeeting(path: path)
        let registry = MeetingAudioCleanupBusyRegistry()
        final class Calls { var count = 0 }
        let calls = Calls()
        let box = PendingBox()
        let candidate = MeetingAudioCleanupRunner(
            folderURL: fixture.recordings,
            meetingsProvider: { try fixture.store.meetingAudioCleanupMeetings() },
            busyProvider: { registry.readerBusyMeetingIDs() },
            resumePathsProvider: { try fixture.store.meetingResumeSnapshotRecordingPaths() },
            initialChoice: MeetingAudioCleanupChoice(
                stored: .days90, confirmed: .days90, allowUnmarked: false, countedResolvedPaths: nil),
            choiceProvider: {
                MeetingAudioCleanupChoice(
                    stored: .days90, confirmed: .days90, allowUnmarked: false, countedResolvedPaths: nil)
            },
            now: { fixture.now }, lastRunAt: nil,
            facts: { storedPath in
                calls.count += 1
                // The second facts read happens inside the recheck plan, after its busy
                // snapshot. The check before the unlink must still see the registration.
                if calls.count == 2 { registry.acquire(id) }
                return MeetingAudioCleanupFileFacts.live(path: storedPath)
            },
            removeFile: { url in try FileManager.default.removeItem(at: url) },
            removeWaveform: { _ in },
            recordRemoval: { meetingID, storedPath, date, size in
                try fixture.store.recordMeetingAudioRemoval(meetingID: meetingID, path: storedPath, removedAt: date, sizeBytes: size)
            },
            persistPending: { box.pending = $0 },
            busyRegistry: registry)
        let result = try candidate.run()
        registry.release(id)
        #expect(result.removedFileCount == 0)
        #expect(result.keptBackCount == 1)
        #expect(FileManager.default.fileExists(atPath: path))
        #expect(try fixture.store.meetingAudioRemovals().isEmpty)
    }

    @Test("Every reader of a recording keeps the file while its meeting is busy")
    func everyReaderKeepsItsFileWhileBusy() throws {
        let fixture = try Fixture(now: now)
        var busyIDs: Set<Int64> = []
        var paths: [String] = []
        // Re-transcription, the automatic full pass, an import, a split, playback, a
        // resume, the repair from audio, a voice sample, the review of speakers and the
        // waveform read all register the meeting they work on.
        for index in 0..<10 {
            let path = try fixture.makeFile("reader-\(index).wav", modifiedDaysAgo: 200)
            paths.append(path)
            busyIDs.insert(try fixture.addMeeting(path: path))
        }
        let plan = try fixture.plan(busy: busyIDs)
        #expect(plan.removals.isEmpty)
        for path in paths {
            #expect(fixture.keptGuard(plan, path: path) == .inUse)
        }
    }

    @Test("Every reader registers in the busy registry before it opens the recording")
    func everyReaderRegistersBusy() throws {
        let controller = try cleanupSource("controller.swift")
        #expect(controller.contains("busyProvider: { busyRegistry.readerBusyMeetingIDs() }"))
        #expect(controller.contains("choiceProvider: { choiceStore.read() }"))
        #expect(controller.contains("meetingAudioCleanupRunCoordinator.acquire()"))
        #expect(!controller.contains("busyProvider: { busy }"))
        #expect(controller.components(separatedBy: "busyRegistry.acquire").count >= 3)
        #expect(controller.components(separatedBy: "meetingAudioCleanupBusyRegistry.acquire").count >= 5)
        let cleanup = try cleanupSource("meeting-audio-cleanup.swift")
        #expect(cleanup.contains("claimRemoval(meetingIDs: namingIDs)"))
        let samplePlayer = try cleanupSource("speaker-sample-player.swift")
        #expect(samplePlayer.contains("self.hold = hold"))
        let people = try cleanupSource("people-view.swift")
        #expect(people.contains("hold: controller.meetingAudioHold(for: meetingID)"))
        let calendarPage = try cleanupSource("calendar-screen-panel-view.swift")
        #expect(calendarPage.contains("hold: controller.meetingAudioHold(for: meetingID)"))
        let player = try cleanupSource("meeting-recording-player-view.swift")
        #expect(player.contains("playback.load(url: url, hold: hold)"))
        let footPlayer = try cleanupSource("meeting-transcript-player-view.swift")
        #expect(footPlayer.contains("playback.load(url: url, hold: hold)"))
        let transcript = try cleanupSource("meeting-transcript-view.swift")
        #expect(transcript.contains("audioHold: audioHold,"))
        let detail = try cleanupSource("meeting-detail-view.swift")
        #expect(detail.components(separatedBy: "controller.meetingAudioHold(for: meeting.id)").count >= 5)
        let review = try cleanupSource("dictionary-review-view.swift")
        #expect(review.contains("controller.meetingAudioHold(for: place.meetingID)"))
        #expect(review.contains("playback.load(url: url, hold: hold)"))
        let chatPage = try cleanupSource("chat-page-view.swift")
        #expect(chatPage.contains("audioHold: { controller.meetingAudioHold(for: $0) }"))
        let chatPane = try cleanupSource("chat-source-pane.swift")
        #expect(chatPane.contains("hold: audioHold(citation.meetingID)"))
        let dockedQuote = try cleanupSource("chat-docked-column.swift")
        #expect(dockedQuote.contains("playback.load(url: URL(fileURLWithPath: path), hold: audioHold(citation.meetingID))"))
        let chatView = try cleanupSource("meeting-chat-view.swift")
        #expect(chatView.contains("controller.meetingAudioHold(for: quoted.meetingID)"))
        let compare = try cleanupSource("models-compare-view.swift")
        #expect(compare.contains("let hold = controller.meetingAudioHold(for: meetingID)"))
        #expect(compare.contains("withRecordingHold(controller: controller, meetingID: meetingID)"))
        #expect(compare.contains("clipForChoice(source: source, meetingID: meetingID"))
        #expect(compare.contains("scanAndClip(source: source, meetingID: meetingID"))
    }

    // MARK: - Keep choice, counting and the confirmed time

    @Test("A keep choice a refusing store rejects leaves the shown state alone")
    func refusedKeepWriteLeavesTheShownStateAlone() throws {
        let fixture = try Fixture(now: now)
        struct WriteRefused: Error {}
        let refused = MeetingAudioCleanupKeepChoice.apply(id: 7, keep: true, current: []) { _, _ in
            throw WriteRefused()
        }
        #expect(!refused.saved)
        #expect(refused.ids.isEmpty)
        let garbageURL = fixture.root.appendingPathComponent("garbage.sqlite")
        try Data("not a library".utf8).write(to: garbageURL)
        let garbageStore = DictationStore(databaseURL: garbageURL)
        let refusedByStore = MeetingAudioCleanupKeepChoice.apply(id: 7, keep: true, current: [9]) { id, keep in
            try garbageStore.setMeetingKeepAudio(id: id, keep: keep)
        }
        #expect(!refusedByStore.saved)
        #expect(refusedByStore.ids == [9])
        let saved = MeetingAudioCleanupKeepChoice.apply(id: 7, keep: true, current: []) { _, _ in }
        #expect(saved.saved)
        #expect(saved.ids == [7])
        let released = MeetingAudioCleanupKeepChoice.apply(id: 7, keep: false, current: [7]) { _, _ in }
        #expect(released.saved)
        #expect(released.ids.isEmpty)
        let controller = try cleanupSource("controller.swift")
        #expect(controller.contains("func setMeetingKeepAudio(id: Int64, keep: Bool) -> Bool"))
        let detail = try cleanupSource("meeting-detail-view.swift")
        #expect(detail.contains("MeetingCopy.Detail.keepChoiceCouldNotBeSaved"))
        let copy = try cleanupSource("meeting-copy.swift")
        #expect(copy.contains("The keep choice could not be saved. Try again."))
    }

    @Test("An unreadable library counts as unreadable, never as nothing to delete")
    func unreadableLibraryCountsAsUnreadable() throws {
        let fixture = try Fixture(now: now)
        struct MeetingsUnreadable: Error {}
        struct ResumeUnreadable: Error {}
        #expect(throws: MeetingsUnreadable.self) {
            _ = try MeetingAudioCleanupCounting.preview(
                meetingsProvider: { throw MeetingsUnreadable() },
                resumePathsProvider: { [] },
                folderURL: fixture.recordings, now: now, retention: .days90,
                includeUnmarked: false, busyMeetingIDs: [])
        }
        #expect(throws: ResumeUnreadable.self) {
            _ = try MeetingAudioCleanupCounting.countedPaths(
                meetingsProvider: { try fixture.meetings() },
                resumePathsProvider: { throw ResumeUnreadable() },
                folderURL: fixture.recordings, now: now, retention: .days90,
                includeUnmarked: false, busyMeetingIDs: [])
        }
        let controller = try cleanupSource("controller.swift")
        #expect(controller.contains("MeetingAudioCleanupPreview(couldNotReadLibrary: true)"))
        #expect(controller.contains("guard let countedPaths else { return }"))
        let dialog = try cleanupSource("meeting-audio-cleanup-dialog.swift")
        #expect(dialog.contains("couldNotReadLibrary"))
        let copy = try cleanupSource("meeting-copy.swift")
        #expect(copy.contains("could not read the meeting library, so it counted no recordings"))
        let footer = dialog.components(separatedBy: "private var footer").last ?? ""
        #expect(footer.contains("if preview.couldNotReadLibrary"))
    }

    @Test("A longer time moves a confirmed time with it and every other change leaves it")
    func longerTimeMovesAConfirmedTimeWithIt() {
        let longer = MeetingAudioCleanupRetentionChange.apply(newValue: .days90, stored: .days30, confirmed: .days30)
        #expect(longer.stored == .days90)
        #expect(longer.confirmed == .days90)
        let shorter = MeetingAudioCleanupRetentionChange.apply(newValue: .days30, stored: .days90, confirmed: .days90)
        #expect(shorter.confirmed == .days90)
        let handEdited = MeetingAudioCleanupRetentionChange.apply(newValue: .days180, stored: .days90, confirmed: .days30)
        #expect(handEdited.confirmed == .days30)
        let unconfirmed = MeetingAudioCleanupRetentionChange.apply(newValue: .days180, stored: .days90, confirmed: nil)
        #expect(unconfirmed.confirmed == nil)
        let off = MeetingAudioCleanupRetentionChange.apply(newValue: .off, stored: .days90, confirmed: .days90)
        #expect(off.stored == .off)
        #expect(off.confirmed == nil)
        let fromOff = MeetingAudioCleanupRetentionChange.apply(newValue: .days30, stored: .off, confirmed: .off)
        #expect(fromOff.confirmed == .off)
    }

    // MARK: - Pending removals, the gap mark and deleted meetings

    @Test("A pending removal stays pending while the recordings folder cannot be read")
    func pendingStaysPendingWhileTheFolderCannotBeRead() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        let id = try fixture.addMeeting(path: path)
        let entry = MeetingAudioCleanupPendingRemoval(
            resolvedPath: fixture.resolved(path), meetingIDs: [id],
            storedPathsByMeeting: [String(id): [path]], sizeBytes: 10, removedAt: now)
        let box = PendingBox()
        let healthy = runner(fixture: fixture, box: box)
        try FileManager.default.removeItem(at: fixture.recordings)
        #expect(healthy.reconcilePending([entry]) == [entry])
        #expect(try fixture.store.meetingAudioRemovals().isEmpty)
    }

    @Test("A pending removal stays pending while the recordings folder is a link")
    func pendingStaysPendingWhileTheFolderIsALink() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        let id = try fixture.addMeeting(path: path)
        let entry = MeetingAudioCleanupPendingRemoval(
            resolvedPath: fixture.resolved(path), meetingIDs: [id],
            storedPathsByMeeting: [String(id): [path]], sizeBytes: 10, removedAt: now)
        try FileManager.default.removeItem(at: URL(fileURLWithPath: path))
        let realFolder = fixture.root.appendingPathComponent("real-recordings")
        try FileManager.default.moveItem(at: fixture.recordings, to: realFolder)
        try FileManager.default.createSymbolicLink(atPath: fixture.recordings.path, withDestinationPath: realFolder.path)
        let box = PendingBox()
        let linked = runner(fixture: fixture, box: box)
        #expect(linked.reconcilePending([entry]) == [entry])
        #expect(try fixture.store.meetingAudioRemovals().isEmpty)
    }

    @Test("A pending removal whose record fails stays pending")
    func pendingStaysPendingWhenItsRecordFails() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        let id = try fixture.addMeeting(path: path)
        let entry = MeetingAudioCleanupPendingRemoval(
            resolvedPath: fixture.resolved(path), meetingIDs: [id],
            storedPathsByMeeting: [String(id): [path]], sizeBytes: 10, removedAt: now)
        try FileManager.default.removeItem(at: URL(fileURLWithPath: path))
        struct RecordFailed: Error {}
        let box = PendingBox()
        let candidate = runner(fixture: fixture, box: box, recordRemoval: { _, _, _, _ in throw RecordFailed() })
        #expect(candidate.reconcilePending([entry]) == [entry])
    }

    @Test("A run whose journal cannot be written removes nothing")
    func unwritableJournalRemovesNothing() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        try fixture.addMeeting(path: path)
        struct JournalFailed: Error {}
        let box = PendingBox()
        let candidate = runner(fixture: fixture, box: box, persistPending: { _ in throw JournalFailed() })
        #expect(throws: JournalFailed.self) {
            _ = try candidate.run()
        }
        #expect(FileManager.default.fileExists(atPath: path))
        #expect(try fixture.store.meetingAudioRemovals().isEmpty)
    }

    @Test("A refused gap write clears the mark instead of leaving a stale clear")
    func refusedGapWriteEndsUnchecked() {
        struct WriteRefused: Error {}
        final class States { var written: [MeetingAudioGapState?] = [] }
        let states = States()
        let cleared = MeetingAudioCleanupGapMarker.markGap(id: 7) { _, state in
            states.written.append(state)
            if state == .gap { throw WriteRefused() }
        }
        #expect(cleared)
        #expect(states.written.count == 2)
        #expect(states.written[0] == .gap)
        #expect(states.written[1] == nil)
        let bothRefused = MeetingAudioCleanupGapMarker.markGap(id: 7) { _, _ in throw WriteRefused() }
        #expect(!bothRefused)
        let marked = MeetingAudioCleanupGapMarker.markGap(id: 7) { _, _ in }
        #expect(marked)
    }

    @Test("A deleted meeting names no file and its guards do not count")
    func deletedMeetingNamesNoFile() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("shared.wav", modifiedDaysAgo: 200)
        let liveID = try fixture.addMeeting(path: path)
        let deletedID = try fixture.addMeeting(path: path)
        try fixture.store.deleteMeeting(id: deletedID)
        let sources = try fixture.meetings()
        #expect(sources.map(\.id) == [liveID])
        let box = PendingBox()
        let result = try runner(fixture: fixture, box: box).run()
        #expect(result.removedFileCount == 1)
        #expect(try fixture.store.meetingAudioRemovals().map(\.meetingID) == [liveID])
    }

    // MARK: - The live choice during a run

    @Test("A choice widens a run only when it would remove more than the run began with")
    func choiceWidensOnlyWhenItRemovesMore() {
        let initial = MeetingAudioCleanupChoice(
            stored: .days90, confirmed: .days90, allowUnmarked: false, countedResolvedPaths: ["a.wav"])
        func choice(_ stored: MeetingAudioCleanupRetention, _ allowUnmarked: Bool = false,
                    _ counted: Set<String>? = ["a.wav"]) -> MeetingAudioCleanupChoice {
            MeetingAudioCleanupChoice(stored: stored, confirmed: stored,
                                      allowUnmarked: allowUnmarked, countedResolvedPaths: counted)
        }
        #expect(!choice(.days90).removesMoreThan(initial))
        #expect(!choice(.year).removesMoreThan(initial))
        #expect(!choice(.days90, true).removesMoreThan(MeetingAudioCleanupChoice(
            stored: .days90, confirmed: .days90, allowUnmarked: true, countedResolvedPaths: ["a.wav"])))
        #expect(!choice(.days90, false, []).removesMoreThan(initial))
        #expect(!choice(.days90, false, nil).removesMoreThan(MeetingAudioCleanupChoice(
            stored: .days90, confirmed: .days90, allowUnmarked: false, countedResolvedPaths: nil)))
        #expect(!MeetingAudioCleanupChoice(
            stored: .off, confirmed: nil, allowUnmarked: false, countedResolvedPaths: nil).removesMoreThan(initial))
        #expect(choice(.days30).removesMoreThan(initial))
        #expect(choice(.days90, true).removesMoreThan(initial))
        #expect(choice(.days90, false, ["a.wav", "b.wav"]).removesMoreThan(initial))
        #expect(choice(.days90, false, nil).removesMoreThan(initial))
    }

    @Test("Turning the clean up off during a run stops it before the next removal")
    func offDuringRunStopsBeforeTheNextRemoval() throws {
        let fixture = try Fixture(now: now)
        let firstPath = try fixture.makeFile("a.wav", modifiedDaysAgo: 200)
        let secondPath = try fixture.makeFile("b.wav", modifiedDaysAgo: 200)
        let firstID = try fixture.addMeeting(path: firstPath)
        try fixture.addMeeting(path: secondPath)
        let initial = MeetingAudioCleanupChoice(
            stored: .days90, confirmed: .days90, allowUnmarked: false, countedResolvedPaths: nil)
        let live = MeetingAudioCleanupChoiceStore(initial)
        let box = PendingBox()
        let candidate = runner(
            fixture: fixture, box: box,
            removeFile: { url in
                try FileManager.default.removeItem(at: url)
                live.write(MeetingAudioCleanupChoice(
                    stored: .off, confirmed: nil, allowUnmarked: false, countedResolvedPaths: nil))
            },
            initialChoice: initial, choiceProvider: { live.read() })
        let result = try candidate.run()
        #expect(result.removedFileCount == 1)
        #expect(!FileManager.default.fileExists(atPath: firstPath))
        #expect(FileManager.default.fileExists(atPath: secondPath))
        #expect(try fixture.store.meetingAudioRemovals().map(\.meetingID) == [firstID])
    }

    @Test("A longer time during a run counts from the next file on")
    func longerTimeCountsFromTheNextFileOn() throws {
        let fixture = try Fixture(now: now)
        let firstPath = try fixture.makeFile("a.wav", modifiedDaysAgo: 200)
        let secondPath = try fixture.makeFile("b.wav", modifiedDaysAgo: 50)
        try fixture.addMeeting(path: firstPath)
        try fixture.addMeeting(endedDaysAgo: 50, path: secondPath)
        let initial = MeetingAudioCleanupChoice(
            stored: .days30, confirmed: .days30, allowUnmarked: false, countedResolvedPaths: nil)
        let live = MeetingAudioCleanupChoiceStore(initial)
        let box = PendingBox()
        let candidate = runner(
            fixture: fixture, box: box,
            removeFile: { url in
                try FileManager.default.removeItem(at: url)
                live.write(MeetingAudioCleanupChoice(
                    stored: .year, confirmed: .year, allowUnmarked: false, countedResolvedPaths: nil))
            },
            initialChoice: initial, choiceProvider: { live.read() })
        let result = try candidate.run()
        #expect(result.removedFileCount == 1)
        #expect(!FileManager.default.fileExists(atPath: firstPath))
        #expect(FileManager.default.fileExists(atPath: secondPath))
        #expect(try fixture.store.meetingAudioRemovals().count == 1)
    }

    @Test("An unticked box during a run counts from the next file on")
    func untickedBoxCountsFromTheNextFileOn() throws {
        let fixture = try Fixture(now: now)
        let firstPath = try fixture.makeFile("a.wav", modifiedDaysAgo: 200)
        let secondPath = try fixture.makeFile("b.wav", modifiedDaysAgo: 200)
        try fixture.addMeeting(path: firstPath)
        try fixture.addMeeting(path: secondPath, gap: nil)
        let initial = MeetingAudioCleanupChoice(
            stored: .days90, confirmed: .days90, allowUnmarked: true, countedResolvedPaths: nil)
        let live = MeetingAudioCleanupChoiceStore(initial)
        let box = PendingBox()
        let candidate = runner(
            fixture: fixture, box: box,
            removeFile: { url in
                try FileManager.default.removeItem(at: url)
                live.write(MeetingAudioCleanupChoice(
                    stored: .days90, confirmed: .days90, allowUnmarked: false, countedResolvedPaths: nil))
            },
            initialChoice: initial, choiceProvider: { live.read() })
        let result = try candidate.run()
        #expect(result.removedFileCount == 1)
        #expect(!FileManager.default.fileExists(atPath: firstPath))
        #expect(FileManager.default.fileExists(atPath: secondPath))
    }

    @Test("A wider choice ends the run and the next run follows it")
    func widerChoiceEndsTheRunAndTheNextRunFollows() throws {
        let fixture = try Fixture(now: now)
        let firstPath = try fixture.makeFile("a.wav", modifiedDaysAgo: 200)
        let secondPath = try fixture.makeFile("b.wav", modifiedDaysAgo: 200)
        let firstID = try fixture.addMeeting(path: firstPath)
        let secondID = try fixture.addMeeting(path: secondPath)
        let initial = MeetingAudioCleanupChoice(
            stored: .days90, confirmed: .days90, allowUnmarked: false, countedResolvedPaths: nil)
        let wider = MeetingAudioCleanupChoice(
            stored: .days30, confirmed: .days30, allowUnmarked: false, countedResolvedPaths: nil)
        let live = MeetingAudioCleanupChoiceStore(initial)
        let box = PendingBox()
        let first = runner(
            fixture: fixture, box: box,
            removeFile: { url in
                try FileManager.default.removeItem(at: url)
                live.write(wider)
            },
            initialChoice: initial, choiceProvider: { live.read() })
        let firstResult = try first.run()
        #expect(firstResult.removedFileCount == 1)
        #expect(FileManager.default.fileExists(atPath: secondPath))
        let second = runner(
            fixture: fixture, box: box, initialChoice: wider, choiceProvider: { live.read() })
        let secondResult = try second.run()
        #expect(secondResult.removedFileCount == 1)
        #expect(!FileManager.default.fileExists(atPath: secondPath))
        #expect(try fixture.store.meetingAudioRemovals().map(\.meetingID) == [firstID, secondID])
    }

    // MARK: - One run at a time and the counted bound

    @Test("Only one clean up run goes at a time and a waiting run follows it")
    func onlyOneRunGoesAtATime() throws {
        let fixture = try Fixture(now: now)
        let firstPath = try fixture.makeFile("first.wav", modifiedDaysAgo: 200)
        let secondPath = try fixture.makeFile("second.wav", modifiedDaysAgo: 200)
        let firstID = try fixture.addMeeting(path: firstPath)
        let secondID = try fixture.addMeeting(path: secondPath)
        let coordinator = MeetingAudioCleanupRunCoordinator()
        let events = EventBox()
        let enteredFirst = DispatchSemaphore(value: 0)
        let releaseFirst = DispatchSemaphore(value: 0)
        let secondAcquired = DispatchSemaphore(value: 0)
        let firstDone = DispatchSemaphore(value: 0)
        let secondDone = DispatchSemaphore(value: 0)
        let firstOutcome = RunOutcomeBox()
        let secondOutcome = RunOutcomeBox()
        let box = PendingBox()
        let firstRunner = runner(
            fixture: fixture, box: box,
            meetingsProvider: { try fixture.meetings().filter { $0.id == firstID } },
            removeFile: { url in
                events.append("first-entered")
                enteredFirst.signal()
                releaseFirst.wait()
                try FileManager.default.removeItem(at: url)
                events.append("first-removed")
            })
        let secondRunner = runner(
            fixture: fixture, box: box,
            meetingsProvider: { try fixture.meetings().filter { $0.id == secondID } },
            removeFile: { url in
                events.append("second-entered")
                try FileManager.default.removeItem(at: url)
            })
        Task.detached {
            await coordinator.acquire()
            firstOutcome.result = try? firstRunner.run()
            await coordinator.release()
            firstDone.signal()
        }
        enteredFirst.wait()
        Task.detached {
            await coordinator.acquire()
            events.append("second-acquired")
            secondAcquired.signal()
            secondOutcome.result = try? secondRunner.run()
            await coordinator.release()
            secondDone.signal()
        }
        // The second run stands in the queue while the first run stands in its removal.
        // The bounded wait only proves the negative: no second acquisition happened.
        #expect(secondAcquired.wait(timeout: .now() + 0.3) == .timedOut)
        #expect(!events.snapshot().contains("second-acquired"))
        #expect(FileManager.default.fileExists(atPath: secondPath))
        releaseFirst.signal()
        firstDone.wait()
        secondDone.wait()
        #expect(firstOutcome.result?.removedFileCount == 1)
        #expect(secondOutcome.result?.removedFileCount == 1)
        #expect(!FileManager.default.fileExists(atPath: firstPath))
        #expect(!FileManager.default.fileExists(atPath: secondPath))
        #expect(events.snapshot() == ["first-entered", "first-removed", "second-acquired", "second-entered"])
        #expect(try fixture.store.meetingAudioRemovals().map(\.meetingID) == [firstID, secondID])
    }

    @Test("A run clears only the counted bound it began with")
    func countedBoundClearsOnlyWhenItIsStillTheRunsBound() throws {
        #expect(MeetingAudioCleanupCountedBound.shouldClear(current: ["a.wav"], runBeganWith: ["a.wav"]))
        #expect(!MeetingAudioCleanupCountedBound.shouldClear(current: ["b.wav"], runBeganWith: ["a.wav"]))
        #expect(!MeetingAudioCleanupCountedBound.shouldClear(current: nil, runBeganWith: ["a.wav"]))
        #expect(!MeetingAudioCleanupCountedBound.shouldClear(current: ["a.wav"], runBeganWith: nil))
        let controller = try cleanupSource("controller.swift")
        #expect(controller.contains("MeetingAudioCleanupCountedBound.shouldClear"))
        #expect(controller.contains("await meetingAudioCleanupRunCoordinator.acquire()"))
        #expect(controller.contains("await performMeetingAudioCleanupRun()"))
    }

    // MARK: - The keep choice during a claimed removal

    @Test("A keep choice during a claimed removal comes too late and saves nothing")
    func keepWriteDuringClaimedRemovalComesTooLate() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        let id = try fixture.addMeeting(path: path)
        let registry = MeetingAudioCleanupBusyRegistry()
        let entered = DispatchSemaphore(value: 0)
        let releaseRemoval = DispatchSemaphore(value: 0)
        let done = DispatchSemaphore(value: 0)
        let outcome = RunOutcomeBox()
        let box = PendingBox()
        let candidate = runner(
            fixture: fixture, box: box,
            busy: { registry.readerBusyMeetingIDs() },
            removeFile: { url in
                entered.signal()
                releaseRemoval.wait()
                try FileManager.default.removeItem(at: url)
            },
            busyRegistry: registry)
        Task.detached {
            outcome.result = try? candidate.run()
            done.signal()
        }
        entered.wait()
        let refused = MeetingAudioCleanupKeepChoice.apply(
            id: id, keep: true, current: [], busyRegistry: registry) { meetingID, keep in
            try fixture.store.setMeetingKeepAudio(id: meetingID, keep: keep)
        }
        #expect(!refused.saved)
        #expect(refused.ids.isEmpty)
        #expect(try fixture.store.meetingKeepAudioIDs().isEmpty)
        releaseRemoval.signal()
        done.wait()
        #expect(outcome.result?.removedFileCount == 1)
        #expect(!FileManager.default.fileExists(atPath: path))
        #expect(try fixture.store.meetingAudioRemovals().count == 1)
    }

    @Test("A keep write under way blocks the claim until it lands")
    func keepWriteInProgressBlocksTheClaim() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        let id = try fixture.addMeeting(path: path)
        let registry = MeetingAudioCleanupBusyRegistry()
        let box = PendingBox()
        #expect(registry.beginKeepWrite(id))
        let blocked = runner(
            fixture: fixture, box: box,
            busy: { registry.readerBusyMeetingIDs() }, busyRegistry: registry)
        let blockedResult = try blocked.run()
        #expect(blockedResult.removedFileCount == 0)
        #expect(blockedResult.keptBackCount == 1)
        #expect(FileManager.default.fileExists(atPath: path))
        registry.endKeepWrite(id)
        // The gate stands while the write runs, so a claim attempted during the write
        // itself fails. It ends with the write, and the claim stands after it.
        final class ClaimBox { var duringWrite: Bool? }
        let claimBox = ClaimBox()
        let applied = MeetingAudioCleanupKeepChoice.apply(
            id: id, keep: true, current: [], busyRegistry: registry) { _, _ in
            claimBox.duringWrite = registry.claimRemoval(meetingIDs: [id])
            if claimBox.duringWrite == true { registry.releaseRemovalClaim(meetingIDs: [id]) }
        }
        #expect(applied.saved)
        #expect(claimBox.duringWrite == false)
        #expect(registry.claimRemoval(meetingIDs: [id]))
        registry.releaseRemovalClaim(meetingIDs: [id])
        let freed = runner(
            fixture: fixture, box: box,
            busy: { registry.readerBusyMeetingIDs() }, busyRegistry: registry)
        let freedResult = try freed.run()
        #expect(freedResult.removedFileCount == 1)
        #expect(!FileManager.default.fileExists(atPath: path))
    }

    // MARK: - Two stored paths for one file and the recovery file

    @Test("One meeting naming a file by two stored paths records each path")
    func meetingNamingOneFileByTwoPathsRecordsEachPath() throws {
        let fixture = try Fixture(now: now)
        let path = try fixture.makeFile("meeting.wav", modifiedDaysAgo: 200)
        let id = try fixture.addMeeting(path: path)
        let variant = fixture.recordings.path + "/./meeting.wav"
        let source = DictationStore.MeetingAudioCleanupMeetingSource(
            id: id, status: .completed, hasTranscriptText: true,
            endedAt: now.addingTimeInterval(-200 * 86_400), keepAudio: false,
            gapState: .clear, recordingPaths: [path, variant])
        let plan = MeetingAudioCleanupPlanner.makePlan(
            meetings: [source], folderURL: fixture.recordings, now: now, lastRunAt: nil,
            stored: .days90, confirmed: .days90, allowUnmarked: false,
            busyMeetingIDs: [], resumeSnapshotPaths: [], countedResolvedPaths: nil,
            facts: MeetingAudioCleanupFileFacts.live)
        #expect(plan.removals.count == 1)
        #expect(Set(plan.removals.first?.naming.map(\.storedPath) ?? []) == [path, variant])

        struct RecordFailed: Error {}
        let box = PendingBox()
        let crashed = runner(
            fixture: fixture, box: box, meetingsProvider: { [source] },
            recordRemoval: { _, _, _, _ in throw RecordFailed() })
        _ = try crashed.run()
        #expect(!FileManager.default.fileExists(atPath: path))
        #expect(box.pending.count == 1)
        #expect(Set(box.pending.first?.storedPathsByMeeting[String(id)] ?? []) == [path, variant])

        let healthy = runner(fixture: fixture, box: box, meetingsProvider: { [source] })
        #expect(healthy.reconcilePending(box.pending).isEmpty)
        let records = try fixture.store.meetingAudioRemovals()
        #expect(Set(records.map(\.path)) == [path, variant])
        #expect(records.allSatisfy { $0.meetingID == id })
    }

    @Test("A pending journal with one path per meeting still reads")
    func pendingJournalWithSinglePathsStillReads() throws {
        let json = "[{\"resolvedPath\":\"/synthetic/meeting.wav\",\"meetingIDs\":[7],"
            + "\"storedPathsByMeeting\":{\"7\":\"/synthetic/meeting.wav\"},\"sizeBytes\":10,\"removedAt\":0}]"
        let decoded = try JSONDecoder().decode(
            [MeetingAudioCleanupPendingRemoval].self, from: Data(json.utf8))
        #expect(decoded.first?.storedPathsByMeeting == ["7": ["/synthetic/meeting.wav"]])
        #expect(decoded.first?.records.count == 1)
        #expect(decoded.first?.records.first?.meetingID == 7)
        #expect(decoded.first?.records.first?.storedPath == "/synthetic/meeting.wav")
    }

    @Test("A recovery file beside the resolved path or any stored path keeps the file")
    func recoveryBesideResolvedOrStoredPathKeepsTheFile() throws {
        // The recovery file stands beside the real file. The stored path reaches it
        // through a link and misses that recovery file when read beside the link alone.
        let fixture = try Fixture(now: now)
        let realPath = try fixture.makeFile("real.wav", modifiedDaysAgo: 200)
        let link = fixture.recordings.appendingPathComponent("linked.wav")
        try FileManager.default.createSymbolicLink(atPath: link.path, withDestinationPath: realPath)
        try Data("{}".utf8).write(to: URL(fileURLWithPath: realPath + ".recovery.json"))
        try fixture.addMeeting(path: link.path)
        let plan = try fixture.plan()
        #expect(plan.removals.isEmpty)
        #expect(fixture.keptGuard(plan, path: link.path) == .recoveryBeside)

        // The recovery file stands beside the stored link path only.
        let other = try Fixture(now: now)
        let otherReal = try other.makeFile("real.wav", modifiedDaysAgo: 200)
        let otherLink = other.recordings.appendingPathComponent("linked.wav")
        try FileManager.default.createSymbolicLink(atPath: otherLink.path, withDestinationPath: otherReal)
        try Data("{}".utf8).write(to: URL(fileURLWithPath: otherLink.path + ".recovery.json"))
        try other.addMeeting(path: otherLink.path)
        let otherPlan = try other.plan()
        #expect(otherPlan.removals.isEmpty)
        #expect(other.keptGuard(otherPlan, path: otherLink.path) == .recoveryBeside)
    }
}
