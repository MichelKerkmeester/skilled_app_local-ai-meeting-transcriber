// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Setup Steps
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

// MARK: - 1. STEP MODEL
enum TranscriberSetupStep: Int, CaseIterable, Hashable, Sendable {
    case welcome = 0
    case model = 1
    case shortcut = 2
    case permissions = 3
    case meetings = 4
    case dictationTest = 5
    case calendar = 6
    case finish = 7

    var title: String {
        switch self {
        case .welcome: return "Welcome"
        case .model: return "Speech model"
        case .shortcut: return "Shortcut"
        case .permissions: return "Permissions"
        case .meetings: return "Meetings"
        case .dictationTest: return "Try it"
        case .calendar: return "Calendar"
        case .finish: return "Finish"
        }
    }
}

enum TranscriberSetupStepStatus: Equatable {
    case completed
    case current
    case upcoming
}

/// The rail state for one use case: the active steps in reading order and the step on screen.
struct TranscriberSetupStepsModel: Equatable {
    let activeSteps: [TranscriberSetupStep]
    let currentStep: TranscriberSetupStep

    var countLabel: String {
        TranscriberSetupStepsLogic.countLabel(activeSteps: activeSteps, currentStep: currentStep)
    }

    func status(for step: TranscriberSetupStep) -> TranscriberSetupStepStatus {
        TranscriberSetupStepsLogic.status(of: step, activeSteps: activeSteps, currentStep: currentStep)
    }

    func number(for step: TranscriberSetupStep) -> Int? {
        activeSteps.firstIndex(of: step).map { $0 + 1 }
    }
}

/// Resolution rules kept free of views so every use case and the shared Permissions and
/// Meetings pair can be proven without a window.
enum TranscriberSetupStepsLogic {
    static let railWidth: CGFloat = 195
    static let railHairlineWidth: CGFloat = 1
    static let sharedCurrentPair: [TranscriberSetupStep] = [.permissions, .meetings]

    /// Eight steps take shorter rows, so the rail fits the 560 point window and nothing above the list moves.
    static func rowHeight(stepCount: Int) -> CGFloat {
        stepCount > 7 ? TranscriberSetupSteps.Metrics.compactRowHeight : TranscriberSetupSteps.Metrics.rowHeight
    }

    static func sharedCurrentSteps(
        activeSteps: [TranscriberSetupStep],
        currentStep: TranscriberSetupStep
    ) -> [TranscriberSetupStep] {
        let pair = sharedCurrentPair.filter { activeSteps.contains($0) }
        if pair.count == 2, pair.contains(currentStep) { return pair }
        return [currentStep]
    }

    static func status(
        of step: TranscriberSetupStep,
        activeSteps: [TranscriberSetupStep],
        currentStep: TranscriberSetupStep
    ) -> TranscriberSetupStepStatus {
        guard let index = activeSteps.firstIndex(of: step) else { return .upcoming }
        let current = sharedCurrentSteps(activeSteps: activeSteps, currentStep: currentStep)
        if current.contains(step) { return .current }
        let currentIndex = current.compactMap { activeSteps.firstIndex(of: $0) }.min() ?? 0
        return index < currentIndex ? .completed : .upcoming
    }

    static func countLabel(activeSteps: [TranscriberSetupStep], currentStep: TranscriberSetupStep) -> String {
        let total = max(activeSteps.count, 1)
        let current = sharedCurrentSteps(activeSteps: activeSteps, currentStep: currentStep)
        let indices = current.compactMap { activeSteps.firstIndex(of: $0) }
        guard let first = indices.min(), let last = indices.max() else { return "1 of \(total)" }
        if first == last { return "\(first + 1) of \(total)" }
        return "\(first + 1)–\(last + 1) of \(total)"
    }

    static func statusWord(_ status: TranscriberSetupStepStatus) -> String {
        switch status {
        case .completed: return "Completed"
        case .current: return "Current"
        case .upcoming: return "Upcoming"
        }
    }
}

// MARK: - 2. SETUP STEPS RAIL
/// The left Setup rail of the onboarding window: brand mark and wordmark, setup count, the
/// active steps with completion marks and the persistent privacy promise at the foot.
struct TranscriberSetupSteps: View {
    let model: TranscriberSetupStepsModel

    enum Metrics {
        static let brandSidePadding: CGFloat = TranscriberStep.space16
        static let brandSpacing: CGFloat = TranscriberStep.space10
        static let brandMarkSize: CGFloat = 28
        static let brandTitleSize: CGFloat = TranscriberStep.text15
        static let brandTitleLineHeight: CGFloat = 21
        static let brandToSetupSpacing: CGFloat = 48
        static let setupSidePadding: CGFloat = TranscriberStep.space20
        static let setupBottomPadding: CGFloat = TranscriberStep.space12
        static let headerLabelSize: CGFloat = TranscriberStep.text12
        static let headerCountSize: CGFloat = TranscriberStep.text12
        static let rowHeight: CGFloat = 40
        static let compactRowHeight: CGFloat = 34
        static let rowSideMargin: CGFloat = TranscriberStep.space8
        static let rowVerticalMargin: CGFloat = TranscriberStep.space2
        // token-exempt(stepValue): the indicator circle is measured to hold its number and check
        static let rowIndicatorSize: CGFloat = 20
        static let rowIndicatorNumberSize: CGFloat = TranscriberStep.text11
        static let rowIndicatorCheckSize: CGFloat = TranscriberStep.glyph14
        static let rowSpacing: CGFloat = TranscriberStep.space12
        static let rowLabelSize: CGFloat = TranscriberStep.text13
        static let privacySpacing: CGFloat = TranscriberStep.space6
        static let privacyTopPadding: CGFloat = TranscriberStep.space16
        /// The least room between the last step and the privacy line.
        static let privacyLeastGap: CGFloat = TranscriberStep.space14
        /// The foot under the privacy line, which gives way before the steps do.
        static let privacyLeastFoot: CGFloat = 8
        static let privacyFoot: CGFloat = 24
        static let privacyTitleSize: CGFloat = TranscriberStep.text12
        static let privacyBodySize: CGFloat = TranscriberStep.text12
        static let privacyLineHeight: CGFloat = 18
        static let lockGlyphSize: CGFloat = TranscriberStep.glyph16
        static let lockSpacing: CGFloat = TranscriberStep.space8
        static let brandMarkSideRatio: CGFloat = 0.72
        static let brandMarkCornerRatio: CGFloat = 0.18
        static let brandBarSpacingRatio: CGFloat = 0.06
        static let brandBarWidthRatio: CGFloat = 0.065
        static let brandBarReferenceHeight: CGFloat = 28
    }

    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                brandRow
                Color.clear.frame(height: rem(Metrics.brandToSetupSpacing))
                // The window stops at the screen's height, so at high zoom the steps scroll.
                ViewThatFits(in: .vertical) {
                    stepList
                    // A capped window still shows the step the person is on.
                    ScrollViewReader { proxy in
                        ScrollView { stepList }
                            .onAppear { proxy.scrollTo(model.currentStep) }
                            .onChange(of: model.currentStep) { _, step in proxy.scrollTo(step) }
                    }
                }
                .layoutPriority(1)
                // The last step keeps its room above the privacy line in a capped window, and the
                // line keeps a flexible foot that gives way before the steps do.
                Spacer(minLength: rem(Metrics.privacyLeastGap))
                privacyBlock
                Color.clear.frame(minHeight: rem(Metrics.privacyLeastFoot), maxHeight: rem(Metrics.privacyFoot))
            }
            .frame(width: rem(TranscriberSetupStepsLogic.railWidth), alignment: .leading)
            Rectangle()
                .fill(TranscriberTheme.listHairline)
                .frame(width: TranscriberTheme.hairline)
                .accessibilityHidden(true)
        }
        .frame(width: rem(TranscriberSetupStepsLogic.railWidth + TranscriberSetupStepsLogic.railHairlineWidth))
        .frame(maxHeight: .infinity, alignment: .top)
        .background(TranscriberTheme.backgroundBase)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Setup steps")
    }

    private var stepList: some View {
        VStack(alignment: .leading, spacing: 0) {
            setupHeader
            ForEach(Array(model.activeSteps.enumerated()), id: \.element) { index, step in
                stepRow(step, number: index + 1)
                    .id(step)
            }
        }
    }

    private var brandRow: some View {
        HStack(alignment: .center, spacing: rem(Metrics.brandSpacing)) {
            TranscriberSetupBrandMark()
                .frame(width: rem(Metrics.brandMarkSize), height: rem(Metrics.brandMarkSize))
                .accessibilityHidden(true)
            Text("Transcriber")
                .font(TranscriberTheme.font(size: Metrics.brandTitleSize, weight: .semibold))
                .foregroundStyle(TranscriberTheme.textPrimary)
                .frame(height: rem(Metrics.brandTitleLineHeight))
        }
        .padding(.top, TranscriberTheme.spacing24)
        .padding(.horizontal, rem(Metrics.brandSidePadding))
    }

    private var setupHeader: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            Text("Setup")
                .font(TranscriberTheme.font(size: Metrics.headerLabelSize, weight: .semibold))
                .foregroundStyle(TranscriberTheme.textSecondary)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            Text(model.countLabel)
                .font(TranscriberTheme.font(size: Metrics.headerCountSize, weight: .medium))
                .foregroundStyle(TranscriberTheme.textLabel)
                .monospacedDigit()
                .accessibilityLabel("Step \(model.countLabel)")
        }
        .padding(.horizontal, rem(Metrics.setupSidePadding))
        .padding(.bottom, rem(Metrics.setupBottomPadding))
        .accessibilityElement(children: .combine)
    }

    private func stepRow(_ step: TranscriberSetupStep, number: Int) -> some View {
        let status = model.status(for: step)
        return HStack(spacing: rem(Metrics.rowSpacing)) {
            stepIndicator(number: number, status: status)
            Text(step.title)
                .font(TranscriberTheme.font(size: Metrics.rowLabelSize,
                                      weight: status == .current ? .semibold : .medium))
                .foregroundStyle(rowLabelInk(status))
                .lineLimit(1)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, TranscriberTheme.spacing12)
        .frame(height: rem(TranscriberSetupStepsLogic.rowHeight(stepCount: model.activeSteps.count)))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            status == .current ? TranscriberTheme.surfaceSelected : Color.clear,
            in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
        )
        .padding(.horizontal, rem(Metrics.rowSideMargin))
        .padding(.vertical, rem(Metrics.rowVerticalMargin))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(step.title), \(TranscriberSetupStepsLogic.statusWord(status))")
    }

    @ViewBuilder
    private func stepIndicator(number: Int, status: TranscriberSetupStepStatus) -> some View {
        ZStack {
            switch status {
            case .completed:
                Circle()
                    .fill(TranscriberTheme.accent)
                TranscriberIcon(.check, size: rem(Metrics.rowIndicatorCheckSize), weight: .line)
                    .foregroundStyle(TranscriberTheme.onAccent)
            case .current:
                Circle()
                    .fill(TranscriberTheme.accent)
                Text("\(number)")
                    .font(TranscriberTheme.font(size: Metrics.rowIndicatorNumberSize, weight: .semibold))
                    .foregroundStyle(TranscriberTheme.onAccent)
                    .monospacedDigit()
            case .upcoming:
                Circle()
                    .strokeBorder(TranscriberTheme.listBorder, lineWidth: TranscriberTheme.hairline)
                Text("\(number)")
                    .font(TranscriberTheme.font(size: Metrics.rowIndicatorNumberSize, weight: .semibold))
                    .foregroundStyle(TranscriberTheme.textLabel)
                    .monospacedDigit()
            }
        }
        .frame(width: rem(Metrics.rowIndicatorSize), height: rem(Metrics.rowIndicatorSize))
        .accessibilityHidden(true)
    }

    private func rowLabelInk(_ status: TranscriberSetupStepStatus) -> Color {
        switch status {
        case .current: return TranscriberTheme.textPrimary
        case .completed: return TranscriberTheme.textSecondary
        case .upcoming: return TranscriberTheme.textLabel
        }
    }

    private var privacyBlock: some View {
        VStack(alignment: .leading, spacing: rem(Metrics.privacySpacing)) {
            HStack(spacing: rem(Metrics.lockSpacing)) {
                TranscriberIcon(.lockSimple, size: rem(Metrics.lockGlyphSize))
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .accessibilityHidden(true)
                Text("On this Mac")
                    .font(TranscriberTheme.font(size: Metrics.privacyTitleSize, weight: .semibold))
                    .foregroundStyle(TranscriberTheme.textPrimary)
            }
            Text("Your audio and text stay on this device.")
                .font(TranscriberTheme.font(size: Metrics.privacyBodySize))
                .foregroundStyle(TranscriberTheme.textSecondary)
                .lineSpacing(rem(Metrics.privacyLineHeight - Metrics.privacyBodySize))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, rem(Metrics.privacyTopPadding))
        .overlay(alignment: .top) {
            Rectangle()
                .fill(TranscriberTheme.listHairline)
                .frame(height: TranscriberTheme.hairline)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, rem(Metrics.setupSidePadding))
        .accessibilityElement(children: .combine)
    }
}

// MARK: - 3. BRAND MARK
/// The coral diamond waveform mark of the app name, drawn at the size its host gives it.
struct TranscriberSetupBrandMark: View {
    private static let barHeights: [CGFloat] = [2.4, 8.2, 15.2, 5.8, 3.5]

    var body: some View {
        let metrics = TranscriberSetupSteps.Metrics.self
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height) * metrics.brandMarkSideRatio
            ZStack {
                RoundedRectangle(cornerRadius: side * metrics.brandMarkCornerRatio)
                    .fill(TranscriberTheme.recordingFill)
                    .frame(width: side, height: side)
                    .rotationEffect(.degrees(45))
                HStack(alignment: .center, spacing: proxy.size.width * metrics.brandBarSpacingRatio) {
                    ForEach(Array(Self.barHeights.enumerated()), id: \.offset) { _, height in
                        Capsule()
                            .fill(TranscriberTheme.backgroundBase)
                            .frame(width: proxy.size.width * metrics.brandBarWidthRatio,
                                   height: height / metrics.brandBarReferenceHeight * proxy.size.height)
                    }
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }
}

// MARK: - 4. CHECKLIST STEP
/// One step of the first-start checklist, in the order the page lists them for a full setup.
enum TranscriberSetupChecklistStep: Int, CaseIterable, Hashable, Sendable {
    case speechModel
    case microphone
    case tryVoice
    case soundOfCall
    case dictationKey
    case writeInApps
    case calendar

    var title: String {
        switch self {
        case .speechModel: return "Speech model"
        case .microphone: return "Microphone"
        case .tryVoice: return "Try your voice"
        case .soundOfCall: return "Sound of the call"
        case .dictationKey: return "Dictation key"
        case .writeInApps: return "Write in other apps"
        case .calendar: return "Your calendar"
        }
    }
}

/// One row of the first-start checklist: its number or done mark, its name and the line that
/// says its result or what it waits for. The row is a button, because every step opens again.
/// Below the column width the line stands under the name, so nothing is cut. The host draws
/// the hairline under the open card, so a row with a card under it leaves its own hairline out.
struct TranscriberSetupChecklistRow: View {
    enum Metrics {
        // token-exempt(stepValue): the checklist mark circle is measured to hold its number and check
        static let markSize: CGFloat = 20
        static let markNumberSize: CGFloat = TranscriberStep.text11
        static let markCheckSize: CGFloat = TranscriberStep.glyph14
        static let rowSpacing: CGFloat = TranscriberStep.space12
        static let verticalPadding: CGFloat = TranscriberStep.space2
    }

    let number: Int
    let title: String
    var detail: String? = nil
    var isDone = false
    var isSkipped = false
    var isOpen = false
    var showsSeparator = true
    let onToggle: () -> Void
    @State private var isHovered = false
    @FocusState private var isFocused: Bool

    private var stateWord: String {
        if isDone { return "Done" }
        if isSkipped { return "Skipped" }
        return isOpen ? "Open" : "Not done"
    }

    private var spoken: String {
        let base = "Step \(number), \(title), \(stateWord)"
        guard let detail, !detail.isEmpty else { return base }
        return "\(base), \(detail)"
    }

    private var titleFont: Font {
        isOpen ? TranscriberTheme.headline() : TranscriberTheme.bodyMedium()
    }

    var body: some View {
        Button(action: onToggle) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: rem(Metrics.rowSpacing)) {
                    mark
                    Text(title)
                        .font(titleFont)
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .lineLimit(1)
                    Spacer(minLength: TranscriberTheme.spacing12)
                    if let detail, !detail.isEmpty {
                        Text(detail)
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textSecondary)
                            .multilineTextAlignment(.trailing)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                    HStack(alignment: .center, spacing: rem(Metrics.rowSpacing)) {
                        mark
                        Text(title)
                            .font(titleFont)
                            .foregroundStyle(TranscriberTheme.textPrimary)
                            .lineLimit(1)
                        Spacer(minLength: 0)
                    }
                    if let detail, !detail.isEmpty {
                        Text(detail)
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.leading, rem(Metrics.markSize) + rem(Metrics.rowSpacing))
                    }
                }
                .padding(.vertical, TranscriberTheme.spacing6)
            }
            .padding(.leading, TranscriberTheme.spacing8)
            .padding(.trailing, TranscriberTheme.spacing32 + TranscriberTheme.spacing2)
            .padding(.vertical, rem(Metrics.verticalPadding))
            .frame(minHeight: rem(TranscriberRowHeight.list.height), alignment: .center)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(isHovered ? TranscriberTheme.backgroundHover : Color.clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .focused($isFocused)
        .focusEffectDisabled()
        .transcriberFocusRing(Rectangle(), isFocused: isFocused, placement: .inside)
        .onHover { isHovered = $0 }
        .overlay(alignment: .bottom) {
            if showsSeparator {
                Rectangle()
                    .fill(TranscriberTheme.listHairline)
                    .frame(height: TranscriberTheme.hairline)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityHint(isOpen ? "Closes the step" : "Opens the step")
        .accessibilityAddTraits(isOpen ? [.isSelected] : [])
    }

    @ViewBuilder
    private var mark: some View {
        ZStack {
            if isDone {
                Circle()
                    .fill(TranscriberStatusTone.success.fill)
                TranscriberIcon(.check, size: rem(Metrics.markCheckSize), weight: .line)
                    .foregroundStyle(TranscriberStatusTone.success.ink)
            } else {
                Circle()
                    .strokeBorder(isOpen ? TranscriberTheme.textSecondary : TranscriberTheme.listBorder,
                                  lineWidth: TranscriberTheme.hairline)
                Text("\(number)")
                    .font(TranscriberTheme.font(size: Metrics.markNumberSize, weight: .semibold))
                    .foregroundStyle(isOpen ? TranscriberTheme.textPrimary : TranscriberTheme.textLabel)
                    .monospacedDigit()
            }
        }
        .frame(width: rem(Metrics.markSize), height: rem(Metrics.markSize))
        .accessibilityHidden(true)
    }
}
