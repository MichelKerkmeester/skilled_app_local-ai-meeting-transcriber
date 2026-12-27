// ───────────────────────────────────────────────────────────────
// MODULE: Models Jobs
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import TranscriberCore

// MARK: - 1. JOBS
/// The four jobs a model can do, in the order the page draws them. Each job
/// reads and writes its own stored choice, so changing one leaves the rest.
enum ModelsJob: String, CaseIterable, Identifiable, Hashable {
    case meetings
    case dictation
    case summaries
    case liveCaptions

    var id: String { rawValue }

    var title: String {
        switch self {
        case .meetings: return "Meetings"
        case .dictation: return "Dictation"
        case .summaries: return "Summaries"
        case .liveCaptions: return "Live captions"
        }
    }

    var help: String {
        switch self {
        case .meetings: return "Transcribe recorded meetings"
        case .dictation: return "Type as you speak"
        case .summaries: return "Write notes after each meeting"
        case .liveCaptions: return "Show words as people speak"
        }
    }

    /// The last column of the table, named for the job the card holds.
    var actionColumnTitle: String { "For \(usePhrase)" }

    /// The job in a sentence, lower case as the sentence needs it.
    var usePhrase: String {
        switch self {
        case .meetings: return "meetings"
        case .dictation: return "dictation"
        case .summaries: return "summaries"
        case .liveCaptions: return "live captions"
        }
    }

    /// The title of the button that gives a model to this job.
    var useTitle: String { "Use for \(usePhrase)" }
}

// MARK: - 2. STORED CHOICES
/// What the settings hold for each job, read whole so the page can say which
/// model each job uses and what a switch would change before it changes it.
struct ModelsJobSnapshot: Equatable {
    /// The final transcript model as its stored id, hosted or local.
    let meetingsModelID: String
    let meetingsLabel: String
    /// The dictation backend as its model id, or the hosted file model.
    let dictationModelID: String
    let dictationLabel: String
    let summariesProviderBackend: String
    /// The model the summary provider writes with, or the provider itself.
    let summariesLabel: String
    /// The live model as its stored id, `off` included.
    let liveModelID: String
    let liveLabel: String
    /// Whether the live model also writes the final transcript.
    let liveProducesFinalTranscript: Bool
    /// The final model a unified live model already is, where it has one.
    let liveFinalModel: MeetingFinalModel?

    /// The stored choices of one config, with a gone model kept under its
    /// stored name so the card never claims a model that is not there.
    static func from(config: AppConfig) -> ModelsJobSnapshot {
        let meetings: (id: String, label: String)
        if config.meetingFinalHostedModel == MeetingFinalModel.mistralID {
            meetings = (MeetingFinalModel.mistralID, MeetingFinalModel.mistral.label)
        } else if let option = BackendOption.resolve(backend: config.meetingTranscriptionBackend,
                                                     model: config.meetingTranscriptionModel) {
            meetings = (MeetingFinalModel.id(for: option), option.label)
        } else {
            meetings = ("\(config.meetingTranscriptionBackend):\(config.meetingTranscriptionModel)",
                        config.meetingTranscriptionModel)
        }

        let dictation: (id: String, label: String)
        if config.resolvedDictationProvider == .mistral {
            dictation = (MistralTranscription.fileModel, MistralTranscription.fileModelLabel)
        } else if let option = BackendOption.resolve(backend: config.sttBackend, model: config.sttModel) {
            dictation = (option.model, option.label)
        } else {
            dictation = (config.sttModel, config.sttModel)
        }

        let provider = MeetingSummaryBackendOption.resolved(config.meetingSummaryBackend)
        let summaryModel = config[keyPath: provider.modelKeyPath]
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let live = config.defaultMeetingLiveModel

        return ModelsJobSnapshot(
            meetingsModelID: meetings.id,
            meetingsLabel: meetings.label,
            dictationModelID: dictation.id,
            dictationLabel: dictation.label,
            summariesProviderBackend: provider.backend,
            summariesLabel: summaryModel.isEmpty ? provider.label : summaryModel,
            liveModelID: live.id,
            liveLabel: live.label,
            liveProducesFinalTranscript: live.producesFinalTranscript,
            liveFinalModel: live.unifiedFinalModel
        )
    }

    func modelID(for job: ModelsJob) -> String {
        switch job {
        case .meetings: return meetingsModelID
        case .dictation: return dictationModelID
        case .summaries: return summariesProviderBackend
        case .liveCaptions: return liveModelID
        }
    }

    func label(for job: ModelsJob) -> String {
        switch job {
        case .meetings: return meetingsLabel
        case .dictation: return dictationLabel
        case .summaries: return summariesLabel
        case .liveCaptions: return liveLabel
        }
    }

    /// The name on the Meetings card. A live model that writes the final
    /// transcript is that transcript, whatever the Meetings choice alone says.
    var meetingsAssignedLabel: String {
        liveProducesFinalTranscript ? "Same model as live captions" : meetingsLabel
    }

    func assignedLabel(for job: ModelsJob) -> String {
        job == .meetings ? meetingsAssignedLabel : label(for: job)
    }
}

// MARK: - 3. ROWS
/// One choice of one job in its table. A row is a list entry, the Off choice
/// of live captions, or a summary service, and every entry of the present
/// list keeps its row under All models.
enum ModelsJobRow: Identifiable, Equatable {
    case entry(ModelsListEntry)
    case off
    case summary(MeetingSummaryBackendOption, modelText: String)

    var id: String {
        switch self {
        case .entry(let entry): return "entry:\(entry.id)"
        case .off: return "off"
        case .summary(let provider, _): return "summary:\(provider.backend)"
        }
    }

    var title: String {
        switch self {
        case .entry(let entry): return entry.title
        case .off: return MeetingCopy.Model.offTitle
        case .summary(let provider, let modelText):
            if provider == .gemmaMLX,
               let model = Gemma4LiteRTModel.generalPurpose.first(where: { $0.nativeChatModelID == modelText }) {
                return model.label
            }
            return modelText.isEmpty ? provider.label : modelText
        }
    }

    /// The line under the name: the maker with where the audio goes, the size
    /// waiting to arrive, or that the model is built into macOS. A hosted row
    /// has no size, so it says where the audio goes instead.
    var subtitle: String? {
        switch self {
        case .off:
            return "Text appears after each part of the conversation"
        case .summary(let provider, _):
            return provider == .gemmaMLX ? "On this Mac" : "Sends text to \(provider.label)"
        case .entry(let entry):
            let maker = entry.maker
            if case .hosted = entry.kind { return entry.disclosure ?? maker }
            if entry.option?.isSystemManaged == true {
                return [maker, "Built in"].compactMap { $0 }.joined(separator: " · ")
            }
            if entry.status.isDownloaded {
                return [maker, "On this Mac"].compactMap { $0 }.joined(separator: " · ")
            }
            let size = ModelsDownloadLogic.sizeText(entry.size)
            let place = size.isEmpty ? nil : size
            return [maker, place].compactMap { $0 }.joined(separator: " · ")
        }
    }

    /// The model a row's speed and accuracy belong to. A family row belongs to
    /// the variant in use, and a summary service belongs to none.
    var scoreModelID: String? {
        switch self {
        case .off, .summary: return nil
        case .entry(let entry):
            if let option = entry.option { return option.model }
            switch entry.kind {
            case .backend(let model), .liveBackend(let model), .comingSoon(let model),
                 .unavailableDownload(let model):
                return model
            case .hosted(let model): return model.modelID
            case .liveCaption: return MeetingLiveCaptionModelStore.modelID
            case .family, .gemma, .postProcessor, .cotypist: return nil
            }
        }
    }

    var entry: ModelsListEntry? {
        if case .entry(let entry) = self { return entry }
        return nil
    }
}

// MARK: - 4. CHOICES AND ORDER
enum ModelsJobsLogic {
    /// The rows at most four under the card: the model in use first, then the
    /// downloaded ones, then the recommended one, then the rest in catalog
    /// order. The in use row always stands among them.
    static let visibleRowLimit = 4

    /// The choices of one job from the present list entries and the summary
    /// services the app has, ordered as the table draws them.
    static func rows(entries: [ModelsListEntry], job: ModelsJob, snapshot: ModelsJobSnapshot,
                     summaryOptions: [MeetingSummaryBackendOption], config: AppConfig) -> [ModelsJobRow] {
        let rows: [ModelsJobRow]
        switch job {
        case .meetings:
            rows = entries.filter { entry in
                guard entry.category == .dictation else { return false }
                switch entry.kind {
                case .hosted(.file): return true
                case .hosted: return false
                case .backend, .family:
                    guard let option = entry.option else { return false }
                    return option.supportsMeetingTranscription
                default: return false
                }
            }.map(ModelsJobRow.entry)
        case .dictation:
            rows = entries.filter { $0.category == .dictation }.map(ModelsJobRow.entry)
        case .liveCaptions:
            rows = [ModelsJobRow.off] + entries.filter { $0.category == .streaming }.map(ModelsJobRow.entry)
        case .summaries:
            rows = summaryOptions.map { provider in
                ModelsJobRow.summary(provider, modelText: config[keyPath: provider.modelKeyPath])
            }
        }
        return ordered(rows, job: job, snapshot: snapshot)
    }

    /// The order of the table: in use, downloaded, recommended, then the rest
    /// in catalog order, with the hosted file model after the Whisper family
    /// where the catalog holds no place for it.
    static func ordered(_ rows: [ModelsJobRow], job: ModelsJob, snapshot: ModelsJobSnapshot) -> [ModelsJobRow] {
        rows.enumerated().sorted { left, right in
            let tierLeft = tier(left.element, job: job, snapshot: snapshot)
            let tierRight = tier(right.element, job: job, snapshot: snapshot)
            if tierLeft != tierRight { return tierLeft < tierRight }
            let rankLeft = catalogRank(left.element)
            let rankRight = catalogRank(right.element)
            return rankLeft != rankRight ? rankLeft < rankRight : left.offset < right.offset
        }.map(\.element)
    }

    private static func catalogRank(_ row: ModelsJobRow) -> Int {
        switch row {
        case .off: return -1
        case .summary: return .max
        case .entry(let entry):
            if case .hosted(let model) = entry.kind {
                return model == .file ? hostedFileRank : .max - 1
            }
            if let option = entry.option,
               let index = BackendOption.all.firstIndex(where: { $0.model == option.model }) { return index }
            if case .liveCaption = entry.kind { return .max - 2 }
            return .max
        }
    }

    private static var hostedFileRank: Int {
        BackendOption.all.firstIndex(where: { $0.model == BackendOption.whisperLargeTurbo.model }) ?? 0
    }

    private static func tier(_ row: ModelsJobRow, job: ModelsJob, snapshot: ModelsJobSnapshot) -> Int {
        if isInUse(row, job: job, snapshot: snapshot) { return 0 }
        if isDownloaded(row) { return 1 }
        if row.entry?.option?.recommended == true { return 2 }
        return 3
    }

    private static func isDownloaded(_ row: ModelsJobRow) -> Bool {
        switch row {
        case .off, .summary: return false
        case .entry(let entry): return entry.status.isDownloaded
        }
    }

    /// The rows the card draws before "more models" is pressed.
    static func visibleRows(_ rows: [ModelsJobRow], expanded: Bool) -> [ModelsJobRow] {
        expanded ? rows : Array(rows.prefix(visibleRowLimit))
    }

    static func moreCount(_ rows: [ModelsJobRow], expanded: Bool) -> Int {
        expanded ? 0 : max(rows.count - visibleRowLimit, 0)
    }

    /// Whether the row is the stored model of the job.
    static func isInUse(_ row: ModelsJobRow, job: ModelsJob, snapshot: ModelsJobSnapshot) -> Bool {
        switch (job, row) {
        case (.summaries, .summary(let provider, _)):
            return provider.backend == snapshot.summariesProviderBackend
        case (.liveCaptions, .off):
            return snapshot.liveModelID == MeetingLiveModel.offID
        case (.meetings, .entry(let entry)):
            return isMeetingsInUse(entry, snapshot: snapshot)
        case (.dictation, .entry(let entry)):
            return isDictationInUse(entry, snapshot: snapshot)
        case (.liveCaptions, .entry(let entry)):
            return isLiveInUse(entry, snapshot: snapshot)
        default:
            return false
        }
    }

    private static func isMeetingsInUse(_ entry: ModelsListEntry, snapshot: ModelsJobSnapshot) -> Bool {
        if snapshot.liveProducesFinalTranscript, let liveFinal = snapshot.liveFinalModel {
            return entryMatchesFinal(entry, final: liveFinal)
        }
        guard let final = MeetingFinalModel(id: snapshot.meetingsModelID) else {
            return entry.option?.model == snapshot.meetingsModelID
        }
        return entryMatchesFinal(entry, final: final)
    }

    private static func entryMatchesFinal(_ entry: ModelsListEntry, final: MeetingFinalModel) -> Bool {
        switch entry.kind {
        case .hosted(let model): return final == .mistral && model == .file
        case .family(let family):
            guard case .local(let option) = final else { return false }
            return Self.family(of: option) == family
        default:
            guard case .local(let option) = final, let entryOption = entry.option else { return false }
            return entryOption == option
        }
    }

    private static func isDictationInUse(_ entry: ModelsListEntry, snapshot: ModelsJobSnapshot) -> Bool {
        switch entry.kind {
        case .hosted(let model):
            return model == .file && snapshot.dictationModelID == MistralTranscription.fileModel
        case .family(let family):
            guard let option = BackendOption.all.first(where: { $0.model == snapshot.dictationModelID }) else { return false }
            return Self.family(of: option) == family
        default:
            return entry.option?.model == snapshot.dictationModelID && snapshot.dictationModelID != MistralTranscription.fileModel
        }
    }

    private static func isLiveInUse(_ entry: ModelsListEntry, snapshot: ModelsJobSnapshot) -> Bool {
        switch entry.kind {
        case .hosted(let model):
            return model == .realtime && snapshot.liveModelID == MeetingLiveCaptionBackend.mistralRealtime.rawValue
        case .liveCaption:
            return snapshot.liveModelID == MeetingLiveCaptionBackend.parakeetRealtimeEOU.rawValue
        case .liveBackend(let model):
            guard let option = BackendOption.all.first(where: { $0.model == model }) else { return false }
            let backend = option.isSystemManaged ? MeetingLiveCaptionBackend.appleSpeech
                : MeetingLiveCaptionBackend(rawValue: option.backend)
            return backend?.rawValue == snapshot.liveModelID
        default:
            return false
        }
    }

    /// The family a backend belongs to, as the list rows group it.
    private static func family(of option: BackendOption) -> ModelsFamily? {
        if BackendOption.parakeetFamily.contains(option) { return .parakeet }
        if BackendOption.whisperFamily.contains(option) { return .whisper }
        return BodhanModel(rawValue: option.model).map { $0.isCore ? .bodhanCore : .bodhanFlex }
    }

    /// The jobs a row already does, by their titles. A model another job uses
    /// counts as used there, so the pane can name every job it serves.
    static func usedForValue(_ row: ModelsJobRow, snapshot: ModelsJobSnapshot) -> String {
        let titles = ModelsJob.allCases.filter { isInUse(row, job: $0, snapshot: snapshot) }.map(\.title)
        return titles.isEmpty ? "Nothing yet" : titles.joined(separator: ", ")
    }

    /// The Status word of the pane for one job. A model in use for this job
    /// reads In use, a downloaded model that serves another job reads
    /// Downloaded, and a download in flight keeps the word of its state.
    static func statusWord(_ row: ModelsJobRow, job: ModelsJob, snapshot: ModelsJobSnapshot) -> String {
        switch row {
        case .off:
            return "Off"
        case .summary:
            return isInUse(row, job: job, snapshot: snapshot) ? "In use" : "Not in use"
        case .entry(let entry):
            if isInUse(row, job: job, snapshot: snapshot) { return "In use" }
            switch entry.status {
            case .downloading: return "Downloading"
            case .paused: return "Paused"
            case .failed: return "Failed"
            case .update, .activeUpdate: return "Downloaded, update available"
            case .active, .downloaded: return "Downloaded"
            case .available: return "Available"
            case .download: return "Not downloaded"
            case .incompatible: return "Not supported on this Mac"
            case .unavailable: return "Unavailable"
            case .notConnected: return "Not connected"
            case .connected, .inUse: return "Connected"
            case .privacy: return "Off in Privacy mode"
            }
        }
    }

    /// Whether the Meetings choice follows the live model, so its Use buttons
    /// must not promise a model that would not be used.
    static func meetingsBlockedByLiveCaptions(_ snapshot: ModelsJobSnapshot) -> Bool {
        snapshot.liveProducesFinalTranscript
    }

    /// The line under the pane buttons, worked out from the stored choices: it
    /// names the job that changes and the other jobs that already use the
    /// choice, where there are any.
    static func effectLine(job: ModelsJob, candidateModelID: String?, candidateName: String,
                           snapshot: ModelsJobSnapshot) -> String {
        if job == .meetings && meetingsBlockedByLiveCaptions(snapshot) {
            return "Live captions write the final transcript, so Meetings follows them. Change Live captions first."
        }
        let ownLabel = snapshot.label(for: job)
        if candidateModelID != nil, candidateModelID == snapshot.modelID(for: job) {
            return "\(ownLabel) already does this job."
        }
        let others = ModelsJob.allCases.filter { other in
            guard other != job, let candidateModelID else { return false }
            let otherID = snapshot.modelID(for: other)
            return otherID == candidateModelID
                || sameFamily(candidateModelID, otherID)
                || snapshot.label(for: other) == candidateName
        }.map(\.title)
        let name = candidateName.isEmpty ? ownLabel : candidateName
        if others.isEmpty {
            return "Switching to \(name) changes \(job.title) only."
        }
        let joined = others.joined(separator: " and ")
        return "Switching to \(name) changes \(job.title) only. \(joined) already uses \(name)."
    }

    /// Whether two model ids stand in one family row, so a job that uses any
    /// variant counts as using the family the candidate names.
    private static func sameFamily(_ first: String, _ second: String) -> Bool {
        guard let firstOption = BackendOption.all.first(where: { $0.model == first }),
              let secondOption = BackendOption.all.first(where: { $0.model == second }) else { return false }
        guard let family = Self.family(of: firstOption) else { return false }
        return Self.family(of: secondOption) == family
    }

    /// What VoiceOver reads for one row: its name, its place, its state and its scores,
    /// with the absence of a score spoken plainly where no bar stands.
    static func rowAccessibilityLabel(title: String, subtitle: String?, state: String,
                                      speedBar: Int?, accuracyBar: Int?) -> String {
        let place = subtitle.map { ", \($0)" } ?? ""
        let speed = speedBar.map { "speed \($0) out of 100" } ?? "no measured speed"
        let accuracy = accuracyBar.map { "accuracy \($0) out of 100" } ?? "no published accuracy"
        return "\(title)\(place), \(state), \(speed), \(accuracy)"
    }

    /// The word for a speed bar and an accuracy bar, from the value alone.
    static func speedWord(_ bar: Int) -> String {
        if bar >= 90 { return "Very fast" }
        if bar >= 65 { return "Fast" }
        if bar >= 35 { return "Moderate" }
        return "Slow"
    }

    static func accuracyWord(_ bar: Int) -> String {
        if bar >= 90 { return "Very high" }
        if bar >= 75 { return "High" }
        if bar >= 50 { return "Medium" }
        return "Low"
    }
}
