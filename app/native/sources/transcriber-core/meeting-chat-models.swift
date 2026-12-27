// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Chat Models
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

public enum MeetingChatSelection: Codable, Equatable, Sendable {
    case all
    case folder(Int64)
    case meetings([Int64])
}

public struct MeetingChatScope: Codable, Equatable, Sendable {
    public var selection: MeetingChatSelection
    public var startDate: Date?
    public var endDateExclusive: Date?
    /// True when the date range is the moving last 30 days rather than two fixed dates, so a
    /// remembered scope rebases onto the day it is read on. Optional so scopes stored before it
    /// existed decode as a fixed range.
    public var isLast30Days: Bool? = nil
    public init(selection: MeetingChatSelection = .all, startDate: Date? = nil, endDateExclusive: Date? = nil, isLast30Days: Bool? = nil) {
        self.selection = selection; self.startDate = startDate; self.endDateExclusive = endDateExclusive
        self.isLast30Days = isLast30Days
    }
}

public enum MeetingChatTurnState: String, Codable, Sendable {
    case finding, writing, completed, failed, stopped, interrupted, sourceDeleted
    public var isPending: Bool { self == .finding || self == .writing }
}

/// Whether a line taken from an answer still waits for its decision in the note.
/// A kept or discarded line stays on its turn so the answer never offers it twice
/// in the same state, and a fresh press replaces it with a new pending line.
public enum MeetingChatSuggestionState: String, Codable, Sendable {
    case pending, kept, discarded
}

/// One line from a finished answer that waits outside the note text until the
/// person keeps or discards it. It stands on the turn it came from, so deleting
/// the chat takes it, and the note reads it only through the pending query.
public struct MeetingChatSuggestion: Codable, Equatable, Sendable {
    public var turnID: UUID
    public var meetingID: Int64
    public var text: String
    /// The kind the answer itself named, such as Risk. Missing when it named none,
    /// and never invented by the app.
    public var kind: String? = nil
    /// The clock label of the source passage, such as "06:52". Missing without a timed source.
    public var timestamp: String? = nil
    /// The seconds of that label in the recording, for the time link a kept line carries.
    public var sourceSeconds: Int? = nil
    public var state: MeetingChatSuggestionState
    public init(turnID: UUID, meetingID: Int64, text: String, kind: String? = nil,
                timestamp: String? = nil, sourceSeconds: Int? = nil, state: MeetingChatSuggestionState) {
        self.turnID = turnID; self.meetingID = meetingID; self.text = text; self.kind = kind
        self.timestamp = timestamp; self.sourceSeconds = sourceSeconds; self.state = state
    }
}

public enum MeetingChatSourceKind: String, Codable, Sendable {
    case transcript, manualNotes, generatedNotes, title
    public var label: String {
        switch self { case .title: "Meeting title"; case .transcript: "Transcript"; case .manualNotes: "Written notes"; case .generatedNotes: "Generated notes" }
    }
}

public struct MeetingChatTextRange: Codable, Equatable, Sendable {
    public var location: Int
    public var length: Int
    public init(location: Int, length: Int) { self.location = location; self.length = length }
    public var nsRange: NSRange { NSRange(location: location, length: length) }
}

public struct MeetingChatDependency: Codable, Equatable, Hashable, Sendable {
    public var meetingID: Int64
    public var revision: String
    public init(meetingID: Int64, revision: String) { self.meetingID = meetingID; self.revision = revision }
}

public struct MeetingChatCitation: Codable, Equatable, Identifiable, Sendable {
    public var id: String { sourceKey }
    public var sourceKey: String
    public var meetingID: Int64
    public var title: String
    public var startDate: Date
    public var kind: MeetingChatSourceKind
    public var excerpt: String
    public var range: MeetingChatTextRange
    public var timestamp: String?
    public var revision: String
    public init(sourceKey: String, meetingID: Int64, title: String, startDate: Date, kind: MeetingChatSourceKind,
                excerpt: String, range: MeetingChatTextRange, timestamp: String? = nil, revision: String) {
        self.sourceKey = sourceKey; self.meetingID = meetingID; self.title = title; self.startDate = startDate
        self.kind = kind; self.excerpt = excerpt; self.range = range; self.timestamp = timestamp; self.revision = revision
    }
}

/// The settings one chat keeps over the chat default: which model answers, how hard it thinks,
/// how freely it writes, standing instructions and whether it may search the library. Every
/// field is optional, and a missing field falls through to the chat default and then to the
/// meeting summary settings, so a chat stores only what was changed in it. Sessions keep it in
/// their JSON body, so older rows decode with no settings and need no table change.
public struct MeetingChatSettings: Codable, Equatable, Sendable {
    public var backend: String?
    public var model: String?
    public var reasoningEffort: String?
    public var creativity: String?
    public var instructions: String?
    public var searchesLibrary: Bool?

    public init(backend: String? = nil, model: String? = nil, reasoningEffort: String? = nil,
                creativity: String? = nil, instructions: String? = nil, searchesLibrary: Bool? = nil) {
        self.backend = backend; self.model = model; self.reasoningEffort = reasoningEffort
        self.creativity = creativity; self.instructions = instructions; self.searchesLibrary = searchesLibrary
    }

    /// True when nothing is set, so a reset can store no settings at all.
    public var isEmpty: Bool { self == MeetingChatSettings() }

    /// This record's fields over `base`: each set field wins, each missing one falls through.
    public func over(_ base: MeetingChatSettings?) -> MeetingChatSettings {
        guard let base else { return self }
        return MeetingChatSettings(
            backend: backend ?? base.backend,
            model: backend == nil ? (model ?? base.model) : model,
            reasoningEffort: reasoningEffort ?? base.reasoningEffort,
            creativity: creativity ?? base.creativity,
            instructions: instructions ?? base.instructions,
            searchesLibrary: searchesLibrary ?? base.searchesLibrary)
    }
}

public struct MeetingChatSession: Codable, Identifiable, Sendable {
    public var id: UUID
    public var title: String
    public var scope: MeetingChatScope
    public var createdAt: Date
    public var updatedAt: Date
    public var contextStartOrdinal: Int
    /// The meeting this thread originated from; independent of its current retrieval scope.
    /// Hydrated from normalized membership so deletion never leaves a dangling anchor.
    public var anchorMeetingID: Int64? = nil
    /// Nil denotes a legacy title, conservatively preserved as user-authored.
    public var allowsRequestedMeetingDiscovery: Bool? = nil
    public var titleIsAutomatic: Bool? = nil
    public var generatedTitleTurnID: UUID? = nil
    public var rollingSummary: MeetingChatRollingSummary? = nil
    public var fileAttachments: [ChatFileReference]? = nil
    /// Nil for a chat that follows the chat default in every field.
    public var settings: MeetingChatSettings? = nil
}

public struct MeetingChatTurn: Codable, Identifiable, Sendable {
    public var id: UUID
    public var sessionID: UUID
    public var ordinal: Int
    public var question: String
    public var scope: MeetingChatScope
    public var state: MeetingChatTurnState
    public var originalAnswer: String?
    public var editableDraft: String?
    public var citations: [MeetingChatCitation]
    public var provider: String
    public var model: String
    public var error: String?
    public var coverage: MeetingChatCoverage?
    public var isDraft: Bool = false
    public var attemptID: UUID?
    public var scopeLabel: String?
    public var fileAttachments: [ChatFileReference]? = nil
    public var fileDependencies: [ChatFileReference]? = nil
    public var composerScopeAtSend: MeetingChatScope? = nil
    public var skillTitle: String? = nil
    public var skillRecentMeetingScope: MeetingChatScope? = nil
    public var documentCoverage: [ChatDocumentCoverage]? = nil
    /// Up to two follow-up questions the model returned with the answer. Missing on answers
    /// written before the field existed, which draw no follow-ups.
    public var followUps: [String]? = nil
    /// The steps the answer really ran, stored when it finished. Missing on older answers and
    /// on answers still running, whose steps come from the live activities instead.
    public var steps: [MeetingChatStep]? = nil
    /// When the question was sent. Missing on turns stored before the field existed, which
    /// draw no time over their messages.
    public var askedAt: Date? = nil
    /// When the answer finished. Missing while an answer streams and on older turns.
    public var answeredAt: Date? = nil
    /// The kind the answer named for itself, such as Risk. Missing on answers written
    /// before the field existed and on answers that named none.
    public var answerKind: String? = nil
    /// The line this answer offered to a note and whether it was kept or discarded.
    /// Missing on turns stored before the field existed, which decode with none.
    public var suggestion: MeetingChatSuggestion? = nil
}

/// One step an answer ran: a search, a read or the writing itself, with the state it ended in.
public struct MeetingChatStep: Codable, Equatable, Sendable {
    public enum State: String, Codable, Sendable {
        case done, running, failed
    }
    public var title: String
    public var detail: String?
    public var state: State
    public init(title: String, detail: String? = nil, state: State) {
        self.title = title; self.detail = detail; self.state = state
    }
}

public struct MeetingChatCoverage: Codable, Equatable, Sendable {
    public var eligibleMeetingCount: Int
    public var evidenceMeetingCount: Int
    public var isPartialRecap: Bool
    public init(eligibleMeetingCount: Int, evidenceMeetingCount: Int, isPartialRecap: Bool) {
        self.eligibleMeetingCount = eligibleMeetingCount; self.evidenceMeetingCount = evidenceMeetingCount
        self.isPartialRecap = isPartialRecap
    }
}

public struct MeetingChatSourceSnapshot: Codable, Sendable {
    public var meetingID: Int64
    public var title: String
    public var startDate: Date
    public var folderID: Int64?
    public var transcript: String
    public var manualNotes: String
    public var generatedNotes: String
    public var participantNames: [String]
    public var revision: String
}

public enum MeetingChatError: Error, LocalizedError {
    case missingSession, invalidResponse, sourceChanged, questionTooLong, promptTooLarge
    public var errorDescription: String? {
        switch self {
        case .missingSession: "This chat is no longer available."
        case .invalidResponse: "The answer did not include usable meeting references. Please retry."
        case .sourceChanged: "A source meeting changed while the answer was being written. Please retry."
        case .questionTooLong: "Keep your question within 2,000 characters."
        case .promptTooLarge: "This context is too large. Choose fewer meetings or start a new chat."
        }
    }
}

public struct MeetingChatSourceChoice: Identifiable, Sendable {
    public let id: Int64
    public let title: String
    public let startDate: Date
    public let folderID: Int64?
    /// The saved recording length in seconds, or nil when the meeting has none. A source can
    /// only offer Play from a place in a recording that exists.
    public var meetingLengthSeconds: Double? = nil
    public init(id: Int64, title: String, startDate: Date, folderID: Int64?, meetingLengthSeconds: Double? = nil) {
        self.id = id; self.title = title; self.startDate = startDate; self.folderID = folderID
        self.meetingLengthSeconds = meetingLengthSeconds
    }
}

/// A shared history representation keeps selection and provider budgets identical.
/// Historical source markers are intentionally removed; they are not current evidence.
public enum MeetingChatHistory {
    public static func promptBlock(_ turn: MeetingChatTurn) -> String {
        let answer = (turn.originalAnswer ?? "").replacingOccurrences(of: #"\[\[[^\]]+\]\]"#, with: "", options: .regularExpression)
        return "Question: \(turn.question)\nPrior assistant reply (conversation context, not source evidence): \(answer)"
    }
}

/// Derived conversation memory. Fingerprints bind it to the exact completed prefix,
/// while dependencies preserve meeting deletion and source-revision invalidation.
public struct MeetingChatRollingSummary: Codable, Sendable {
    public let text: String
    public let throughOrdinal: Int
    public let coveredTurnFingerprints: [String: String]
    public let dependencies: [MeetingChatDependency]
}
