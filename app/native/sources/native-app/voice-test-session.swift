// ───────────────────────────────────────────────────────────────
// MODULE: Voice Test Session
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AudioToolbox
import Combine
import CoreAudio
import Foundation
import SwiftUI

// MARK: - 1. THRESHOLDS AND JUDGE

/// The starting values for a verdict that must not fail a good microphone.
/// They stand in one place so a real voice trial can change them together.
enum VoiceTestThresholds {
    /// The present 0 to 1 power scale at which sound counts as loud.
    static let loudLevel: Double = 0.35
    /// How much loud sound, in seconds across the attempt, marks a voice loud enough.
    static let loudSecondsNeeded: Double = 1
    /// The share of the sentence words that must appear in order.
    static let matchWordFraction: Double = 0.75
    /// Any sound at or over this level counts as speaking for the pause rule.
    static let activeLevel: Double = 0.15
    /// Silence after speaking that ends an attempt and asks for a match.
    static let pauseSeconds: Double = 1
    /// Seconds a live model may still finish its words after the pause before a verdict that is not a match stands.
    static let finishSeconds: Double = 2
    /// Silence from the start that says nothing was heard.
    static let silenceSeconds: Double = 10
    /// The longest one attempt may record.
    static let limitSeconds: Double = 20
    /// The sample rate the capture delivers.
    static let sampleRate: Double = 16_000
}

/// The two verdict rules as pure functions, so each can be proven without sound.
enum VoiceTestJudge {
    /// Words with case and punctuation removed, because neither counts for a match.
    static func normalizedWords(_ text: String) -> [String] {
        text.split(whereSeparator: \.isWhitespace).map { word in
            word.lowercased().trimmingCharacters(in: .punctuationCharacters)
        }.filter { !$0.isEmpty }
    }

    /// Whether the heard words hold the sentence words in order, at least three quarters of them.
    static func matches(sentence: String, transcript: String) -> Bool {
        let target = normalizedWords(sentence)
        guard !target.isEmpty else { return false }
        let heard = normalizedWords(transcript)
        if target.count >= 3 {
            var matched = 0
            var cursor = heard.startIndex
            for word in target {
                guard let found = heard[cursor...].firstIndex(of: word) else { continue }
                matched += 1
                cursor = heard.index(after: found)
            }
            return Double(matched) >= VoiceTestThresholds.matchWordFraction * Double(target.count)
        }
        // A sentence without word spaces is one token, so its characters carry the match.
        let targetCharacters = Array(target.joined())
        let heardCharacters = Array(heard.joined())
        guard !targetCharacters.isEmpty else { return false }
        var matched = 0
        var cursor = heardCharacters.startIndex
        for character in targetCharacters {
            guard let found = heardCharacters[cursor...].firstIndex(of: character) else { continue }
            matched += 1
            cursor = heardCharacters.index(after: found)
        }
        return Double(matched) >= VoiceTestThresholds.matchWordFraction * Double(targetCharacters.count)
    }

    /// The power of one buffer on the present 0 to 1 scale.
    static func level(of samples: [Float]) -> Double {
        guard !samples.isEmpty else { return 0 }
        let meanSquare = samples.reduce(Float(0)) { $0 + $1 * $1 } / Float(samples.count)
        guard meanSquare > 0, meanSquare.isFinite else { return 0 }
        let decibels = 20 * log10(sqrt(meanSquare))
        return OnboardingSetupState.normalizedPowerLevel(Float(decibels))
    }
}

// MARK: - 2. PRESENTATION

/// Where one attempt stands. The card draws its words from this value alone.
enum VoiceTestPhase: Equatable {
    case ready
    case listening
    case checking
    case matched
    case notMatched
    case tooQuiet
    case nothingHeard
    case failed
    case unavailable
    case stopped
}

/// Everything the voice test card draws for one attempt, kept free of views.
struct VoiceTestPresentation: Equatable {
    var phase: VoiceTestPhase = .ready
    var sentence = ""
    var committedText = ""
    var tailText = ""
    var elapsedSeconds = 0
    var isRecording = false
    var loudEnough = false
    var heardSomething = false
    var wordsMatch: Bool?
    var failureMessage: String?
    var unavailableMessage: String?
    var unavailableActionTitle: String?
    var waveformLevels: [Double] = []
    var deviceName = ""
    var isLiveModel = true

    var heardText: String { committedText + tailText }

    /// The one rule for the action button: a match that was also loud enough.
    var canAccept: Bool { phase == .matched && loudEnough }

    var elapsedText: String {
        "\(elapsedSeconds / 60):\(String(format: "%02d", elapsedSeconds % 60))"
    }

    /// The line under the words that says what happens next.
    var hintText: String {
        switch phase {
        case .listening, .checking:
            return "Pause after speaking. Wait for a match to continue."
        case .matched:
            return canAccept ? "Press That works to continue." : "Press Again and speak a bit louder."
        case .notMatched:
            return "Say the sentence again, or press Again to start over."
        case .tooQuiet:
            return "Press Again and speak a bit louder."
        case .nothingHeard:
            return "We hear nothing. Check the microphone."
        case .failed:
            return "Choose Again to try once more."
        case .unavailable:
            return "Skip this step and continue setup."
        case .ready, .stopped:
            return isRecording ? "Pause after speaking. Wait for a match to continue."
                : "Press Again to try once more."
        }
    }

    /// The loudness line of the checks row, or nil while nothing was heard.
    var loudLineText: String? {
        if loudEnough { return "Loud enough" }
        return heardSomething ? "Speak a bit louder or move closer" : nil
    }

    /// The match line of the checks row.
    var matchLineText: String? {
        switch phase {
        case .checking:
            return "Checking for a match…"
        case .matched, .tooQuiet:
            return wordsMatch == true ? "That matches" : "That did not match. Try again."
        case .notMatched:
            return "That did not match. Try again."
        default:
            return nil
        }
    }

    /// The spoken result, said once when the verdict lands.
    var resultAnnouncement: String? {
        switch phase {
        case .matched:
            return "That matches. The voice test passed."
        case .notMatched:
            return "That did not match."
        case .tooQuiet:
            return "Speak a bit louder or move closer."
        case .nothingHeard:
            return "We hear nothing. Check the microphone."
        case .failed:
            return failureMessage
        default:
            return nil
        }
    }
}

// MARK: - 3. CAPTURE AND MODEL

/// The clock one attempt reads, so tests can move time without waiting.
protocol VoiceTestClock {
    var now: Double { get }
}

/// The uptime clock a live attempt reads.
struct SystemUptimeClock: VoiceTestClock {
    var now: Double { ProcessInfo.processInfo.systemUptime }
}

/// The microphone as a test feeds it. One owner starts it and one stop ends it.
/// Each attempt writes only in the folder handed to its start, so a late cleanup of an old attempt cannot reach a new one.
protocol VoiceTestCapturing: AnyObject {
    func start(attemptFolder: URL,
               onSamples: @escaping @MainActor @Sendable ([Float]) -> Void,
               onFailure: @escaping @MainActor @Sendable (Error) -> Void) throws
    /// Stops the capture and hands its file to the caller, who removes it.
    func finish() -> URL?
    /// Stops the capture and keeps nothing.
    func discard()
}

/// The live model session as the test feeds it.
protocol VoiceTestModelSession: AnyObject {
    func enqueue(_ samples: [Float])
    func cancel()
}

extension BufferedTranscriptionSession: VoiceTestModelSession {}

/// How a model takes part: words live, words after the pause, or not at all.
enum VoiceTestModelKind: Equatable {
    case live
    case afterPause
    case unsupported

    /// Hosted models never take part, and only the live families and Apple Speech do.
    static func kind(for backend: BackendOption) -> VoiceTestModelKind {
        if backend.supportsBufferedLiveTranscription { return .live }
        if backend.backend == "apple-speech" { return .afterPause }
        return .unsupported
    }
}

/// Every way an attempt can end. Each one stops the capture and removes its file.
enum VoiceTestStopReason {
    case cardClosed
    case windowClosed
    case stepSkipped
    case meetingStarted
    case timeLimit
    case deviceFailed
    case quit
}

// MARK: - 4. SESSION

/// Owns the capture and the model session for one attempt. Every way out stops both.
@MainActor
final class VoiceTestSession: ObservableObject {
    typealias LiveSessionFactory = (@escaping @Sendable (BufferedTranscriptionUpdate) -> Void,
        @escaping @Sendable (Error) -> Void) throws -> any VoiceTestModelSession
    typealias FileTranscriber = (URL) async throws -> String

    @Published private(set) var presentation = VoiceTestPresentation()

    private var sentence: String
    private var isLiveModel: Bool
    private var temporaryFolder: URL
    private var clock: any VoiceTestClock
    private var capture: (any VoiceTestCapturing)?
    private var makeLiveSession: LiveSessionFactory?
    private var transcribeFile: FileTranscriber?
    private var deviceName: String

    private var liveSession: (any VoiceTestModelSession)?
    private var startedAt: Double?
    private var isRecording = false
    private var phase: VoiceTestPhase = .ready
    private var committedText = ""
    private var tailText = ""
    private var waveformLevels: [Double] = []
    private var loudDuration: Double = 0
    private var heardSomething = false
    private var wordsMatch: Bool?
    private var lastActiveAt: Double?
    private var judgedEpisode = false
    private var failureMessage: String?
    private var unavailableMessage: String?
    private var unavailableActionTitle: String?
    private var generation = 0
    private var modelIdentity = ""
    private var attemptFolder: URL?
    private var liveAttemptFolders: Set<URL> = []
    private var endedAt: Double?
    private var judgementDeadline: Double?
    /// The model that gave the standing verdict, as the host names it at configure time.
    private(set) var verdictModelIdentity: String?
    /// Why another owner holds the microphone, asked before every start so a blocked attempt never opens the capture.
    var microphoneBlocker: (() -> String?)?
    var pendingJudgement: Task<Void, Never>?

    /// A session with no attempt, which the host configures before it starts one.
    init() {
        sentence = VoiceTestSentences.sentence(forCode: "en")
        isLiveModel = true
        temporaryFolder = FileManager.default.temporaryDirectory
            .appendingPathComponent("transcriber-native-voice-test", isDirectory: true)
        clock = SystemUptimeClock()
        deviceName = "Microphone"
        publish()
    }

    /// Points the session at one model, microphone and temporary folder.
    /// A standing match from the same model keeps its verdict, so a model change beside the card cannot erase it.
    func configure(sentence: String, isLiveModel: Bool, temporaryFolder: URL,
                   clock: any VoiceTestClock, capture: any VoiceTestCapturing,
                   makeLiveSession: LiveSessionFactory?, transcribeFile: FileTranscriber?,
                   deviceName: String, modelIdentity: String = "") {
        if phase == .matched, !modelIdentity.isEmpty, verdictModelIdentity == modelIdentity {
            self.modelIdentity = modelIdentity
            return
        }
        generation += 1
        pendingJudgement?.cancel()
        pendingJudgement = nil
        stopCaptureOnly()
        self.sentence = sentence
        self.isLiveModel = isLiveModel
        self.temporaryFolder = temporaryFolder
        self.clock = clock
        self.capture = capture
        self.makeLiveSession = makeLiveSession
        self.transcribeFile = transcribeFile
        self.deviceName = deviceName
        self.modelIdentity = modelIdentity
        resetAttemptState()
        phase = .ready
        publish()
    }

    /// Shows why no attempt can run, with the sentence still readable for the next attempt.
    func showUnavailable(message: String, sentence: String, deviceName: String, actionTitle: String? = nil) {
        generation += 1
        pendingJudgement?.cancel()
        pendingJudgement = nil
        stopCaptureOnly()
        resetAttemptState()
        self.sentence = sentence
        self.deviceName = deviceName
        phase = .unavailable
        unavailableMessage = message
        unavailableActionTitle = actionTitle
        publish()
    }

    /// Starts the capture and, for a live model, its session. A failed start offers Again.
    func start() {
        if let reason = microphoneBlocker?() {
            showUnavailable(message: reason, sentence: sentence, deviceName: deviceName)
            return
        }
        guard capture != nil, !isRecording else { return }
        if phase == .matched, !modelIdentity.isEmpty, verdictModelIdentity == modelIdentity { return }
        generation += 1
        let runGeneration = generation
        resetAttemptState()
        // A crash can leave a folder behind, and the next start is where it goes.
        // Folders of attempts whose file work still runs stay registered and are spared.
        sweepFinishedAttemptFolders()
        let folder = temporaryFolder.appendingPathComponent("attempt-\(UUID().uuidString)", isDirectory: true)
        attemptFolder = folder
        liveAttemptFolders.insert(folder)
        liveSession = nil
        if isLiveModel {
            guard let makeLiveSession else {
                fail(message: "The voice test could not start its model. Choose Again to try once more.")
                return
            }
            do {
                liveSession = try makeLiveSession({ [weak self] update in
                    Task { @MainActor [weak self] in
                        self?.receiveTranscript(committed: update.committedText, tail: update.tail,
                                                  generation: runGeneration)
                    }
                }, { [weak self] _ in
                    Task { @MainActor [weak self] in
                        self?.failFromModel(generation: runGeneration)
                    }
                })
            } catch {
                fail(message: "The voice test could not start its model. Choose Again to try once more.")
                return
            }
        }
        do {
            try capture?.start(attemptFolder: folder, onSamples: { [weak self] samples in
                guard let self, runGeneration == generation else { return }
                feed(samples: samples)
            }, onFailure: { [weak self] _ in
                self?.failFromDevice(generation: runGeneration)
            })
        } catch {
            fail(message: "The microphone could not start. Choose Again to try once more.")
            return
        }
        startedAt = clock.now
        isRecording = true
        phase = .listening
        publish()
    }

    /// Starts the attempt over: a fresh capture, fresh words and a fresh clock.
    func again() {
        guard capture != nil, phase != .unavailable else { return }
        generation += 1
        verdictModelIdentity = nil
        stopCaptureOnly()
        start()
    }

    /// Ends the attempt. Every reason stops the capture, cancels the model and removes the file.
    func stop(reason: VoiceTestStopReason) {
        generation += 1
        pendingJudgement?.cancel()
        pendingJudgement = nil
        judgementDeadline = nil
        stopCaptureOnly()
        if reason == .timeLimit {
            if phase == .listening || phase == .checking { phase = .stopped }
        } else {
            phase = .stopped
            wordsMatch = nil
            committedText = ""
            tailText = ""
            heardSomething = false
            verdictModelIdentity = nil
        }
        publish()
    }

    /// One buffer from the capture. Made-up buffers drive the same rule in tests.
    func feed(samples: [Float]) {
        guard isRecording, !samples.isEmpty else { return }
        let bufferEnd = clock.now
        let level = VoiceTestJudge.level(of: samples)
        waveformLevels.append(level)
        if waveformLevels.count > 160 {
            waveformLevels.removeFirst(waveformLevels.count - 160)
        }
        let duration = Double(samples.count) / VoiceTestThresholds.sampleRate
        if level >= VoiceTestThresholds.activeLevel {
            lastActiveAt = bufferEnd
            heardSomething = true
            if phase == .notMatched || phase == .tooQuiet || phase == .nothingHeard || phase == .checking {
                phase = .listening
                wordsMatch = nil
                judgedEpisode = false
                judgementDeadline = nil
            }
        }
        if level >= VoiceTestThresholds.loudLevel {
            loudDuration += duration
        }
        if isLiveModel {
            liveSession?.enqueue(samples)
        }
        publish()
    }

    /// Words from a live model session. Late words from a stopped attempt are dropped.
    /// Words that arrive while the pause verdict waits are judged again, so the verdict follows the newest words.
    func receiveTranscript(committed: String, tail: String, generation expectedGeneration: Int? = nil) {
        if let expectedGeneration, expectedGeneration != generation { return }
        guard isRecording || phase == .checking else { return }
        committedText = committed
        tailText = tail
        if !committed.isEmpty || !tail.isEmpty {
            heardSomething = true
        }
        if phase == .checking, isLiveModel {
            let text = committed + tail
            let loudEnough = loudDuration >= VoiceTestThresholds.loudSecondsNeeded
            if VoiceTestJudge.matches(sentence: sentence, transcript: text), loudEnough {
                applyVerdict(text: text)
            } else if let judgementDeadline, clock.now >= judgementDeadline {
                applyVerdict(text: text)
            }
        }
        publish()
    }

    /// The clock checks a running attempt makes several times a second.
    /// An attempt that is not recording has nothing to check, so it publishes nothing.
    func tick() {
        guard let startedAt, isRecording else { return }
        let now = clock.now
        if now - startedAt >= VoiceTestThresholds.limitSeconds {
            stop(reason: .timeLimit)
            return
        }
        if phase == .checking, let judgementDeadline, now >= judgementDeadline {
            applyVerdict(text: committedText + tailText)
            publish()
            return
        }
        let lastSound = lastActiveAt ?? startedAt
        if now - startedAt >= VoiceTestThresholds.silenceSeconds
            && now - lastSound >= VoiceTestThresholds.silenceSeconds
            && (phase == .listening || phase == .nothingHeard) {
            phase = .nothingHeard
        } else if heardSomething && !judgedEpisode && lastActiveAt != nil
            && now - (lastActiveAt ?? now) >= VoiceTestThresholds.pauseSeconds {
            judgedEpisode = true
            judgeAfterPause()
        }
        publish()
    }

    private func judgeAfterPause() {
        if isLiveModel {
            phase = .checking
            let text = committedText + tailText
            let loudEnough = loudDuration >= VoiceTestThresholds.loudSecondsNeeded
            if VoiceTestJudge.matches(sentence: sentence, transcript: text), loudEnough {
                // A match that already stands needs no waiting.
                applyVerdict(text: text)
            } else {
                // The checking line stands until the model gets its named time to finish its words.
                judgementDeadline = clock.now + VoiceTestThresholds.finishSeconds
            }
            return
        }
        phase = .checking
        publish()
        let runGeneration = generation
        pendingJudgement = Task { [weak self] in
            await self?.transcribeAfterPause(generation: runGeneration)
        }
    }

    private func transcribeAfterPause(generation runGeneration: Int) async {
        // An attempt that ended before this work starts must not finish the capture of the attempt that replaced it.
        guard runGeneration == generation else { return }
        guard let capture, let transcribeFile else {
            fail(message: "The voice test could not finish. Choose Again to try once more.")
            return
        }
        guard let fileURL = capture.finish() else {
            fail(message: "The voice test could not finish. Choose Again to try once more.")
            return
        }
        isRecording = false
        endedAt = clock.now
        let folder = attemptFolder
        let text = try? await transcribeFile(fileURL)
        // This attempt removes only its own file and folder, whatever attempt runs by then.
        try? FileManager.default.removeItem(at: fileURL)
        if let folder { removeAttemptFolder(folder) }
        guard runGeneration == generation, phase == .checking else { return }
        guard let text else {
            phase = .failed
            failureMessage = "The voice test could not finish. Choose Again to try once more."
            publish()
            return
        }
        applyVerdict(text: text, keepHeardText: false)
        if !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            heardSomething = true
        }
        publish()
    }

    private func applyVerdict(text: String, keepHeardText: Bool = true) {
        if !keepHeardText {
            committedText = text
            tailText = ""
        }
        judgementDeadline = nil
        wordsMatch = VoiceTestJudge.matches(sentence: sentence, transcript: text)
        let loudEnough = loudDuration >= VoiceTestThresholds.loudSecondsNeeded
        if wordsMatch == true && loudEnough {
            phase = .matched
            verdictModelIdentity = modelIdentity.isEmpty ? nil : modelIdentity
            // The verdict stands, so the microphone has no work left in this attempt.
            stopCaptureOnly()
        } else if heardSomething {
            phase = loudEnough ? .notMatched : .tooQuiet
        } else {
            phase = .notMatched
        }
    }

    private func failFromDevice(generation runGeneration: Int) {
        guard runGeneration == generation, isRecording else { return }
        stop(reason: .deviceFailed)
        phase = .failed
        failureMessage = "The microphone stopped. Choose Again to try once more."
        publish()
    }

    private func failFromModel(generation runGeneration: Int) {
        // A cancelled session may report its cancellation, and that report must not turn a wanted stop into a failure.
        guard runGeneration == generation, isRecording || phase == .checking else { return }
        stop(reason: .deviceFailed)
        phase = .failed
        failureMessage = "The voice test could not finish. Choose Again to try once more."
        publish()
    }

    private func fail(message: String) {
        stop(reason: .deviceFailed)
        phase = .failed
        failureMessage = message
        publish()
    }

    private func stopCaptureOnly() {
        capture?.discard()
        let session = liveSession
        liveSession = nil
        session?.cancel()
        isRecording = false
        if startedAt != nil, endedAt == nil {
            endedAt = clock.now
        }
        if let folder = attemptFolder {
            removeAttemptFolder(folder)
        }
    }

    private func resetAttemptState() {
        committedText = ""
        tailText = ""
        waveformLevels = []
        loudDuration = 0
        heardSomething = false
        wordsMatch = nil
        lastActiveAt = nil
        judgedEpisode = false
        failureMessage = nil
        unavailableMessage = nil
        unavailableActionTitle = nil
        startedAt = nil
        endedAt = nil
        judgementDeadline = nil
        verdictModelIdentity = nil
        isRecording = false
    }

    /// Removes one attempt folder and unregisters it, so the next start sweep may take what is left of it.
    private func removeAttemptFolder(_ folder: URL) {
        liveAttemptFolders.remove(folder)
        if attemptFolder == folder {
            attemptFolder = nil
        }
        try? FileManager.default.removeItem(at: folder)
    }

    /// Removes folders no running file work owns. A folder still being transcribed stays registered and is spared.
    private func sweepFinishedAttemptFolders() {
        let contents = try? FileManager.default.contentsOfDirectory(
            at: temporaryFolder, includingPropertiesForKeys: nil)
        for url in contents ?? [] where !liveAttemptFolders.contains(url) {
            try? FileManager.default.removeItem(at: url)
        }
    }

    private func publish() {
        let end = endedAt ?? clock.now
        let elapsed = startedAt.map { max(0, Int(end - $0)) } ?? 0
        presentation = VoiceTestPresentation(
            phase: phase,
            sentence: sentence,
            committedText: committedText,
            tailText: tailText,
            elapsedSeconds: elapsed,
            isRecording: isRecording,
            loudEnough: loudDuration >= VoiceTestThresholds.loudSecondsNeeded,
            heardSomething: heardSomething,
            wordsMatch: wordsMatch,
            failureMessage: failureMessage,
            unavailableMessage: unavailableMessage,
            unavailableActionTitle: unavailableActionTitle,
            waveformLevels: waveformLevels,
            deviceName: deviceName,
            isLiveModel: isLiveModel)
    }
}

// MARK: - 5. RECORDER CAPTURE

/// The real capture: the audio queue recorder the app already uses for dictation.
/// Each attempt gets a fresh recorder for its own folder, so an old recorder cannot write into a new attempt.
final class VoiceTestRecorderCapture: VoiceTestCapturing {
    private var recorder: AudioQueueInputRecorder?
    var preferredInputDeviceID: AudioObjectID?

    func start(attemptFolder: URL,
               onSamples: @escaping @MainActor @Sendable ([Float]) -> Void,
               onFailure: @escaping @MainActor @Sendable (Error) -> Void) throws {
        recorder?.cancel()
        let attemptRecorder = AudioQueueInputRecorder(directoryName: Self.directoryName(for: attemptFolder))
        recorder = attemptRecorder
        attemptRecorder.preferredInputDeviceID = preferredInputDeviceID
        attemptRecorder.onAudioBuffer = { samples in
            Task { @MainActor in onSamples(samples) }
        }
        attemptRecorder.onRecordingFailed = { error in
            Task { @MainActor in onFailure(error) }
        }
        try attemptRecorder.prepare()
        try attemptRecorder.start()
    }

    func finish() -> URL? {
        recorder?.stop()
    }

    func discard() {
        recorder?.cancel()
        recorder = nil
    }

    /// The recorder writes under the temporary root, so the attempt folder travels as the path below that root.
    private static func directoryName(for attemptFolder: URL) -> String {
        let root = FileManager.default.temporaryDirectory.path
        let path = attemptFolder.path
        guard path.hasPrefix(root + "/") else {
            return "transcriber-native-voice-test-\(UUID().uuidString)"
        }
        return String(path.dropFirst(root.count + 1))
    }
}
