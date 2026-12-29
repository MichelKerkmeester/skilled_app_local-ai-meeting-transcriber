// ───────────────────────────────────────────────────────────────
// MODULE: Voice Test Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberApp

@Suite("VoiceTest")
@MainActor
struct VoiceTestTests {
    private static let sampleRate = 16_000
    private static let sentence = "Avery sends the notes to Jordan on Friday."

    private final class ManualClock: VoiceTestClock {
        var now: Double = 0
    }

    private final class FakeCapture: VoiceTestCapturing {
        // The handlers are main actor closures, so only the delivery calls hop there.
        let folder: URL
        private(set) var started = false
        private(set) var discarded = false
        private(set) var finished = false
        private(set) var attemptFolders: [URL] = []
        private var handlerSets: [(@MainActor @Sendable ([Float]) -> Void,
                                   @MainActor @Sendable (Error) -> Void)] = []
        var startError: Error?

        init(folder: URL) {
            self.folder = folder
        }

        var currentFolder: URL { attemptFolders.last ?? folder }

        var fileURL: URL { currentFolder.appendingPathComponent("voice-test.wav") }

        func start(attemptFolder: URL,
                   onSamples: @escaping @MainActor @Sendable ([Float]) -> Void,
                   onFailure: @escaping @MainActor @Sendable (Error) -> Void) throws {
            if let startError { throw startError }
            started = true
            discarded = false
            finished = false
            attemptFolders.append(attemptFolder)
            handlerSets.append((onSamples, onFailure))
            try FileManager.default.createDirectory(at: attemptFolder, withIntermediateDirectories: true)
            FileManager.default.createFile(atPath: fileURL.path, contents: Data("fake".utf8))
        }

        func finish() -> URL? {
            finished = true
            started = false
            return fileURL
        }

        func discard() {
            discarded = true
            started = false
            try? FileManager.default.removeItem(at: fileURL)
        }

        @MainActor
        func deliver(_ samples: [Float]) {
            handlerSets.last?.0(samples)
        }

        @MainActor
        func deliverStale(_ samples: [Float]) {
            handlerSets.first?.0(samples)
        }

        @MainActor
        func fail(_ error: Error) {
            handlerSets.last?.1(error)
        }

        @MainActor
        func failStale(_ error: Error) {
            handlerSets.first?.1(error)
        }
    }

    private final class FakeLiveSession: VoiceTestModelSession {
        private(set) var enqueuedSamples = 0
        private(set) var cancelled = false
        // Failure handlers stay indexed by attempt, so a cancelled session can still report late.
        var failureHandlers: [@Sendable (Error) -> Void] = []

        func enqueue(_ samples: [Float]) {
            enqueuedSamples += samples.count
        }

        func cancel() {
            cancelled = true
        }

        func reportFailure(fromAttempt attempt: Int) {
            guard failureHandlers.indices.contains(attempt) else { return }
            failureHandlers[attempt](TestError.boom)
        }
    }

    // A gate the file transcriber waits on, so a test can start the next attempt while the old one still runs.
    private final class TranscriptionGate: @unchecked Sendable {
        private let lock = NSLock()
        private var continuation: CheckedContinuation<String, Error>?

        func wait() async throws -> String {
            try await withCheckedThrowingContinuation { continuation in
                lock.lock()
                self.continuation = continuation
                lock.unlock()
            }
        }

        func open(_ text: String) {
            lock.lock()
            let pending = continuation
            continuation = nil
            lock.unlock()
            pending?.resume(returning: text)
        }

        var isWaiting: Bool {
            lock.lock()
            defer { lock.unlock() }
            return continuation != nil
        }
    }

    private enum TestError: Error {
        case boom
    }

    private struct Rig {
        let session: VoiceTestSession
        let capture: FakeCapture
        let clock: ManualClock
        let live: FakeLiveSession
        let folder: URL
    }

    private func makeRig(isLive: Bool = true,
                         fileText: String = "Avery sends the notes to Jordan on Friday.",
                         liveFactoryThrows: Bool = false,
                         gate: TranscriptionGate? = nil,
                         modelIdentity: String = "parakeet-unified|test-model") throws -> Rig {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("voice-test-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let capture = FakeCapture(folder: folder)
        let clock = ManualClock()
        let live = FakeLiveSession()
        let session = VoiceTestSession()
        session.configure(
            sentence: Self.sentence,
            isLiveModel: isLive,
            temporaryFolder: folder,
            clock: clock,
            capture: capture,
            makeLiveSession: isLive ? { _, onFailure in
                if liveFactoryThrows { throw TestError.boom }
                live.failureHandlers.append(onFailure)
                return live
            } : nil,
            transcribeFile: isLive ? nil : { _ in
                if let gate { return try await gate.wait() }
                return fileText
            },
            deviceName: "MacBook microphone",
            modelIdentity: modelIdentity)
        return Rig(session: session, capture: capture, clock: clock, live: live, folder: folder)
    }

    private func feed(_ rig: Rig, at time: Double, amplitude: Float, seconds: Double) {
        rig.clock.now = time
        rig.session.feed(samples: Array(repeating: amplitude, count: Int(seconds * Double(Self.sampleRate))))
    }

    private func folderIsEmpty(_ folder: URL) -> Bool {
        ((try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []).isEmpty
    }

    private func speakLoudly(rig: Rig) {
        feed(rig, at: 1, amplitude: 0.5, seconds: 1)
        feed(rig, at: 2, amplitude: 0.5, seconds: 1)
    }

    private func matchLoudly(rig: Rig) {
        speakLoudly(rig: rig)
        rig.session.receiveTranscript(committed: Self.sentence, tail: "")
        rig.clock.now = 3
        rig.session.tick()
    }

    // MARK: Judge

    @Test("the match rule counts six of eight words in order and ignores case and punctuation")
    func matchRule() {
        #expect(VoiceTestJudge.matches(sentence: Self.sentence, transcript: Self.sentence))
        #expect(VoiceTestJudge.matches(sentence: Self.sentence,
                                       transcript: "avery sends the notes, to Jordan on Friday!"))
        #expect(VoiceTestJudge.matches(sentence: Self.sentence,
                                       transcript: "Avery sends notes to Jordan on Friday"))
        // Six of the eight words in order is the match line; five is not.
        #expect(VoiceTestJudge.matches(sentence: Self.sentence,
                                        transcript: "Avery sends notes to Jordan on"))
        #expect(!VoiceTestJudge.matches(sentence: Self.sentence,
                                         transcript: "Avery sends notes to Jordan"))
        #expect(!VoiceTestJudge.matches(sentence: Self.sentence,
                                        transcript: "Friday Jordan on to notes the sends Avery"))
        // Seven of the eight in order still matches, with the wrong word beside them.
        #expect(VoiceTestJudge.matches(sentence: Self.sentence,
                                        transcript: "Avery sends the mail to Jordan on Friday"))
        #expect(!VoiceTestJudge.matches(sentence: Self.sentence,
                                         transcript: "Avery sends the parcel to Robin on Monday"))
        #expect(VoiceTestJudge.matches(sentence: "One two three four",
                                       transcript: "one two three extra"))
        #expect(!VoiceTestJudge.matches(sentence: "One two three four",
                                        transcript: "one two extra"))
    }

    @Test("the level rule reads silence, quiet and loud buffers on the present scale")
    func levelRule() {
        #expect(VoiceTestJudge.level(of: []) == 0)
        #expect(VoiceTestJudge.level(of: Array(repeating: Float(0), count: 1600)) == 0)
        let quiet = VoiceTestJudge.level(of: Array(repeating: Float(0.01), count: 1600))
        let loud = VoiceTestJudge.level(of: Array(repeating: Float(0.5), count: 1600))
        #expect(quiet < VoiceTestThresholds.loudLevel)
        #expect(loud >= VoiceTestThresholds.loudLevel)
    }

    // MARK: Live words and verdicts

    @Test("words show while speaking with the tail apart and loud enough needs one loud second")
    func liveWordsWhileSpeaking() throws {
        let rig = try makeRig()
        rig.session.start()
        #expect(rig.capture.started)
        #expect(FileManager.default.fileExists(atPath: rig.capture.fileURL.path))
        feed(rig, at: 1, amplitude: 0.5, seconds: 0.5)
        #expect(!rig.session.presentation.loudEnough)
        rig.session.receiveTranscript(committed: "Avery sends the notes to Jordan on ", tail: "Fri")
        #expect(rig.session.presentation.committedText == "Avery sends the notes to Jordan on ")
        #expect(rig.session.presentation.tailText == "Fri")
        #expect(rig.session.presentation.phase == .listening)
        #expect(rig.live.enqueuedSamples > 0)
        feed(rig, at: 2, amplitude: 0.5, seconds: 0.5)
        #expect(rig.session.presentation.loudEnough)
        #expect(rig.session.presentation.hintText == "Pause after speaking. Wait for a match to continue.")
    }

    @Test("a loud match enables That works and a quiet match does not")
    func verdictRequiresLoudAndMatch() throws {
        let loudRig = try makeRig()
        loudRig.session.start()
        matchLoudly(rig: loudRig)
        #expect(loudRig.session.presentation.phase == .matched)
        #expect(loudRig.session.presentation.canAccept)
        #expect(loudRig.session.presentation.matchLineText == "That matches")
        #expect(loudRig.session.presentation.loudLineText == "Loud enough")

        let quietRig = try makeRig()
        quietRig.session.start()
        feed(quietRig, at: 1, amplitude: 0.01, seconds: 1)
        feed(quietRig, at: 2, amplitude: 0.01, seconds: 1)
        quietRig.session.receiveTranscript(committed: Self.sentence, tail: "")
        quietRig.clock.now = 3
        quietRig.session.tick()
        #expect(quietRig.session.presentation.phase == .checking)
        quietRig.clock.now = 3 + VoiceTestThresholds.finishSeconds
        quietRig.session.tick()
        #expect(!quietRig.session.presentation.loudEnough)
        #expect(quietRig.session.presentation.phase == .tooQuiet)
        #expect(!quietRig.session.presentation.canAccept)
        #expect(quietRig.session.presentation.loudLineText == "Speak a bit louder or move closer")
    }

    @Test("wrong words after a pause say they did not match once the model had its finish time")
    func noMatchAfterPause() throws {
        let rig = try makeRig()
        rig.session.start()
        speakLoudly(rig: rig)
        rig.session.receiveTranscript(committed: "Avery sends the parcel to Robin on Monday", tail: "")
        rig.clock.now = 3
        rig.session.tick()
        #expect(rig.session.presentation.phase == .checking)
        #expect(rig.session.presentation.matchLineText == "Checking for a match…")
        rig.clock.now = 3 + VoiceTestThresholds.finishSeconds
        rig.session.tick()
        #expect(rig.session.presentation.phase == .notMatched)
        #expect(!rig.session.presentation.canAccept)
        #expect(rig.session.presentation.matchLineText == "That did not match. Try again.")
    }

    @Test("words that arrive after the pause are judged again before the finish time")
    func lateWordsAfterPauseAreJudgedAgain() throws {
        let rig = try makeRig()
        rig.session.start()
        speakLoudly(rig: rig)
        rig.session.receiveTranscript(committed: "Avery sends the mail", tail: "")
        rig.clock.now = 3
        rig.session.tick()
        #expect(rig.session.presentation.phase == .checking)
        #expect(rig.session.presentation.matchLineText == "Checking for a match…")
        rig.clock.now = 3.5
        rig.session.receiveTranscript(committed: Self.sentence, tail: "")
        #expect(rig.session.presentation.phase == .matched)
        #expect(rig.session.presentation.canAccept)
        #expect(rig.session.presentation.matchLineText == "That matches")
        #expect(rig.session.presentation.heardText == Self.sentence)
    }

    @Test("a match stops the capture at once and keeps the words and the checks")
    func matchStopsTheCaptureAtOnce() throws {
        let rig = try makeRig()
        rig.session.start()
        matchLoudly(rig: rig)
        #expect(rig.session.presentation.phase == .matched)
        #expect(!rig.session.presentation.isRecording)
        #expect(rig.capture.discarded)
        #expect(!rig.capture.started)
        #expect(rig.session.presentation.heardText == Self.sentence)
        #expect(rig.session.presentation.loudEnough)
        #expect(folderIsEmpty(rig.folder))
        rig.clock.now = 30
        rig.session.tick()
        #expect(rig.session.presentation.phase == .matched)
        #expect(rig.session.presentation.elapsedSeconds == 3)
    }

    @Test("ten seconds of silence say nothing was heard")
    func silenceState() throws {
        let rig = try makeRig()
        rig.session.start()
        rig.clock.now = 10
        rig.session.tick()
        #expect(rig.session.presentation.phase == .nothingHeard)
        #expect(rig.session.presentation.hintText == "We hear nothing. Check the microphone.")
        #expect(rig.capture.started)
    }

    @Test("words with a non-live model appear after the pause and the file is removed")
    func afterPauseWords() async throws {
        let rig = try makeRig(isLive: false)
        rig.session.start()
        speakLoudly(rig: rig)
        #expect(rig.session.presentation.heardText.isEmpty)
        rig.clock.now = 3
        rig.session.tick()
        await rig.session.pendingJudgement?.value
        #expect(rig.session.presentation.phase == .matched)
        #expect(rig.session.presentation.heardText == Self.sentence)
        #expect(rig.session.presentation.canAccept)
        #expect(folderIsEmpty(rig.folder))
    }

    @Test("Again starts over with cleared words and a fresh clock")
    func againRestarts() throws {
        let rig = try makeRig()
        rig.session.start()
        speakLoudly(rig: rig)
        rig.session.receiveTranscript(committed: "Avery sends the mail", tail: "")
        rig.clock.now = 3
        rig.session.tick()
        rig.clock.now = 3 + VoiceTestThresholds.finishSeconds
        rig.session.tick()
        #expect(rig.session.presentation.phase == .notMatched)
        rig.session.again()
        #expect(rig.session.presentation.phase == .listening)
        #expect(rig.session.presentation.heardText.isEmpty)
        #expect(!rig.session.presentation.loudEnough)
        #expect(rig.session.presentation.elapsedSeconds == 0)
        #expect(rig.capture.started)
    }

    // MARK: Ways out

    @Test("closing the card stops the capture and removes the file")
    func stopsOnCardClose() throws {
        let rig = try makeRig()
        rig.session.start()
        rig.session.receiveTranscript(committed: Self.sentence, tail: "")
        rig.session.stop(reason: .cardClosed)
        #expect(rig.capture.discarded)
        #expect(!rig.capture.started)
        #expect(rig.live.cancelled)
        #expect(folderIsEmpty(rig.folder))
        #expect(rig.session.presentation.heardText.isEmpty)
        #expect(!rig.session.presentation.isRecording)
    }

    @Test("closing the window stops the capture and removes the file")
    func stopsOnWindowClose() throws {
        let rig = try makeRig()
        rig.session.start()
        rig.session.stop(reason: .windowClosed)
        #expect(rig.capture.discarded)
        #expect(rig.live.cancelled)
        #expect(folderIsEmpty(rig.folder))
    }

    @Test("a skipped step stops the capture and removes the file")
    func stopsOnSkip() throws {
        let rig = try makeRig()
        rig.session.start()
        rig.session.stop(reason: .stepSkipped)
        #expect(rig.capture.discarded)
        #expect(rig.live.cancelled)
        #expect(folderIsEmpty(rig.folder))
    }

    @Test("a starting meeting stops the capture and removes the file")
    func stopsOnMeetingStart() throws {
        let rig = try makeRig()
        rig.session.start()
        rig.session.stop(reason: .meetingStarted)
        #expect(rig.capture.discarded)
        #expect(rig.live.cancelled)
        #expect(folderIsEmpty(rig.folder))
    }

    @Test("twenty seconds stops the capture and the last result stands")
    func stopsAtTwentySeconds() throws {
        let rig = try makeRig()
        rig.session.start()
        speakLoudly(rig: rig)
        rig.session.receiveTranscript(committed: "Avery sends the parcel to Robin on Monday", tail: "")
        rig.clock.now = 3
        rig.session.tick()
        rig.clock.now = 3 + VoiceTestThresholds.finishSeconds
        rig.session.tick()
        #expect(rig.session.presentation.phase == .notMatched)
        rig.clock.now = 20
        rig.session.tick()
        #expect(!rig.session.presentation.isRecording)
        #expect(rig.capture.discarded)
        #expect(folderIsEmpty(rig.folder))
        #expect(rig.session.presentation.phase == .notMatched)
        #expect(rig.session.presentation.elapsedSeconds == 20)
    }

    @Test("the elapsed time stands still after the capture stops")
    func elapsedTimeStandsStillAfterStop() throws {
        let rig = try makeRig()
        rig.session.start()
        feed(rig, at: 1, amplitude: 0.5, seconds: 0.5)
        rig.clock.now = 4
        rig.session.stop(reason: .cardClosed)
        #expect(rig.session.presentation.elapsedSeconds == 4)
        let stopped = rig.session.presentation
        rig.clock.now = 30
        rig.session.tick()
        #expect(rig.session.presentation == stopped)
    }

    @Test("a failed device stops the capture and offers Again")
    func failedDeviceOffersAgain() throws {
        let rig = try makeRig()
        rig.session.start()
        rig.capture.fail(TestError.boom)
        #expect(rig.session.presentation.phase == .failed)
        #expect(rig.session.presentation.failureMessage?.contains("microphone stopped") == true)
        #expect(!rig.session.presentation.isRecording)
        #expect(folderIsEmpty(rig.folder))
        rig.session.again()
        #expect(rig.session.presentation.phase == .listening)
        #expect(rig.capture.started)
    }

    @Test("quitting stops the capture and removes the file")
    func stopsOnQuit() throws {
        let rig = try makeRig()
        rig.session.start()
        rig.session.stop(reason: .quit)
        #expect(rig.capture.discarded)
        #expect(rig.live.cancelled)
        #expect(folderIsEmpty(rig.folder))
    }

    @Test("a model that cannot start fails before the capture opens")
    func modelStartFailure() throws {
        let rig = try makeRig(liveFactoryThrows: true)
        rig.session.start()
        #expect(rig.session.presentation.phase == .failed)
        #expect(!rig.capture.started)
        #expect(folderIsEmpty(rig.folder))
    }

    @Test("the controller runs the meeting stop handler once")
    func controllerMeetingStopRunsOnce() throws {
        let support = FileManager.default.temporaryDirectory
            .appendingPathComponent("voice-test-controller-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: support) }
        let store = DictationStore(databaseURL: support.appendingPathComponent("transcriber.db"))
        try store.migrateIfNeeded()
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: support, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: makeTestConfigStore(supportDirectory: support))
        var calls = 0
        controller.voiceTestStopHandler = { calls += 1 }
        controller.stopVoiceTestForMeetingStart()
        controller.stopVoiceTestForMeetingStart()
        #expect(calls == 1)
        #expect(controller.voiceTestStopHandler == nil)
        controller.voiceTestStopHandler = { calls += 1 }
        controller.stopVoiceTestForMicrophoneUse()
        controller.stopVoiceTestForMicrophoneUse()
        #expect(calls == 2)
        #expect(controller.voiceTestMicrophoneBlockReason() == nil)
    }

    // MARK: Attempt isolation

    @Test("a finished attempt removes only its own folder while the next attempt runs")
    func finishedAttemptRemovesOnlyItsOwnFolder() async throws {
        let gate = TranscriptionGate()
        let rig = try makeRig(isLive: false, gate: gate)
        rig.session.start()
        let firstFolder = rig.capture.currentFolder
        speakLoudly(rig: rig)
        rig.clock.now = 3
        rig.session.tick()
        #expect(rig.session.presentation.phase == .checking)
        let pending = rig.session.pendingJudgement
        // Let the pending work reach the transcriber, as it does before a person can press Again.
        for _ in 0..<1000 where !gate.isWaiting { await Task.yield() }
        #expect(gate.isWaiting)
        rig.session.again()
        #expect(rig.session.presentation.phase == .listening)
        #expect(rig.capture.attemptFolders.count == 2)
        #expect(rig.capture.attemptFolders[0] != rig.capture.attemptFolders[1])
        let secondFile = rig.capture.fileURL
        #expect(FileManager.default.fileExists(atPath: secondFile.path))
        gate.open(Self.sentence)
        await pending?.value
        #expect(FileManager.default.fileExists(atPath: secondFile.path))
        #expect(!FileManager.default.fileExists(atPath: firstFolder.path))
        #expect(rig.session.presentation.phase == .listening)
        #expect(rig.session.presentation.heardText.isEmpty)
    }

    @Test("a start removes what a crash left in the voice test folder")
    func startRemovesCrashLeftovers() throws {
        let rig = try makeRig()
        let strayFolder = rig.folder.appendingPathComponent("attempt-crashed", isDirectory: true)
        try FileManager.default.createDirectory(at: strayFolder, withIntermediateDirectories: true)
        FileManager.default.createFile(atPath: strayFolder.appendingPathComponent("voice-test.wav").path,
                                       contents: Data("crash".utf8))
        FileManager.default.createFile(atPath: rig.folder.appendingPathComponent("voice-test.wav").path,
                                       contents: Data("crash".utf8))
        rig.session.start()
        #expect(rig.capture.started)
        #expect(!FileManager.default.fileExists(atPath: strayFolder.path))
        #expect(FileManager.default.fileExists(atPath: rig.capture.fileURL.path))
        let contents = try FileManager.default.contentsOfDirectory(atPath: rig.folder.path)
        #expect(contents == [rig.capture.currentFolder.lastPathComponent])
    }

    @Test("samples from an ended attempt do not feed the next one")
    func staleSamplesDoNotFeedTheNextAttempt() throws {
        let rig = try makeRig()
        rig.session.start()
        rig.session.again()
        let enqueuedBefore = rig.live.enqueuedSamples
        rig.capture.deliverStale(Array(repeating: Float(0.5), count: Self.sampleRate))
        #expect(rig.session.presentation.waveformLevels.isEmpty)
        #expect(!rig.session.presentation.loudEnough)
        #expect(rig.live.enqueuedSamples == enqueuedBefore)
        rig.capture.deliver(Array(repeating: Float(0.5), count: Self.sampleRate))
        #expect(!rig.session.presentation.waveformLevels.isEmpty)
    }

    @Test("a late device failure from an ended attempt does not fail the next one")
    func staleDeviceFailureDoesNotFailTheNextAttempt() throws {
        let rig = try makeRig()
        rig.session.start()
        rig.session.again()
        rig.capture.failStale(TestError.boom)
        #expect(rig.session.presentation.phase == .listening)
        #expect(rig.session.presentation.failureMessage == nil)
        #expect(rig.capture.started)
    }

    @Test("a cancelled model session reporting late does not fail a standing match")
    func cancelledModelFailureDoesNotFailTheMatch() async throws {
        let rig = try makeRig()
        rig.session.start()
        matchLoudly(rig: rig)
        #expect(rig.session.presentation.phase == .matched)
        #expect(rig.live.cancelled)
        rig.live.reportFailure(fromAttempt: 0)
        // Let the main actor delivery of that late report run.
        for _ in 0..<3 { await Task.yield() }
        #expect(rig.session.presentation.phase == .matched)
        #expect(rig.session.presentation.failureMessage == nil)
        #expect(rig.session.presentation.canAccept)
    }

    // MARK: Microphone owners

    @Test("opening while another owner holds the microphone names it and opens nothing")
    func blockedStartNamesTheOwner() throws {
        let rig = try makeRig()
        rig.session.microphoneBlocker = { "A meeting is using the microphone. Stop the meeting to try your voice." }
        rig.session.start()
        #expect(rig.session.presentation.phase == .unavailable)
        #expect(rig.session.presentation.unavailableMessage?.contains("meeting") == true)
        #expect(rig.session.presentation.hintText == "Skip this step and continue setup.")
        #expect(!rig.capture.started)
        #expect(folderIsEmpty(rig.folder))
    }

    @Test("Again while another owner holds the microphone names it and opens nothing")
    func blockedAgainNamesTheOwner() throws {
        let rig = try makeRig()
        rig.session.start()
        rig.session.stop(reason: .meetingStarted)
        rig.session.microphoneBlocker = { "Dictation is using the microphone. Stop it to try your voice." }
        rig.session.again()
        #expect(rig.session.presentation.phase == .unavailable)
        #expect(rig.session.presentation.unavailableMessage?.contains("Dictation") == true)
        #expect(folderIsEmpty(rig.folder))
    }

    @Test("every microphone start in the controller stops the voice test")
    func microphoneStartsStopTheVoiceTest() throws {
        let source = try String(contentsOf: URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/controller.swift"), encoding: .utf8)
        let stops = source.components(separatedBy: "stopVoiceTestForMicrophoneUse()").count - 1
        #expect(stops >= 5)
        #expect(source.contains("func voiceTestMicrophoneBlockReason()"))
    }

    // MARK: Standing verdict

    @Test("configuring the same model after a match keeps the verdict")
    func sameModelConfigureKeepsTheMatch() throws {
        let rig = try makeRig()
        rig.session.start()
        matchLoudly(rig: rig)
        #expect(rig.session.presentation.phase == .matched)
        let freshCapture = FakeCapture(folder: rig.folder)
        rig.session.configure(
            sentence: Self.sentence, isLiveModel: true, temporaryFolder: rig.folder,
            clock: rig.clock, capture: freshCapture,
            makeLiveSession: { _, _ in rig.live }, transcribeFile: nil,
            deviceName: "MacBook microphone", modelIdentity: "parakeet-unified|test-model")
        rig.session.start()
        #expect(rig.session.presentation.phase == .matched)
        #expect(rig.session.presentation.canAccept)
        #expect(rig.session.presentation.heardText == Self.sentence)
        #expect(!freshCapture.started)
    }

    @Test("configuring a different model after a match starts over")
    func differentModelConfigureStartsOver() throws {
        let rig = try makeRig()
        rig.session.start()
        matchLoudly(rig: rig)
        let freshCapture = FakeCapture(folder: rig.folder)
        rig.session.configure(
            sentence: Self.sentence, isLiveModel: true, temporaryFolder: rig.folder,
            clock: rig.clock, capture: freshCapture,
            makeLiveSession: { _, _ in rig.live }, transcribeFile: nil,
            deviceName: "MacBook microphone", modelIdentity: "whisper|other-model")
        #expect(rig.session.presentation.phase == .ready)
        rig.session.start()
        #expect(rig.session.presentation.phase == .listening)
        #expect(freshCapture.started)
    }

    @Test("Again after a match starts over")
    func againAfterMatchStartsOver() throws {
        let rig = try makeRig()
        rig.session.start()
        matchLoudly(rig: rig)
        rig.session.again()
        #expect(rig.session.presentation.phase == .listening)
        #expect(rig.session.presentation.heardText.isEmpty)
        #expect(rig.capture.started)
    }

    // MARK: Sentences

    @Test("every language a supported model can be set to has its own sentence")
    func sentenceForEveryLanguage() {
        let english = VoiceTestSentences.sentence(forCode: "en")
        #expect(VoiceTestJudge.normalizedWords(english).count == 8)
        #expect(VoiceTestSentences.sentence(forCode: "auto") == english)
        #expect(VoiceTestSentences.sentence(forCode: "en-US") == english)
        for language in ParakeetLanguage.allCases {
            let sentence = VoiceTestSentences.sentence(forCode: language.rawValue)
            #expect(!sentence.isEmpty, "\(language.rawValue) has no sentence")
            if language != .english, language != .auto {
                #expect(sentence != english, "\(language.rawValue) falls back to English")
            }
        }
        for language in BodhanLanguage.allCases {
            let sentence = VoiceTestSentences.sentence(forCode: language.rawValue)
            #expect(!sentence.isEmpty, "\(language.rawValue) has no sentence")
            if language != .english, language != .automatic {
                #expect(sentence != english, "\(language.rawValue) falls back to English")
            }
        }
        for language in WhisperKitLanguage.allCases {
            let sentence = VoiceTestSentences.sentence(forCode: language.rawValue)
            #expect(!sentence.isEmpty, "\(language.rawValue) has no sentence")
            if language != .english, language != .auto {
                #expect(sentence != english, "\(language.rawValue) falls back to English")
            }
        }
    }

    @Test("sentences without word spaces are the only short ones")
    func sentenceWordCounts() {
        let noSpaceCodes: Set<String> = ["bo", "ja", "km", "lo", "th", "yue", "zh"]
        for (code, sentence) in VoiceTestSentences.sentences {
            let words = VoiceTestJudge.normalizedWords(sentence)
            if words.count < 3 {
                #expect(noSpaceCodes.contains(code), "\(code) has only \(words.count) words")
            }
        }
    }

    // MARK: Card

    @Test("the card draws at every width the window allows")
    func cardDrawsAtEveryWidth() throws {
        let presentation = VoiceTestPresentation(
            phase: .listening, sentence: Self.sentence,
            committedText: "Avery sends the notes to Jordan on ", tailText: "Fri",
            elapsedSeconds: 4, isRecording: true, loudEnough: true, heardSomething: true,
            waveformLevels: OnboardingSetupState.fixtureWaveformLevels(),
            deviceName: "MacBook microphone")
        for width in [448, 604, 1000, 1920] {
            let probe = RenderedViewProbe(
                VoiceTestCard(
                    presentation: presentation,
                    microphoneOptions: [
                        VoiceTestMicrophoneOption(uid: nil, label: "Automatic"),
                        VoiceTestMicrophoneOption(uid: "mic-1", label: "MacBook microphone"),
                    ],
                    selectedMicrophoneUID: "mic-1",
                    showsDownload: false,
                    downloadPresentation: nil,
                    onSelectMicrophone: { _ in },
                    onUnavailableAction: {},
                    onSkip: {}, onAgain: {}, onAccept: {}),
                width: CGFloat(width), height: 700)
            let strings = probe.strings
            probe.close()
            #expect(strings.contains { $0.contains("Try saying") }, "width \(width)")
            #expect(strings.contains { $0.contains("Avery sends") }, "width \(width)")
            #expect(strings.contains { $0.contains("Recording") }, "width \(width)")
            #expect(strings.contains { $0.contains("That works") }, "width \(width)")
            #expect(strings.contains { $0.contains("Skip") }, "width \(width)")
        }
    }

    @Test("reduce motion holds the waveform still")
    func reducedMotionStillsWaveform() {
        #expect(VoiceTestCard.waveformIsActive(isRecording: true, reduceMotion: false))
        #expect(!VoiceTestCard.waveformIsActive(isRecording: true, reduceMotion: true))
        #expect(!VoiceTestCard.waveformIsActive(isRecording: false, reduceMotion: false))
    }

    @Test("the checks carry the plain line tick of the checklist done rows")
    func checksUseThePlainTick() throws {
        let source = try String(contentsOf: URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/voice-test-card.swift"), encoding: .utf8)
        let plainTicks = source.components(
            separatedBy: "TranscriberIcon(.check, size: TranscriberTheme.glyphSmall, weight: .line)").count - 1
        #expect(plainTicks == 2)
        #expect(!source.contains("TranscriberIcon(.check, size: TranscriberTheme.glyphSmall, weight: .state)"))
    }

    @Test("the downloading line ends in the one ellipsis character")
    func downloadingLineUsesOneEllipsis() throws {
        let source = try String(contentsOf: URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/onboarding-view.swift"), encoding: .utf8)
        #expect(source.contains("Downloading \\(selectedBackend.label)…"))
        #expect(!source.contains("Downloading \\(selectedBackend.label)..."))
    }

    @Test("Escape skips and Return accepts only a passed test")
    func keyboardRulesStandInTheView() throws {
        let source = try String(contentsOf: URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/onboarding-view.swift"), encoding: .utf8)
        #expect(source.contains("if openChecklistStep == .tryVoice {\n                skipVoiceTest()"))
        #expect(source.contains("guard voiceTestPresentation.canAccept else { return false }"))
        // The view hands its stop to the controller, and a meeting start calls it there.
        #expect(source.contains("controller.voiceTestStopHandler = {"))
        let controllerSource = try String(contentsOf: URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/controller.swift"), encoding: .utf8)
        #expect(controllerSource.contains("voiceTestStopHandler"))
        #expect(controllerSource.contains("stopVoiceTestForMeetingStart()"))
    }
}
