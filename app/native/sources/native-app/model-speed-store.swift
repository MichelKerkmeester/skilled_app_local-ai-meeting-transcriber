// ───────────────────────────────────────────────────────────────
// MODULE: Model Speed Store
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Observation

// MARK: - 1. RUN
/// One finished transcription on this Mac, as two durations and nothing else.
/// The file holds no text, title or path, so a run time reveals no meeting.
struct ModelSpeedRun: Codable, Equatable, Sendable {
    let audioSeconds: Double
    let processingSeconds: Double
}

// MARK: - 2. LIMITS AND SPEED
/// The bar a speed must clear before a speed shows: a few short runs swing too
/// much to compare, so five runs of at least three seconds and two minutes of
/// audio together are the least that speaks for a model.
enum ModelSpeedLogic {
    static let minimumRunAudioSeconds = 3.0
    static let minimumRunCount = 5
    static let minimumTotalAudioSeconds = 120.0
    static let maximumRunsUsed = 50

    /// What the runs of one model prove so far, speed included once it shows.
    struct Progress: Equatable {
        let qualifyingRuns: Int
        let audioSeconds: Double
        let speed: Double?
    }

    /// The runs long enough to count, in the order they finished.
    static func qualifying(_ runs: [ModelSpeedRun]) -> [ModelSpeedRun] {
        runs.filter {
            $0.audioSeconds >= minimumRunAudioSeconds && $0.processingSeconds > 0
                && $0.audioSeconds.isFinite && $0.processingSeconds.isFinite
        }
    }

    /// The runs a speed is worked out over: the last fifty that count.
    static func usedRuns(_ runs: [ModelSpeedRun]) -> [ModelSpeedRun] {
        Array(qualifying(runs).suffix(maximumRunsUsed))
    }

    static func progress(_ runs: [ModelSpeedRun]) -> Progress {
        let used = usedRuns(runs)
        let audio = used.reduce(0) { $0 + $1.audioSeconds }
        let processing = used.reduce(0) { $0 + $1.processingSeconds }
        let speed = used.count >= minimumRunCount && audio >= minimumTotalAudioSeconds && processing > 0
            ? audio / processing : nil
        return Progress(qualifyingRuns: used.count, audioSeconds: audio, speed: speed)
    }

    /// Seconds of audio per second of transcription, or nil below the limit.
    static func speed(_ runs: [ModelSpeedRun]) -> Double? {
        progress(runs).speed
    }

    /// The bar of one model against the fastest measured model on this Mac, from
    /// 0 to 100. Nil where the model has no speed of its own yet.
    static func bar(runsByModel: [String: [ModelSpeedRun]], modelID: String) -> Int? {
        guard let own = speed(runsByModel[modelID] ?? []) else { return nil }
        guard let fastest = runsByModel.values.compactMap(speed).max(), fastest > 0 else { return nil }
        let value = Int((own / fastest * 100).rounded())
        return min(100, max(0, value))
    }

    /// The pane line for a model below the limit, naming what is still missing.
    static func notMeasuredLine(_ runs: [ModelSpeedRun]) -> String {
        let progress = progress(runs)
        var line = "Not measured yet · \(progress.qualifyingRuns) of \(minimumRunCount) runs"
        if progress.audioSeconds < minimumTotalAudioSeconds {
            line += " · \(minutesText(progress.audioSeconds)) of 2 minutes of audio"
        }
        return line
    }

    private static func minutesText(_ seconds: Double) -> String {
        let minutes = seconds / 60
        let text = String(format: "%.1f", minutes)
        return text.hasSuffix(".0") ? String(text.dropLast(2)) : text
    }
}

// MARK: - 3. STORE
/// The measured run times of every model, kept in one small file beside the
/// settings and read back whole. A missing or broken file starts empty, so a
/// lost store costs bars, never a meeting.
@MainActor
@Observable
final class ModelSpeedStore {
    static let shared = ModelSpeedStore(directory: AppIdentity.supportDirectoryURL)

    private(set) var runsByModel: [String: [ModelSpeedRun]]
    let directory: URL

    init(directory: URL, runsByModel: [String: [ModelSpeedRun]]? = nil) {
        self.directory = directory
        self.runsByModel = runsByModel ?? Self.load(directory: directory)
    }

    /// The file the runs live in. Its keys are model ids and its values are
    /// durations, so the file content says nothing about any meeting.
    var fileURL: URL {
        directory.appendingPathComponent("model-speed-runs.json")
    }

    /// Keeps one finished run, trimming each model to the runs a speed reads.
    func record(modelID: String, audioSeconds: Double, processingSeconds: Double) {
        guard audioSeconds > 0, processingSeconds > 0,
              audioSeconds.isFinite, processingSeconds.isFinite else { return }
        var runs = runsByModel[modelID] ?? []
        runs.append(ModelSpeedRun(audioSeconds: audioSeconds, processingSeconds: processingSeconds))
        runs = Array(runs.suffix(ModelSpeedLogic.maximumRunsUsed))
        runsByModel[modelID] = runs
        save()
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(runsByModel) else { return }
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try? data.write(to: fileURL, options: .atomic)
    }

    static func load(directory: URL) -> [String: [ModelSpeedRun]] {
        let url = directory.appendingPathComponent("model-speed-runs.json")
        guard let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([String: [ModelSpeedRun]].self, from: data) else { return [:] }
        return decoded
    }
}
