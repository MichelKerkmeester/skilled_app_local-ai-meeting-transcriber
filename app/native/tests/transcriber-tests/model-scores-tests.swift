// ───────────────────────────────────────────────────────────────
// MODULE: Model Scores Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Speed limits and accuracy records over invented runs and figures in a store
// of their own. Nothing here calls a service or reads a real library.
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberApp

@Suite("Model scores", .serialized)
@MainActor
struct ModelScoresTests {
    private func runs(_ count: Int, audio: Double, processing: Double) -> [ModelSpeedRun] {
        (0..<count).map { _ in ModelSpeedRun(audioSeconds: audio, processingSeconds: processing) }
    }

    @Test("no speed stands below five runs or below two minutes of audio")
    func belowTheLimit() throws {
        #expect(ModelSpeedLogic.speed([]) == nil)
        #expect(ModelSpeedLogic.speed(runs(4, audio: 60, processing: 6)) == nil)
        #expect(ModelSpeedLogic.speed(runs(5, audio: 20, processing: 2)) == nil)
        #expect(ModelSpeedLogic.notMeasuredLine([]).contains("0 of 5 runs"))
        #expect(ModelSpeedLogic.notMeasuredLine(runs(3, audio: 30, processing: 3)).contains("3 of 5 runs"))
        #expect(ModelSpeedLogic.bar(runsByModel: ["a": runs(4, audio: 60, processing: 6)], modelID: "a") == nil)
    }

    @Test("short runs do not count toward the limit")
    func shortRunsDoNotCount() throws {
        var list = runs(4, audio: 60, processing: 6)
        list += runs(20, audio: 2, processing: 0.2)
        #expect(ModelSpeedLogic.speed(list) == nil)
        #expect(ModelSpeedLogic.progress(list).qualifyingRuns == 4)
    }

    @Test("a speed shows once enough real runs stand together")
    func speedShows() throws {
        let list = runs(5, audio: 30, processing: 3)
        #expect(ModelSpeedLogic.speed(list) == 10)
        #expect(ModelSpeedLogic.bar(runsByModel: ["a": list], modelID: "a") == 100)
    }

    @Test("only the last fifty qualifying runs are used")
    func lastFiftyOnly() throws {
        var list = runs(10, audio: 30, processing: 0.3)
        list += runs(50, audio: 30, processing: 3)
        #expect(list.count == 60)
        #expect(ModelSpeedLogic.speed(list) == 10)
        #expect(ModelSpeedLogic.usedRuns(list).count == 50)
    }

    @Test("a bar is the measured speed against the fastest measured model")
    func barAgainstFastest() throws {
        let byModel = [
            "fast": runs(5, audio: 30, processing: 3),
            "half": runs(5, audio: 30, processing: 6),
            "slow": runs(5, audio: 30, processing: 12),
        ]
        #expect(ModelSpeedLogic.bar(runsByModel: byModel, modelID: "fast") == 100)
        #expect(ModelSpeedLogic.bar(runsByModel: byModel, modelID: "half") == 50)
        #expect(ModelSpeedLogic.bar(runsByModel: byModel, modelID: "slow") == 25)
        #expect(ModelSpeedLogic.bar(runsByModel: byModel, modelID: "absent") == nil)
    }

    @Test("the store keeps its runs in its own folder and a broken file starts empty")
    func storeRoundTrip() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("model-scores-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = ModelSpeedStore(directory: directory)
        #expect(store.runsByModel.isEmpty)
        for run in runs(5, audio: 30, processing: 3) {
            store.record(modelID: "fixture-model", audioSeconds: run.audioSeconds,
                         processingSeconds: run.processingSeconds)
        }
        let reread = ModelSpeedStore(directory: directory)
        #expect(reread.runsByModel["fixture-model"]?.count == 5)
        #expect(ModelSpeedLogic.speed(reread.runsByModel["fixture-model"] ?? []) == 10)
        try Data("not json".utf8).write(to: reread.fileURL)
        #expect(ModelSpeedStore(directory: directory).runsByModel.isEmpty)
        try FileManager.default.removeItem(at: directory)
        #expect(ModelSpeedStore(directory: directory).runsByModel.isEmpty)
    }

    private func fixtureRecord(wer: Double = 5.4, testSet: String = "LibriSpeech test-clean",
                        variant: String? = nil) -> ModelAccuracyRecord {
        ModelAccuracyRecord(
            modelID: BackendOption.parakeetUnified.model,
            variant: variant ?? BackendOption.parakeetUnified.model,
            wordErrorRate: wer,
            measures: "Word error rate",
            testSet: testSet,
            language: "en",
            sourceName: "Fixture model card",
            sourceAddress: "https://example.test/model-card",
            dateRead: "2026-01-01")
    }

    @Test("a complete record draws its bar only in the reference set")
    func referenceSetBars() throws {
        let record = fixtureRecord()
        #expect(record.isComplete)
        #expect(record.isCatalogModel)
        #expect(ModelAccuracyLogic.barValue(of: record) == 95)
        #expect(ModelAccuracyLogic.barValue(of: fixtureRecord(wer: 30)) == 70)
        let other = fixtureRecord(testSet: "Another published set")
        #expect(other.isComplete)
        #expect(ModelAccuracyLogic.barValue(of: other) == nil)
        #expect(other.sourceLine.contains("Another published set"))
        #expect(other.sourceLine.contains("Fixture model card"))
        #expect(other.sourceLine.contains("5.4%"))
    }

    @Test("a record with an empty field is never used")
    func incompleteRecords() throws {
        let base = fixtureRecord()
        let broken = [
            ModelAccuracyRecord(modelID: "", variant: base.variant, wordErrorRate: base.wordErrorRate,
                                  measures: base.measures, testSet: base.testSet, language: base.language,
                                  sourceName: base.sourceName, sourceAddress: base.sourceAddress,
                                  dateRead: base.dateRead),
            ModelAccuracyRecord(modelID: base.modelID, variant: "", wordErrorRate: base.wordErrorRate,
                                  measures: base.measures, testSet: base.testSet, language: base.language,
                                  sourceName: base.sourceName, sourceAddress: base.sourceAddress,
                                  dateRead: base.dateRead),
            ModelAccuracyRecord(modelID: base.modelID, variant: base.variant, wordErrorRate: base.wordErrorRate,
                                  measures: "", testSet: base.testSet, language: base.language,
                                  sourceName: base.sourceName, sourceAddress: base.sourceAddress,
                                  dateRead: base.dateRead),
            ModelAccuracyRecord(modelID: base.modelID, variant: base.variant, wordErrorRate: base.wordErrorRate,
                                  measures: base.measures, testSet: "", language: base.language,
                                  sourceName: base.sourceName, sourceAddress: base.sourceAddress,
                                  dateRead: base.dateRead),
            ModelAccuracyRecord(modelID: base.modelID, variant: base.variant, wordErrorRate: base.wordErrorRate,
                                  measures: base.measures, testSet: base.testSet, language: "",
                                  sourceName: base.sourceName, sourceAddress: base.sourceAddress,
                                  dateRead: base.dateRead),
            ModelAccuracyRecord(modelID: base.modelID, variant: base.variant, wordErrorRate: base.wordErrorRate,
                                  measures: base.measures, testSet: base.testSet, language: base.language,
                                  sourceName: "", sourceAddress: base.sourceAddress, dateRead: base.dateRead),
            ModelAccuracyRecord(modelID: base.modelID, variant: base.variant, wordErrorRate: base.wordErrorRate,
                                  measures: base.measures, testSet: base.testSet, language: base.language,
                                  sourceName: base.sourceName, sourceAddress: "fixture", dateRead: base.dateRead),
            ModelAccuracyRecord(modelID: base.modelID, variant: base.variant, wordErrorRate: base.wordErrorRate,
                                  measures: base.measures, testSet: base.testSet, language: base.language,
                                  sourceName: base.sourceName, sourceAddress: base.sourceAddress, dateRead: ""),
        ]
        for item in broken {
            #expect(!item.isComplete)
            #expect(ModelAccuracyLogic.record(forModelID: base.modelID, variant: base.variant, in: [item]) == nil)
            #expect(ModelAccuracyLogic.barValue(of: item) == nil)
        }
    }

    @Test("a variant never borrows the record of a sibling")
    func variantNeverBorrows() throws {
        let sibling = fixtureRecord(variant: BackendOption.parakeetMultilingual.model)
        #expect(ModelAccuracyLogic.record(forModelID: BackendOption.parakeetUnified.model,
                                          variant: BackendOption.parakeetUnified.model,
                                          in: [sibling]) == nil)
        #expect(ModelAccuracyLogic.record(forModelID: BackendOption.parakeetUnified.model,
                                          variant: BackendOption.parakeetMultilingual.model,
                                          in: [sibling]) == sibling)
    }

    @Test("every published record is complete and names a catalog model")
    func publishedRecordsHold() throws {
        for item in ModelAccuracyCatalog.published {
            #expect(item.isComplete)
            #expect(item.isCatalogModel)
        }
        let bogus = ModelAccuracyRecord(
            modelID: "fixture-not-a-model", variant: "fixture-not-a-model", wordErrorRate: 5,
            measures: "Word error rate", testSet: "LibriSpeech test-clean", language: "en",
            sourceName: "Fixture model card", sourceAddress: "https://example.test/model-card",
            dateRead: "2026-01-01")
        #expect(!bogus.isCatalogModel)
    }

    @Test("no drawn value stands without a run list or a record behind it")
    func noInventedValues() throws {
        let byModel = ["fixture-model": runs(5, audio: 30, processing: 3)]
        #expect(ModelSpeedLogic.bar(runsByModel: byModel, modelID: "fixture-other") == nil)
        #expect(ModelAccuracyLogic.barValue(forModelID: "fixture-other", in: [fixtureRecord()]) == nil)
        #expect(ModelAccuracyLogic.record(forModelID: BackendOption.parakeetUnified.model,
                                          variant: BackendOption.parakeetUnified.model,
                                          in: [fixtureRecord()]) == fixtureRecord())
    }
}
