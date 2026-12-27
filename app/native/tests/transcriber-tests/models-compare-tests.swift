// ───────────────────────────────────────────────────────────────
// MODULE: Models Compare Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The comparison of two models on made up texts with a made up clock. No
// model loads, no sound plays and no library outside a temporary folder
// is touched.
import CryptoKit
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberApp

@Suite("Models compare", .serialized)
@MainActor
struct ModelsCompareTests {

    // MARK: Alignment

    @Test("the comparison words stand in the models copy file")
    func comparisonCopyWords() {
        #expect(ModelsCopy.Compare.backToModels == "Back to models")
        #expect(ModelsCopy.Compare.heading == "Compare for meetings")
        #expect(ModelsCopy.Compare.noRecording.contains("Record a meeting"))
    }

    @Test("a changed, an added and a missing word are marked in both columns")
    func differingWordsMarked() {
        let result = ModelsCompareDiff.align(
            left: "Then we show the brannix team how the date is on the left today Monday.",
            right: "Then we show the Brennix team how the date sits at the left Monday.",
            dictionaryNames: [])
        #expect(result.leftDifferenceCount == 4)
        #expect(result.rightDifferenceCount == 3)
        #expect(result.leftRuns.filter(\.isDiffering).map(\.text) == ["brannix", "is\u{00A0}on", "today"])
        #expect(result.rightRuns.filter(\.isDiffering).map(\.text) == ["Brennix", "sits\u{00A0}at"])
    }

    @Test("case and punctuation alone never count as a difference")
    func caseAndPunctuationIgnored() {
        let result = ModelsCompareDiff.align(
            left: "Hello, the team arrives Monday.",
            right: "hello the team arrives monday",
            dictionaryNames: [])
        #expect(result.leftDifferenceCount == 0)
        #expect(result.rightDifferenceCount == 0)
        #expect(result.leftRuns.allSatisfy { !$0.isDiffering })
    }

    @Test("identical texts mark nothing and the runs reread as written")
    func identicalTexts() {
        let text = "One line here.\n\nSecond paragraph follows."
        let result = ModelsCompareDiff.align(left: text, right: text, dictionaryNames: ["Brennix"])
        #expect(result.leftDifferenceCount == 0)
        #expect(result.rightDifferenceCount == 0)
        #expect(result.leftRuns.map(\.text).joined() == text)
    }

    @Test("a dictionary name one text has is marked as such and never judged")
    func dictionaryNameMarked() {
        let result = ModelsCompareDiff.align(
            left: "Then we show the brannix team the header.",
            right: "Then we show the Brennix team the header.",
            dictionaryNames: ["Brennix"])
        #expect(result.rightDictionaryNameCount == 1)
        #expect(result.leftDictionaryNameCount == 0)
        #expect(result.rightRuns.first(where: { $0.isDictionaryName })?.text == "Brennix")
        let spoken = ModelsCompareAlignment.spokenLabel(side: "right column", modelName: "Parakeet",
                                                        runs: result.rightRuns, seconds: 2)
        #expect(spoken.contains("Brennix differs, name from your dictionary"))
        #expect(!spoken.lowercased().contains("wrong"))
        #expect(!spoken.lowercased().contains("is right"))
    }

    @Test("a multi word dictionary name marks every differing word of the name")
    func dictionaryNameMultiWord() {
        let result = ModelsCompareDiff.align(
            left: "Sam sends the pictures on Monday.",
            right: "Sam sends the Brennix team pictures on Monday.",
            dictionaryNames: ["Brennix team"])
        #expect(result.rightDictionaryNameCount == 2)
        #expect(result.rightRuns.filter(\.isDictionaryName).map(\.text) == ["Brennix\u{00A0}team"])
    }

    // MARK: Minutes

    @Test("a forty second recording compares as forty seconds from the start")
    func shortRecording() {
        let starts = ModelsCompareMinutes.starts(duration: 40, gaps: [])
        #expect(starts == [0])
        #expect(ModelsCompareMinutes.label(start: 0, clipSeconds: 40) == "40 seconds from 00:00")
        #expect(ModelsCompareMinutes.label(start: 240, clipSeconds: 60) == "One minute from 04:00")
    }

    @Test("the first minute with speech starts after three silent minutes")
    func firstSpeechMinute() {
        let gaps = [MeetingSilenceGap(start: 0, end: 180)]
        let starts = ModelsCompareMinutes.starts(duration: 3600, gaps: gaps)
        #expect(starts.first == 180)
        #expect(ModelsCompareMinutes.next(after: 180, in: starts) == 240)
    }

    @Test("other minute moves on and wraps at the end of an hour")
    func otherMinuteWraps() {
        let starts = ModelsCompareMinutes.starts(duration: 3600, gaps: [])
        #expect(starts.count == 60)
        #expect(ModelsCompareMinutes.next(after: 3540, in: starts) == 0)
        #expect(ModelsCompareMinutes.next(after: 0, in: starts) == 60)
    }

    @Test("a recording without speech offers no minute")
    func noSpeechMinute() {
        let starts = ModelsCompareMinutes.starts(duration: 600,
                                                 gaps: [MeetingSilenceGap(start: 0, end: 600)])
        #expect(starts.isEmpty)
        #expect(ModelsCompareMinutes.next(after: 0, in: starts) == nil)
    }

    // MARK: Offered models

    @Test("the offered list holds downloaded local models and no hosted model")
    func offeredModels() {
        func entry(_ title: String, kind: ModelsListEntry.Kind, status: ModelsListStatus,
                   option: BackendOption?) -> ModelsListEntry {
            ModelsListEntry(category: .dictation, kind: kind, title: title, size: "",
                            logo: nil, summary: "", status: status, option: option)
        }
        let rows = [
            ModelsJobRow.entry(entry("Apple Speech", kind: .backend(BackendOption.appleSpeechAnalyzer.model),
                                     status: .active, option: .appleSpeechAnalyzer)),
            ModelsJobRow.entry(entry("Parakeet", kind: .family(.parakeet), status: .downloaded,
                                     option: .parakeetUnified)),
            ModelsJobRow.entry(entry("Voxtral", kind: .hosted(.file), status: .active, option: nil)),
            ModelsJobRow.entry(entry("Whisper", kind: .family(.whisper), status: .download,
                                     option: .whisperSmall)),
        ]
        let offered = ModelsCompareModel.offered(from: rows)
        #expect(offered.map(\.name) == ["Apple Speech", "Parakeet"])
        #expect(offered.allSatisfy { $0.option.model != MistralTranscription.fileModel })
    }

    // MARK: The run

    @Test("both passes run in order with the first model released between them")
    func runOrderAndRelease() async {
        let harness = RunHarness()
        let runner = harness.makeRunner { option, _ in
            option == .appleSpeechAnalyzer ? "Left text here." : "Right text here."
        }
        runner.start(left: .appleSpeechAnalyzer, right: .parakeetUnified,
                           clip: harness.clip, inUseModelIDs: [], dictionaryNames: [])
        await runner.waitUntilIdle()
        #expect(harness.events == [
            "prepare:apple-speech-transcriber",
            "transcribe:apple-speech-transcriber",
            "release:apple-speech-transcriber",
            "prepare:\(BackendOption.parakeetUnified.model)",
            "transcribe:\(BackendOption.parakeetUnified.model)",
            "release:\(BackendOption.parakeetUnified.model)",
            "reload",
        ])
        #expect(runner.leftState == .done(text: "Left text here.", seconds: 3))
        #expect(runner.rightState == .done(text: "Right text here.", seconds: 2))
        #expect(harness.cleanups == 0)
        #expect(runner.alignment != nil)
    }

    @Test("the model in use is not released between the passes")
    func inUseModelKept() async {
        let harness = RunHarness()
        let runner = harness.makeRunner { _, _ in "Some text." }
        runner.start(left: .appleSpeechAnalyzer, right: .parakeetUnified,
                           clip: harness.clip,
                           inUseModelIDs: [BackendOption.appleSpeechAnalyzer.model],
                           dictionaryNames: [])
        await runner.waitUntilIdle()
        #expect(!harness.events.contains("release:apple-speech-transcriber"))
        #expect(harness.events.contains("release:\(BackendOption.parakeetUnified.model)"))
    }

    @Test("closing the view stops the run, drops the clip and changes no store file")
    func closeStopsRun() async throws {
        let harness = RunHarness()
        let before = try harness.storeHashes()
        let gate = Gate()
        let runner = harness.makeRunner { _, _ in
            await gate.wait()
            return "Never reached."
        }
        runner.start(left: .appleSpeechAnalyzer, right: .parakeetUnified,
                     clip: harness.clip, inUseModelIDs: [], dictionaryNames: [])
        await gate.waitUntilEntered()
        runner.cancel()
        gate.release()
        await runner.waitUntilIdle()
        #expect(harness.cleanups == 1)
        #expect(harness.events.contains("reload"))
        #expect(runner.leftState == .stopped)
        #expect(runner.rightState == .stopped)
        #expect(try harness.storeHashes() == before)
        #expect(!FileManager.default.fileExists(atPath: harness.clip.path))
    }

    @Test("a meeting start stops a running comparison through the controller")
    func meetingStartStopsRun() async throws {
        let fixture = try compareFixture()
        defer { try? FileManager.default.removeItem(at: fixture.directory) }
        let before = try compareStoreHashes(in: fixture.directory)
        let harness = RunHarness()
        let gate = Gate()
        let runner = harness.makeRunner { _, _ in
            await gate.wait()
            return "Never reached."
        }
        fixture.controller.activeModelsCompareRunner = runner
        runner.start(left: .appleSpeechAnalyzer, right: .parakeetUnified,
                     clip: harness.clip, inUseModelIDs: [], dictionaryNames: [])
        await gate.waitUntilEntered()
        #expect(fixture.controller.isModelsComparing)
        #expect(!fixture.controller.canRetranscribeMeeting(fixture.meeting))
        fixture.controller.cancelActiveModelsCompare()
        gate.release()
        await runner.waitUntilIdle()
        #expect(harness.cleanups == 1)
        #expect(runner.leftState == .stopped)
        #expect(runner.rightState == .stopped)
        #expect(try compareStoreHashes(in: fixture.directory) == before)
    }

    @Test("a failed pass stops the run, drops the clip and leaves the store alone")
    func failureStopsRun() async throws {
        let harness = RunHarness()
        let before = try harness.storeHashes()
        let runner = harness.makeRunner { option, _ in
            if option == .appleSpeechAnalyzer {
                throw CompareTestError.failed
            }
            return "Right text."
        }
        runner.start(left: .appleSpeechAnalyzer, right: .parakeetUnified,
                           clip: harness.clip, inUseModelIDs: [], dictionaryNames: [])
        await runner.waitUntilIdle()
        #expect(harness.events.filter { $0.hasPrefix("transcribe") }
            == ["transcribe:apple-speech-transcriber"])
        guard case .failed = runner.leftState else {
            Issue.record("left column should fail")
            return
        }
        #expect(runner.rightState == .waiting)
        #expect(harness.cleanups == 1)
        #expect(harness.events.contains("reload"))
        #expect(try harness.storeHashes() == before)
        #expect(!FileManager.default.fileExists(atPath: harness.clip.path))
    }

    @Test("try again after a failure completes both passes")
    func retryCompletesPair() async {
        let harness = RunHarness()
        var attempts = 0
        let runner = harness.makeRunner { option, _ in
            if option == .appleSpeechAnalyzer {
                attempts += 1
                if attempts == 1 { throw CompareTestError.failed }
                return "Left text."
            }
            return "Right text."
        }
        runner.start(left: .appleSpeechAnalyzer, right: .parakeetUnified,
                           clip: harness.clip, inUseModelIDs: [], dictionaryNames: [])
        await runner.waitUntilIdle()
        runner.retry(.left, clip: harness.clip)
        await runner.waitUntilIdle()
        #expect(runner.leftState.isDone)
        #expect(runner.rightState.isDone)
        #expect(runner.alignment != nil)
    }

    @Test("a busy gate refuses the start and a second start cannot run beside it")
    func busyRefusesStart() async {
        let harness = RunHarness()
        harness.busy = true
        let runner = harness.makeRunner { _, _ in "Some text." }
        runner.start(left: .appleSpeechAnalyzer, right: .parakeetUnified,
                     clip: harness.clip, inUseModelIDs: [], dictionaryNames: [])
        await runner.waitUntilIdle()
        #expect(harness.events.isEmpty)
        #expect(runner.leftState == .waiting)
    }

    @Test("the same model twice and a second start never transcribe twice")
    func refusedStarts() async {
        let harness = RunHarness()
        let gate = Gate()
        let runner = harness.makeRunner { _, _ in
            await gate.wait()
            return "Never reached."
        }
        runner.start(left: .appleSpeechAnalyzer, right: .appleSpeechAnalyzer,
                     clip: harness.clip, inUseModelIDs: [], dictionaryNames: [])
        #expect(harness.events.isEmpty)
        runner.start(left: .appleSpeechAnalyzer, right: .parakeetUnified,
                     clip: harness.clip, inUseModelIDs: [], dictionaryNames: [])
        await gate.waitUntilEntered()
        let runningEvents = harness.events
        runner.start(left: .whisperSmall, right: .parakeetUnified,
                     clip: harness.clip, inUseModelIDs: [], dictionaryNames: [])
        #expect(harness.events == runningEvents)
        runner.cancel()
        gate.release()
        await runner.waitUntilIdle()
    }

    @Test("two model choices before the old run ends leave the newest pair standing")
    func twoModelChoicesNewestWins() async {
        let harness = RunHarness()
        let gate = Gate()
        let runner = harness.makeRunner { option, _ in
            switch option {
            case .appleSpeechAnalyzer:
                await gate.wait()
                return "Apple old text."
            case .parakeetUnified:
                return "Parakeet new text."
            default:
                return "Whisper new text."
            }
        }
        let owner = ModelsCompareOwner(
            choice: ModelsCompareChoice(meetingID: 1, minuteStart: 0,
                                         left: .appleSpeechAnalyzer, right: .parakeetUnified),
            makeClip: { choice, held, _, _ in
                let url = held?.url ?? harness.clip
                if !FileManager.default.fileExists(atPath: url.path) {
                    try! Data("clip".utf8).write(to: url)
                }
                return .ready(clip: ModelsCompareHeldClip(
                    meetingID: choice.meetingID ?? 0, start: choice.minuteStart,
                    url: url, seconds: 60), starts: [0], duration: 600, scanned: false)
            },
            startRun: { choice, clip in
                runner.start(left: choice.left!, right: choice.right!, clip: clip,
                             inUseModelIDs: [], dictionaryNames: [])
                return runner.isRunning
            },
            retryRun: { side, _, clip in
                runner.retry(side, clip: clip)
                return runner.isRunning
            },
            waitIdle: { await runner.waitUntilIdle() },
            clearResults: { runner.clearResults() },
            removeClip: { url in try? FileManager.default.removeItem(at: url) })
        owner.begin()
        await gate.waitUntilEntered()
        owner.choose(ModelsCompareChoice(meetingID: 1, minuteStart: 0,
                                         left: .whisperSmall, right: .appleSpeechAnalyzer))
        owner.choose(ModelsCompareChoice(meetingID: 1, minuteStart: 0,
                                         left: .parakeetUnified, right: .whisperSmall))
        gate.release()
        await owner.waitUntilIdle()
        await runner.waitUntilIdle()
        #expect(runner.leftState == .done(text: "Parakeet new text.", seconds: 2))
        #expect(runner.rightState == .done(text: "Whisper new text.", seconds: 2))
        let releasedOld = harness.events.firstIndex(of: "release:apple-speech-transcriber")
        #expect(releasedOld != nil)
        if let releasedOld {
            #expect(Array(harness.events[releasedOld...]) == [
                "release:apple-speech-transcriber",
                "reload",
                "prepare:\(BackendOption.parakeetUnified.model)",
                "transcribe:\(BackendOption.parakeetUnified.model)",
                "release:\(BackendOption.parakeetUnified.model)",
                "prepare:\(BackendOption.whisperSmall.model)",
                "transcribe:\(BackendOption.whisperSmall.model)",
                "release:\(BackendOption.whisperSmall.model)",
                "reload",
            ])
        }
        #expect(runner.alignment?.leftRuns.map(\.text).joined() == "Parakeet new text.")
    }

    @Test("a new clip never reads the file a stopped pass still held")
    func newClipChoiceReplacesHeldClip() async {
        let harness = RunHarness()
        let gate = Gate()
        var makeClipCalls = 0
        let runner = harness.makeRunner { option, _ in
            if option == .appleSpeechAnalyzer {
                await gate.wait()
                return "Old text."
            }
            return "New text."
        }
        let owner = ModelsCompareOwner(
            choice: ModelsCompareChoice(meetingID: 1, minuteStart: 0,
                                         left: .appleSpeechAnalyzer, right: .parakeetUnified),
            makeClip: { choice, _, _, _ in
                makeClipCalls += 1
                let url = makeClipCalls == 1 ? harness.clip : harness.clip2
                return .ready(clip: ModelsCompareHeldClip(
                    meetingID: choice.meetingID ?? 0, start: choice.minuteStart,
                    url: url, seconds: 60), starts: [0], duration: 600, scanned: false)
            },
            startRun: { choice, clip in
                runner.start(left: choice.left!, right: choice.right!, clip: clip,
                             inUseModelIDs: [], dictionaryNames: [])
                return runner.isRunning
            },
            retryRun: { side, _, clip in
                runner.retry(side, clip: clip)
                return runner.isRunning
            },
            waitIdle: { await runner.waitUntilIdle() },
            clearResults: { runner.clearResults() },
            removeClip: { url in try? FileManager.default.removeItem(at: url) })
        owner.begin()
        await gate.waitUntilEntered()
        owner.choose(ModelsCompareChoice(meetingID: 1, minuteStart: 0,
                                         left: .whisperSmall, right: .parakeetUnified))
        gate.release()
        await owner.waitUntilIdle()
        await runner.waitUntilIdle()
        #expect(harness.transcribedURLs.first == harness.clip)
        #expect(harness.transcribedURLs.contains(harness.clip2))
        #expect(harness.clipExistsAtTranscribe.allSatisfy { $0 })
        #expect(!FileManager.default.fileExists(atPath: harness.clip.path))
        #expect(FileManager.default.fileExists(atPath: harness.clip2.path))
        #expect(runner.leftState == .done(text: "New text.", seconds: 2))
    }

    @Test("clearing the results drops the old texts before any new pass runs")
    func clearResultsDropsTextsAtOnce() async {
        let harness = RunHarness()
        let runner = harness.makeRunner { _, _ in "Some text." }
        runner.start(left: .appleSpeechAnalyzer, right: .parakeetUnified,
                     clip: harness.clip, inUseModelIDs: [], dictionaryNames: [])
        await runner.waitUntilIdle()
        #expect(runner.leftState.isDone)
        runner.clearResults()
        #expect(runner.leftState == .waiting)
        #expect(runner.rightState == .waiting)
        #expect(runner.alignment == nil)
    }

    @Test("a cancelled pass releases the model it loaded")
    func cancelledPassReleasesLoadedModel() async {
        let harness = RunHarness()
        let gate = Gate()
        let runner = harness.makeRunner { _, _ in
            await gate.wait()
            return "Late text."
        }
        runner.start(left: .appleSpeechAnalyzer, right: .parakeetUnified,
                     clip: harness.clip, inUseModelIDs: [], dictionaryNames: [])
        await gate.waitUntilEntered()
        runner.cancel()
        gate.release()
        await runner.waitUntilIdle()
        #expect(harness.events.contains("release:apple-speech-transcriber"))
        #expect(harness.events.contains("reload"))
        #expect(harness.cleanups == 1)
        #expect(runner.leftState == .stopped)
    }

    @Test("an engine error after a cancel shows no failure")
    func ownErrorAfterCancelShowsNoFailure() async {
        let harness = RunHarness()
        let gate = Gate()
        let runner = harness.makeRunner { _, _ in
            await gate.wait()
            throw CompareTestError.failed
        }
        runner.start(left: .appleSpeechAnalyzer, right: .parakeetUnified,
                     clip: harness.clip, inUseModelIDs: [], dictionaryNames: [])
        await gate.waitUntilEntered()
        runner.cancel()
        gate.release()
        await runner.waitUntilIdle()
        #expect(runner.leftState == .stopped)
        #expect(runner.rightState == .stopped)
    }

    @Test("the run owns the reload, and nothing starts beside it")
    func reloadKeepsRunBusyUntilItEnds() async throws {
        let fixture = try compareFixture()
        defer { try? FileManager.default.removeItem(at: fixture.directory) }
        let harness = RunHarness()
        let reloadGate = Gate()
        harness.reloadGate = reloadGate
        let runner = harness.makeRunner { _, _ in "Some text." }
        fixture.controller.activeModelsCompareRunner = runner
        runner.start(left: .appleSpeechAnalyzer, right: .parakeetUnified,
                     clip: harness.clip, inUseModelIDs: [], dictionaryNames: [])
        await reloadGate.waitUntilEntered()
        #expect(runner.isRunning)
        #expect(fixture.controller.isModelsComparing)
        #expect(!fixture.controller.canRetranscribeMeeting(fixture.meeting))
        let eventsBefore = harness.events
        runner.start(left: .whisperSmall, right: .parakeetUnified,
                     clip: harness.clip, inUseModelIDs: [], dictionaryNames: [])
        #expect(harness.events == eventsBefore)
        reloadGate.release()
        await runner.waitUntilIdle()
        #expect(!runner.isRunning)
        #expect(!fixture.controller.isModelsComparing)
        #expect(harness.events.last == "reload-end")
    }

    @Test("a dictation or meeting stop leaves both columns stopped, ready to run again")
    func externalStopLeavesColumnsStopped() async throws {
        let fixture = try compareFixture()
        defer { try? FileManager.default.removeItem(at: fixture.directory) }
        let harness = RunHarness()
        let gate = Gate()
        let runner = harness.makeRunner { _, _ in
            await gate.wait()
            return "Late text."
        }
        fixture.controller.activeModelsCompareRunner = runner
        runner.start(left: .appleSpeechAnalyzer, right: .parakeetUnified,
                     clip: harness.clip, inUseModelIDs: [], dictionaryNames: [])
        await gate.waitUntilEntered()
        fixture.controller.cancelActiveModelsCompare()
        gate.release()
        await runner.waitUntilIdle()
        #expect(runner.leftState == .stopped)
        #expect(runner.rightState == .stopped)
        #expect(!runner.isRunning)
    }

    @Test("cancelling a finished run keeps its texts and clip and stops the sound")
    func finishedRunCancelStopsSoundOnly() async throws {
        let fixture = try compareFixture()
        defer { try? FileManager.default.removeItem(at: fixture.directory) }
        let harness = RunHarness()
        let runner = harness.makeRunner { _, _ in "Done text." }
        fixture.controller.activeModelsCompareRunner = runner
        runner.start(left: .appleSpeechAnalyzer, right: .parakeetUnified,
                     clip: harness.clip, inUseModelIDs: [], dictionaryNames: [])
        await runner.waitUntilIdle()
        #expect(runner.leftState.isDone)
        let soundFile = try SilentRecording.write(seconds: 1)
        defer { try? FileManager.default.removeItem(at: soundFile) }
        let playback = MeetingPlaybackModel()
        try playback.load(url: soundFile)
        playback.toggle()
        #expect(playback.isPlaying)
        fixture.controller.activeModelsComparePlayback = playback
        fixture.controller.cancelActiveModelsCompare()
        await runner.waitUntilIdle()
        #expect(!playback.isPlaying)
        #expect(playback.isLoaded)
        #expect(runner.leftState == .done(text: "Done text.", seconds: 3))
        #expect(runner.rightState == .done(text: "Done text.", seconds: 2))
        #expect(runner.alignment != nil)
        #expect(harness.cleanups == 0)
        #expect(FileManager.default.fileExists(atPath: harness.clip.path))
    }

    @Test("a meeting chosen then a model at once runs the new meeting clip")
    func meetingThenModelUsesNewMeetingClip() async {
        let harness = OwnerHarness()
        defer { try? FileManager.default.removeItem(at: harness.directory) }
        let owner = harness.makeOwner(choice: ModelsCompareChoice(
            meetingID: 1, minuteStart: 0, left: .appleSpeechAnalyzer, right: .parakeetUnified))
        owner.begin()
        await owner.waitUntilIdle()
        #expect(harness.startedClips.first?.lastPathComponent == "meeting-1-0.wav")
        owner.choose(ModelsCompareChoice(meetingID: 2, minuteStart: 0,
                                         left: .appleSpeechAnalyzer, right: .parakeetUnified))
        owner.choose(ModelsCompareChoice(meetingID: 2, minuteStart: 0,
                                         left: .whisperSmall, right: .parakeetUnified))
        await owner.waitUntilIdle()
        #expect(harness.startedClips.count == 2)
        #expect(harness.startedClips.last?.lastPathComponent == "meeting-2-0.wav")
        #expect(harness.startedChoices.last?.meetingID == 2)
        #expect(harness.startedChoices.last?.left == .whisperSmall)
        #expect(owner.heldClip?.meetingID == 2)
    }

    @Test("Other minute then a model at once runs the new minute clip")
    func otherMinuteThenModelUsesNewMinuteClip() async {
        let harness = OwnerHarness()
        defer { try? FileManager.default.removeItem(at: harness.directory) }
        let owner = harness.makeOwner(choice: ModelsCompareChoice(
            meetingID: 1, minuteStart: 0, left: .appleSpeechAnalyzer, right: .parakeetUnified))
        owner.begin()
        await owner.waitUntilIdle()
        #expect(owner.heldClip?.start == 0)
        #expect(owner.minuteStarts == [0, 60])
        owner.choose(ModelsCompareChoice(meetingID: 1, minuteStart: 60,
                                         left: .appleSpeechAnalyzer, right: .parakeetUnified))
        owner.choose(ModelsCompareChoice(meetingID: 1, minuteStart: 60,
                                         left: .whisperSmall, right: .parakeetUnified))
        await owner.waitUntilIdle()
        #expect(harness.startedClips.last?.lastPathComponent == "meeting-1-60.wav")
        #expect(owner.heldClip?.start == 60)
        #expect(owner.choice.minuteStart == 60)
    }

    @Test("closing during the wait for the old run starts nothing and leaves no file")
    func closeDuringRestartWaitStartsNothing() async {
        let harness = OwnerHarness()
        defer { try? FileManager.default.removeItem(at: harness.directory) }
        let gate = Gate()
        var waitIdleCalls = 0
        let owner = harness.makeOwner(
            choice: ModelsCompareChoice(meetingID: 1, minuteStart: 0,
                                        left: .appleSpeechAnalyzer, right: .parakeetUnified),
            waitIdle: {
                waitIdleCalls += 1
                if waitIdleCalls == 2 { await gate.wait() }
            })
        owner.begin()
        await owner.waitUntilIdle()
        #expect(harness.startedClips.count == 1)
        owner.choose(ModelsCompareChoice(meetingID: 1, minuteStart: 0,
                                         left: .whisperSmall, right: .parakeetUnified))
        await gate.waitUntilEntered()
        owner.close()
        gate.release()
        await owner.waitUntilIdle()
        #expect(harness.startedClips.count == 1)
        #expect(harness.makeClipCalls == 1)
        #expect(owner.heldClip == nil)
        #expect(try! FileManager.default.contentsOfDirectory(atPath: harness.directory.path).isEmpty)
    }

    @Test("closing during a retry clip wait starts no pass and leaves no file")
    func closeDuringRetryClipWaitLeavesNoFile() async {
        let harness = OwnerHarness()
        defer { try? FileManager.default.removeItem(at: harness.directory) }
        let gate = Gate()
        let owner = harness.makeOwner(
            choice: ModelsCompareChoice(meetingID: 1, minuteStart: 0,
                                        left: .appleSpeechAnalyzer, right: .parakeetUnified),
            makeClip: { choice, held, _, _ in
                harness.makeClipCalls += 1
                if harness.makeClipCalls == 1 {
                    return harness.defaultOutcome(choice: choice, held: held)
                }
                let url = harness.writeClip(meetingID: choice.meetingID ?? 0,
                                            start: choice.minuteStart, suffix: "retry")
                await gate.wait()
                return .ready(clip: ModelsCompareHeldClip(
                    meetingID: choice.meetingID ?? 0, start: choice.minuteStart,
                    url: url, seconds: 60), starts: [0], duration: 600, scanned: false)
            })
        owner.begin()
        await owner.waitUntilIdle()
        owner.retry(.left)
        await gate.waitUntilEntered()
        owner.close()
        gate.release()
        await owner.waitUntilIdle()
        #expect(harness.retriedSides.isEmpty)
        #expect(harness.startedClips.count == 1)
        #expect(try! FileManager.default.contentsOfDirectory(atPath: harness.directory.path).isEmpty)
    }

    @Test("closing during an Other minute clip wait starts nothing and leaves no file")
    func closeDuringOtherMinuteWaitLeavesNoFile() async {
        let harness = OwnerHarness()
        defer { try? FileManager.default.removeItem(at: harness.directory) }
        let gate = Gate()
        let owner = harness.makeOwner(
            choice: ModelsCompareChoice(meetingID: 1, minuteStart: 0,
                                        left: .appleSpeechAnalyzer, right: .parakeetUnified),
            makeClip: { choice, held, _, _ in
                harness.makeClipCalls += 1
                if harness.makeClipCalls == 1 {
                    return harness.defaultOutcome(choice: choice, held: held)
                }
                let url = harness.writeClip(meetingID: choice.meetingID ?? 0,
                                            start: choice.minuteStart, suffix: "minute")
                await gate.wait()
                return .ready(clip: ModelsCompareHeldClip(
                    meetingID: choice.meetingID ?? 0, start: choice.minuteStart,
                    url: url, seconds: 60), starts: [0, 60], duration: 600, scanned: false)
            })
        owner.begin()
        await owner.waitUntilIdle()
        owner.choose(ModelsCompareChoice(meetingID: 1, minuteStart: 60,
                                         left: .appleSpeechAnalyzer, right: .parakeetUnified))
        await gate.waitUntilEntered()
        owner.close()
        gate.release()
        await owner.waitUntilIdle()
        #expect(harness.startedClips.count == 1)
        #expect(owner.heldClip == nil)
        #expect(try! FileManager.default.contentsOfDirectory(atPath: harness.directory.path).isEmpty)
    }

    @Test("an older preparation finishing late leaves the newer one preparing")
    func olderPreparationLeavesNewerPreparing() async {
        let harness = OwnerHarness()
        defer { try? FileManager.default.removeItem(at: harness.directory) }
        let firstGate = Gate()
        let secondGate = Gate()
        var makeClipCalls = 0
        let owner = harness.makeOwner(
            choice: ModelsCompareChoice(meetingID: 1, minuteStart: 0,
                                        left: .appleSpeechAnalyzer, right: .parakeetUnified),
            makeClip: { choice, held, _, _ in
                makeClipCalls += 1
                let gate = makeClipCalls == 1 ? firstGate : secondGate
                let outcome = harness.defaultOutcome(choice: choice, held: held)
                await gate.wait()
                return outcome
            })
        owner.begin()
        await firstGate.waitUntilEntered()
        owner.choose(ModelsCompareChoice(meetingID: 1, minuteStart: 0,
                                         left: .whisperSmall, right: .parakeetUnified))
        await secondGate.waitUntilEntered()
        firstGate.release()
        await harness.waitUntilRemoved()
        #expect(owner.isPreparing)
        #expect(harness.startedClips.isEmpty)
        secondGate.release()
        await owner.waitUntilIdle()
        #expect(!owner.isPreparing)
        #expect(harness.startedChoices.last?.left == .whisperSmall)
    }

    @Test("the controller compares until the reload of a closed page ends")
    func controllerKeepsRunnerUntilReloadEnds() async throws {
        let fixture = try compareFixture()
        defer { try? FileManager.default.removeItem(at: fixture.directory) }
        let harness = RunHarness()
        let reloadGate = Gate()
        harness.reloadGate = reloadGate
        let runner = harness.makeRunner { _, _ in "Some text." }
        let playback = MeetingPlaybackModel()
        fixture.controller.registerModelsCompare(runner: runner, playback: playback)
        runner.start(left: .appleSpeechAnalyzer, right: .parakeetUnified,
                     clip: harness.clip, inUseModelIDs: [], dictionaryNames: [])
        await reloadGate.waitUntilEntered()
        fixture.controller.modelsCompareViewDisappeared(runner: runner, playback: playback)
        #expect(fixture.controller.isModelsComparing)
        #expect(!fixture.controller.canRetranscribeMeeting(fixture.meeting))
        #expect(!fixture.controller.canStartModelsCompare())
        #expect(fixture.controller.retiringModelsCompareRunner === runner)
        let nextRunner = harness.makeRunner { _, _ in "Next text." }
        fixture.controller.registerModelsCompare(runner: nextRunner,
                                                 playback: MeetingPlaybackModel())
        #expect(fixture.controller.isModelsComparing)
        #expect(!fixture.controller.canStartModelsCompare())
        reloadGate.release()
        await runner.waitUntilIdle()
        #expect(fixture.controller.retiringModelsCompareRunner == nil)
        #expect(!fixture.controller.isModelsComparing)
    }

    @Test("a closed clip store makes no new clip folder")
    func closedStoreMakesNoNewClip() throws {
        let source = try SilentRecording.write(seconds: 1)
        defer { try? FileManager.default.removeItem(at: source) }
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("models-compare-store-\(UUID().uuidString)")
        let store = ModelsCompareClipStore(directory: directory)
        let clip = try store.makeClip(source: source, startSeconds: 0, seconds: 1)
        #expect(FileManager.default.fileExists(atPath: clip.path))
        store.cleanup()
        #expect(!FileManager.default.fileExists(atPath: directory.path))
        #expect(throws: CocoaError.self) {
            _ = try store.makeClip(source: source, startSeconds: 0, seconds: 1)
        }
        #expect(!FileManager.default.fileExists(atPath: directory.path))
    }

    // MARK: Use for meetings

    @Test("Use for meetings sets the final model only and Keep changes nothing")
    func useSetsMeetingsOnly() throws {
        let fixture = try compareFixture()
        defer { try? FileManager.default.removeItem(at: fixture.directory) }
        let controller = fixture.controller
        let before = controller.config
        controller.setDefaultFinalModel(.local(.parakeetUnified))
        var after = controller.config
        #expect(after.meetingTranscriptionBackend == BackendOption.parakeetUnified.backend)
        #expect(after.meetingTranscriptionModel == BackendOption.parakeetUnified.model)
        after.meetingTranscriptionBackend = before.meetingTranscriptionBackend
        after.meetingTranscriptionModel = before.meetingTranscriptionModel
        after.meetingFinalHostedModel = before.meetingFinalHostedModel
        #expect(after == before)
    }

    // MARK: Keys and labels

    @Test("escape leaves, space plays and the side arrows seek inside the minute")
    func keyActions() {
        #expect(ModelsCompareKeys.action(for: .escape) == .exit)
        #expect(ModelsCompareKeys.action(for: .shortcut(TranscriberShortcut(" "))) == .togglePlayback)
        #expect(ModelsCompareKeys.action(for: .shortcut(.leftArrow)) == .seek(-5))
        #expect(ModelsCompareKeys.action(for: .shortcut(.rightArrow)) == .seek(5))
        #expect(ModelsCompareKeys.action(for: .moveDown) == nil)
    }

    @Test("the columns stack below the named width and hold beside it")
    func stackWidth() {
        let threshold = rem(ModelsCompareMetrics.stackWidth)
        #expect(ModelsCompareMetrics.stacks(contentWidth: threshold - 1))
        #expect(!ModelsCompareMetrics.stacks(contentWidth: threshold + 1))
    }

    // MARK: Fixtures

    private enum CompareTestError: Error, LocalizedError {
        case failed
        var errorDescription: String? { "The model could not transcribe this minute." }
    }

    /// A hand opened step by step. A pass waits here until the test lets it
    /// go, so the order of events needs no clock to settle.
    private final class Gate: @unchecked Sendable {
        private let lock = NSLock()
        private var entered = 0
        private var released = false
        private var waiters: [CheckedContinuation<Void, Never>] = []
        private var enteredWaiters: [CheckedContinuation<Void, Never>] = []

        func wait() async {
            await withCheckedContinuation { continuation in
                var enteredToResume: [CheckedContinuation<Void, Never>] = []
                lock.withLock {
                    entered += 1
                    enteredToResume = enteredWaiters
                    enteredWaiters = []
                    if released {
                        continuation.resume()
                    } else {
                        waiters.append(continuation)
                    }
                }
                enteredToResume.forEach { $0.resume() }
            }
        }

        func waitUntilEntered() async {
            await withCheckedContinuation { continuation in
                lock.withLock {
                    if entered > 0 {
                        continuation.resume()
                    } else {
                        enteredWaiters.append(continuation)
                    }
                }
            }
        }

        func release() {
            var toResume: [CheckedContinuation<Void, Never>] = []
            lock.withLock {
                released = true
                toResume = waiters
                waiters = []
            }
            toResume.forEach { $0.resume() }
        }
    }

    /// A test clock and event log for the handed in steps of a run.
    @MainActor
    private final class RunHarness {
        var events: [String] = []
        var cleanups = 0
        var busy = false
        var now: TimeInterval = 0
        var reloadGate: Gate?
        var transcribedURLs: [URL] = []
        var clipExistsAtTranscribe: [Bool] = []
        let directory: URL
        let clip: URL
        let clip2: URL

        init() {
            directory = FileManager.default.temporaryDirectory
                .appendingPathComponent("models-compare-test-\(UUID().uuidString)")
            try! FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            clip = directory.appendingPathComponent("minute-one.wav")
            try! Data("clip one".utf8).write(to: clip)
            clip2 = directory.appendingPathComponent("minute-two.wav")
            try! Data("clip two".utf8).write(to: clip2)
            try! Data("library".utf8).write(to: directory.appendingPathComponent("store.db"))
            try! Data("config".utf8).write(to: directory.appendingPathComponent("config.json"))
        }

        func makeRunner(transcribe: @escaping (BackendOption, URL) async throws -> String) -> ModelsCompareRunner {
            let harness = self
            return ModelsCompareRunner(
                prepare: { option in
                    harness.events.append("prepare:\(option.model)")
                    harness.now += 10
                },
                transcribe: { option, url in
                    harness.events.append("transcribe:\(option.model)")
                    harness.transcribedURLs.append(url)
                    harness.clipExistsAtTranscribe.append(FileManager.default.fileExists(atPath: url.path))
                    harness.now += option == .appleSpeechAnalyzer ? 3 : 2
                    return try await transcribe(option, url)
                },
                release: { option in
                    harness.events.append("release:\(option.model)")
                },
                reloadInUse: {
                    harness.events.append("reload")
                    if let reloadGate = harness.reloadGate {
                        await reloadGate.wait()
                        harness.events.append("reload-end")
                    }
                },
                applyDictionary: { $0 },
                cleanup: { url in
                    harness.cleanups += 1
                    try? FileManager.default.removeItem(at: url)
                },
                clock: { harness.now },
                isBusy: { harness.busy })
        }

        func storeHashes() throws -> [String: String] {
            try compareStoreHashes(in: directory)
        }
    }


    /// A test owner with handed in steps that write made up clip files in
    /// one temporary folder and record every start, retry and removal.
    @MainActor
    private final class OwnerHarness {
        let directory: URL
        var startedChoices: [ModelsCompareChoice] = []
        var startedClips: [URL] = []
        var retriedSides: [ModelsCompareSide] = []
        var makeClipCalls = 0
        var removedClips: [URL] = []
        private var removedWaiters: [CheckedContinuation<Void, Never>] = []

        init() {
            directory = FileManager.default.temporaryDirectory
                .appendingPathComponent("models-compare-owner-\(UUID().uuidString)")
            try! FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        }

        func writeClip(meetingID: Int64, start: TimeInterval, suffix: String = "") -> URL {
            let name = suffix.isEmpty
                ? "meeting-\(meetingID)-\(Int(start)).wav"
                : "meeting-\(meetingID)-\(Int(start))-\(suffix).wav"
            let url = directory.appendingPathComponent(name)
            if !FileManager.default.fileExists(atPath: url.path) {
                try! Data("clip".utf8).write(to: url)
            }
            return url
        }

        func removeClip(_ url: URL) {
            removedClips.append(url)
            try? FileManager.default.removeItem(at: url)
            let waiters = removedWaiters
            removedWaiters = []
            waiters.forEach { $0.resume() }
        }

        func waitUntilRemoved() async {
            guard removedClips.isEmpty else { return }
            await withCheckedContinuation { continuation in
                removedWaiters.append(continuation)
            }
        }

        /// The plain clip step: a held clip stands for its own choice, any
        /// other choice writes the clip of its meeting and minute.
        func defaultOutcome(choice: ModelsCompareChoice, held: ModelsCompareHeldClip?) -> ModelsCompareClipOutcome {
            if let held {
                return .ready(clip: held, starts: [0, 60], duration: 600, scanned: false)
            }
            let url = writeClip(meetingID: choice.meetingID ?? 0, start: choice.minuteStart)
            let clip = ModelsCompareHeldClip(meetingID: choice.meetingID ?? 0,
                                             start: choice.minuteStart,
                                             url: url, seconds: 60)
            return .ready(clip: clip, starts: [0, 60], duration: 600, scanned: true)
        }

        func makeOwner(choice: ModelsCompareChoice,
                       waitIdle: @escaping ModelsCompareOwner.WaitIdle = {},
                       makeClip: ModelsCompareOwner.MakeClip? = nil) -> ModelsCompareOwner {
            let harness = self
            return ModelsCompareOwner(
                choice: choice,
                makeClip: makeClip ?? { choice, held, _, _ in
                    harness.makeClipCalls += 1
                    return harness.defaultOutcome(choice: choice, held: held)
                },
                startRun: { choice, clip in
                    harness.startedChoices.append(choice)
                    harness.startedClips.append(clip)
                    return true
                },
                retryRun: { side, _, _ in
                    harness.retriedSides.append(side)
                    return true
                },
                waitIdle: waitIdle,
                clearResults: {},
                removeClip: { harness.removeClip($0) })
        }
    }

    private struct CompareFixture {
        let controller: TranscriberController
        let directory: URL
        let meeting: MeetingRecord
    }

    private func compareFixture() throws -> CompareFixture {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("models-compare-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let store = DictationStore(databaseURL: directory.appendingPathComponent("store.db"))
        try store.migrateIfNeeded()
        let configStore = makeTestConfigStore(supportDirectory: directory)
        var config = AppConfig()
        config.meetingTranscriptionBackend = BackendOption.appleSpeechAnalyzer.backend
        config.meetingTranscriptionModel = BackendOption.appleSpeechAnalyzer.model
        configStore.save(config)
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: directory, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: configStore,
            downloadedBackendOptions: { [.parakeetUnified, .whisperSmall] })
        controller.meetingModels.makesVoicePrints = false
        let meeting = MeetingRecord(id: 1, title: "Fixture meeting", startTime: "2026-12-09T10:00:00Z",
                                    durationSeconds: 600, rawTranscript: "Fixture transcript.",
                                    formattedNotes: "", wordCount: 2, folderID: nil,
                                    calendarEventID: nil, calendarOccurrence: nil,
                                    micAudioPath: nil, systemAudioPath: nil,
                                    savedRecordingPath: nil, status: .completed)
        return CompareFixture(controller: controller, directory: directory, meeting: meeting)
    }
}

/// Hashes of the made up store files of one test folder.
private func compareStoreHashes(in directory: URL) throws -> [String: String] {
    var hashes: [String: String] = [:]
    for name in ["store.db", "config.json"] {
        let data = try Data(contentsOf: directory.appendingPathComponent(name))
        hashes[name] = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }
    return hashes
}
