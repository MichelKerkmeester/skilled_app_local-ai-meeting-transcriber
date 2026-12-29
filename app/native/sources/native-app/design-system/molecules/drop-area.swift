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

/// A file the area already holds, shown as a row with a cross.
struct TranscriberDropAreaFile: Equatable {
    var name: String
    var size: String? = nil

    init(name: String, size: String? = nil) {
        self.name = name
        self.size = size
    }

    init(url: URL) {
        let values = try? url.resourceValues(forKeys: [.fileSizeKey, .isDirectoryKey])
        name = url.lastPathComponent
        size = values?.isDirectory == true ? nil : values?.fileSize.map {
            ByteCountFormatter.string(fromByteCount: Int64($0), countStyle: .file)
        }
    }
}

/// A file drop area with its own button. The host reads the dropped files.
struct TranscriberDropArea: View {
    let model: TranscriberDropAreaModel
    var files: [TranscriberDropAreaFile] = []
    var onRemove: (Int) -> Void = { _ in }
    let onChoose: () -> Void
    let onDrop: ([URL]) -> Void
    @State private var isHeld = false
    @Environment(\.transcriberLooksEnabled) private var looksEnabled

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
        VStack(spacing: TranscriberTheme.spacing8) {
            if files.isEmpty || isHeld {
                TranscriberIcon(.arrowLineUp, size: TranscriberTheme.glyphMedium)
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .accessibilityHidden(true)
                Text(model.shownPrompt(isHeld: isHeld))
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textPrimary)
            }
            ForEach(Array(files.enumerated()), id: \.offset) { index, file in
                fileRow(index, file)
            }
            if let chooseTitle = model.chooseTitle {
                Button(action: onChoose) { TranscriberButtonLabel(chooseTitle) }
                    .buttonStyle(.transcriber(.secondary))
                    .fixedSize()
            }
            if files.isEmpty {
                Text(model.hint)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textTertiary)
            }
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
        // The whole empty area chooses. Once it holds files, its own rows and button take clicks.
        .onTapGesture { if looksEnabled, files.isEmpty { onChoose() } }
        .transcriberPointer(files.isEmpty ? .hand : .arrow)
        .dropDestination(for: URL.self) { urls, _ in
            guard looksEnabled, !urls.isEmpty else { return false }
            onDrop(urls)
            return true
        } isTargeted: { isHeld = $0 && looksEnabled }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(model.prompt)
    }

    private func fileRow(_ index: Int, _ file: TranscriberDropAreaFile) -> some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            TranscriberIcon(.fileText, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textTertiary)
                .accessibilityHidden(true)
            Text(file.name)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .transcriberCut(file.name, truncation: .middle)
            Spacer(minLength: TranscriberTheme.spacing8)
            if let size = file.size {
                Text(size)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textTertiary)
            }
            TranscriberCloseButton(action: { onRemove(index) }, help: "Remove \(file.name)")
        }
        .padding(.leading, TranscriberTheme.spacing8)
        .background(TranscriberTheme.backgroundRaised,
                    in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
    }

    private var edgeColor: Color {
        if model.error != nil { return TranscriberTheme.destructiveText }
        return isHeld ? TranscriberTheme.textPrimary : TranscriberTheme.borderStrong
    }
}

/// The outline over a whole page while files are held over it, naming where they will go.
struct TranscriberPageDropOutline: View {
    let label: String

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
        ZStack {
            shape.fill(TranscriberTheme.backgroundRaised.opacity(TranscriberTheme.disabledGraphic))
            shape.strokeBorder(TranscriberTheme.textPrimary, lineWidth: TranscriberTheme.focusRingWidth)
            HStack(spacing: TranscriberTheme.spacing8) {
                TranscriberIcon(.arrowLineUp, size: TranscriberTheme.glyphMedium)
                    .accessibilityHidden(true)
                Text(label)
                    .font(TranscriberTheme.headline())
            }
            .foregroundStyle(TranscriberTheme.textPrimary)
            .padding(.horizontal, TranscriberTheme.spacing12)
            .padding(.vertical, TranscriberTheme.spacing8)
            .background(TranscriberTheme.backgroundRaised,
                        in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
        }
        .padding(TranscriberTheme.spacing8)
        .allowsHitTesting(false)
    }
}
