// ───────────────────────────────────────────────────────────────
// MODULE: Notch Instruction
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The live instruction panel under the notch. Its working state keeps the textSecondary spinner,
// the latest safe operation summary and a pinned Cancel. Its review state leads with "Review
// needed" and gives Review in app the sole primary action on one baseline with Dismiss. A
// finished outcome that needs no review shows its outcome glyph, status and Dismiss instead of
// the working row.
import AppKit
import CoreGraphics
import SwiftUI

struct NotchLiveInstructionView: View {
    let instruction: String
    let status: String
    let appName: String
    let appIcon: NSImage?
    let accent: Color
    var requiresReview = false
    var outcome: NotchOutcome? = nil
    var toolResults: [NotchToolResult] = []
    var onReview: () -> Void = {}
    let onCollapse: () -> Void
    let onCancel: () -> Void

    /// The control keyboard focus rests on. Working pins Cancel, a finished outcome without
    /// review pins Dismiss, and the review handoff moves it to Review in app so a held Space
    /// from the former Cancel position cannot dismiss the result.
    enum FocusedControl: Hashable {
        case collapse
        case cancel
        case review
    }

    @FocusState private var focusedControl: FocusedControl?
    /// True while the Space key is down. Dismiss stays disabled for as long as a press started
    /// at the former Cancel position is still held, and lifts as soon as the key is released.
    @State private var spaceHeldFromCancel = false
    @State private var spaceMonitor: Any?

    init(instruction: String, status: String, appName: String, appIcon: NSImage?, accent: Color,
         requiresReview: Bool = false, outcome: NotchOutcome? = nil, toolResults: [NotchToolResult] = [],
         onReview: @escaping () -> Void = {}, onCollapse: @escaping () -> Void, onCancel: @escaping () -> Void) {
        self.instruction = instruction
        self.status = status
        self.appName = appName
        self.appIcon = appIcon
        self.accent = accent
        self.requiresReview = requiresReview
        self.outcome = outcome
        self.toolResults = toolResults
        self.onReview = onReview
        self.onCollapse = onCollapse
        self.onCancel = onCancel
    }

    private var showsOutcomeRow: Bool { outcome != nil || requiresReview }

    private var summaryLine: String {
        NotchInstructionLogic.workingSummary(status: status, toolResults: toolResults.map(\.message))
    }

    private var outcomeSummary: String {
        status.isEmpty ? (outcome?.title ?? "") : status
    }

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.fixed.spacing6) {
            header
            ScrollView {
                Text(instruction)
                    .font(TranscriberTheme.fixed.font(size: NotchInstructionMetrics.instructionSize, weight: .medium))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            TranscriberDivider(tone: .surface)
            if showsOutcomeRow {
                if requiresReview {
                    reviewBlock
                } else {
                    outcomeRow
                }
            } else {
                workingRow
                toolResultRows
            }
        }
        .padding(.horizontal, NotchInstructionMetrics.horizontalPadding)
        .padding(.vertical, NotchInstructionMetrics.verticalPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(TranscriberTheme.backgroundBase)
        .clipShape(UnevenRoundedRectangle(bottomLeadingRadius: NotchInstructionMetrics.panelRadius,
                                          bottomTrailingRadius: NotchInstructionMetrics.panelRadius))
        .overlay {
            UnevenRoundedRectangle(bottomLeadingRadius: NotchInstructionMetrics.panelRadius,
                                   bottomTrailingRadius: NotchInstructionMetrics.panelRadius)
                .strokeBorder(accent.opacity(NotchInstructionMetrics.accentBorderOpacity),
                              lineWidth: NotchInstructionMetrics.accentBorderWidth)
                .allowsHitTesting(false)
        }
        .font(TranscriberTheme.fixed.callout())
        .foregroundStyle(TranscriberTheme.textPrimary)
        .tint(accent)
        .preferredColorScheme(.dark)
        // Shared types inside the panel read this to stay at actual size.
        .environment(\.transcriberZoomExempt, true)
        .onAppear {
            installSpaceMonitor()
            syncSpaceGuard()
            syncFocus()
        }
        .onDisappear { removeSpaceMonitor() }
        .onChange(of: requiresReview) { _, _ in handOffReviewIfNeeded() }
    }

    private var header: some View {
        HStack(spacing: TranscriberTheme.fixed.spacing6) {
            if let appIcon {
                Image(nsImage: appIcon).resizable()
                    .frame(width: NotchInstructionMetrics.appIconSize, height: NotchInstructionMetrics.appIconSize)
            } else {
                TranscriberStoredIcon(symbol: "square.and.pencil", size: TranscriberTheme.fixed.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textSecondary)
            }
            Text(appName.isEmpty ? "Instruction" : appName)
                .font(TranscriberTheme.fixed.caption())
                .foregroundStyle(TranscriberTheme.textSecondary)
            Spacer()
            Button(action: onCollapse) {
                TranscriberIcon(.caretUp, size: TranscriberTheme.fixed.glyphSmall)
                    .contentShape(Rectangle())
            }
            .buttonStyle(TranscriberQuietFocusButtonStyle())
            .focused($focusedControl, equals: .collapse)
            .accessibilityLabel(NotchInstructionLogic.collapseLabel)
            .help(NotchInstructionLogic.collapseLabel)
        }
    }

    /// Working state: the textSecondary spinner stays legible on black, the latest safe
    /// operation summary sits on one line and Cancel stays pinned beside it.
    private var workingRow: some View {
        HStack(spacing: TranscriberTheme.fixed.spacing8) {
            ProgressView()
                .controlSize(.small)
                .tint(TranscriberTheme.textSecondary)
                .accessibilityLabel("Processing")
            Text(summaryLine)
                .font(TranscriberTheme.fixed.caption())
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(NotchInstructionLogic.cancelTitle, action: onCancel)
                .buttonStyle(.bordered)
                .focused($focusedControl, equals: .cancel)
        }
    }

    /// A finished outcome without review: its outcome glyph, status and Dismiss. It never draws
    /// the working spinner, Cancel or a Review in app action that is not part of this state.
    private var outcomeRow: some View {
        HStack(spacing: TranscriberTheme.fixed.spacing8) {
            if let outcome {
                TranscriberIcon(outcome == .success ? .checkCircle : .warningCircle,
                           size: TranscriberTheme.fixed.glyphSmall, weight: .state)
                    .foregroundStyle(outcomeTint(outcome))
                    .accessibilityHidden(true)
            }
            Text(outcomeSummary)
                .font(TranscriberTheme.fixed.caption())
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(NotchInstructionLogic.dismissTitle, action: onCancel)
                .buttonStyle(TranscriberQuietFocusButtonStyle())
                .focused($focusedControl, equals: .cancel)
        }
    }

    private func outcomeTint(_ outcome: NotchOutcome) -> Color {
        switch outcome {
        case .success: return TranscriberTheme.successText
        case .needsInput: return TranscriberTheme.warningText
        case .failure: return TranscriberTheme.recordingFill
        }
    }

    private var toolResultRows: some View {
        ForEach(toolResults.suffix(3)) { result in
            HStack(alignment: .top, spacing: TranscriberTheme.fixed.spacing6) {
                TranscriberIcon(result.failed ? .warningCircle : .checkCircle, size: TranscriberTheme.fixed.glyphSmall,
                           label: result.failed ? "Tool did not complete" : "Tool response")
                    .foregroundStyle(result.failed ? TranscriberTheme.warningText : accent)
                Text(result.message)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(TranscriberTheme.fixed.font(size: NotchInstructionMetrics.toolResultSize))
            .foregroundStyle(TranscriberTheme.textSecondary)
            .frame(minHeight: NotchInstructionMetrics.toolResultMinHeight, alignment: .top)
            .help("Full response available in Dictations")
        }
    }

    /// Review state: the amber warning and "Review needed" lead line, then Dismiss and Review in
    /// app grouped on one baseline with Review in app as the sole primary action. It never
    /// claims the edit was applied.
    private var reviewBlock: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.fixed.spacing8) {
            HStack(spacing: TranscriberTheme.fixed.spacing6) {
                TranscriberIcon(.warning, size: TranscriberTheme.fixed.glyphSmall, weight: .state)
                    .foregroundStyle(TranscriberTheme.warningText)
                Text(NotchInstructionLogic.reviewLead)
                    .font(TranscriberTheme.fixed.font(size: NotchInstructionMetrics.reviewLeadSize, weight: .semibold))
                    .foregroundStyle(TranscriberTheme.warningText)
                Spacer()
            }
            HStack(spacing: TranscriberTheme.fixed.spacing12) {
                Spacer(minLength: TranscriberTheme.fixed.spacing8)
                Button(NotchInstructionLogic.dismissTitle, action: onCancel)
                    .buttonStyle(TranscriberQuietFocusButtonStyle())
                    .focused($focusedControl, equals: .cancel)
                    .disabled(!NotchInstructionLogic.dismissActivationAllowed(heldSpaceFromCancel: spaceHeldFromCancel))
                Button(action: onReview) {
                    HStack(spacing: TranscriberTheme.fixed.spacing4) {
                        Text(NotchInstructionLogic.reviewAction)
                        TranscriberIcon(.arrowUpRight, size: TranscriberTheme.fixed.glyphSmall)
                    }
                }
                .buttonStyle(TranscriberReviewPrimaryButtonStyle())
                .focused($focusedControl, equals: .review)
            }
        }
    }

    private func syncFocus() {
        switch NotchInstructionLogic.focusTarget(requiresReview: requiresReview) {
        case .cancel: focusedControl = .cancel
        case .reviewInApp: focusedControl = .review
        }
    }

    private func handOffReviewIfNeeded() {
        guard NotchInstructionLogic.isReviewHandoff(previousRequiresReview: !requiresReview,
                                                     nextRequiresReview: requiresReview) else { return }
        focusedControl = .review
        syncSpaceGuard()
    }

    /// Reads the real Space key state so the guard also covers a press that began before the
    /// view appeared or before this controller saw a key event.
    private func syncSpaceGuard() {
        spaceHeldFromCancel = CGEventSource.keyState(.combinedSessionState,
                                                     key: CGKeyCode(NotchInstructionLogic.spaceKeyCode))
    }

    private func installSpaceMonitor() {
        guard spaceMonitor == nil else { return }
        spaceMonitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .keyUp]) { event in
            guard event.keyCode == NotchInstructionLogic.spaceKeyCode else { return event }
            spaceHeldFromCancel = event.type == .keyDown
            return event
        }
    }

    private func removeSpaceMonitor() {
        if let spaceMonitor {
            NSEvent.removeMonitor(spaceMonitor)
        }
        spaceMonitor = nil
    }
}

/// A quiet button with a visible keyboard focus ring for the notch review and collapse
/// controls. The notch panel draws at actual size, so no window zoom applies.
private struct TranscriberQuietFocusButtonStyle: ButtonStyle {
    @Environment(\.isFocused) private var isFocused

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(configuration.isPressed ? TranscriberTheme.textSecondary : TranscriberTheme.textPrimary)
            .padding(.horizontal, TranscriberTheme.fixed.spacing8)
            .frame(minHeight: NotchInstructionMetrics.quietButtonMinHeight)
            .background(configuration.isPressed ? TranscriberTheme.surfacePrimary : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.fixed.cornerSmall))
            .overlay {
                if isFocused {
                    RoundedRectangle(cornerRadius: TranscriberTheme.fixed.cornerSmall)
                        .strokeBorder(TranscriberTheme.accentText, lineWidth: TranscriberTheme.fixed.focusRingWidth)
                        .padding(-TranscriberTheme.fixed.focusRingGap)
                }
            }
    }
}

/// The one primary treatment of the review state: the Mist fill with dark ink and the arrow
/// glyph. It is a button style so the shared focus ring and disabled state stay consistent.
private struct TranscriberReviewPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(TranscriberTheme.fixed.font(size: NotchInstructionMetrics.primaryActionSize, weight: .semibold))
            .foregroundStyle(TranscriberTheme.onAccent)
            .padding(.horizontal, TranscriberTheme.fixed.spacing12)
            .frame(minHeight: TranscriberTheme.fixed.controlHeight)
            .background(TranscriberTheme.defaultAccent.opacity(configuration.isPressed ? NotchInstructionMetrics.primaryPressedOpacity : 1))
            .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.fixed.cornerMedium))
    }
}
