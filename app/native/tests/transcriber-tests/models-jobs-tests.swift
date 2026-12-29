// ───────────────────────────────────────────────────────────────
// MODULE: Models Jobs Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The four job cards over invented entries and a test store of their own. No
// picture, download or real library is touched.
import AppKit
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@Suite("Models jobs", .serialized)
@MainActor
struct ModelsJobsTests {
    /// A config with a different stored model for every job.
    private func fixtureConfig() -> AppConfig {
        var config = AppConfig()
        config.sttBackend = BackendOption.parakeetUnified.backend
        config.sttModel = BackendOption.parakeetUnified.model
        config.meetingTranscriptionBackend = BackendOption.appleSpeechAnalyzer.backend
        config.meetingTranscriptionModel = BackendOption.appleSpeechAnalyzer.model
        config.meetingSummaryBackend = MeetingSummaryBackendOption.chatGPT.backend
        config.chatGPTModel = "fixture-summary-model"
        config.meetingLiveCaptionBackend = MeetingLiveCaptionBackend.parakeetRealtimeEOU.rawValue
        config.enableLiveStreamingPartials = true
        return config
    }

    private func entry(_ title: String, kind: ModelsListEntry.Kind, category: ModelsCategory = .dictation,
                       status: ModelsListStatus = .download, option: BackendOption? = nil,
                       size: String = "~100 MB") -> ModelsListEntry {
        ModelsListEntry(category: category, kind: kind, title: title, size: size, logo: nil,
                        summary: "Fixture summary", status: status, option: option)
    }

    @Test("the four cards stand in the drawn order with their help and their stored model")
    func cardOrderAndStoredModels() throws {
        let snapshot = ModelsJobSnapshot.from(config: fixtureConfig())
        #expect(ModelsJob.allCases.map(\.title) == ["Meetings", "Dictation", "Summaries", "Live captions"])
        #expect(ModelsJob.allCases.map(\.help) == [
            "Transcribe recorded meetings", "Type as you speak",
            "Write notes after each meeting", "Show words as people speak"])
        #expect(snapshot.meetingsLabel == BackendOption.appleSpeechAnalyzer.label)
        #expect(snapshot.dictationLabel == BackendOption.parakeetUnified.label)
        #expect(snapshot.summariesLabel == "fixture-summary-model")
        #expect(snapshot.liveLabel == MeetingLiveCaptionBackend.parakeetRealtimeEOU.label)
        #expect(snapshot.meetingsAssignedLabel == BackendOption.appleSpeechAnalyzer.label)
        #expect(!ModelsJobsLogic.meetingsBlockedByLiveCaptions(snapshot))
    }

    @Test("a search holds the full list open, and the cleared search lets the job cards stand")
    func searchHoldsListOpenUntilCleared() {
        #expect(ModelsPageLayout.allModelsStand(
            showsAllModels: false, queryIsEmpty: false, hasInitialSelection: false,
            previewsDetails: false, tourPointsAtRow: false))
        #expect(!ModelsPageLayout.allModelsStand(
            showsAllModels: false, queryIsEmpty: true, hasInitialSelection: false,
            previewsDetails: false, tourPointsAtRow: false))
        #expect(ModelsPageLayout.allModelsStand(
            showsAllModels: true, queryIsEmpty: true, hasInitialSelection: false,
            previewsDetails: false, tourPointsAtRow: false))
    }

    @Test("unified live captions hold the meetings card and disable its choice")
    func unifiedLiveCaptionsBlockMeetings() throws {
        var config = fixtureConfig()
        config.meetingLiveCaptionBackend = MeetingLiveCaptionBackend.appleSpeech.rawValue
        let snapshot = ModelsJobSnapshot.from(config: config)
        #expect(ModelsJobsLogic.meetingsBlockedByLiveCaptions(snapshot))
        #expect(snapshot.meetingsAssignedLabel == "Same model as live captions")
        let line = ModelsJobsLogic.effectLine(job: .meetings,
                                              candidateModelID: BackendOption.parakeetUnified.model,
                                              candidateName: "Parakeet", snapshot: snapshot)
        #expect(line.contains("Change Live captions first"))
        var nemotron = fixtureConfig()
        nemotron.meetingLiveCaptionBackend = MeetingLiveCaptionBackend.nemotron35.rawValue
        #expect(ModelsJobsLogic.meetingsBlockedByLiveCaptions(ModelsJobSnapshot.from(config: nemotron)))
    }

    @Test("the effect line names the job that changes and the job that already uses the model")
    func effectLines() throws {
        let snapshot = ModelsJobSnapshot.from(config: fixtureConfig())
        #expect(ModelsJobsLogic.effectLine(job: .meetings,
                                           candidateModelID: BackendOption.parakeetUnified.model,
                                           candidateName: "Parakeet", snapshot: snapshot)
            == "Switching to Parakeet changes Meetings only. Dictation already uses Parakeet.")
        #expect(ModelsJobsLogic.effectLine(job: .meetings,
                                           candidateModelID: BackendOption.whisperSmall.model,
                                           candidateName: "Whisper", snapshot: snapshot)
            == "Switching to Whisper changes Meetings only.")
        #expect(ModelsJobsLogic.effectLine(job: .dictation,
                                           candidateModelID: BackendOption.parakeetMultilingual.model,
                                           candidateName: "Parakeet", snapshot: snapshot)
            == "Switching to Parakeet changes Dictation only.")
    }

    @Test("rows order in use first, then downloaded, then the rest in catalog order")
    func rowOrder() throws {
        let snapshot = ModelsJobSnapshot.from(config: fixtureConfig())
        let parakeet = entry("Parakeet", kind: .family(.parakeet), status: .active, option: .parakeetUnified)
        let whisper = entry("Whisper", kind: .family(.whisper), status: .downloaded, option: .whisperSmall)
        let phonon = entry("Phonon", kind: .backend(BackendOption.phonon25.model), option: .phonon25)
        let bodhan = entry("Bodhan Core", kind: .family(.bodhanCore), option: .bodhanCore)
        let cohere = entry("Cohere", kind: .backend(BackendOption.cohereTranscribe.model), option: .cohereTranscribe)
        let medASR = entry("MedASR", kind: .backend(BackendOption.medASR.model), option: .medASR)
        let rows = ModelsJobsLogic.rows(entries: [phonon, whisper, bodhan, parakeet, cohere, medASR],
                                        job: .dictation, snapshot: snapshot, summaryOptions: [], config: fixtureConfig())
        #expect(rows.map(\.title) == ["Parakeet", "Whisper", "Phonon", "MedASR", "Cohere", "Bodhan Core"])
        #expect(rows.first.map { ModelsJobsLogic.isInUse($0, job: .dictation, snapshot: snapshot) } == true)
        #expect(ModelsJobsLogic.visibleRows(rows, expanded: false).count == 4)
        #expect(ModelsJobsLogic.moreCount(rows, expanded: false) == 2)
        #expect(ModelsJobsLogic.moreCount(rows, expanded: true) == 0)
        #expect(ModelsJobsLogic.visibleRows(rows, expanded: true).count == rows.count)
    }

    @Test("a family row counts every variant of the family as in use")
    func familyInUse() throws {
        var config = fixtureConfig()
        config.sttBackend = BackendOption.parakeetMultilingual.backend
        config.sttModel = BackendOption.parakeetMultilingual.model
        let snapshot = ModelsJobSnapshot.from(config: config)
        let row = ModelsJobRow.entry(entry("Parakeet", kind: .family(.parakeet),
                                           status: .downloaded, option: .parakeetUnified))
        #expect(ModelsJobsLogic.isInUse(row, job: .dictation, snapshot: snapshot))
    }

    @Test("meetings rows hold only models that write a final transcript, hosted included")
    func meetingsRowFilter() throws {
        let snapshot = ModelsJobSnapshot.from(config: fixtureConfig())
        let entries = [
            entry("Apple Speech", kind: .backend(BackendOption.appleSpeechAnalyzer.model),
                  status: .active, option: .appleSpeechAnalyzer),
            entry("MedASR", kind: .backend(BackendOption.medASR.model), option: .medASR),
            entry("Cohere", kind: .backend(BackendOption.cohereTranscribe.model), option: .cohereTranscribe),
            entry("Voxtral", kind: .hosted(.file), size: ""),
        ]
        let rows = ModelsJobsLogic.rows(entries: entries, job: .meetings, snapshot: snapshot,
                                        summaryOptions: [], config: fixtureConfig())
        #expect(rows.map(\.title) == ["Apple Speech", "Voxtral"])
        #expect(rows.last?.subtitle == SettingsCopy.Mistral.sendsAudio)
    }

    @Test("live captions rows hold Off and every streaming entry")
    func liveCaptionRows() throws {
        var config = fixtureConfig()
        config.enableLiveStreamingPartials = false
        let snapshot = ModelsJobSnapshot.from(config: config)
        #expect(snapshot.liveLabel == MeetingCopy.Model.offTitle)
        let entries = [
            entry("Apple Speech", kind: .liveBackend(BackendOption.appleSpeechAnalyzer.model),
                  category: .streaming, option: .appleSpeechAnalyzer),
            entry("Parakeet Live", kind: .liveCaption, category: .streaming),
        ]
        let rows = ModelsJobsLogic.rows(entries: entries, job: .liveCaptions, snapshot: snapshot,
                                        summaryOptions: [], config: fixtureConfig())
        #expect(rows.map(\.title) == [MeetingCopy.Model.offTitle, "Apple Speech", "Parakeet Live"])
        #expect(rows.first.map { ModelsJobsLogic.isInUse($0, job: .liveCaptions, snapshot: snapshot) } == true)
    }

    @Test("summaries rows list the services the app has, in use first")
    func summaryRows() throws {
        let snapshot = ModelsJobSnapshot.from(config: fixtureConfig())
        let rows = ModelsJobsLogic.rows(entries: [], job: .summaries, snapshot: snapshot,
                                        summaryOptions: MeetingSummaryBackendOption.all, config: fixtureConfig())
        #expect(rows.count == MeetingSummaryBackendOption.all.count)
        #expect(rows.first?.title == "fixture-summary-model")
        #expect(rows.first.map { ModelsJobsLogic.isInUse($0, job: .summaries, snapshot: snapshot) } == true)
        let gemmaTitle = Gemma4LiteRTModel.generalPurpose
            .first { $0.nativeChatModelID == fixtureConfig().gemmaChatModel }?.label
        #expect(rows.contains { $0.title == gemmaTitle })
    }

    @Test("every entry of the present list stays reachable through All models")
    func allModelsReachable() throws {
        let entries = [
            entry("Parakeet", kind: .family(.parakeet), option: .parakeetUnified),
            entry("Apple Speech", kind: .liveBackend(BackendOption.appleSpeechAnalyzer.model),
                  category: .streaming, option: .appleSpeechAnalyzer),
            entry("Cleanup", kind: .postProcessor("fixture-cleanup"), category: .postProcessing),
            entry("Gemma", kind: .gemma(Gemma4LiteRTModel.e2b.rawValue), category: .postProcessing),
            entry("Coming", kind: .comingSoon("fixture-soon")),
        ]
        let sections = ModelsListLogic.sections(entries, query: "", scope: nil)
        let reached = sections.flatMap(\.entries)
        #expect(reached.count == entries.count)
        #expect(Set(reached.map(\.id)) == Set(entries.map(\.id)))
        for category in ModelsCategory.allCases {
            #expect(reached.filter { $0.category == category }.map(\.id)
                == entries.filter { $0.category == category }.map(\.id))
        }
        let snapshot = ModelsJobSnapshot.from(config: fixtureConfig())
        let dictationRows = ModelsJobsLogic.rows(entries: entries, job: .dictation, snapshot: snapshot,
                                                 summaryOptions: [], config: fixtureConfig())
        #expect(dictationRows.map(\.title).contains("Parakeet"))
        #expect(dictationRows.map(\.title).contains("Coming"))
    }

    @Test("an empty job has no rows")
    func emptyJob() throws {
        let snapshot = ModelsJobSnapshot.from(config: fixtureConfig())
        #expect(ModelsJobsLogic.rows(entries: [], job: .meetings, snapshot: snapshot,
                                     summaryOptions: [], config: fixtureConfig()).isEmpty)
    }

    @Test("a long name stands whole in its row value")
    func longName() throws {
        let name = String(repeating: "Fixturemodel", count: 7)
        #expect(name.count == 84)
        let label = ModelsJobsLogic.rowAccessibilityLabel(title: name, subtitle: "Fixture maker · On this Mac",
                                                          state: "in use for Meetings",
                                                          speedBar: 90, accuracyBar: nil)
        #expect(label.contains(name))
        #expect(label.contains("speed 90 out of 100"))
        #expect(label.contains("no published accuracy"))
    }

    @Test("changing the final model leaves every other job key alone")
    func meetingsUseLeavesOtherJobs() throws {
        let fixture = try jobsFixture()
        defer { try? FileManager.default.removeItem(at: fixture.directory) }
        let controller = fixture.controller
        let before = controller.config
        controller.setDefaultFinalModel(.mistral)
        var after = controller.config
        #expect(after.meetingFinalHostedModel == MeetingFinalModel.mistralID)
        #expect(ModelsJobSnapshot.from(config: after).meetingsLabel == MistralTranscription.fileModelLabel)
        after.meetingFinalHostedModel = before.meetingFinalHostedModel
        #expect(after == before)
    }

    @Test("changing the live model leaves every other job key alone")
    func liveUseLeavesOtherJobs() throws {
        let fixture = try jobsFixture()
        defer { try? FileManager.default.removeItem(at: fixture.directory) }
        let controller = fixture.controller
        let before = controller.config
        controller.setDefaultLiveModel(.backend(.appleSpeech))
        var after = controller.config
        #expect(after.meetingLiveCaptionBackend == MeetingLiveCaptionBackend.appleSpeech.rawValue)
        #expect(after.enableLiveStreamingPartials == true)
        after.meetingLiveCaptionBackend = before.meetingLiveCaptionBackend
        after.enableLiveStreamingPartials = before.enableLiveStreamingPartials
        #expect(after == before)
    }

    @Test("changing the summary service leaves every other job key alone")
    func summaryUseLeavesOtherJobs() throws {
        let fixture = try jobsFixture()
        defer { try? FileManager.default.removeItem(at: fixture.directory) }
        let controller = fixture.controller
        let before = controller.config
        controller.selectMeetingSummaryBackend(.openAI)
        var after = controller.config
        #expect(after.meetingSummaryBackend == MeetingSummaryBackendOption.openAI.backend)
        after.meetingSummaryBackend = before.meetingSummaryBackend
        #expect(after == before)
    }

    @Test("changing the dictation model leaves the meeting and summary keys alone")
    func dictationUseLeavesOtherJobs() throws {
        let fixture = try jobsFixture()
        defer { try? FileManager.default.removeItem(at: fixture.directory) }
        let controller = fixture.controller
        let before = controller.config
        controller.selectBackend(.whisperSmall)
        var after = controller.config
        #expect(after.sttBackend == BackendOption.whisperSmall.backend)
        #expect(after.sttModel == BackendOption.whisperSmall.model)
        after.sttBackend = before.sttBackend
        after.sttModel = before.sttModel
        #expect(after.meetingTranscriptionBackend == before.meetingTranscriptionBackend)
        #expect(after.meetingTranscriptionModel == before.meetingTranscriptionModel)
        #expect(after.meetingSummaryBackend == before.meetingSummaryBackend)
        #expect(after.meetingFinalHostedModel == before.meetingFinalHostedModel)
    }

    @Test("the pane status stays true for the job on the card, and Used for names its jobs")
    func paneStatusAndUsedFor() throws {
        let snapshot = ModelsJobSnapshot.from(config: fixtureConfig())
        let parakeet = ModelsJobRow.entry(entry("Parakeet", kind: .family(.parakeet), status: .active, option: .parakeetUnified))
        #expect(ModelsJobsLogic.statusWord(parakeet, job: .meetings, snapshot: snapshot) == "Downloaded")
        #expect(ModelsJobsLogic.statusWord(parakeet, job: .dictation, snapshot: snapshot) == "In use")
        #expect(ModelsJobsLogic.usedForValue(parakeet, snapshot: snapshot) == "Dictation")
        let apple = ModelsJobRow.entry(entry("Apple Speech", kind: .backend(BackendOption.appleSpeechAnalyzer.model),
                                             status: .active, option: .appleSpeechAnalyzer))
        #expect(ModelsJobsLogic.statusWord(apple, job: .meetings, snapshot: snapshot) == "In use")
        #expect(ModelsJobsLogic.usedForValue(apple, snapshot: snapshot) == "Meetings")
        let whisper = ModelsJobRow.entry(entry("Whisper", kind: .family(.whisper), status: .downloaded, option: .whisperSmall))
        #expect(ModelsJobsLogic.statusWord(whisper, job: .meetings, snapshot: snapshot) == "Downloaded")
        #expect(ModelsJobsLogic.usedForValue(whisper, snapshot: snapshot) == "Nothing yet")
        let summary = ModelsJobRow.summary(.chatGPT, modelText: "fixture-summary-model")
        #expect(ModelsJobsLogic.statusWord(summary, job: .summaries, snapshot: snapshot) == "In use")
        #expect(ModelsJobsLogic.usedForValue(summary, snapshot: snapshot) == "Summaries")
        #expect(ModelsJobsLogic.statusWord(.off, job: .liveCaptions, snapshot: snapshot) == "Off")
        #expect(ModelsJobsLogic.usedForValue(.off, snapshot: snapshot) == "Nothing yet")
    }

    @Test("the jobs page bar stands over the cards on one edge, twelve points under its hairline")
    func pageBarFrames() async throws {
        let previousScale = TranscriberTheme.zoom.scale
        defer { TranscriberTheme.zoom.setScale(previousScale) }
        let (probe, fixture) = try await jobsProbe(preview: jobsPreview())
        defer { closeProbe(probe, fixture: fixture) }
        let title = try #require(probe.node(label: "Models"))
        // The Meetings node is the card header button, inside the card inset, so the
        // card edge stands one inset outside it.
        let card = try #require(probe.nodes.first { ($0.label ?? "").hasPrefix("Meetings,") })
        #expect(abs((card.frame.minX - TranscriberTheme.spacing16) - title.frame.minX) <= 1.5)
        let barHeight = rem(TranscriberPageGrid.pageBarHeight)
        let expected = (barHeight - title.frame.height) / 2 + rem(12)
        let cardTop = card.frame.maxY + TranscriberTheme.spacing16
        #expect(abs((title.frame.minY - cardTop) - expected) <= 2)
    }

    @Test("a table subtitle stands on one line and its row keeps the two line height")
    func rowSubtitleOneLine() async throws {
        let previousScale = TranscriberTheme.zoom.scale
        defer { TranscriberTheme.zoom.setScale(previousScale) }
        let (probe, fixture) = try await jobsProbe(preview: jobsPreview())
        defer { closeProbe(probe, fixture: fixture) }
        let row = try #require(probe.nodes.first { ($0.label ?? "").hasPrefix("Parakeet,") })
        #expect(row.frame.height <= rem(TranscriberRowHeight.twoLine.height) + rem(8))
    }

    @Test("the table head and rows start on the card title edge and end where it ends")
    func tableAlignmentFrames() async throws {
        let previousScale = TranscriberTheme.zoom.scale
        defer { TranscriberTheme.zoom.setScale(previousScale) }
        let (probe, fixture) = try await jobsProbe(preview: jobsPreview())
        defer { closeProbe(probe, fixture: fixture) }
        let card = try #require(probe.nodes.first { ($0.label ?? "").hasPrefix("Meetings,") })
        // Plain texts carry their words in the value, controls in the label.
        let head = try #require(probe.nodes.first { ($0.label ?? $0.value) == "Model" })
        let row = try #require(probe.nodes.first { ($0.label ?? "").hasPrefix("Parakeet,") })
        #expect(abs(head.frame.minX - card.frame.minX) <= 1.5)
        #expect(abs(row.frame.minX - card.frame.minX) <= 1.5)
        let use = try #require(probe.node(label: "Use Parakeet for Meetings"))
        let inUse = try #require(probe.nodes.first { ($0.label ?? $0.value) == "In use" })
        #expect(abs(use.frame.maxX - card.frame.maxX) <= 1.5)
        #expect(abs(inUse.frame.maxX - card.frame.maxX) <= 1.5)
    }

    @Test("the pane facts stand in two columns and its buttons share the foot at one width")
    func paneFootFrames() async throws {
        let previousScale = TranscriberTheme.zoom.scale
        defer { TranscriberTheme.zoom.setScale(previousScale) }
        let (probe, fixture) = try await jobsProbe(preview: jobsPreview())
        defer { closeProbe(probe, fixture: fixture) }
        let status = try #require(probe.nodes.first { ($0.label ?? $0.value ?? "").hasPrefix("Status:") })
        let size = try #require(probe.nodes.first { ($0.label ?? $0.value ?? "").hasPrefix("Size:") })
        let usedFor = try #require(probe.nodes.first { ($0.label ?? $0.value ?? "").hasPrefix("Used for:") })
        #expect(size.frame.minX > status.frame.minX + 40)
        #expect(abs(status.frame.minY - size.frame.minY) <= 2)
        #expect(abs(usedFor.frame.minX - status.frame.minX) <= 1.5)
        #expect(usedFor.frame.minY < status.frame.minY - 10)
        let use = try #require(probe.node(label: "Use for meetings"))
        let deleteButton = try #require(probe.node(label: "Delete"))
        #expect(abs(use.frame.minY - deleteButton.frame.minY) <= 1.5)
        #expect(abs(use.frame.width - deleteButton.frame.width) <= 1.5)
        #expect(abs((use.frame.minY - probe.window.frame.minY) - rem(16)) <= 2)
        let effect = try #require(probe.node(containing: "Switching to Parakeet changes Meetings only"))
        #expect(abs((effect.frame.minY - use.frame.maxY) - rem(12)) <= 2)
    }

    @Test("the Accuracy column stands only where a published figure stands")
    func accuracyColumnFrames() async throws {
        let previousScale = TranscriberTheme.zoom.scale
        defer { TranscriberTheme.zoom.setScale(previousScale) }
        let (withRecords, firstFixture) = try await jobsProbe(preview: jobsPreview())
        let headed = withRecords.nodes.filter { ($0.label ?? $0.value) == "Accuracy" }.count
        closeProbe(withRecords, fixture: firstFixture)
        #expect(headed >= 1)
        var preview = jobsPreview()
        preview.accuracyRecords = []
        let (withoutRecords, secondFixture) = try await jobsProbe(preview: preview)
        defer { closeProbe(withoutRecords, fixture: secondFixture) }
        #expect(withoutRecords.nodes.filter { ($0.label ?? $0.value) == "Accuracy" }.isEmpty)
        #expect(withoutRecords.nodes.contains { ($0.label ?? $0.value) == "Speed" })
    }

    @Test("a table without one measured speed leaves its Speed column out")
    func speedColumnFrames() async throws {
        let previousScale = TranscriberTheme.zoom.scale
        defer { TranscriberTheme.zoom.setScale(previousScale) }
        var preview = jobsPreview()
        preview.speedRuns = [:]
        let (probe, fixture) = try await jobsProbe(preview: preview)
        defer { closeProbe(probe, fixture: fixture) }
        #expect(probe.nodes.filter { ($0.label ?? $0.value) == "Speed" }.isEmpty)
    }

    private struct JobsPageHost: View {
        let controller: TranscriberController
        @State private var text = ""

        var body: some View {
            var view = ModelsView(appState: controller.appState, controller: controller)
            view.pageQuery = $text
            return view
        }
    }

    @Test("A card with a failed download names the download, not the model in use")
    func failedDownloadIsNamed() async throws {
        let id = BackendOption.whisperSmall.model
        // Whisper is not on this Mac here, or its row would read Downloaded.
        let (probe, fixture) = try await jobsProbe(preview: jobsPreview(),
                                                   onDisk: [.parakeetUnified, .appleSpeechAnalyzer]) { controller in
            let library = controller.appState.modelLibrary
            library.downloadMessages[id] = "Not enough disk space"
            library.downloadSnapshots[id] = ModelDownloadProgress(
                modelID: id, phase: .failed, currentFile: "weights.bin", completedBytes: 1, totalBytes: 2,
                currentFileCompletedBytes: 1, currentFileTotalBytes: 2, bytesPerSecond: 0,
                estimatedSecondsRemaining: nil, retryCount: 1, completedFileCount: 0, totalFileCount: 1,
                message: "Not enough disk space")
        }
        defer { closeProbe(probe, fixture: fixture) }
        #expect(probe.strings.contains { $0.contains("Whisper download failed") }, "\(probe.strings)")
    }

    private func jobsPreview() -> ModelsRenderPreview {
        func runs(ratio: Double) -> [ModelSpeedRun] {
            (0..<5).map { _ in ModelSpeedRun(audioSeconds: 30, processingSeconds: 30 / ratio) }
        }
        func record(_ modelID: String, _ wordErrorRate: Double) -> ModelAccuracyRecord {
            ModelAccuracyRecord(modelID: modelID, variant: modelID, wordErrorRate: wordErrorRate,
                                measures: "Word error rate", testSet: "LibriSpeech test-clean",
                                language: "en", sourceName: "Fixture model card",
                                sourceAddress: "https://example.test/model-card", dateRead: "2026-01-01")
        }
        return ModelsRenderPreview(
            showsAllModels: false, openJob: .meetings, jobSelectionKind: .family(.parakeet),
            speedRuns: [
                BackendOption.appleSpeechAnalyzer.model: runs(ratio: 9),
                BackendOption.parakeetUnified.model: runs(ratio: 9.5),
                BackendOption.whisperSmall.model: runs(ratio: 6.2),
                MistralTranscription.fileModel: runs(ratio: 8.4),
                BackendOption.bodhanFlexInt8.model: runs(ratio: 10),
            ],
            accuracyRecords: [
                record(BackendOption.appleSpeechAnalyzer.model, 30),
                record(BackendOption.parakeetUnified.model, 18),
                record(BackendOption.whisperSmall.model, 14),
                record(MistralTranscription.fileModel, 12),
            ])
    }

    private func jobsProbe(preview: ModelsRenderPreview,
                           onDisk: [BackendOption] = [.parakeetUnified, .whisperSmall, .appleSpeechAnalyzer],
                           prepare: (TranscriberController) -> Void = { _ in }) async throws
        -> (probe: RenderedViewProbe<AnyView>, fixture: JobsFixture) {
        let fixture = try jobsFixture(onDisk: onDisk)
        let availability = SettingsModelAvailability(
            backendIDs: Set((BackendOption.systemManaged + onDisk)
                .map { $0.backend + ":" + $0.model }))
        fixture.controller.settingsAvailabilityScan = { _ in availability }
        fixture.controller.settingsAvailabilityFolderLook = { [:] }
        fixture.controller.calendarReader = CalendarReader(availableCalendars: { [] }, upcomingEvents: { _, _, _, _ in [] })
        fixture.controller.calendarAccountStore = CalendarAccountStore(defaults: nil, initialAccounts: [])
        fixture.controller.calendarWriteConsentStore = CalendarWriteConsentStore(defaults: nil)
        fixture.controller.syncAppState()
        fixture.controller.appState.settingsModelAvailability = availability
        fixture.controller.appState.modelLibrary.reconcile(availability)
        prepare(fixture.controller)
        TranscriberTheme.zoom.set(.actualSize)
        TranscriberTheme.zoom.setScale(1)
        let host = JobsPageHost(controller: fixture.controller)
            .environment(\.modelsRenderPreview, preview)
        let probe = RenderedViewProbe<AnyView>(AnyView(host), width: 720, height: 660)
        await probe.settle(20, milliseconds: 30)
        return (probe, fixture)
    }

    private func closeProbe(_ probe: RenderedViewProbe<AnyView>, fixture: JobsFixture) {
        probe.close()
        try? FileManager.default.removeItem(at: fixture.directory)
    }

    private struct JobsFixture {
        let controller: TranscriberController
        let directory: URL
    }

    private func jobsFixture(onDisk: [BackendOption] = [.parakeetUnified, .whisperSmall, .appleSpeechAnalyzer])
        throws -> JobsFixture {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("models-jobs-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let store = DictationStore(databaseURL: directory.appendingPathComponent("test.db"))
        try store.migrateIfNeeded()
        let configStore = makeTestConfigStore(supportDirectory: directory)
        configStore.save(fixtureConfig())
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: directory, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: configStore,
            downloadedBackendOptions: { onDisk })
        controller.meetingModels.makesVoicePrints = false
        return JobsFixture(controller: controller, directory: directory)
    }
}
