// ───────────────────────────────────────────────────────────────
// MODULE: Voice Test Card
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

// MARK: - 1. MICROPHONE OPTION

/// One entry of the microphone menu: the automatic entry or one input device.
struct VoiceTestMicrophoneOption: Equatable, Identifiable {
    let uid: String?
    let label: String

    var id: String { uid ?? "__automatic__" }
}

// MARK: - 2. CARD

/// The voice test card of the Try your voice step. It draws the sentence and the
/// recording row with its waveform and the words with a dimmed tail and the two checks.
struct VoiceTestCard: View {
    let presentation: VoiceTestPresentation
    let microphoneOptions: [VoiceTestMicrophoneOption]
    let selectedMicrophoneUID: String?
    let showsDownload: Bool
    let downloadPresentation: OnboardingModelDownloadPresentation?
    let onSelectMicrophone: (String?) -> Void
    let onUnavailableAction: () -> Void
    let onSkip: () -> Void
    let onAgain: () -> Void
    let onAccept: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var headerStacksControls = false
    @State private var actionsStackControls = false

    /// Lengths this card owns, because no row of another page holds them.
    private enum Metrics {
        static let microphoneMenuMaximum: CGFloat = 220
        static let headerStackWidth: CGFloat = 500
        static let actionsStackWidth: CGFloat = 480
        static let checksRowHeight: CGFloat = 20
    }

    var body: some View {
        TranscriberCard(style: .inset, inset: TranscriberTheme.spacing16) {
            VStack(alignment: .leading, spacing: 0) {
                headerRow
                Color.clear.frame(height: TranscriberTheme.spacing12)
                recordingRow
                if showsDownload, let downloadPresentation {
                    Color.clear.frame(height: TranscriberTheme.spacing12)
                    downloadBlock(downloadPresentation)
                }
                Color.clear.frame(height: TranscriberTheme.spacing16)
                wordsSlot
                Color.clear.frame(height: TranscriberTheme.spacing12)
                checksRow
                Color.clear.frame(height: TranscriberTheme.spacing12)
                Rectangle()
                    .fill(TranscriberTheme.surfaceBorder)
                    .frame(height: TranscriberTheme.hairline)
                    .accessibilityHidden(true)
                Color.clear.frame(height: TranscriberTheme.spacing12)
                bottomRow
                    .modifier(SidebarWholeRow())
            }
        }
        .accessibilityElement(children: .contain)
        .onChange(of: presentation.phase) { _, phase in
            if phase == .matched || phase == .notMatched || phase == .tooQuiet || phase == .nothingHeard,
               let announcement = presentation.resultAnnouncement {
                AccessibilityNotification.Announcement(announcement).post()
            }
        }
    }

    private var headerRow: some View {
        Group {
            if headerStacksControls {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                    sentenceBlock
                    microphoneMenu
                }
            } else {
                HStack(alignment: .top, spacing: TranscriberTheme.spacing12) {
                    sentenceBlock
                    Spacer(minLength: TranscriberTheme.spacing8)
                    microphoneMenu
                }
            }
        }
        .background {
            GeometryReader { proxy in
                Color.clear
                    .onAppear { headerStacksControls = proxy.size.width < rem(Metrics.headerStackWidth) }
                    .onChange(of: proxy.size.width) { _, width in
                        headerStacksControls = width < rem(Metrics.headerStackWidth)
                    }
            }
        }
    }

    private var sentenceBlock: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
            Text(OnboardingCopy.VoiceTest.trySaying)
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(TranscriberTheme.textTertiary)
            Text("“\(presentation.sentence)”")
                .font(TranscriberTheme.headline())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var selectedMicrophoneLabel: String {
        microphoneOptions.first { $0.uid == selectedMicrophoneUID }?.label
            ?? microphoneOptions.first { $0.uid == nil }?.label
            ?? OnboardingCopy.automatic
    }

    private var microphoneMenu: some View {
        TranscriberMenuTrigger(
            itemID: "voice-test.microphone",
            title: "Microphone, \(selectedMicrophoneLabel)",
            sections: [TranscriberActionSection(id: "microphone", actions: microphoneOptions.map { option in
                TranscriberAction(id: option.id, title: option.label, symbol: "microphone",
                                  mark: option.uid == selectedMicrophoneUID ? .on : .off) {
                    onSelectMicrophone(option.uid)
                }
            }, kind: .radio)],
            keepsSectionTitles: true,
            help: selectedMicrophoneLabel,
            variant: .list
        ) {
            HStack(alignment: .center, spacing: TranscriberTheme.spacing6) {
                TranscriberIcon(.microphone, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textTertiary)
                MeetingsCappedLabel(maximum: rem(Metrics.microphoneMenuMaximum)) {
                    Text(selectedMicrophoneLabel)
                        .font(TranscriberTheme.captionMedium())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .transcriberCut(selectedMicrophoneLabel, truncation: .middle)
                }
            }
        }
        .transcriberScopeChip(size: .regular)
        .accessibilityValue(selectedMicrophoneLabel)
    }

    private var recordingRow: some View {
        HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
            TranscriberIcon(.microphone, size: TranscriberTheme.glyphMedium, weight: .state)
                .foregroundStyle(presentation.isRecording ? TranscriberTheme.destructiveText : TranscriberTheme.textTertiary)
            Text(presentation.isRecording ? OnboardingCopy.VoiceTest.recording : OnboardingCopy.VoiceTest.ready)
                .font(TranscriberTheme.calloutSemibold())
                .foregroundStyle(presentation.isRecording ? TranscriberTheme.destructiveText : TranscriberTheme.textRow)
            Text(presentation.elapsedText)
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .monospacedDigit()
            Spacer(minLength: TranscriberTheme.spacing8)
            waveform
        }
        .frame(height: rem(TranscriberRowHeight.menu.height))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(presentation.isRecording
            ? "Recording, \(presentation.elapsedText)"
            : "Ready, \(presentation.elapsedText)")
    }

    private var waveform: some View {
        GeometryReader { proxy in
            let count = max(1, Int((proxy.size.width + TranscriberTheme.spacing2) / TranscriberTheme.setupWaveformPitch))
            let levels = waveformLevels(count: count)
            HStack(alignment: .center, spacing: TranscriberTheme.setupWaveformPitch - TranscriberTheme.setupWaveformBarWidth) {
                ForEach(0..<count, id: \.self) { index in
                    RoundedRectangle(cornerRadius: TranscriberTheme.setupWaveformCorner)
                        .fill(presentation.isRecording ? TranscriberTheme.recording : TranscriberTheme.textTertiary)
                        .frame(width: TranscriberTheme.setupWaveformBarWidth,
                               height: max(TranscriberTheme.setupWaveformMinHeight,
                                           proxy.size.height * CGFloat(levels[index])))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
        .accessibilityHidden(true)
    }

    private func waveformLevels(count: Int) -> [Double] {
        let source: [Double]
        if reduceMotion {
            source = OnboardingSetupState.fixtureWaveformLevels()
        } else if !presentation.waveformLevels.isEmpty {
            source = presentation.waveformLevels
        } else {
            source = OnboardingSetupState.fixtureWaveformLevels().map { $0 * 0.12 }
        }
        guard !source.isEmpty else { return Array(repeating: 0.08, count: count) }
        return (0..<count).map { index in
            source[index % source.count] * (presentation.isRecording ? 1 : 0.35)
        }
    }

    /// Whether the waveform may move. Reduce Motion holds it still.
    static func waveformIsActive(isRecording: Bool, reduceMotion: Bool) -> Bool {
        isRecording && !reduceMotion
    }

    private func downloadBlock(_ presentation: OnboardingModelDownloadPresentation) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            TranscriberProgressBar(fraction: presentation.fraction ?? 0, label: OnboardingCopy.modelDownloadLabel)
            HStack(spacing: TranscriberTheme.spacing8) {
                if let percentage = presentation.percentageText {
                    Text(percentage)
                        .font(TranscriberTheme.captionMedium())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .monospacedDigit()
                }
                Text(presentation.byteProgressLine ?? "")
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .monospacedDigit()
                Spacer(minLength: TranscriberTheme.spacing8)
                Text(presentation.timeLeftLine ?? "")
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .monospacedDigit()
            }
        }
    }

    /// One line of words stands in every state, so the card keeps its height while listening.
    private var wordsSlot: some View {
        ZStack(alignment: .leading) {
            Text(verbatim: OnboardingCopy.blank).font(TranscriberTheme.title2()).hidden()
            wordsContent
        }
    }

    @ViewBuilder
    private var wordsContent: some View {
        switch presentation.phase {
        case .unavailable:
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                TranscriberNotice(
                    style: .warning,
                    message: presentation.unavailableMessage ?? OnboardingCopy.VoiceTest.notReadyYet)
                if let actionTitle = presentation.unavailableActionTitle {
                    Button {
                        onUnavailableAction()
                    } label: {
                        TranscriberButtonLabel(actionTitle, size: .compact)
                    }
                    .buttonStyle(.transcriber(.secondary, size: .compact))
                }
            }
        case .failed:
            TranscriberNotice(
                style: .failure,
                message: presentation.failureMessage ?? OnboardingCopy.VoiceTest.couldNotFinish)
        default:
            if presentation.heardText.isEmpty {
                Text(verbatim: OnboardingCopy.blank).font(TranscriberTheme.title2())
            } else {
                StyledWords(text: presentation)
                    .font(TranscriberTheme.title2())
                    .lineSpacing(TranscriberTheme.spacing6)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(presentation.heardText)
            }
        }
    }

    private var checksRow: some View {
        HStack(alignment: .center, spacing: TranscriberTheme.spacing16) {
            if let loudLine = presentation.loudLineText {
                if presentation.loudEnough {
                    HStack(spacing: TranscriberTheme.spacing4) {
                        TranscriberIcon(.check, size: TranscriberTheme.glyphSmall, weight: .line)
                            .foregroundStyle(TranscriberTheme.successText)
                        Text(loudLine)
                            .font(TranscriberTheme.calloutMedium())
                            .foregroundStyle(TranscriberTheme.textPrimary)
                    }
                } else {
                    Text(loudLine)
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textRow)
                }
            }
            if let matchLine = presentation.matchLineText {
                if presentation.phase == .matched || presentation.wordsMatch == true,
                   presentation.phase != .checking {
                    HStack(spacing: TranscriberTheme.spacing4) {
                        TranscriberIcon(.check, size: TranscriberTheme.glyphSmall, weight: .line)
                            .foregroundStyle(TranscriberTheme.successText)
                        Text(matchLine)
                            .font(TranscriberTheme.calloutMedium())
                            .foregroundStyle(TranscriberTheme.textPrimary)
                    }
                } else {
                    Text(matchLine)
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textRow)
                }
            }
            Spacer(minLength: 0)
        }
        .frame(height: rem(Metrics.checksRowHeight), alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(checksAccessibilityLabel)
        .accessibilityHidden(presentation.loudLineText == nil && presentation.matchLineText == nil)
    }

    private var checksAccessibilityLabel: String {
        [presentation.loudLineText, presentation.matchLineText].compactMap { $0 }.joined(separator: ". ")
    }

    private var bottomRow: some View {
        Group {
            if actionsStackControls {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                    hintText
                    HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                        Spacer(minLength: 0)
                        actionButtons
                    }
                }
            } else {
                HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                    hintText
                    Spacer(minLength: TranscriberTheme.spacing8)
                    actionButtons
                }
            }
        }
        .background {
            GeometryReader { proxy in
                Color.clear
                    .onAppear { actionsStackControls = proxy.size.width < rem(Metrics.actionsStackWidth) }
                    .onChange(of: proxy.size.width) { _, width in
                        actionsStackControls = width < rem(Metrics.actionsStackWidth)
                    }
            }
        }
    }

    private var hintText: some View {
        Text(presentation.hintText)
            .font(TranscriberTheme.callout())
            .foregroundStyle(TranscriberTheme.textRow)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var actionButtons: some View {
        HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
            Button {
                onSkip()
            } label: {
                TranscriberButtonLabel(OnboardingCopy.skipForNow)
            }
            .buttonStyle(.transcriber(.quiet, size: .regular))
            .accessibilityHint(OnboardingCopy.VoiceTest.skipHint)
            Button {
                onAgain()
            } label: {
                TranscriberButtonLabel(OnboardingCopy.VoiceTest.again)
            }
            .buttonStyle(.transcriber(.secondary, size: .regular))
            .disabled(presentation.phase == .unavailable)
            .accessibilityHint(OnboardingCopy.VoiceTest.againHint)
            Button {
                onAccept()
            } label: {
                TranscriberButtonLabel(OnboardingCopy.VoiceTest.thatWorks)
            }
            .buttonStyle(.transcriber(.primary, size: .regular))
            .disabled(!presentation.canAccept)
            .accessibilityHint(OnboardingCopy.VoiceTest.acceptHint)
        }
        // The hint wraps before a button's words are cut.
        .fixedSize()
    }
}

/// The heard words with the unfinished tail dimmed, as a live session reports them.
private struct StyledWords: View {
    let text: VoiceTestPresentation

    var body: some View {
        (Text(text.committedText).foregroundStyle(TranscriberTheme.textPrimary)
            + Text(text.tailText).foregroundStyle(TranscriberTheme.textRow))
    }
}
