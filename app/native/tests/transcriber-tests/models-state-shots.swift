// ───────────────────────────────────────────────────────────────
// MODULE: Models State Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pictures of the states of Models, Shortcuts and About, for the screenshot reference. Every
// name, title and address in them is invented.
import AppKit
import SwiftUI
import TranscriberCore
@testable import TranscriberApp

@MainActor
enum ModelsStateShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    /// The operator's window, a low one, a wide one and the narrowest.
    private static let usual = NSSize(width: 1225, height: 800)
    private static let low = NSSize(width: 1410, height: 690)
    private static let wide = NSSize(width: 1920, height: 1000)
    private static let small = NSSize(width: 520, height: 600)

    static func screens() -> [Shot] { shortcuts + models + hostedModels + about + jobs + compare }

    static func components() -> [Shot] {
        [
            .init(name: "shortcut-recorder-states", state: "The recorder of a global key at rest, off with full ink, listening, with two and with five modifiers held, saving, cleared with Delete and so off with its keys kept, with the keyboard ring, and a clash with its sentence under the row", fitWidth: 860, view: { _ in
                AnyView(recorder.padding(TranscriberTheme.spacing20)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .background(TranscriberTheme.backgroundBase))
            }),
            .init(name: "model-menu-companies", state: "The final transcript menu of a meeting: every model names its company on its second line, before its state", fitWidth: MeetingModelControlMetrics.panelWidth + 40, view: { _ in
                AnyView(companyMenu.padding(TranscriberTheme.spacing20)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .background(TranscriberTheme.backgroundBase))
            }),
        ]
    }

    // MARK: - 1. SHOT BUILDERS

    /// A nil zoom follows the run, so the same shot draws at 100 and at 150 percent.
    private static func window(_ name: String, _ state: String, size: NSSize = usual, zoom: TranscriberZoomStep? = nil,
                               preview: ModelsRenderPreview = ModelsRenderPreview(),
                               prepare: @escaping (Fixture) -> Void) -> Shot {
        .init(name: name, state: state, size: size, zoom: zoom, prepare: prepare,
              view: { AnyView($0.dashboard.environment(\.modelsRenderPreview, preview)) }, canvas: .window)
    }

    // MARK: - 2. SHORTCUTS

    private static var shortcuts: [Shot] {
        [
            window("22-shortcuts-wide", "Shortcuts in a wide window: the table stops growing and stands in the middle", size: wide) {
                $0.show(.shortcuts)
            },
            window("22-shortcuts-small", "Shortcuts in the narrowest window: the keys and buttons under the text of each row", size: small) {
                $0.show(.shortcuts)
            },
            window("22e-shortcuts-conflicts", "Shortcuts with a menu key selected with Replace shortcut, Spotlight's key and another global key, each with its whole sentence under the row", prepare: conflicts),
            window("22e-shortcuts-conflicts-small", "The three clashes in the narrowest window, every sentence whole", size: small, prepare: conflicts),
            window("22f-shortcuts-recording-none", "The dictation key recording with nothing held: the caret before Press new keys in its row") {
                $0.shortcutsPreview = ShortcutsRenderPreview(selection: "global-dictation", recording: .dictation)
                $0.show(.shortcuts)
            },
            window("22g-shortcuts-recording-five", "The dictation key recording with five modifiers held, in one cap inside the field") {
                $0.shortcutsPreview = ShortcutsRenderPreview(selection: "global-dictation", recording: .dictation,
                                                             held: [.function, .control, .option, .shift, .command])
                $0.show(.shortcuts)
            },
            window("22h-shortcuts-saving", "The dictation key while its new keys are saved") {
                $0.shortcutsPreview = ShortcutsRenderPreview(selection: "global-dictation", saving: .dictation)
                $0.show(.shortcuts)
            },
            blocked("22i-shortcuts-blocked", "Shortcuts with microphone access missing, all keys on: the blocked word in the line of help with Review access",
                    missing: .microphone),
            blocked("22i-shortcuts-blocked-100", "The blocked keys with Accessibility access missing, where the whole reason stands under the row",
                    missing: .accessibility),
            blocked("22i-shortcuts-blocked-low", "The blocked keys with Input Monitoring access missing in a low window", size: low,
                    missing: .inputMonitoring),
            blocked("22i-shortcuts-blocked-small", "The blocked keys without any access in the narrowest window", size: small, missing: .all),
            window("22j-shortcuts-no-match", "Shortcuts with a search that finds nothing: one block with Clear search") {
                $0.shortcutsPreview = ShortcutsRenderPreview(query: "zzqx")
                $0.show(.shortcuts)
            },
            window("22k-shortcuts-row-hover", "Shortcuts with one row under the pointer beside the selected row, each on its own plate") {
                $0.shortcutsPreview = ShortcutsRenderPreview(selection: "global-dictation", hover: "global-\(ShortcutAssignment.meetingRecording.rawValue)")
                $0.show(.shortcuts)
            },
        ]
    }

    private static func conflicts(_ fixture: Fixture) {
        fixture.controller.updateConfig {
            $0.enableMeetingRecordingHotkey = true
            $0.enableQuilMode = true
            $0.enableComputerUseHotkey = true
            // Command-N belongs to Start meeting, Command-Space to Spotlight, and Quill and
            // Computer use overlap.
            $0.meetingRecordingHotkey = .combination(modifiers: [.command], keyCode: 45)
            $0.dictationHotkey = .combination(modifiers: [.command], keyCode: 49)
            $0.quilHotkey = .combination(modifiers: [.control, .option], keyCode: 15)
            $0.computerUseHotkey = .combination(modifiers: [.control, .option], keyCode: 15)
        }
        fixture.shortcutsPreview = ShortcutsRenderPreview(selection: "global-\(ShortcutAssignment.meetingRecording.rawValue)")
        fixture.show(.shortcuts)
    }

    /// One blocked kind per picture: the snapshot denies the named grant and holds the rest, so
    /// each row names the access it actually misses.
    private static func blocked(_ name: String, _ state: String, size: NSSize = usual, zoom: TranscriberZoomStep? = nil,
                                missing: BlockedGrant = .all) -> Shot {
        window(name, state, size: size, zoom: zoom) { fixture in
            fixture.controller.updateConfig {
                $0.enableMeetingRecordingHotkey = true
                $0.enableQuilMode = true
                $0.enableComputerUseHotkey = true
            }
            fixture.show(.shortcuts)
        }
        // After the page has read this Mac's own permissions.
        .opening { fixture, _ in
            fixture.appState.interactionPermissionSnapshot = missing.snapshot
        }
    }

    /// The grant a blocked picture denies, with the snapshot that denies only it.
    private enum BlockedGrant {
        case microphone, accessibility, inputMonitoring, all

        var snapshot: InteractionPermissionSnapshot {
            switch self {
            case .microphone:
                return InteractionPermissionSnapshot(microphone: false, accessibility: true,
                                                     inputMonitoring: true, screenRecording: true)
            case .accessibility:
                return InteractionPermissionSnapshot(microphone: true, accessibility: false,
                                                     inputMonitoring: true, screenRecording: true)
            case .inputMonitoring:
                return InteractionPermissionSnapshot(microphone: true, accessibility: true,
                                                     inputMonitoring: false, screenRecording: true)
            case .all:
                return InteractionPermissionSnapshot(microphone: false, accessibility: false,
                                                     inputMonitoring: false, screenRecording: false)
            }
        }
    }

    // MARK: - 3. MODELS

    private static var models: [Shot] {
        [
            window("31-models-wide", "Models in a wide window: the list and its details stop growing and stand in the middle", size: wide) {
                $0.showModels(.dictation, selecting: .family(.parakeet))
            },
            window("31-models-narrow", "Models at 150 percent: the list over the whole width, every name and size whole, and a caret at each row that opens its details") {
                $0.showModels(.dictation, selecting: .family(.bodhanCore))
            },
            window("31-models-small", "Models in the narrowest window", size: small) {
                $0.showModels(.dictation, selecting: .family(.bodhanCore))
            },
            window("31o-models-details", "The details of a model as their own view, with All models above them", preview: ModelsRenderPreview(showsDetails: true)) {
                $0.showModels(.dictation, selecting: .family(.whisper))
            },
            window("31o-models-details-small", "The details as their own view in the narrowest window", size: small,
                   preview: ModelsRenderPreview(showsDetails: true)) {
                $0.showModels(.dictation, selecting: .family(.whisper))
            },
            download("31b-models-downloading-bytes", "A download with its bytes: the percent in the row, the bar, how much has arrived and one quiet line of facts", phase: .downloading),
            download("31b2-models-downloading-fraction", "A download known only as a fraction: the bar, the percent in the row, and under the bar too where the details stand alone",
                     phase: .downloading, totalBytes: nil),
            download("31m-models-paused", "A paused download: Paused in the row and the details, Resume download in the bar and on the button", phase: .paused,
                     message: "Paused. Resume to finish downloading."),
            // The details are asked for, so the sentence and Retry download also show where the page
            // is too narrow for a pane beside the list.
            download("31n-models-failed", "A download that stopped for lack of space: the notice under the pane's name says the cause and the step, over Retry download", phase: .failed,
                     message: "Not enough disk space (need 3400000000 bytes, have 1200000000)"),
            window("31p-models-no-match", "Models with a search without a match in one category: Clear search and Show all categories in one block",
                   preview: ModelsRenderPreview(query: "zzqx", scope: .dictation)) {
                $0.showModels(.dictation)
            },
        ]
    }

    private static func download(_ name: String, _ state: String, phase: ModelDownloadPhase,
                                 message: String? = nil, totalBytes: Int64? = 430_000_000) -> Shot {
        window(name, state, preview: ModelsRenderPreview(showsDetails: true)) { fixture in
            fixture.showModels(.streaming, selecting: .liveCaption)
            // The seeded scan reports the live-caption model as downloaded. A stopped phase needs
            // a scan that does not, so the reconcile on appear keeps the seeded phase.
            let seeded = fixture.controller.settingsAvailabilityScan
            fixture.controller.settingsAvailabilityScan = { path in
                var snapshot = seeded(path)
                snapshot.liveCaptionIDs.remove(MeetingLiveCaptionBackend.parakeetRealtimeEOU.rawValue)
                return snapshot
            }
            let library = fixture.appState.modelLibrary
            let id = MeetingLiveCaptionModelStore.modelID
            library.isLiveCaptionModelDownloaded = false
            library.isDownloadingLiveCaptionModel = phase == .downloading
            library.liveCaptionDownloadProgress = 0.42
            library.downloadMessages[id] = message
            library.downloadSnapshots[id] = ModelDownloadProgress(
                modelID: id, phase: phase, currentFile: "encoder/weights.bin",
                completedBytes: 180_600_000, totalBytes: totalBytes,
                currentFileCompletedBytes: 100_000_000, currentFileTotalBytes: 300_000_000,
                bytesPerSecond: phase == .downloading ? 12_400_000 : 0,
                estimatedSecondsRemaining: phase == .downloading ? 20 : nil, retryCount: 0,
                completedFileCount: 2, totalFileCount: 5, message: message)
        }
    }

    // MARK: - 3B. MODEL JOBS

    /// Invented runs for the drawn scores. An extra model's runs set the fastest
    /// speed on this Mac, so each drawn bar stands as drawn.
    private static var drawnSpeedRuns: [String: [ModelSpeedRun]] {
        func runs(ratio: Double) -> [ModelSpeedRun] {
            (0..<5).map { _ in ModelSpeedRun(audioSeconds: 30, processingSeconds: 30 / ratio) }
        }
        return [
            BackendOption.appleSpeechAnalyzer.model: runs(ratio: 9),
            BackendOption.parakeetUnified.model: runs(ratio: 9.5),
            BackendOption.whisperSmall.model: runs(ratio: 6.2),
            MistralTranscription.fileModel: runs(ratio: 8.4),
            BackendOption.bodhanFlexInt8.model: runs(ratio: 10),
        ]
    }

    /// Invented published figures for the drawn bars, each with its fixture source.
    private static var drawnAccuracyRecords: [ModelAccuracyRecord] {
        func record(_ modelID: String, _ wordErrorRate: Double) -> ModelAccuracyRecord {
            ModelAccuracyRecord(modelID: modelID, variant: modelID, wordErrorRate: wordErrorRate,
                                measures: "Word error rate", testSet: "LibriSpeech test-clean",
                                language: "en", sourceName: "Fixture model card",
                                sourceAddress: "https://example.test/model-card", dateRead: "2026-01-01")
        }
        return [
            record(BackendOption.appleSpeechAnalyzer.model, 30),
            record(BackendOption.parakeetUnified.model, 18),
            record(BackendOption.whisperSmall.model, 14),
            record(MistralTranscription.fileModel, 12),
        ]
    }

    /// The drawn library and choices: Apple Speech for meetings, Parakeet for dictation,
    /// Parakeet Live for live captions and Whisper still to download.
    private static func drawnJobs(_ fixture: Fixture) {
        fixture.seedModelLibrary()
        let seeded = fixture.controller.settingsAvailabilityScan
        fixture.controller.settingsAvailabilityScan = { path in
            var snapshot = seeded(path)
            snapshot.backendIDs.remove(BackendOption.whisperSmall.backend + ":" + BackendOption.whisperSmall.model)
            return snapshot
        }
        fixture.appState.modelLibrary.downloadedModels.remove(BackendOption.whisperSmall.model)
        fixture.controller.updateConfig {
            $0.meetingTranscriptionBackend = BackendOption.appleSpeechAnalyzer.backend
            $0.meetingTranscriptionModel = BackendOption.appleSpeechAnalyzer.model
            $0.meetingFinalHostedModel = ""
            $0.meetingLiveCaptionBackend = MeetingLiveCaptionBackend.parakeetRealtimeEOU.rawValue
            $0.enableLiveStreamingPartials = true
        }
    }

    private static func jobsShot(_ name: String, _ state: String, size: NSSize = usual,
                                 preview: ModelsRenderPreview,
                                 prepare: @escaping (Fixture) -> Void = { _ in }) -> Shot {
        window(name, state, size: size, preview: preview) { fixture in
            drawnJobs(fixture)
            prepare(fixture)
            fixture.show(.models)
        }
    }

    private static var jobs: [Shot] {
        func preview(_ mutate: (inout ModelsRenderPreview) -> Void) -> ModelsRenderPreview {
            var value = ModelsRenderPreview(showsAllModels: false, openJob: .meetings,
                                            jobSelectionKind: .family(.parakeet),
                                            speedRuns: drawnSpeedRuns, accuracyRecords: drawnAccuracyRecords)
            mutate(&value)
            return value
        }
        return [
            jobsShot("models-1", "The Meetings card open with Parakeet chosen, its scores, the effect line and the way to every model", preview: preview { _ in }),
            jobsShot("24-models-dictation", "The Dictation card open with Parakeet in use", preview: preview {
                $0.openJob = .dictation
                $0.jobSelectionKind = nil
            }),
            jobsShot("24-models-summaries", "The Summaries card open with its services", preview: preview {
                $0.openJob = .summaries
                $0.jobSelectionKind = nil
            }),
            jobsShot("24-models-live", "The Live captions card open with Parakeet Live in use and Off below its in use row", preview: preview {
                $0.openJob = .liveCaptions
                $0.jobSelectionKind = nil
            }),
            jobsShot("24-models-unified", "Apple Speech live captions write the final transcript, so Meetings follows them and its Use buttons stand disabled", preview: preview { _ in }) { fixture in
                fixture.controller.updateConfig {
                    $0.meetingLiveCaptionBackend = MeetingLiveCaptionBackend.appleSpeech.rawValue
                    $0.enableLiveStreamingPartials = true
                }
            },
            jobsShot("24-models-privacy", "Privacy mode with a Mistral key present and Voxtral chosen, so its Use button stands disabled and its status says why", preview: preview {
                $0.jobSelectionKind = .hosted(.file)
            }) { fixture in
                fixture.controller.updateConfig {
                    $0.mistralAPIKey = "synthetic-key-for-pictures"
                    $0.mistralAudioConsent = true
                }
                fixture.appState.privateMode = true
            },
            jobsShot("24-models-downloading", "Parakeet downloading at forty two percent in the Meetings table and its pane", preview: preview { _ in }) { fixture in
                let library = fixture.appState.modelLibrary
                let id = BackendOption.parakeetUnified.model
                library.downloadingModels.insert(id)
                library.downloadProgress[id] = 0.42
                library.downloadSnapshots[id] = ModelDownloadProgress(
                    modelID: id, phase: .downloading, currentFile: "encoder/weights.bin",
                    completedBytes: 180_600_000, totalBytes: 430_000_000,
                    currentFileCompletedBytes: 100_000_000, currentFileTotalBytes: 300_000_000,
                    bytesPerSecond: 12_400_000, estimatedSecondsRemaining: 20, retryCount: 0,
                    completedFileCount: 2, totalFileCount: 5, message: nil)
            },
            jobsShot("24-models-failed", "Whisper with a download that stopped for lack of space, Failed on its row and the cause in its pane", preview: preview {
                $0.jobSelectionKind = .family(.whisper)
            }) { fixture in
                let library = fixture.appState.modelLibrary
                let id = BackendOption.whisperSmall.model
                let message = "Not enough disk space (need 3400000000 bytes, have 1200000000)"
                library.downloadMessages[id] = message
                library.downloadSnapshots[id] = ModelDownloadProgress(
                    modelID: id, phase: .failed, currentFile: "encoder/weights.bin",
                    completedBytes: 42_000_000, totalBytes: 250_000_000,
                    currentFileCompletedBytes: 42_000_000, currentFileTotalBytes: 250_000_000,
                    bytesPerSecond: 0, estimatedSecondsRemaining: nil, retryCount: 1,
                    completedFileCount: 1, totalFileCount: 4, message: message)
            },
            jobsShot("24-models-no-scores", "Parakeet chosen with no measured runs and no published figure, so both scores say so in place of a bar", preview: preview {
                $0.speedRuns = [:]
                $0.accuracyRecords = []
            }),
            jobsShot("24-models-no-accuracy", "Parakeet chosen with measured speeds and no published figure, so the Accuracy column leaves the table and the pane says why", preview: preview {
                $0.accuracyRecords = []
            }),
            jobsShot("24-models-expanded", "The Meetings card with every row shown past the first four", preview: preview {
                $0.showsAllJobRows = true
            }),
            jobsShot("24-models-narrow-details", "The details of Parakeet as their own view in the narrowest window, with Jobs above them", size: small, preview: preview {
                $0.jobDetails = true
            }),
        ]
    }

    // MARK: - 3C. MODELS COMPARE

    /// The invented waveform bars a picture draws in place of a recording.
    private static var drawnPeaks: [UInt8] {
        (0..<512).map { index in
            let wave = abs(sin(Double(index) * 0.09)) * 0.7
                + abs(sin(Double(index) * 0.023 + 1.7)) * 0.3
            return UInt8(min(255, max(18, Int(wave * 240))))
        }
    }

    /// The drawn comparison: Apple Speech against Parakeet on one minute of
    /// an invented meeting, with the differing words marked.
    private static func drawnCompare(_ mutate: (inout ModelsCompareRenderPreview) -> Void = { _ in }) -> ModelsCompareRenderPreview {
        let apple = ModelsCompareModel(option: .appleSpeechAnalyzer, name: "Apple Speech", maker: "Apple")
        let parakeet = ModelsCompareModel(option: .parakeetUnified, name: "Parakeet", maker: "NVIDIA")
        var preview = ModelsCompareRenderPreview(
            meetings: [ModelsCompareMeetingOption(id: 1, title: "Quillet design review", dateText: "09.12.2026")],
            selectedMeetingIndex: 0,
            offered: [apple, parakeet],
            leftModelID: apple.id,
            rightModelID: parakeet.id,
            inUseModelID: apple.id,
            leftState: .done(text: "Then we show the brannix team how the new header works.\n\nThe second layout has one line less, and the date is on the left.\n\nSam sends the pictures on Monday.", seconds: 4),
            rightState: .done(text: "Then we show the Brennix team how the new header works.\n\nThe second layout has one line less, and the date sits at the left.\n\nSam sends the pictures on Monday.", seconds: 2),
            minuteStart: 240,
            clipSeconds: 60,
            isPlaying: true,
            fraction: 0.42,
            peaks: drawnPeaks,
            dictionaryNames: ["Brennix"])
        mutate(&preview)
        return preview
    }

    private static func compareShot(_ name: String, _ state: String, size: NSSize = usual,
                                    preview: ModelsCompareRenderPreview) -> Shot {
        window(name, state, size: size,
               preview: ModelsRenderPreview(comparePreview: preview)) { fixture in
            drawnJobs(fixture)
            fixture.show(.models)
        }
    }

    private static var compare: [Shot] {
        [
            compareShot("models-2", "Both columns done on one minute from 04:00: the differing words marked, the seconds and counts under each text, Keep on the left and Use on the right",
                        preview: drawnCompare()),
            compareShot("25-models-running", "The left model transcribing the minute while the right column waits",
                        preview: drawnCompare {
                            $0.leftState = .running
                            $0.rightState = .waiting
                            $0.isPlaying = false
                            $0.fraction = 0
                        }),
            compareShot("25-models-failed", "The right model failed on this minute with Try again under its message",
                        preview: drawnCompare {
                            $0.rightState = .failed(message: "The model could not transcribe this minute.")
                        }),
            compareShot("25-models-no-recording", "No meeting with a saved recording: the page names it and offers the way back",
                        preview: drawnCompare {
                            $0.meetings = []
                            $0.missing = .noRecording
                        }),
            compareShot("25-models-one-model", "Only one downloaded model: the page names it and offers the way back to Models",
                        preview: drawnCompare {
                            $0.offered = [$0.offered[0]]
                            $0.missing = .oneModel
                        }),
            compareShot("25-models-silent", "A recording without a minute of speech: the page names it",
                        preview: drawnCompare { $0.missing = .noSpeech }),
            compareShot("25-models-stopped", "A meeting or dictation stopped the comparison: both columns say so and offer to run it again",
                        preview: drawnCompare {
                            $0.leftState = .stopped
                            $0.rightState = .stopped
                            $0.isPlaying = false
                            $0.fraction = 0
                        }),
            compareShot("25-models-busy", "Another transcription uses the models: the notice stands over the player and columns with Try again",
                        preview: drawnCompare {
                            $0.leftState = .waiting
                            $0.rightState = .waiting
                            $0.missing = .busy
                            $0.isPlaying = false
                            $0.fraction = 0
                        }),
            compareShot("25-models-narrow", "Both columns done in the narrowest window: the player folds and the columns stack",
                        size: small, preview: drawnCompare()),
        ]
    }

    // MARK: - 3A. HOSTED MODELS

    /// The search keeps both Mistral rows on screen, beside the details of the file model.
    private static func hosted(_ name: String, _ state: String, prepare: @escaping (Fixture) -> Void) -> Shot {
        window(name, state, preview: ModelsRenderPreview(query: "voxtral")) { fixture in
            prepare(fixture)
            fixture.showModels(.dictation)
        }
    }

    private static var hostedModels: [Shot] {
        [
            hosted("31q-models-mistral-not-connected", "The Mistral models without a key: Not connected, Sends audio to Mistral under each name and Connect") { _ in },
            hosted("31r-models-mistral-connected", "The Mistral models with a key and no use of them: Connected and Use") {
                connectMistral($0)
            },
            hosted("31s-models-mistral-in-use", "The Mistral models in use for final transcripts and live text: Active with its dot, never counted as downloaded") {
                connectMistral($0)
                $0.controller.updateConfig {
                    $0.meetingFinalHostedModel = MeetingFinalModel.mistralID
                    $0.meetingLiveCaptionBackend = MeetingLiveCaptionBackend.mistralRealtime.rawValue
                    $0.enableLiveStreamingPartials = true
                }
            },
        ]
    }

    private static func connectMistral(_ fixture: Fixture) {
        fixture.controller.updateConfig {
            $0.mistralAPIKey = "synthetic-key-for-pictures"
            $0.mistralAudioConsent = true
        }
    }

    private static var companyMenu: some View {
        let menu = MeetingModelMenu(
            scope: .standard, final: .local(.parakeetMultilingual), live: .off,
            defaultFinal: .local(.parakeetMultilingual), defaultLive: .off,
            finalOptions: MeetingModelCatalog.finalOptions(
                compatible: [.parakeetUnified, .parakeetMultilingual, .whisperSmall, .voxtralMini, .graniteSpeech41],
                isDownloaded: { [.parakeetUnified, .parakeetMultilingual].contains($0) }, mistral: .ready,
                languages: []),
            liveOptions: [])
        return TranscriberActionPanel(pageTitle: MeetingModelCopy.finalTitle,
                                      sections: menu.finalSections(prefix: "companies") { _ in }, selectedID: nil,
                                      query: .constant(""), placeholder: "Search models…",
                                      width: MeetingModelControlMetrics.panelWidth, onRun: { _ in })
    }

    // MARK: - 4. ABOUT

    private static var about: [Shot] {
        [
            window("23-about-low", "About in a low window at 150 percent", size: low) { $0.show(.about) },
            window("23-about-narrow", "About in a narrow, tall window", size: NSSize(width: 740, height: 900)) { $0.show(.about) },
            version("23-about-downloaded", "About with an update ready to install: one title, one line and Open updater once", .downloaded(version: "9.9.9")),
            version("23-about-checking", "About while it looks for an update", .checking),
            version("23-about-failed", "About after an update check failed, with the way to try again", .failed(message: "The update feed could not be read.")),
            version("23-about-disabled", "About with updates disabled and a long reason", .disabled(
                message: "This copy was built on this Mac and is not signed for updates. Install a released version to receive them.")),
            notices("23-about-notices-jump", "The notices with the jump menu open under its button and the open section checked",
                    AboutNoticesView(focus: .thirdParty, showsJumpMenu: true)),
            // The plain third-party list has no name here: the screen catalog draws that state
            // from View notices, and two names for one capture would repeat the same bytes.
        ]
    }

    private static func version(_ name: String, _ state: String, _ status: SparkleUpdateStatus) -> Shot {
        window(name, state) { fixture in
            fixture.appState.sparkleUpdateStatus = status
            fixture.show(.about)
        }
    }

    private static func notices(_ name: String, _ state: String, _ sheet: AboutNoticesView) -> Shot {
        .init(name: name, state: state, fitWidth: AboutNoticesLayout.sheetWidth, view: { _ in
            AnyView(sheet.background(TranscriberTheme.backgroundBase))
        }, canvas: .sheet)
    }

    // MARK: - 5. RECORDER

    private static var recorder: some View {
        VStack(alignment: .leading, spacing: 0) {
            row("Rest")
            row("Off", isOn: false)
            row("Listening", .recording(held: []))
            row("Two held", .recording(held: [.control, .option]))
            row("Five held", .recording(held: [.function, .control, .option, .shift, .command]))
            row("Saving", .saving)
            // Delete while it listens turns a global key off and keeps its keys.
            row("Cleared", isOn: false)
            row("Keyboard ring").environment(\.transcriberForcedInteractionState, .focused)
            row("Clash", detail: ShortcutsRowDetail(
                text: "⌃⌥R clashes with the keys of “Hold to dictate”. Record other keys for one of them.", isWarning: true))
        }
    }

    private static func row(_ title: String, _ state: ShortcutRecorderCell.CellState = .idle, isOn: Bool = true,
                            detail: ShortcutsRowDetail? = nil) -> some View {
        ShortcutsTableRow(title: title, help: "A global shortcut in the recorder gallery.",
                          isSelected: false, detail: detail,
                          onSelect: {}, onActivate: {}) {
            ShortcutRecorderCell(parts: ["⌃", "⌥", "R"], state: state, isEnabled: isOn,
                                 accessibilityName: title, onPress: {})
        }
    }
}
