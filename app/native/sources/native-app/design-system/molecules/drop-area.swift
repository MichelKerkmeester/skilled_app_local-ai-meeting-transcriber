// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Drop Area
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The place where files are dropped. A dashed edge says "drop here", a file held over it turns the
// edge solid, and the same area carries a button, so nobody has to drag.
import SwiftUI

/// The words and the state of a drop area, apart from its drawing.
struct TranscriberDropAreaModel: Equatable {
    var prompt: String
    var heldPrompt: String
    var hint: String
    /// Nil where the host already has a choose button, so the area draws none and is itself
    /// the thing to click.
    var chooseTitle: String? = nil
    var error: String? = nil

    /// What the area asks for: the release once a file is held over it.
    func shownPrompt(isHeld: Bool) -> String { isHeld ? heldPrompt : prompt }
}

/// A file drop area with its own button. The host reads the dropped files.
struct TranscriberDropArea: View {
    let model: TranscriberDropAreaModel
    let onChoose: () -> Void
    let onDrop: ([URL]) -> Void
    @State private var isHeld = false
    @Environment(\.transcriberLooksEnabled) private var looksEnabled

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
        VStack(spacing: TranscriberTheme.spacing8) {
            TranscriberIcon(.arrowLineUp, size: TranscriberTheme.glyphMedium)
                .foregroundStyle(TranscriberTheme.textTertiary)
                .accessibilityHidden(true)
            Text(model.shownPrompt(isHeld: isHeld))
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textPrimary)
            if let chooseTitle = model.chooseTitle {
                Button(action: onChoose) { TranscriberButtonLabel(chooseTitle) }
                    .buttonStyle(.transcriber(.secondary))
                    .fixedSize()
            }
            Text(model.hint)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textTertiary)
            if let error = model.error { TranscriberFieldError(error) }
        }
        .frame(maxWidth: .infinity)
        .padding(TranscriberTheme.spacing16)
        .background(isHeld ? TranscriberTheme.backgroundRaised : Color.clear, in: shape)
        .overlay {
            shape.strokeBorder(edgeColor,
                               style: StrokeStyle(lineWidth: isHeld ? TranscriberTheme.focusRingWidth : TranscriberTheme.hairline,
                                                  dash: isHeld ? [] : [TranscriberTheme.spacing4, TranscriberTheme.spacing3]))
                .allowsHitTesting(false)
        }
        .opacity(looksEnabled ? 1 : TranscriberTheme.disabledGraphic)
        .contentShape(shape)
        .onTapGesture { if looksEnabled, model.chooseTitle == nil { onChoose() } }
        .transcriberPointer(.hand)
        .dropDestination(for: URL.self) { urls, _ in
            guard looksEnabled, !urls.isEmpty else { return false }
            onDrop(urls)
            return true
        } isTargeted: { isHeld = $0 && looksEnabled }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(model.prompt)
    }

    private var edgeColor: Color {
        if model.error != nil { return TranscriberTheme.destructiveText }
        return isHeld ? TranscriberTheme.textPrimary : TranscriberTheme.borderStrong
    }
}
