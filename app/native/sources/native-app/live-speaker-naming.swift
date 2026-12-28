// ───────────────────────────────────────────────────────────────
// MODULE: Live Speaker Naming
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import Foundation
import TranscriberCore

// MARK: - 2. LIVE SPEAKER CONFIG
/// Live naming settings, read once from the config when a meeting starts.
struct LiveSpeakerConfig: Sendable, Equatable {
    static let maximumVoicesPerMeeting = 32

    let minimumChunkSeconds: Double
    let candidateSegments: Int
    let candidateSeconds: Double
    let groupingSimilarity: Float
    let maximumVoices: Int

    init(
        minimumChunkSeconds: Double = 1.5,
        candidateSegments: Int = 3,
        candidateSeconds: Double = 8,
        groupingSimilarity: Float = 0.60,
        maximumVoices: Int = LiveSpeakerConfig.maximumVoicesPerMeeting
    ) {
        self.minimumChunkSeconds = minimumChunkSeconds
        self.candidateSegments = candidateSegments
        self.candidateSeconds = candidateSeconds
        self.groupingSimilarity = groupingSimilarity
        self.maximumVoices = maximumVoices
    }

    init(config: AppConfig) {
        self.init(
            minimumChunkSeconds: config.speakerLiveMinimumChunkSeconds,
            candidateSegments: config.speakerLiveCandidateSegments,
            candidateSeconds: config.speakerLiveCandidateSeconds,
            groupingSimilarity: Float(config.speakerLiveGroupingSimilarity)
        )
    }

    /// Live names match voices against the people voice memory holds, so both switches must be on.
    static func isEnabled(_ config: AppConfig) -> Bool {
        config.speakerLiveNamesEnabled && config.speakerVoiceMemoryEnabled
    }
}

// MARK: - 3. LIVE SPEAKER PEOPLE
/// The people a meeting can name live, read once when it starts.
struct LiveSpeakerPeople: Sendable, Equatable {
    var samples: [SpeakerVoiceprintMatcher.PersonSamples]
    var displayNames: [String: String]

    static let empty = LiveSpeakerPeople(samples: [], displayNames: [:])

    /// A failed read names nobody and never stops the meeting.
    static func load(databaseURL: URL, minimumTeachSeconds: Double) -> LiveSpeakerPeople {
        let store = DictationStore(databaseURL: databaseURL)
        do {
            let samples = try store.personVoiceSamples(minimumSeconds: minimumTeachSeconds)
            var displayNames: [String: String] = [:]
            for person in try store.peopleWithVoices() where displayNames[person.personID] == nil {
                displayNames[person.personID] = person.displayName
            }
            return LiveSpeakerPeople(samples: samples, displayNames: displayNames)
        } catch {
            fputs("[meeting] live speaker names unavailable: \(ContentPrivacy.shared.logDescription(error))\n", stderr)
            return .empty
        }
    }
}

// MARK: - 4. LIVE SPEAKER NAMING
/// One segment's new display name, or nil when the name was cleared.
struct LiveSpeakerNameChange: Equatable, Sendable {
    let segmentID: UUID
    let name: String?
}

/// The result of naming one chunk: its own name and every segment whose name changed.
struct LiveSpeakerChunkUpdate: Equatable, Sendable {
    let name: String?
    let changes: [LiveSpeakerNameChange]
}

/// Names the remote voices of one running meeting for display only.
///
/// Each system chunk is embedded once, grouped into an in-meeting voice, and the confirmed
/// voices are matched with the same matcher the saved meeting uses. The resulting name is a
/// display extra: nothing is written to disk and everything is dropped at stop, when the
/// post-meeting pass names the meeting for real.
actor LiveSpeakerNaming {
    typealias Embedder = @Sendable () async throws -> [Float]?

    /// Chunks that may wait on an embedding at once. Later chunks skip naming, so a backlog never builds.
    static let maximumPendingEmbeddings = 2

    private let people: [SpeakerVoiceprintMatcher.PersonSamples]
    private let displayNames: [String: String]
    private let thresholds: SpeakerVoiceprintMatcher.Thresholds
    private let config: LiveSpeakerConfig

    private var grouper: LiveSpeakerGrouper
    private var namesBySegmentID: [UUID: String] = [:]
    private var segmentIDsByVoiceLabel: [String: [UUID]] = [:]
    private var chunkRanges: [ClosedRange<Double>] = []
    private var pendingEmbeddings = 0
    private var isStopped = false
    private var failureGate = LiveEmbeddingFailureGate()

    init(
        people: [SpeakerVoiceprintMatcher.PersonSamples],
        displayNames: [String: String] = [:],
        thresholds: SpeakerVoiceprintMatcher.Thresholds,
        config: LiveSpeakerConfig
    ) {
        self.people = people
        self.displayNames = displayNames
        self.thresholds = thresholds
        self.config = config
        self.grouper = Self.makeGrouper(config)
    }

    /// Starts live naming for one meeting, or returns nil when live names are off. The people are
    /// read off the caller's path, once.
    static func begin(
        config: AppConfig,
        people provider: (@Sendable () async -> LiveSpeakerPeople)?
    ) -> Task<LiveSpeakerNaming, Never>? {
        guard LiveSpeakerConfig.isEnabled(config) else { return nil }

        let thresholds = SpeakerIdentityCapture.thresholds(from: config)
        let liveConfig = LiveSpeakerConfig(config: config)

        return Task {
            let people = await provider?() ?? .empty
            return LiveSpeakerNaming(
                people: people.samples,
                displayNames: people.displayNames,
                thresholds: thresholds,
                config: liveConfig
            )
        }
    }

    var namedSegmentCount: Int { namesBySegmentID.count }

    func name(for segmentID: UUID) -> String? {
        return namesBySegmentID[segmentID]
    }

    func nameChunk(segmentIDs: [UUID], range: ClosedRange<Double>, embed: Embedder) async -> String? {
        await nameChunkUpdate(segmentIDs: segmentIDs, range: range, embed: embed)?.name
    }

    func nameChunkUpdate(segmentIDs: [UUID], range: ClosedRange<Double>,
                         embed: Embedder) async -> LiveSpeakerChunkUpdate? {
        guard !isStopped, !failureGate.isClosed else { return nil }

        let seconds = range.upperBound - range.lowerBound
        guard seconds.isFinite, seconds >= config.minimumChunkSeconds else { return nil }
        guard pendingEmbeddings < Self.maximumPendingEmbeddings else { return nil }

        pendingEmbeddings += 1
        defer { pendingEmbeddings -= 1 }

        do {
            guard let embedding = try await embed() else { return nil }
            failureGate.recordSuccess()
            guard !isStopped else { return nil }
            chunkRanges.append(range)
            return provisionalUpdate(segmentIDs: segmentIDs, embedding: embedding, seconds: seconds)
        } catch {
            // Naming is an extra that rides along with a meeting, so a failed embedding
            // skips its chunk and only a run of failures turns naming off.
            if failureGate.recordFailure() {
                fputs(
                    "[meeting] live speaker naming off for this meeting after \(LiveEmbeddingFailureGate.maximumFailuresInARow) failed embeddings in a row: \(ContentPrivacy.shared.logDescription(error))\n",
                    stderr
                )
            } else if !failureGate.isClosed {
                fputs(
                    "[meeting] live speaker naming skipped one chunk: \(ContentPrivacy.shared.logDescription(error))\n",
                    stderr
                )
            }
            return nil
        }
    }

    func provisionalName(segmentIDs: [UUID], embedding: [Float], seconds: Double) -> String? {
        provisionalUpdate(segmentIDs: segmentIDs, embedding: embedding, seconds: seconds)?.name
    }

    private func provisionalUpdate(segmentIDs: [UUID], embedding: [Float],
                                   seconds: Double) -> LiveSpeakerChunkUpdate? {
        guard !isStopped else { return nil }
        guard let voice = grouper.add(embedding: embedding, seconds: seconds) else { return nil }
        let currentLabel = Self.label(for: voice)
        var ids = segmentIDsByVoiceLabel[currentLabel] ?? []
        for id in segmentIDs where !ids.contains(id) { ids.append(id) }
        segmentIDsByVoiceLabel[currentLabel] = ids

        // Every confirmed voice is matched in one call, because the matcher keeps
        // one person to one voice and that rule spans the whole meeting.
        var candidates: [SpeakerVoiceprintMatcher.Candidate] = []
        for index in 0..<grouper.voiceCount {
            guard let centroid = grouper.centroid(of: index) else { continue }
            guard let speechSeconds = grouper.seconds(of: index) else { continue }
            candidates.append(
                SpeakerVoiceprintMatcher.Candidate(
                    label: Self.label(for: index),
                    route: .system,
                    embedding: centroid,
                    modelKey: SpeakerVoiceprintModel.currentKey,
                    speechSeconds: speechSeconds
                )
            )
        }

        let outcomes = SpeakerVoiceprintMatcher.match(
            candidates: candidates,
            people: people,
            rejectedPersonIDsByLabel: [:],
            lockedLabels: [],
            thresholds: thresholds,
            autoNamingEnabled: true
        )

        var nextNames: [UUID: String] = [:]
        for (label, ids) in segmentIDsByVoiceLabel {
            guard let name = resolvedName(for: outcomes[label]) else { continue }
            for id in ids { nextNames[id] = name }
        }
        var changes: [LiveSpeakerNameChange] = []
        let allIDs = Set(namesBySegmentID.keys).union(nextNames.keys)
        for id in allIDs {
            let old = namesBySegmentID[id]
            let new = nextNames[id]
            if old != new {
                changes.append(LiveSpeakerNameChange(segmentID: id, name: new))
            }
        }
        changes.sort { $0.segmentID.uuidString < $1.segmentID.uuidString }
        namesBySegmentID = nextNames
        let currentName = segmentIDs.compactMap { nextNames[$0] }.first
        return LiveSpeakerChunkUpdate(name: currentName, changes: changes)
    }

    private func resolvedName(for outcome: SpeakerVoiceprintMatcher.Outcome?) -> String? {
        guard let outcome else { return nil }
        // A suggestion is good enough here: the name is display only and the saved
        // meeting decides for itself which names it accepts.
        let personID: String
        switch outcome {
        case .suggest(personID: let proposed, score: _), .auto(personID: let proposed, score: _):
            personID = proposed
        case .none:
            return nil
        }

        guard let stored = displayNames[personID] else { return nil }
        let name = stored.trimmingCharacters(in: .whitespacesAndNewlines)
        // A contact saved without a name carries its address as the name, and the live
        // transcript must never show an address.
        guard !name.isEmpty, !SpeakerNameLayer.isIdentifierNotName(name) else { return nil }
        return name
    }

    func chunkPurity(
        segments: [(speakerID: String, start: Double, end: Double)],
        minimumOverlapSeconds: Double = 0.5
    ) -> (total: Int, mixed: Int) {
        return SystemChunkPurity.mixedChunkCount(
            chunks: chunkRanges,
            segments: segments,
            minimumOverlapSeconds: minimumOverlapSeconds
        )
    }

    func finish(segments: [(speakerID: String, start: Double, end: Double)]?) {
        if let segments {
            // Only counts reach the log, never a name or a word of speech.
            let purity = chunkPurity(segments: segments)
            fputs(
                "[meeting] live speaker chunk purity: \(SystemChunkPurity.summary(total: purity.total, mixed: purity.mixed))\n",
                stderr
            )
        }
        reset()
    }

    func reset() {
        isStopped = true
        namesBySegmentID = [:]
        segmentIDsByVoiceLabel = [:]
        chunkRanges = []
        grouper = Self.makeGrouper(config)
    }

    private static func label(for voice: Int) -> String {
        return "live-voice-\(voice)"
    }

    private static func makeGrouper(_ config: LiveSpeakerConfig) -> LiveSpeakerGrouper {
        return LiveSpeakerGrouper(
            groupingSimilarity: config.groupingSimilarity,
            candidateSegments: config.candidateSegments,
            candidateSeconds: config.candidateSeconds,
            maximumVoices: config.maximumVoices
        )
    }
}

// MARK: - 5. LIVE SPEAKER CHUNK ROUTING
/// Delivers one system chunk to the live views. The transcript goes out first and always under
/// `Others`, so checkpoints and the saved meeting never see a provisional name. The name follows
/// through its own display-only callback once it is known.
enum LiveSpeakerChunkRouting {
    static let remoteSpeaker = "Others"

    static func deliver(
        segments: [SpeechSegment],
        name: Task<String?, Never>?,
        onTranscribed: ([SpeechSegment], String) -> Void,
        onProvisional: ([SpeechSegment], String) -> Void
    ) async {
        onTranscribed(segments, remoteSpeaker)
        guard let name, let resolved = await name.value else { return }
        onProvisional(segments, resolved)
    }

    static func deliverUpdate(
        segments: [SpeechSegment],
        chunkID: UUID,
        update: Task<LiveSpeakerChunkUpdate?, Never>?,
        onTranscribed: ([SpeechSegment], String) -> Void,
        onProvisional: ([SpeechSegment], UUID, [LiveSpeakerNameChange]) -> Void
    ) async {
        onTranscribed(segments, remoteSpeaker)
        guard let update, let resolved = await update.value else { return }
        onProvisional(segments, chunkID, resolved.changes)
    }
}

// MARK: - 6. LIVE EMBEDDING FAILURE GATE
/// Counts failed live embeddings in a row. One failure skips only its own chunk. Three in a
/// row turn live names off for the rest of the meeting, and a success starts the count again.
struct LiveEmbeddingFailureGate: Sendable, Equatable {
    static let maximumFailuresInARow = 3

    private(set) var failuresInARow = 0
    private(set) var isClosed = false

    /// Returns true only for the failure that closes the gate, so the caller logs that once.
    mutating func recordFailure() -> Bool {
        guard !isClosed else { return false }
        failuresInARow += 1
        guard failuresInARow >= Self.maximumFailuresInARow else { return false }
        isClosed = true
        return true
    }

    mutating func recordSuccess() {
        guard !isClosed else { return }
        failuresInARow = 0
    }
}
