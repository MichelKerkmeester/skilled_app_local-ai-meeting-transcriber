// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Audio Cleanup
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import TranscriberCore

// MARK: - 1. RETENTION
/// How long meeting audio is kept before the clean up may remove it. Off is the state every
/// install starts in, and a stored time removes nothing until a person confirmed that same
/// time in the dialog.
enum MeetingAudioCleanupRetention: String, Codable, CaseIterable, Sendable {
    case off
    case days30 = "30"
    case days90 = "90"
    case days180 = "180"
    case year = "365"

    var label: String {
        switch self {
        case .off: return "Off"
        case .days30: return "30 days"
        case .days90: return "90 days"
        case .days180: return "180 days"
        case .year: return "1 year"
        }
    }

    /// The kept time in days. Nil keeps everything, so the shortest real time stays 30 days.
    var days: Int? {
        switch self {
        case .off: return nil
        case .days30: return 30
        case .days90: return 90
        case .days180: return 180
        case .year: return 365
        }
    }

    /// Whether switching to this time needs the confirmation dialog first. Turning on and
    /// shortening ask, because both can only remove more. Turning off and keeping longer do
    /// not ask, because neither can remove a file the old time kept.
    func needsConfirmation(from current: MeetingAudioCleanupRetention) -> Bool {
        guard let newDays = days else { return false }
        guard let currentDays = current.days else { return true }
        return newDays < currentDays
    }
}

/// The stored and confirmed times after a change that needs no dialog. Turning off clears the
/// confirmation. Keeping the audio longer moves a confirmed time with it, because a longer
/// time can only keep more audio. Every other change leaves the confirmed time alone, so a
/// stored time nobody confirmed in the dialog still removes nothing.
enum MeetingAudioCleanupRetentionChange {
    static func apply(
        newValue: MeetingAudioCleanupRetention,
        stored: MeetingAudioCleanupRetention,
        confirmed: MeetingAudioCleanupRetention?
    ) -> (stored: MeetingAudioCleanupRetention, confirmed: MeetingAudioCleanupRetention?) {
        if newValue == .off { return (newValue, nil) }
        guard confirmed == stored, let storedDays = stored.days, let newDays = newValue.days, newDays > storedDays else {
            return (newValue, confirmed)
        }
        return (newValue, newValue)
    }
}

/// The stored, confirmed and counted choice as one value. The run thread reads the live
/// value at every recheck, so a choice made during a run counts before the next removal
/// instead of after the run ends.
struct MeetingAudioCleanupChoice: Equatable, Sendable {
    var stored: MeetingAudioCleanupRetention
    var confirmed: MeetingAudioCleanupRetention?
    var allowUnmarked: Bool
    var countedResolvedPaths: Set<String>?

    var isOff: Bool { stored.days == nil }

    /// Whether this choice would remove more than the choice a run began with. An off
    /// choice removes nothing, so it widens nothing. A wider choice never widens a run
    /// under way, because the files it adds were never counted for that run. A counted
    /// bound widens when it admits a path the first bound held back or drops the bound
    /// altogether.
    func removesMoreThan(_ initial: MeetingAudioCleanupChoice) -> Bool {
        guard stored.days != nil else { return false }
        if let days = stored.days, let initialDays = initial.stored.days, days < initialDays { return true }
        if stored.days != nil, initial.stored.days == nil { return true }
        if allowUnmarked, !initial.allowUnmarked { return true }
        if countedResolvedPaths == nil, initial.countedResolvedPaths != nil { return true }
        if let live = countedResolvedPaths, let bound = initial.countedResolvedPaths,
           !live.isSubset(of: bound) { return true }
        return false
    }
}

/// The live choice in a thread safe cell. The main actor writes it in the same step as the
/// config, so the run thread sees a new choice without touching main actor state.
final class MeetingAudioCleanupChoiceStore: @unchecked Sendable {
    private let lock = NSLock()
    private var choice: MeetingAudioCleanupChoice

    init(_ choice: MeetingAudioCleanupChoice) {
        self.choice = choice
    }

    func read() -> MeetingAudioCleanupChoice {
        lock.withLock { choice }
    }

    func write(_ choice: MeetingAudioCleanupChoice) {
        lock.withLock { self.choice = choice }
    }
}

/// Whether a finished run may clear the counted bound in the config. Only the bound the
/// run began with may go, because a confirmation during the run owns the bound it stored.
enum MeetingAudioCleanupCountedBound {
    static func shouldClear(current: Set<String>?, runBeganWith: Set<String>?) -> Bool {
        guard let runBeganWith else { return false }
        return current == runBeganWith
    }
}

/// The meetings using their audio, readable from the run thread while the main actor starts
/// and ends each use. A reader registers before it opens the recording and releases when it
/// lets go. A removal claim is granted only while no reader holds the meeting and no keep
/// write for it is under way, and the claim itself counts as busy until the removal attempt
/// ends.
final class MeetingAudioCleanupBusyRegistry: @unchecked Sendable {
    private let lock = NSLock()
    private var counts: [Int64: Int] = [:]
    private var claims: [Int64: Int] = [:]
    private var keepWrites: [Int64: Int] = [:]
    private var legacyBusyIDs: Set<Int64> = []

    func acquire(_ meetingID: Int64) {
        lock.withLock { counts[meetingID, default: 0] += 1 }
    }

    func release(_ meetingID: Int64) {
        lock.withLock {
            guard let count = counts[meetingID] else { return }
            if count <= 1 { counts.removeValue(forKey: meetingID) } else { counts[meetingID] = count - 1 }
        }
    }

    /// The busy meetings the main actor reads from its own state, copied in before a run so
    /// the run thread sees them without touching main actor state.
    func setLegacyBusyMeetingIDs(_ ids: Set<Int64>) {
        lock.withLock { legacyBusyIDs = ids }
    }

    func busyMeetingIDs() -> Set<Int64> {
        lock.withLock { Set(counts.keys).union(claims.keys).union(legacyBusyIDs) }
    }

    /// The meetings a reader holds, without removal claims. The run claims a file before
    /// its recheck, so the recheck reads this set and its own claim never reads as a use
    /// of the file. A reader that registers after the claim still stands here.
    func readerBusyMeetingIDs() -> Set<Int64> {
        lock.withLock { Set(counts.keys).union(legacyBusyIDs) }
    }

    /// Whether a reader registered for one of the meetings after its claim was granted.
    /// The recheck snapshot can predate such a reader, so the run asks again here right
    /// before the unlink.
    func hasRegisteredReader(meetingIDs: [Int64]) -> Bool {
        lock.withLock { meetingIDs.contains { counts[$0] != nil } }
    }

    /// Marks a keep write of one meeting as under way. False means a removal claim stands
    /// for the meeting, so the write must answer that it came too late. A claim in turn
    /// fails while a keep write stands, because the choice must land before the recheck
    /// that reads the store or miss the removal altogether.
    func beginKeepWrite(_ meetingID: Int64) -> Bool {
        lock.withLock {
            guard claims[meetingID] == nil else { return false }
            keepWrites[meetingID, default: 0] += 1
            return true
        }
    }

    func endKeepWrite(_ meetingID: Int64) {
        lock.withLock {
            guard let count = keepWrites[meetingID] else { return }
            if count <= 1 { keepWrites.removeValue(forKey: meetingID) } else { keepWrites[meetingID] = count - 1 }
        }
    }

    /// Claims the removal of one file for every meeting that names it. False keeps the file,
    /// because a reader holds a naming meeting or a keep write for one is under way.
    func claimRemoval(meetingIDs: [Int64]) -> Bool {
        lock.withLock {
            guard meetingIDs.allSatisfy({ counts[$0] == nil && claims[$0] == nil && keepWrites[$0] == nil }) else { return false }
            for meetingID in meetingIDs { claims[meetingID, default: 0] += 1 }
            return true
        }
    }

    func releaseRemovalClaim(meetingIDs: [Int64]) {
        lock.withLock {
            for meetingID in meetingIDs {
                guard let count = claims[meetingID] else { continue }
                if count <= 1 { claims.removeValue(forKey: meetingID) } else { claims[meetingID] = count - 1 }
            }
        }
    }
}

/// One use of a meeting's recording. It registers when it is made and lets go when its last
/// owner drops it, so a reader that ends in any way never leaves the meeting busy.
final class MeetingAudioHold: Sendable {
    private let registry: MeetingAudioCleanupBusyRegistry
    private let meetingID: Int64

    init(registry: MeetingAudioCleanupBusyRegistry, meetingID: Int64) {
        self.registry = registry
        self.meetingID = meetingID
        registry.acquire(meetingID)
    }

    deinit {
        registry.release(meetingID)
    }
}

/// Applies one keep choice. The shown state changes only after the store holds the choice,
/// so a refused write leaves the meetings marked as they were. Keeping a meeting whose
/// removal is claimed refuses before the write, because a kept state over a removed file
/// would tell the person the audio stays when it is gone. False is the answer that the
/// choice came too late for this removal.
enum MeetingAudioCleanupKeepChoice {
    static func apply(
        id: Int64,
        keep: Bool,
        current: Set<Int64>,
        busyRegistry: MeetingAudioCleanupBusyRegistry? = nil,
        write: (Int64, Bool) throws -> Void
    ) -> (ids: Set<Int64>, saved: Bool) {
        // The gate stands for the whole write. Ending it at the write alone would let a
        // claim land between the gate check and the store holding the choice.
        var gateHeld = false
        defer {
            if gateHeld, let busyRegistry { busyRegistry.endKeepWrite(id) }
        }
        if keep, let busyRegistry {
            guard busyRegistry.beginKeepWrite(id) else { return (current, false) }
            gateHeld = true
        }
        do { try write(id, keep) } catch { return (current, false) }
        var ids = current
        if keep { ids.insert(id) } else { ids.remove(id) }
        return (ids, true)
    }
}

/// Marks a transcript with a known gap. A refused gap write clears the mark instead, because
/// an unchecked meeting stays while a stale clear mark would let its audio go. False means
/// the store refused both writes, so no reading of the library can steer the clean up yet.
enum MeetingAudioCleanupGapMarker {
    static func markGap(
        id: Int64,
        write: (Int64, MeetingAudioGapState?) throws -> Void
    ) -> Bool {
        do {
            try write(id, .gap)
            return true
        } catch {
            do {
                try write(id, nil)
                return true
            } catch {
                return false
            }
        }
    }
}

// MARK: - 2. FILE FACTS
/// What the disk says about one stored recording path. A missing or unreadable value keeps
/// the file, because doubt is the only safe answer before a removal that cannot be undone.
struct MeetingAudioCleanupFileFacts: Equatable, Sendable {
    var exists = false
    var isRegularFile = false
    var sizeBytes: Int64 = 0
    var modifiedAt: Date? = nil
    var hasRecoveryBeside = false

    /// Reads the facts of one path from the real folder. A path that cannot be read reports
    /// nothing, which the plan treats as a reason to keep the file.
    static func live(path: String) -> MeetingAudioCleanupFileFacts {
        var facts = MeetingAudioCleanupFileFacts()
        facts.hasRecoveryBeside = FileManager.default.fileExists(
            atPath: path + MeetingRecordingRecoveryReference.suffix)
        guard let values = try? URL(fileURLWithPath: path).resourceValues(
            forKeys: [.isRegularFileKey, .fileSizeKey, .contentModificationDateKey]) else { return facts }
        facts.exists = true
        facts.isRegularFile = values.isRegularFile ?? false
        facts.sizeBytes = Int64(values.fileSize ?? 0)
        facts.modifiedAt = values.contentModificationDate
        return facts
    }
}

// MARK: - 3. GUARDS
/// Why a file was kept. Every guard of the plan names the one that held it back, so a person
/// reading the result can see which condition stood between the file and removal.
enum MeetingAudioCleanupGuard: String, Equatable, Sendable {
    case retentionOff
    case confirmedMismatch
    case clockBeforeLastRun
    case folderIsALink
    case outsideFolder
    case inVideosFolder
    case fileMissing
    case notARegularFile
    case recoveryBeside
    case resumeSnapshot
    case meetingNotCompleted
    case transcriptEmpty
    case knownGap
    case gapUnchecked
    case keepAudio
    case inUse
    case dateMissingOrTooNew
    case notCountedByDialog
}

/// One file that passed every guard, with each meeting that names it. The guards hold for
/// every naming meeting, because a file shared by a split belongs to all of them.
struct MeetingAudioCleanupRemovalCandidate: Equatable, Sendable {
    /// The meeting id and the path exactly as that meeting stored it.
    let naming: [(meetingID: Int64, storedPath: String)]
    let resolvedPath: String
    let sizeBytes: Int64
    let modifiedAt: Date?

    static func == (lhs: MeetingAudioCleanupRemovalCandidate, right: MeetingAudioCleanupRemovalCandidate) -> Bool {
        lhs.resolvedPath == right.resolvedPath
            && lhs.sizeBytes == right.sizeBytes
            && lhs.modifiedAt == right.modifiedAt
            && lhs.naming.count == right.naming.count
            && zip(lhs.naming, right.naming).allSatisfy { pair in
                pair.0.meetingID == pair.1.meetingID && pair.0.storedPath == pair.1.storedPath
            }
    }
}

/// One file the guards kept, with the first guard that held it. The checks run in a fixed
/// order, so the reason always names the earliest blocker.
struct MeetingAudioCleanupKeptFile: Equatable, Sendable {
    let path: String
    let guardHeard: MeetingAudioCleanupGuard
}

/// The files to remove and the files kept with their guards. The dialog preview and the run
/// read the same plan, so what the dialog counted is what a run may remove.
struct MeetingAudioCleanupPlan: Equatable, Sendable {
    var removals: [MeetingAudioCleanupRemovalCandidate] = []
    var kept: [MeetingAudioCleanupKeptFile] = []

    var removalMeetingIDs: Set<Int64> { Set(removals.flatMap { $0.naming.map(\.meetingID) }) }
    var removalBytes: Int64 { removals.reduce(0) { $0 + $1.sizeBytes } }
}

// MARK: - 4. PLAN
/// The pure plan over the library, the folder and the clock. It reads nothing itself: the
/// caller hands in the meetings, the busy set and a facts reader, which keeps every guard
/// testable against a temporary folder and a fixed clock.
enum MeetingAudioCleanupPlanner {
    static func makePlan(
        meetings: [DictationStore.MeetingAudioCleanupMeetingSource],
        folderURL: URL,
        now: Date,
        lastRunAt: Date?,
        stored: MeetingAudioCleanupRetention,
        confirmed: MeetingAudioCleanupRetention?,
        allowUnmarked: Bool,
        busyMeetingIDs: Set<Int64>,
        resumeSnapshotPaths: Set<String>,
        countedResolvedPaths: Set<String>?,
        facts: (String) -> MeetingAudioCleanupFileFacts
    ) -> MeetingAudioCleanupPlan {
        let resolvedFolder = folderURL.resolvingSymlinksInPath().path
        // The recordings folder itself must stand where the app put it. A link there points the
        // clean up at a place the library does not own, so doubt keeps every file.
        let folderPath = folderURL.path.hasSuffix("/") ? String(folderURL.path.dropLast()) : folderURL.path
        // A folder whose link state cannot be read keeps every file, because doubt is the
        // only safe answer before a removal that cannot be undone.
        let folderIsALink = ((try? URL(fileURLWithPath: folderPath)
            .resourceValues(forKeys: [.isSymbolicLinkKey]))?.isSymbolicLink) ?? true
        var byResolvedPath: [String: (storedPaths: Set<String>, meetings: [DictationStore.MeetingAudioCleanupMeetingSource])] = [:]
        var storedPathsByMeetingPath: [String: [String]] = [:]
        for meeting in meetings {
            for path in meeting.recordingPaths where !path.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                let resolved = URL(fileURLWithPath: path).resolvingSymlinksInPath().path
                var entry = byResolvedPath[resolved] ?? (storedPaths: [], meetings: [])
                entry.storedPaths.insert(path)
                if !entry.meetings.contains(where: { $0.id == meeting.id }) {
                    entry.meetings.append(meeting)
                }
                byResolvedPath[resolved] = entry
                // One meeting can name the same file by two stored paths. Both paths keep
                // a naming entry, so each stored path gets its removal record.
                let key = "\(meeting.id)|\(resolved)"
                if !storedPathsByMeetingPath[key, default: []].contains(path) {
                    storedPathsByMeetingPath[key, default: []].append(path)
                }
            }
        }

        var plan = MeetingAudioCleanupPlan()
        for resolvedPath in byResolvedPath.keys.sorted() {
            guard let entry = byResolvedPath[resolvedPath] else { continue }
            // The size and dates come from the resolved path. A recovery file beside the
            // resolved path or beside any stored path of the entry keeps the file, because
            // one stored path can reach the file through a link and miss the recovery file
            // that stands beside the file itself.
            var entryFacts = facts(resolvedPath)
            for storedPath in entry.storedPaths.sorted() where storedPath != resolvedPath {
                if facts(storedPath).hasRecoveryBeside { entryFacts.hasRecoveryBeside = true }
            }
            if let block = globalBlock(stored: stored, confirmed: confirmed, lastRunAt: lastRunAt, now: now) {
                plan.kept.append(MeetingAudioCleanupKeptFile(path: resolvedPath, guardHeard: block))
                continue
            }
            if let block = folderBlock(resolvedPath: resolvedPath, resolvedFolder: resolvedFolder,
                                       folderIsALink: folderIsALink, facts: entryFacts) {
                plan.kept.append(MeetingAudioCleanupKeptFile(path: resolvedPath, guardHeard: block))
                continue
            }
            if entry.storedPaths.contains(where: { resumeSnapshotPaths.contains($0) }) {
                plan.kept.append(MeetingAudioCleanupKeptFile(path: resolvedPath, guardHeard: .resumeSnapshot))
                continue
            }
            if let block = meetingsBlock(entry.meetings, facts: entryFacts, stored: stored, now: now,
                                         allowUnmarked: allowUnmarked, busyMeetingIDs: busyMeetingIDs) {
                plan.kept.append(MeetingAudioCleanupKeptFile(path: resolvedPath, guardHeard: block))
                continue
            }
            if let countedResolvedPaths, !countedResolvedPaths.contains(resolvedPath) {
                plan.kept.append(MeetingAudioCleanupKeptFile(path: resolvedPath, guardHeard: .notCountedByDialog))
                continue
            }
            let naming = entry.meetings.flatMap { meeting -> [(meetingID: Int64, storedPath: String)] in
                (storedPathsByMeetingPath["\(meeting.id)|\(resolvedPath)"] ?? [])
                    .map { (meetingID: meeting.id, storedPath: $0) }
            }.sorted {
                if $0.meetingID != $1.meetingID { return $0.meetingID < $1.meetingID }
                return $0.storedPath < $1.storedPath
            }
            plan.removals.append(MeetingAudioCleanupRemovalCandidate(
                naming: naming, resolvedPath: resolvedPath, sizeBytes: entryFacts.sizeBytes, modifiedAt: entryFacts.modifiedAt))
        }
        return plan
    }

    /// The guards that span the whole run. A stopped or unconfirmed clean up and a clock that
    /// moved backwards keep every file before any meeting is looked at.
    private static func globalBlock(stored: MeetingAudioCleanupRetention,
                                    confirmed: MeetingAudioCleanupRetention?,
                                    lastRunAt: Date?, now: Date) -> MeetingAudioCleanupGuard? {
        if stored.days == nil { return .retentionOff }
        if confirmed != stored { return .confirmedMismatch }
        if let lastRunAt, now < lastRunAt { return .clockBeforeLastRun }
        return nil
    }

    /// The guards on the place and kind of the file. Links inside the folder are resolved before
    /// this check, so a link out of the recordings folder reads as outside it, and the videos
    /// shelf of screen recordings is never inside the meeting audio the clean up may take. The
    /// folder itself as a link keeps every file, because the place is then not the app's own.
    private static func folderBlock(resolvedPath: String, resolvedFolder: String, folderIsALink: Bool,
                                    facts: MeetingAudioCleanupFileFacts) -> MeetingAudioCleanupGuard? {
        if folderIsALink { return .folderIsALink }
        let prefix = resolvedFolder.hasSuffix("/") ? resolvedFolder : resolvedFolder + "/"
        guard resolvedPath.hasPrefix(prefix) else { return .outsideFolder }
        let remainder = String(resolvedPath.dropFirst(prefix.count))
        if remainder == "videos" || remainder.hasPrefix("videos/") { return .inVideosFolder }
        if !facts.exists { return .fileMissing }
        if !facts.isRegularFile { return .notARegularFile }
        if facts.hasRecoveryBeside { return .recoveryBeside }
        return nil
    }

    /// The guards on every meeting that names the file. One meeting that still needs its audio
    /// keeps the file for all of them.
    private static func meetingsBlock(
        _ meetings: [DictationStore.MeetingAudioCleanupMeetingSource],
        facts: MeetingAudioCleanupFileFacts,
        stored: MeetingAudioCleanupRetention,
        now: Date,
        allowUnmarked: Bool,
        busyMeetingIDs: Set<Int64>
    ) -> MeetingAudioCleanupGuard? {
        guard let days = stored.days else { return .retentionOff }
        let requiredAge = TimeInterval(days) * 86_400
        for meeting in meetings {
            if meeting.status != .completed { return .meetingNotCompleted }
            if !meeting.hasTranscriptText { return .transcriptEmpty }
            if meeting.gapState == .gap { return .knownGap }
            if meeting.gapState == nil && !allowUnmarked { return .gapUnchecked }
            if meeting.keepAudio { return .keepAudio }
            if busyMeetingIDs.contains(meeting.id) { return .inUse }
            guard let endedAt = meeting.endedAt, let modifiedAt = facts.modifiedAt else {
                return .dateMissingOrTooNew
            }
            // The later of the two dates counts, so a wrong date on either one alone can only
            // ever keep a file, never remove one early.
            if now.timeIntervalSince(max(endedAt, modifiedAt)) < requiredAge { return .dateMissingOrTooNew }
        }
        return nil
    }

    /// The numbers the dialog shows before a person confirms. The unmarked counts come from a
    /// second plan that allows unchecked meetings, so the box in the dialog names exactly the
    /// meetings it would add.
    static func preview(
        meetings: [DictationStore.MeetingAudioCleanupMeetingSource],
        folderURL: URL,
        now: Date,
        retention: MeetingAudioCleanupRetention,
        allowUnmarked: Bool,
        busyMeetingIDs: Set<Int64>,
        resumeSnapshotPaths: Set<String>,
        facts: (String) -> MeetingAudioCleanupFileFacts
    ) -> MeetingAudioCleanupPreview {
        let counted = makePlan(meetings: meetings, folderURL: folderURL, now: now, lastRunAt: nil,
                               stored: retention, confirmed: retention, allowUnmarked: allowUnmarked,
                               busyMeetingIDs: busyMeetingIDs, resumeSnapshotPaths: resumeSnapshotPaths,
                               countedResolvedPaths: nil, facts: facts)
        let withUnmarked = allowUnmarked ? counted : makePlan(
            meetings: meetings, folderURL: folderURL, now: now, lastRunAt: nil,
            stored: retention, confirmed: retention, allowUnmarked: true,
            busyMeetingIDs: busyMeetingIDs, resumeSnapshotPaths: resumeSnapshotPaths,
            countedResolvedPaths: nil, facts: facts)
        let extraMeetings = withUnmarked.removalMeetingIDs.subtracting(counted.removalMeetingIDs)
        let oldestEndedAt = counted.removals.flatMap { $0.naming.map(\.meetingID) }
            .compactMap { id in meetings.first { $0.id == id }?.endedAt }
            .min()
        return MeetingAudioCleanupPreview(
            removalMeetingCount: counted.removalMeetingIDs.count,
            removalFileCount: counted.removals.count,
            removalBytes: counted.removalBytes,
            oldestEndedAt: oldestEndedAt,
            unmarkedMeetingCount: extraMeetings.count,
            unmarkedBytes: withUnmarked.removals
                .filter { !$0.naming.map(\.meetingID).allSatisfy { counted.removalMeetingIDs.contains($0) } }
                .reduce(0) { $0 + $1.sizeBytes })
    }
}

// MARK: - 5. PREVIEW AND PENDING REMOVALS
/// What the confirmation dialog says before it asks. Counts, sizes and the oldest date, with
/// the unchecked older meetings counted apart for the box that offers them.
struct MeetingAudioCleanupPreview: Equatable, Sendable {
    var removalMeetingCount = 0
    var removalFileCount = 0
    var removalBytes: Int64 = 0
    var oldestEndedAt: Date? = nil
    var unmarkedMeetingCount = 0
    var unmarkedBytes: Int64 = 0
    /// The library or a resume snapshot could not be read, so the counts say nothing. The
    /// dialog names this state and offers no confirmation, because an unreadable library
    /// must never read as a library with nothing old enough to delete.
    var couldNotReadLibrary = false

    var isEmpty: Bool { removalFileCount == 0 }
}

/// Reads the library and the resume snapshots for the dialog counts. Both reads throw, so a
/// failure reaches the caller instead of becoming an empty count that a confirmation could
/// store and a later run could outgrow.
enum MeetingAudioCleanupCounting {
    static func preview(
        meetingsProvider: () throws -> [DictationStore.MeetingAudioCleanupMeetingSource],
        resumePathsProvider: () throws -> Set<String>,
        folderURL: URL,
        now: Date,
        retention: MeetingAudioCleanupRetention,
        includeUnmarked: Bool,
        busyMeetingIDs: Set<Int64>
    ) throws -> MeetingAudioCleanupPreview {
        let meetings = try meetingsProvider()
        let resumePaths = try resumePathsProvider()
        return MeetingAudioCleanupPlanner.preview(
            meetings: meetings, folderURL: folderURL, now: now, retention: retention,
            allowUnmarked: includeUnmarked, busyMeetingIDs: busyMeetingIDs,
            resumeSnapshotPaths: resumePaths, facts: MeetingAudioCleanupFileFacts.live)
    }

    static func countedPaths(
        meetingsProvider: () throws -> [DictationStore.MeetingAudioCleanupMeetingSource],
        resumePathsProvider: () throws -> Set<String>,
        folderURL: URL,
        now: Date,
        retention: MeetingAudioCleanupRetention,
        includeUnmarked: Bool,
        busyMeetingIDs: Set<Int64>
    ) throws -> [String] {
        let meetings = try meetingsProvider()
        let resumePaths = try resumePathsProvider()
        let plan = MeetingAudioCleanupPlanner.makePlan(
            meetings: meetings, folderURL: folderURL, now: now, lastRunAt: nil,
            stored: retention, confirmed: retention, allowUnmarked: includeUnmarked,
            busyMeetingIDs: busyMeetingIDs, resumeSnapshotPaths: resumePaths,
            countedResolvedPaths: nil, facts: MeetingAudioCleanupFileFacts.live)
        return plan.removals.map(\.resolvedPath)
    }
}

/// One removal written down before the file goes. A quit between the removal and its record
/// leaves this entry behind, and the next run records the missing file from it.
struct MeetingAudioCleanupPendingRemoval: Codable, Equatable, Sendable {
    var resolvedPath: String
    var meetingIDs: [Int64]
    /// Every stored path a meeting named for the file, keyed by the meeting id as text.
    /// A meeting can name one file by two stored paths, and each path owes its own record.
    var storedPathsByMeeting: [String: [String]]
    var sizeBytes: Int64
    var removedAt: Date

    /// The records this removal writes once the file is gone.
    var records: [(meetingID: Int64, storedPath: String)] {
        meetingIDs.flatMap { id in
            (storedPathsByMeeting[String(id)] ?? []).map { (meetingID: id, storedPath: $0) }
        }
    }
}

extension MeetingAudioCleanupPendingRemoval {
    private enum CodingKeys: String, CodingKey {
        case resolvedPath
        case meetingIDs
        case storedPathsByMeeting
        case sizeBytes
        case removedAt
    }

    /// Reads a journal shape with one path per meeting, so its values read as one path each.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        resolvedPath = try container.decode(String.self, forKey: .resolvedPath)
        meetingIDs = try container.decode([Int64].self, forKey: .meetingIDs)
        if let multiPath = try? container.decode([String: [String]].self, forKey: .storedPathsByMeeting) {
            storedPathsByMeeting = multiPath
        } else {
            let singlePath = try container.decode([String: String].self, forKey: .storedPathsByMeeting)
            storedPathsByMeeting = singlePath.mapValues { [$0] }
        }
        sizeBytes = try container.decode(Int64.self, forKey: .sizeBytes)
        removedAt = try container.decode(Date.self, forKey: .removedAt)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(resolvedPath, forKey: .resolvedPath)
        try container.encode(meetingIDs, forKey: .meetingIDs)
        try container.encode(storedPathsByMeeting, forKey: .storedPathsByMeeting)
        try container.encode(sizeBytes, forKey: .sizeBytes)
        try container.encode(removedAt, forKey: .removedAt)
    }
}

// MARK: - 6. RUNNER
/// The outcome of one run, in counts and sizes only. No title or path leaves the run.
struct MeetingAudioCleanupRunResult: Equatable, Sendable {
    var removedFileCount = 0
    var removedBytes: Int64 = 0
    var failedFileCount = 0
    var keptBackCount = 0
    var remainingPending: [MeetingAudioCleanupPendingRemoval] = []
}

/// Lets one clean up run go at a time. A caller that arrives during a run waits for it and
/// then runs with the choice in the config at that point, so two runs never write the same
/// journal or clear each other's counted bound. Ownership passes straight to the longest
/// waiting caller when a run releases.
actor MeetingAudioCleanupRunCoordinator {
    private var busy = false
    private var waiters: [CheckedContinuation<Void, Never>] = []
    private(set) var queuedWaiters = 0

    func acquire() async {
        if !busy {
            busy = true
            return
        }
        queuedWaiters += 1
        await withCheckedContinuation { waiters.append($0) }
        queuedWaiters -= 1
    }

    func release() {
        guard !waiters.isEmpty else {
            busy = false
            return
        }
        waiters.removeFirst().resume()
    }
}

/// Applies a plan. Everything it touches arrives as an argument: the folder, the clock, the
/// file removal, the record writer and the meetings. Nothing falls back to the real library,
/// so a test hands it a temporary folder and its own store.
struct MeetingAudioCleanupRunner {
    let folderURL: URL
    let meetingsProvider: () throws -> [DictationStore.MeetingAudioCleanupMeetingSource]
    let busyProvider: () -> Set<Int64>
    let resumePathsProvider: () throws -> Set<String>
    /// The choice the run began with. A live choice that removes more than this one ends
    /// the run, because the wider choice owes its own run with its own counted bound.
    let initialChoice: MeetingAudioCleanupChoice
    /// The live choice, read at every recheck. Off ends the run before the next removal.
    /// A longer time or an unticked box counts from the next file on.
    let choiceProvider: () -> MeetingAudioCleanupChoice
    let now: () -> Date
    let lastRunAt: Date?
    let facts: (String) -> MeetingAudioCleanupFileFacts
    let removeFile: (URL) throws -> Void
    let removeWaveform: (URL) -> Void
    let recordRemoval: (Int64, String, Date, Int64) throws -> Void
    /// Writes the journal before any file goes. A refused write stops the run, because a
    /// crash after a removal with no journal would leave the file gone and unrecorded.
    let persistPending: ([MeetingAudioCleanupPendingRemoval]) throws -> Void
    /// The live busy set the removal claim reads. Nil plans and removes without a claim.
    let busyRegistry: MeetingAudioCleanupBusyRegistry?
    /// Entries a reconciliation could not settle, carried into this run journal.
    var reconciledPending: [MeetingAudioCleanupPendingRemoval] = []

    /// Whether the recordings folder itself can be read and stands where the app put it. A
    /// folder that is missing, unreadable or a link proves nothing about the files in it.
    private var recordingsFolderReadablyStands: Bool {
        let values = try? folderURL.resourceValues(forKeys: [.isSymbolicLinkKey, .isDirectoryKey])
        guard values?.isSymbolicLink == false, values?.isDirectory == true else { return false }
        return (try? FileManager.default.contentsOfDirectory(atPath: folderURL.path)) != nil
    }

    /// Records the removals of a run that stopped between removing a file and writing its
    /// record. A pending file that is gone gets its record, but only while the folder
    /// itself can be read and is no link. Otherwise every entry stays pending, because a
    /// folder that cannot be read makes its files look gone when they are still there. A
    /// pending file that is still there also stays pending and is retried by the plan.
    func reconcilePending(_ pending: [MeetingAudioCleanupPendingRemoval]) -> [MeetingAudioCleanupPendingRemoval] {
        guard recordingsFolderReadablyStands else { return pending }
        let resolvedFolder = folderURL.resolvingSymlinksInPath().path
        let folderPrefix = resolvedFolder.hasSuffix("/") ? resolvedFolder : resolvedFolder + "/"
        var remaining: [MeetingAudioCleanupPendingRemoval] = []
        for entry in pending {
            guard entry.resolvedPath.hasPrefix(folderPrefix) else {
                remaining.append(entry)
                continue
            }
            let fileFacts = facts(entry.resolvedPath)
            if fileFacts.exists {
                remaining.append(entry)
                continue
            }
            var recorded = true
            for record in entry.records {
                do {
                    try recordRemoval(record.meetingID, record.storedPath, entry.removedAt, entry.sizeBytes)
                } catch {
                    recorded = false
                }
            }
            if !recorded { remaining.append(entry) }
        }
        return remaining
    }

    /// Removes the planned files. Each file is planned again right before its removal, and
    /// the removal claims every naming meeting in the busy registry before that recheck, so
    /// a keep choice made after the claim answers that it came too late and a reader that
    /// registers after the claim keeps the file at the last check before the unlink. Every
    /// recheck reads the live choice. Off or a choice that removes more than the run began
    /// with ends the run before the next removal, and the next run follows the wider
    /// choice. A failed removal writes no record and stays pending for the next run.
    func run() throws -> MeetingAudioCleanupRunResult {
        let runDate = now()
        let meetings = try meetingsProvider()
        let plan = try buildPlan(meetings: meetings, choice: initialChoice)
        var remainingPending = plan.removals.map { candidate in
            var storedPathsByMeeting: [String: [String]] = [:]
            var meetingIDs: [Int64] = []
            for naming in candidate.naming {
                storedPathsByMeeting[String(naming.meetingID), default: []].append(naming.storedPath)
                if !meetingIDs.contains(naming.meetingID) { meetingIDs.append(naming.meetingID) }
            }
            return MeetingAudioCleanupPendingRemoval(
                resolvedPath: candidate.resolvedPath,
                meetingIDs: meetingIDs,
                storedPathsByMeeting: storedPathsByMeeting,
                sizeBytes: candidate.sizeBytes,
                removedAt: runDate)
        }
        for entry in reconciledPending where !remainingPending.contains(where: { $0.resolvedPath == entry.resolvedPath }) {
            remainingPending.append(entry)
        }
        try persistPending(remainingPending)

        var result = MeetingAudioCleanupRunResult()
        for index in plan.removals.indices {
            let candidate = plan.removals[index]
            let namingIDs = candidate.naming.map(\.meetingID)
            func releaseClaim(_ claimed: Bool) {
                if claimed { busyRegistry?.releaseRemovalClaim(meetingIDs: namingIDs) }
            }
            func keepBack(_ claimed: Bool) {
                releaseClaim(claimed)
                result.keptBackCount += 1
                remainingPending.removeAll { $0.resolvedPath == candidate.resolvedPath }
            }
            func stopRun(_ claimed: Bool) {
                releaseClaim(claimed)
                let unprocessed = Set(plan.removals[index...].map(\.resolvedPath))
                remainingPending.removeAll { unprocessed.contains($0.resolvedPath) }
                result.keptBackCount += plan.removals.count - index
            }

            let liveChoice = choiceProvider()
            if liveChoice.isOff || liveChoice.removesMoreThan(initialChoice) {
                stopRun(false)
                break
            }
            var claimed = false
            if let busyRegistry {
                guard busyRegistry.claimRemoval(meetingIDs: namingIDs) else {
                    keepBack(false)
                    continue
                }
                claimed = true
            }
            let rechecked: MeetingAudioCleanupPlan
            do {
                rechecked = try buildPlan(meetings: try meetingsProvider(), choice: liveChoice)
            } catch {
                releaseClaim(claimed)
                throw error
            }
            guard rechecked.removals.contains(where: { $0.resolvedPath == candidate.resolvedPath }) else {
                keepBack(claimed)
                continue
            }
            if let busyRegistry, busyRegistry.hasRegisteredReader(meetingIDs: namingIDs) {
                keepBack(claimed)
                continue
            }
            let choiceBeforeRemoval = choiceProvider()
            if choiceBeforeRemoval.isOff || choiceBeforeRemoval.removesMoreThan(initialChoice) {
                stopRun(claimed)
                break
            }
            let url = URL(fileURLWithPath: candidate.resolvedPath)
            do {
                try removeFile(url)
            } catch {
                releaseClaim(claimed)
                result.failedFileCount += 1
                continue
            }
            removeWaveform(url)
            var recordFailed = false
            for naming in candidate.naming {
                do {
                    try recordRemoval(naming.meetingID, naming.storedPath, runDate, candidate.sizeBytes)
                } catch {
                    recordFailed = true
                }
            }
            releaseClaim(claimed)
            if recordFailed {
                // The file is gone but its record is not written. The pending entry stays, and
                // the next run records the missing file from it instead of removing anything.
                result.failedFileCount += 1
                continue
            }
            result.removedFileCount += 1
            result.removedBytes += candidate.sizeBytes
            remainingPending.removeAll { $0.resolvedPath == candidate.resolvedPath }
        }
        result.remainingPending = remainingPending
        // The records already stand in the store, so a refused final journal write only
        // leaves stale entries that the next reconciliation settles without a second record.
        try? persistPending(remainingPending)
        return result
    }

    /// A resume snapshot read that fails stops the run, because planning on with no snapshots
    /// could remove a file a snapshot still names.
    private func buildPlan(meetings: [DictationStore.MeetingAudioCleanupMeetingSource],
                           choice: MeetingAudioCleanupChoice) throws -> MeetingAudioCleanupPlan {
        let resumePaths = try resumePathsProvider()
        return MeetingAudioCleanupPlanner.makePlan(
            meetings: meetings, folderURL: folderURL, now: now(), lastRunAt: lastRunAt,
            stored: choice.stored, confirmed: choice.confirmed, allowUnmarked: choice.allowUnmarked,
            busyMeetingIDs: busyProvider(), resumeSnapshotPaths: resumePaths,
            countedResolvedPaths: choice.countedResolvedPaths, facts: facts)
    }
}

// MARK: - 7. RUNTIME GATE
/// Whether automatic runs may start in this process. A test process and a picture run never
/// start the launch run or the daily timer, so no test can touch the real library by itself.
enum MeetingAudioCleanupRuntimeGate {
    static func automaticRunsAllowed(environment: [String: String], isTestHostBundle: Bool) -> Bool {
        if isTestHostBundle { return false }
        if environment["XCTestConfigurationFilePath"] != nil { return false }
        if environment["TRANSCRIBER_SCREENSHOT_RENDER"] == "1" { return false }
        return true
    }

    static var automaticRunsAllowedHere: Bool {
        let bundleIsTestHost = Bundle.main.bundleURL.pathExtension == "xctest"
            || NSClassFromString("XCTestCase") != nil
        return automaticRunsAllowed(environment: ProcessInfo.processInfo.environment,
                                      isTestHostBundle: bundleIsTestHost)
    }
}
