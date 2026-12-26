// ───────────────────────────────────────────────────────────────
// MODULE: Model Accuracy Records
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

// MARK: - 1. RECORD
/// One published accuracy figure with the source that printed it. Every field
/// names a part of the claim, so a figure without one of them proves nothing
/// and is never drawn.
struct ModelAccuracyRecord: Equatable, Sendable {
    /// The catalog model the figure belongs to, as its id in `BackendOption`.
    let modelID: String
    /// The variant the figure was measured on. A sibling variant never borrows it.
    let variant: String
    /// The published word error rate in percent, as the source printed it.
    let wordErrorRate: Double
    /// What the figure measures, in the source words.
    let measures: String
    /// The test set the figure was measured on.
    let testSet: String
    /// The language of the test set, as a code such as `en`.
    let language: String
    let sourceName: String
    /// The public address of the source.
    let sourceAddress: String
    /// The day the figure was read, as `yyyy-MM-dd`.
    let dateRead: String

    /// A record counts only when every field stands and the address is a public
    /// web address a reader can open.
    var isComplete: Bool {
        guard !modelID.trimmingCharacters(in: .whitespaces).isEmpty,
              !variant.trimmingCharacters(in: .whitespaces).isEmpty,
              wordErrorRate >= 0, wordErrorRate <= 100,
              !measures.trimmingCharacters(in: .whitespaces).isEmpty,
              !testSet.trimmingCharacters(in: .whitespaces).isEmpty,
              !language.trimmingCharacters(in: .whitespaces).isEmpty,
              !sourceName.trimmingCharacters(in: .whitespaces).isEmpty,
              !dateRead.trimmingCharacters(in: .whitespaces).isEmpty,
              let url = URL(string: sourceAddress),
              let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https",
              let host = url.host(), !host.isEmpty else { return false }
        return true
    }

    /// The accuracy bar value of the figure: the words right out of one hundred.
    var score: Int {
        min(100, max(0, Int((100 - wordErrorRate).rounded())))
    }

    /// The figure as printed percent, without a trailing zero the source did not need.
    var wordErrorRateText: String {
        let text = String(format: "%.1f", wordErrorRate)
        return (text.hasSuffix(".0") ? String(text.dropLast(2)) : text) + "%"
    }

    /// The one line a record outside the reference set stands on: its figure and
    /// its source, so a reader can judge it without a bar beside other sets.
    var sourceLine: String {
        "\(measures) \(wordErrorRateText) on \(testSet) · \(sourceName)"
    }

    /// Whether the record names a model the catalog holds today.
    var isCatalogModel: Bool {
        Self.catalogModelIDs.contains(modelID)
    }

    /// Every model id a record may name: a catalog backend, a hosted model or
    /// the live caption model.
    static var catalogModelIDs: Set<String> {
        var ids = Set(BackendOption.all.map(\.model))
        ids.formUnion(ModelsHostedModel.allCases.map(\.modelID))
        ids.insert(MeetingLiveCaptionModelStore.modelID)
        return ids
    }
}

// MARK: - 2. BARS
/// Which records draw a bar. Figures from different test sets do not compare,
/// so one reference set per language draws bars and every other record stands
/// as text with its source.
enum ModelAccuracyLogic {
    /// The one test set whose figures stand beside each other, per language.
    static let referenceTestSets: [String: String] = ["en": "LibriSpeech test-clean"]

    static func referenceTestSet(forLanguage language: String) -> String? {
        referenceTestSets[language]
    }

    /// The complete record of one model and variant, or nil where none stands.
    /// A variant never borrows the record of a sibling variant.
    static func record(forModelID modelID: String, variant: String? = nil,
                       in records: [ModelAccuracyRecord]) -> ModelAccuracyRecord? {
        let complete = records.filter { $0.isComplete && $0.modelID == modelID }
        guard let variant else { return complete.first }
        return complete.first { $0.variant == variant }
    }

    /// The bar value of a record in the reference set of its language, or nil
    /// where the record stands as text instead.
    static func barValue(of record: ModelAccuracyRecord) -> Int? {
        guard record.isComplete, let reference = referenceTestSet(forLanguage: record.language),
              record.testSet == reference else { return nil }
        return record.score
    }

    static func barValue(forModelID modelID: String, variant: String? = nil,
                         in records: [ModelAccuracyRecord]) -> Int? {
        guard let record = record(forModelID: modelID, variant: variant, in: records) else { return nil }
        return barValue(of: record)
    }
}

// MARK: - 3. CATALOG
/// The published figures the app ships. A figure joins only with its source
/// read and named, so the list stays empty until one is collected that way
/// and every model without one shows no bar.
enum ModelAccuracyCatalog {
    static let published: [ModelAccuracyRecord] = []
}
