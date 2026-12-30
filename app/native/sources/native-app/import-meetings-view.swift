// ───────────────────────────────────────────────────────────────
// MODULE: Import Meetings View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The sheet "Import meetings": choose files, check the meetings, import. Nothing is stored
// before the Import button.
import SwiftUI
import UniformTypeIdentifiers
import TranscriberCore

/// What opens the sheet: the files already dropped on the page, if any.
struct ImportRequest: Identifiable {
    let id = UUID()
    var urls: [URL] = []
}

/// The state a picture of the sheet opens with. Nil in the app.
struct ImportMeetingsPreviewState {
    var files: [URL] = []
    var preview: ImportPreview? = nil
    var isBusy = false
    var errorMessage: String? = nil
    var imported: Int? = nil
}

private enum ImportRowFocus: Hashable {
    case title(String)
    case date(String)
}

struct ImportMeetingsView: View {
    let controller: TranscriberController
    @Environment(\.dismiss) private var dismiss
    @PresentingWindowSize private var presentingContentSize
    @State private var choosingFiles = false
    @State private var chosen: ImportChosenFiles
    @State private var preview: ImportPreview?
    @State private var busy: Bool
    @State private var errorMessage: String?
    @State private var imported: Int?
    @State private var reading: Task<Void, Never>?
    @FocusState private var focus: ImportRowFocus?

    init(controller: TranscriberController, urls: [URL] = [], previewState: ImportMeetingsPreviewState? = nil) {
        self.controller = controller
        var files = ImportChosenFiles()
        files.add(previewState?.files ?? urls)
        _chosen = State(initialValue: files)
        _preview = State(initialValue: previewState?.preview)
        _busy = State(initialValue: previewState?.isBusy ?? false)
        _errorMessage = State(initialValue: previewState?.errorMessage)
        _imported = State(initialValue: previewState?.imported)
    }

    /// The export path in scalable text, so a reader can read the steps at their own text size.
    static let exportSteps: [(title: String, detail: String)] = [
        (MeetingsCopy.ImportCopy.exportOpenTitle, MeetingsCopy.ImportCopy.exportOpenDetail),
        (MeetingsCopy.ImportCopy.exportRequestTitle, MeetingsCopy.ImportCopy.exportRequestDetail),
        (MeetingsCopy.ImportCopy.exportSelectTitle, MeetingsCopy.ImportCopy.exportSelectDetail),
    ]

    private static var contentTypes: [UTType] {
        [.zip, .commaSeparatedText, .plainText, .folder]
            + ["md", "vtt", "srt"].compactMap { UTType(filenameExtension: $0) }
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            if let imported {
                doneContent(imported)
            } else if let preview {
                previewContent(preview)
            } else {
                chooseContent
            }
            if let errorMessage {
                Text(errorMessage)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.destructiveText)
                    .textSelection(.enabled)
                    .padding(.horizontal, TranscriberTheme.spacing24)
                    .padding(.vertical, TranscriberTheme.spacing8)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            footer
        }
        .frame(width: sheetSize.width, height: sheetSize.height, alignment: .top)
        .foregroundStyle(TranscriberTheme.textPrimary)
        .background(TranscriberTheme.backgroundBase)
        .interactiveDismissDisabled(busy && reading == nil)
        .fileImporter(isPresented: $choosingFiles, allowedContentTypes: Self.contentTypes,
                      allowsMultipleSelection: true) { result in
            switch result {
            case .failure(let error): errorMessage = error.localizedDescription
            case .success(let urls): add(urls)
            }
        }
        .onDisappear { reading?.cancel() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
            Text(MeetingsCopy.ImportCopy.title)
                .font(TranscriberTheme.title2())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Text(subtitle)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textRow)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, TranscriberTheme.spacing24)
        .padding(.top, TranscriberTheme.spacing20)
    }

    private var subtitle: String {
        if imported != nil { return MeetingsCopy.ImportCopy.finished }
        guard let preview else { return MeetingsCopy.ImportCopy.chooseSubtitle }
        if preview.isEmpty { return MeetingsCopy.ImportCopy.nothingFound }
        return MeetingsCopy.ImportCopy.summary(found: preview.foundCount,
                                               waiting: preview.waitingForDateCount,
                                               before: preview.importedBeforeCount)
    }

    // MARK: - 1. CHOOSE

    private var chooseContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                TranscriberDropArea(
                    model: TranscriberDropAreaModel(
                        prompt: MeetingsCopy.ImportCopy.dropPrompt,
                        heldPrompt: MeetingsCopy.ImportCopy.dropHeld,
                        hint: MeetingsCopy.ImportCopy.dropHint,
                        chooseTitle: chosen.isEmpty ? MeetingsCopy.ImportCopy.chooseFiles
                            : MeetingsCopy.ImportCopy.addAnother,
                        error: chosen.refusedMessage),
                    files: chosen.urls.map(TranscriberDropAreaFile.init(url:)),
                    onRemove: { chosen.remove(at: $0) },
                    onChoose: { choosingFiles = true },
                    onDrop: add)
                    .disabled(busy)
                // A row someone opens reads in the text ink, not the gray of a caption.
                DisclosureGroup(MeetingsCopy.ImportCopy.exportDisclosure) {
                    exportStepsCard
                        .padding(.top, TranscriberTheme.spacing8)
                }
                .font(TranscriberTheme.captionMedium())
                .disclosureGroupStyle(TranscriberDisclosureStyle(metric: { rem($0) },
                                                                 labelInk: TranscriberTheme.textRow))
            }
            .padding(.horizontal, TranscriberTheme.spacing24)
            .padding(.vertical, TranscriberTheme.spacing16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private var exportStepsCard: some View {
        TranscriberCard(style: .inset, inset: 0) {
            VStack(spacing: 0) {
                ForEach(Array(Self.exportSteps.enumerated()), id: \.offset) { index, step in
                    if index > 0 {
                        TranscriberDivider(tone: .surface)
                            .padding(.horizontal, TranscriberTheme.spacing16)
                    }
                    HStack(alignment: .center, spacing: TranscriberTheme.spacing12 + TranscriberTheme.spacing2) {
                        Text("\(index + 1)")
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textPrimary)
                            .frame(width: ImportMeetingsMetrics.stepNumberSide,
                                   height: ImportMeetingsMetrics.stepNumberSide)
                            .background(TranscriberTheme.surfaceSelected, in: Circle())
                            .overlay {
                                Circle().strokeBorder(TranscriberTheme.surfaceMark,
                                                      lineWidth: TranscriberTheme.hairline)
                            }
                            .accessibilityHidden(true)
                        VStack(alignment: .leading,
                               spacing: TranscriberTheme.spacing4 - TranscriberTheme.hairline) {
                            Text(step.title)
                                .font(TranscriberTheme.headline())
                                .foregroundStyle(TranscriberTheme.textPrimary)
                            Text(step.detail)
                                .font(TranscriberTheme.callout())
                                .foregroundStyle(TranscriberTheme.textRow)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, TranscriberTheme.spacing16)
                    .frame(minHeight: ImportMeetingsMetrics.stepRowHeight)
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(MeetingsCopy.ImportCopy.exportAccessibility)
    }

    // MARK: - 2. PREVIEW

    private func previewContent(_ preview: ImportPreview) -> some View {
        VStack(spacing: 0) {
            SidebarFadingScroll(surface: TranscriberTheme.backgroundBase,
                                cue: .words(leadingInset: TranscriberTheme.spacing24),
                                keepsSystemScroller: true,
                                bottomInset: TranscriberTheme.spacing16) {
                LazyVStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                    if !preview.files.items.isEmpty {
                        heading(MeetingsCopy.ImportCopy.filesHeading)
                        ForEach(preview.files.items) { item in
                            fileRow(item).modifier(SidebarWholeRow())
                        }
                    }
                    if !preview.granola.isEmpty {
                        heading(MeetingsCopy.ImportCopy.granolaHeading)
                        ForEach(Array(preview.granola.prefix(50).enumerated()), id: \.offset) { _, record in
                            granolaRow(record, before: preview.importedGranola.contains(record.id))
                                .modifier(SidebarWholeRow())
                        }
                        if preview.granola.count > 50 {
                            note(MeetingsCopy.ImportCopy.granolaLimit).modifier(SidebarWholeRow())
                        }
                    }
                    if !preview.files.skipped.isEmpty {
                        heading(MeetingsCopy.ImportCopy.skippedHeading)
                        ForEach(Array(preview.files.skipped.enumerated()), id: \.offset) { _, file in
                            note("\(file.name): \(file.reason)").modifier(SidebarWholeRow())
                        }
                    }
                }
                .padding(.horizontal, TranscriberTheme.spacing24)
                .padding(.vertical, TranscriberTheme.spacing16)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            if !preview.isEmpty {
                Text(MeetingsCopy.ImportCopy.landing(preview.folderNames))
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textRow)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, TranscriberTheme.spacing24)
                    .padding(.vertical, TranscriberTheme.spacing8)
            }
        }
        .disabled(busy)
    }

    private func heading(_ text: String) -> some View {
        Text(text)
            .font(TranscriberTheme.sectionHeading())
            .foregroundStyle(TranscriberTheme.textTertiary)
            .accessibilityAddTraits(.isHeader)
            .modifier(SidebarWholeRow())
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .font(TranscriberTheme.caption())
            .foregroundStyle(TranscriberTheme.textTertiary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func fileRow(_ item: FileImportPreviewItem) -> some View {
        TranscriberCard(style: .inset, inset: TranscriberTheme.spacing12) {
            HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing8) {
                Toggle(MeetingsCopy.ImportCopy.importThis, isOn: included(item))
                    .toggleStyle(ZoomedCheckboxStyle())
                    .disabled(item.alreadyImported)
                    .transcriberHelp(MeetingsCopy.ImportCopy.importThis)
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing6) {
                    HStack(spacing: TranscriberTheme.spacing8) {
                        titleField(item)
                        dateField(item)
                    }
                    facts(item)
                }
            }
        }
        .disabled(item.alreadyImported)
    }

    private func titleField(_ item: FileImportPreviewItem) -> some View {
        let id = item.id
        return TextField("", text: title(item))
            .textFieldStyle(.plain)
            .focused($focus, equals: .title(id))
            .transcriberField(MeetingsCopy.ImportCopy.titlePlaceholder, value: item.title,
                              isFocused: focus == .title(id), isInvalid: item.title.isEmpty,
                              font: TranscriberTheme.callout(),
                              accessibilityLabel: MeetingsCopy.ImportCopy.titlePlaceholder)
            .onKeyPress(.upArrow) { step(.title(id), by: -1) }
            .onKeyPress(.downArrow) { step(.title(id), by: 1) }
            .onSubmit { step(.title(id), by: 1) }
            .onExitCommand { focus = nil }
    }

    private func dateField(_ item: FileImportPreviewItem) -> some View {
        let id = item.id
        let text = preview?.dateText(for: item) ?? ""
        return TextField("", text: date(item))
            .textFieldStyle(.plain)
            .focused($focus, equals: .date(id))
            .transcriberField(MeetingsCopy.ImportCopy.datePlaceholder, value: text,
                              isFocused: focus == .date(id),
                              isInvalid: preview?.badDates.contains(id) == true,
                              leadingSymbol: "calendar", font: TranscriberTheme.callout(),
                              accessibilityLabel: MeetingsCopy.ImportCopy.datePlaceholder)
            .frame(width: ImportMeetingsMetrics.dateWidth)
            .onKeyPress(.upArrow) { step(.date(id), by: -1) }
            .onKeyPress(.downArrow) { step(.date(id), by: 1) }
            .onSubmit { step(.date(id), by: 1) }
            .onExitCommand { focus = nil }
    }

    @ViewBuilder
    private func facts(_ item: FileImportPreviewItem) -> some View {
        let id = item.id
        note(item.fileNames.joined(separator: ", "))
        if preview?.badDates.contains(id) == true, focus != .date(id) {
            TranscriberFieldError(MeetingsCopy.ImportCopy.dateError(ImportDateText.errorExample))
        }
        if item.alreadyImported {
            note(MeetingsCopy.ImportCopy.importedBefore)
        } else {
            ForEach(Array(item.shownWarnings.enumerated()), id: \.offset) { _, warning in
                HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing4) {
                    if warning.code == .unclearDate {
                        Text(MeetingsCopy.ImportCopy.check)
                            .font(TranscriberTheme.captionMedium())
                            .foregroundStyle(TranscriberTheme.warningText)
                    }
                    Text(warning.message)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textRow)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        if let file = item.pairedTranscriptFile, !item.alreadyImported {
            Toggle(MeetingsCopy.ImportCopy.useTranscript(file), isOn: paired(item))
                .toggleStyle(ZoomedCheckboxStyle(showsLabel: true))
                .font(TranscriberTheme.caption())
        }
        if item.date == nil, let suggested = item.suggestedDate, !item.alreadyImported {
            Button {
                preview?.useSuggestedDate(id)
            } label: {
                TranscriberButtonLabel(MeetingsCopy.ImportCopy.useChangeDate(ImportDateText.written(suggested)))
            }
            .buttonStyle(.transcriber(.secondary))
            .fixedSize()
        }
    }

    private func granolaRow(_ record: GranolaImportRecord, before: Bool) -> some View {
        TranscriberCard(style: .inset, inset: TranscriberTheme.spacing12) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                Text(record.title.isEmpty ? MeetingsCopy.ImportCopy.untitledDocument : record.title)
                    .font(TranscriberTheme.headline())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                note(MeetingsCopy.ImportCopy.createdLine(
                    TranscriberDateFormatting.listDateTime(record.createdAt), record.workspace))
                if before { note(MeetingsCopy.ImportCopy.importedBefore) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - 3. BINDINGS AND KEYS

    private func title(_ item: FileImportPreviewItem) -> Binding<String> {
        Binding(get: { preview?.item(item.id)?.title ?? "" },
                set: { value in preview?.update(item.id) { $0.title = value } })
    }

    private func date(_ item: FileImportPreviewItem) -> Binding<String> {
        Binding(get: { preview?.item(item.id).map { preview?.dateText(for: $0) ?? "" } ?? "" },
                set: { preview?.type(date: $0, for: item.id) })
    }

    private func included(_ item: FileImportPreviewItem) -> Binding<Bool> {
        Binding(get: { !item.alreadyImported && preview?.item(item.id)?.isIncluded == true },
                set: { value in preview?.update(item.id) { $0.isIncluded = value } })
    }

    private func paired(_ item: FileImportPreviewItem) -> Binding<Bool> {
        Binding(get: { preview?.item(item.id)?.usePairedTranscript == true },
                set: { value in preview?.update(item.id) { $0.usePairedTranscript = value } })
    }

    /// Up and Down walk the rows in the same column, and Return goes to the next row.
    private func step(_ from: ImportRowFocus, by offset: Int) -> KeyPress.Result {
        guard let preview else { return .ignored }
        switch from {
        case .title(let id):
            guard let next = preview.neighbor(of: id, by: offset) else { return .handled }
            focus = .title(next)
        case .date(let id):
            guard let next = preview.neighbor(of: id, by: offset) else { return .handled }
            focus = .date(next)
        }
        return .handled
    }

    // MARK: - 4. DONE AND FOOTER

    private func doneContent(_ count: Int) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            Label {
                Text(MeetingsCopy.ImportCopy.result(imported: count))
                    .foregroundStyle(TranscriberTheme.textPrimary)
            } icon: {
                TranscriberIcon(.checkCircle, size: TranscriberTheme.glyphMedium)
                    .foregroundStyle(TranscriberTheme.successText)
            }
            .font(TranscriberTheme.font(.headline))
            Spacer(minLength: 0)
        }
        .padding(.horizontal, TranscriberTheme.spacing24)
        .padding(.top, TranscriberTheme.spacing16)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var footer: some View {
        let layout = ImportFooter.resolve(hasFiles: !chosen.isEmpty, preview: preview,
                                          isDone: imported != nil, isBusy: busy, isEditing: focus != nil)
        return TranscriberSheetFooter(height: 60) {
            if let leading = layout.leading {
                footerButton(leading)
            }
            if layout.showsProgress {
                ProgressView().transcriberSpinner()
                Text(preview == nil ? MeetingsCopy.ImportCopy.reading : MeetingsCopy.ImportCopy.importing)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textRow)
            }
            if layout.showsPrivacyNote {
                TranscriberIcon(.lockSimple, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .accessibilityHidden(true)
                Text(MeetingsCopy.ImportCopy.privacyNote)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textRow)
            }
            Spacer(minLength: TranscriberTheme.spacing8)
            ForEach(layout.trailing, id: \.title) { item in
                footerButton(item)
            }
        }
        // Return runs Done once the import has finished, and Escape closes the sheet too.
        .background {
            if imported != nil {
                Button(MeetingsCopy.ImportCopy.done) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                    .opacity(0)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
    }

    private func footerButton(_ item: ImportFooter.Item) -> some View {
        Button { perform(item.action) } label: {
            TranscriberSheetActionLabel(item.title)
        }
        .buttonStyle(.transcriber(item.isPrimary ? .primary : .secondary))
        .keyboardShortcut(shortcut(for: item.key))
        // Cancel stays usable while files are read, and stops the reading.
        .disabled(item.action == .cancel ? busy && reading == nil : !item.isEnabled || busy)
    }

    private func shortcut(for key: ImportFooter.Key?) -> KeyboardShortcut? {
        switch key {
        case .returnKey: return .defaultAction
        case .escape: return focus == nil ? .cancelAction : nil
        case nil: return nil
        }
    }

    private func perform(_ action: ImportFooter.Action) {
        switch action {
        case .cancel:
            reading?.cancel()
            dismiss()
        case .done: dismiss()
        case .preview: read()
        case .back: preview = nil; errorMessage = nil
        case .importMeetings: store()
        }
    }

    private func add(_ urls: [URL]) {
        errorMessage = nil
        preview = nil
        chosen.add(urls)
    }

    private var sheetSize: CGSize {
        TranscriberZoomWindowSizing.sheetContentSize(
            base: CGSize(width: 620, height: imported != nil ? 220 : (preview == nil ? 520 : 640)),
            factor: TranscriberTheme.zoom.factor, screen: NSScreen.main?.visibleFrame.size,
            presenting: presentingContentSize
        )
    }

    // MARK: - 5. READ AND STORE

    /// Reads the chosen files into the preview, off the main thread. Nothing is stored.
    private func read() {
        let files = chosen
        busy = true
        errorMessage = nil
        reading = Task { @MainActor in
            defer { busy = false; reading = nil }
            do {
                let result = try await ImportPreview.read(files, controller: controller)
                try Task.checkCancellation()
                preview = result
            } catch is CancellationError {
            } catch { errorMessage = error.localizedDescription }
        }
    }

    private func store() {
        guard let preview else { return }
        focus = nil
        busy = true
        errorMessage = nil
        Task { @MainActor in
            defer { busy = false }
            var count = 0
            do {
                if !preview.granola.isEmpty {
                    count += try await controller.importGranolaMeetings(preview.granola).imported
                }
                if !preview.files.items.isEmpty {
                    count += try await controller.importFileMeetings(preview.itemsToImport).imported
                }
                imported = count
            } catch {
                errorMessage = count > 0
                    ? MeetingsCopy.ImportCopy.partlyImported(count, error.localizedDescription)
                    : MeetingsCopy.ImportCopy.nothingImported(error.localizedDescription)
            }
        }
    }
}

extension ImportPreview {
    /// Reads both kinds of file. A Granola export goes through its own reader, everything else
    /// through the file reader, and neither stores anything.
    @MainActor
    static func read(_ chosen: ImportChosenFiles, controller: TranscriberController) async throws -> ImportPreview {
        var result = ImportPreview()
        let granolaURLs = chosen.granolaURLs
        if !granolaURLs.isEmpty {
            // A detached task does not take the caller's cancellation, so Cancel is passed on.
            let worker = Task.detached(priority: .userInitiated) {
                try GranolaImport.read(files: granolaURLs)
            }
            result.granola = try await withTaskCancellationHandler {
                try await worker.value
            } onCancel: {
                worker.cancel()
            }
            try Task.checkCancellation()
            result.importedGranola = await controller.importedGranolaIDs(result.granola)
        }
        if !chosen.textURLs.isEmpty {
            result.files = try await controller.fileImportPreview(urls: chosen.textURLs)
        }
        return result
    }
}

// MARK: - IMPORT METRICS
private enum ImportMeetingsMetrics {
    static var stepNumberSide: CGFloat { rem(24) }
    static var stepRowHeight: CGFloat { rem(62) }
    static var dateWidth: CGFloat { rem(180) }
}
