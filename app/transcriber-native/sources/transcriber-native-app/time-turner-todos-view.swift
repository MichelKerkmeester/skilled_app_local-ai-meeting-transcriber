// ───────────────────────────────────────────────────────────────
// MODULE: Time Turner Todos View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import SwiftUI
import TranscriberCore

// MARK: - 2. TIME TURNER TODOS VIEW
struct TimeTurnerTodosView: View {
    @Bindable var appState: AppState
    let controller: TranscriberController
    @State private var items: [TimeTurnerRecapStore.Todo] = []
    @State private var loaded = false
    @State private var showCompleted = false
    @State private var error: String?
    @State private var revision = UUID()
    @State private var pendingDeletion: TimeTurnerRecapStore.Todo?
    @State private var deletingIDs: Set<String> = []

    var body: some View {
        VStack(alignment: .leading, spacing: rem(14)) {
            HStack {
                Text("Open to-dos").font(TranscriberTheme.font(size: 18, weight: .semibold))
                Spacer()
                Text("Newest first").font(TranscriberTheme.caption()).foregroundStyle(.secondary)
            }
            if let error { Text(error).foregroundStyle(.secondary) }
            if !loaded { ProgressView() }
            else if items.allSatisfy(\.completed) {
                Text("No open to-dos. Follow-ups from saved recaps appear here.").font(TranscriberTheme.body())
            }
            ForEach(items.filter { !$0.completed }) { row($0) }
            let completed = items.filter(\.completed)
            if !completed.isEmpty {
                DisclosureGroup("Completed (\(completed.count))", isExpanded: $showCompleted) {
                    ForEach(completed) { row($0) }
                }
            }
        }
        .padding(rem(18))
        .background(TranscriberTheme.backgroundRaised, in: RoundedRectangle(cornerRadius: rem(16)))
        .frame(maxWidth: rem(820), alignment: .leading)
        .alert("Delete to-do?", isPresented: Binding(
            get: { pendingDeletion != nil },
            set: { if !$0 { pendingDeletion = nil } }
        ), presenting: pendingDeletion) { item in
            Button("Cancel", role: .cancel) { pendingDeletion = nil }
            Button("Delete", role: .destructive) { delete(item) }
        } message: { _ in
            Text("This removes the to-do and its reminders. Your recap is kept.")
        }
        .task(id: revision) {
            let db = controller.timeTurnerRecapDatabaseURL
            let root = controller.visualMemory.store?.root
            do {
                let result = try await Task.detached(priority: .utility) {
                    try TimeTurnerRecapStore(databaseURL: db).todos(root: root, databaseURL: db)
                }.value
                guard !Task.isCancelled else { return }
                items = result
                error = nil
            } catch { if !Task.isCancelled { items = []; self.error = error.localizedDescription } }
            loaded = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .timeTurnerTodosChanged)) { _ in revision = UUID() }
        .onReceive(DistributedNotificationCenter.default().publisher(for: TranscriberNotifications.dataDidChange)) { _ in revision = UUID() }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in revision = UUID() }
    }

    private func delete(_ item: TimeTurnerRecapStore.Todo) {
        guard deletingIDs.insert(item.id).inserted else { return }
        pendingDeletion = nil
        let db = controller.timeTurnerRecapDatabaseURL
        Task {
            defer { deletingIDs.remove(item.id) }
            do {
                try await Task.detached(priority: .utility) {
                    try TimeTurnerRecapStore(databaseURL: db).deleteTodo(item.id)
                }.value
                items.removeAll { $0.id == item.id }
                NotificationCenter.default.post(name: .timeTurnerTodosChanged, object: nil)
            } catch { self.error = error.localizedDescription }
        }
    }

    private func snooze(_ item: TimeTurnerRecapStore.Todo, hours: Double?) {
        let db = controller.timeTurnerRecapDatabaseURL
        Task {
            do {
                try await Task.detached(priority: .utility) {
                    try TimeTurnerRecapStore(databaseURL: db).snoozeTodo(item.id, interval: hours.map { $0 * 3600 })
                }.value
                NotificationCenter.default.post(name: .timeTurnerTodosChanged, object: nil)
            } catch { self.error = error.localizedDescription }
        }
    }

    private func reminderSections(for item: TimeTurnerRecapStore.Todo) -> [TranscriberActionSection] {
        var sections = [TranscriberActionSection(id: "todo-reminder", actions: [
            TranscriberAction(id: "remind-12", title: "Every 12 hours", symbol: "bell") { snooze(item, hours: 12) },
            TranscriberAction(id: "remind-24", title: "Every 24 hours", symbol: "bell") { snooze(item, hours: 24) },
        ])]
        if item.remindAt != nil {
            sections.append(TranscriberActionSection(id: "todo-reminder-off", actions: [
                TranscriberAction(id: "remind-off", title: "Off", symbol: "bell") { snooze(item, hours: nil) },
            ]))
        }
        return sections
    }

    private func row(_ item: TimeTurnerRecapStore.Todo) -> some View {
        HStack(spacing: rem(12)) {
            Button {
                let db = controller.timeTurnerRecapDatabaseURL
                Task {
                    do {
                        try await Task.detached(priority: .utility) {
                            try TimeTurnerRecapStore(databaseURL: db).setTodo(item.id, completed: !item.completed)
                        }.value
                        NotificationCenter.default.post(name: .timeTurnerTodosChanged, object: nil)
                    } catch { self.error = error.localizedDescription }
                }
            } label: { TranscriberIcon(item.completed ? .checkCircle : .circle, size: TranscriberTheme.glyphMedium, weight: item.completed ? .state : .line) }
            .buttonStyle(.plain).accessibilityLabel(item.completed ? "Reopen to-do" : "Complete to-do")
            VStack(alignment: .leading, spacing: rem(4)) {
                Text(item.title).font(TranscriberTheme.body()).strikethrough(item.completed)
                Text("Created " + item.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(TranscriberTheme.caption()).foregroundStyle(.secondary)
                if let next = item.remindAt, !item.completed {
                    Text("Reminder " + next.formatted(date: .abbreviated, time: .shortened))
                        .font(TranscriberTheme.caption()).foregroundStyle(.secondary)
                }
            }
            Spacer()
            if !item.completed {
                TranscriberMenuTrigger(itemID: "todo.reminder.\(item.id)", title: "Remind me about " + item.title,
                                  sections: reminderSections(for: item), keepsSectionTitles: true,
                                  help: "Repeats while \(AppIdentity.displayName) is running until completed or turned off",
                                  variant: .list) {
                    TranscriberIcon(item.remindAt == nil ? .bell : .bellRinging, size: TranscriberTheme.glyphMedium)
                }
                .fixedSize().accessibilityLabel("Remind me about " + item.title)
            }
            Button {
                let db = controller.timeTurnerRecapDatabaseURL
                Task {
                    do {
                        if let saved = try await Task.detached(priority: .utility, operation: {
                            try TimeTurnerRecapStore(databaseURL: db, readOnly: true).load(key: item.recapKey)
                        }).value { appState.openTimeTurnerRecap(saved) } else { revision = UUID() }
                    } catch { self.error = error.localizedDescription }
                }
            } label: { TranscriberIcon(.arrowSquareOut, size: TranscriberTheme.glyphMedium) }
            .controlSize(TranscriberTheme.controlSize(.small)).help("View recap").accessibilityLabel("View supporting recap")
            Button { pendingDeletion = item } label: {
                if deletingIDs.contains(item.id) {
                    ProgressView().controlSize(TranscriberTheme.controlSize(.small)).frame(width: rem(28), height: rem(28))
                } else {
                    TranscriberIcon(.trash, size: TranscriberTheme.glyphSmall)
                        .foregroundStyle(TranscriberTheme.destructiveText)
                        .frame(width: rem(28), height: rem(28))
                }
            }
            .buttonStyle(.transcriber(.quiet))
            .help("Delete to-do").accessibilityLabel("Delete to-do")
        }
        .disabled(deletingIDs.contains(item.id))
        .padding(rem(10))
        .background(appState.timeTurnerFocusedTodo == item.id ? TranscriberTheme.accent.opacity(0.12) : Color.clear, in: RoundedRectangle(cornerRadius: rem(8)))
    }
}

// MARK: - 3. NOTIFICATION NAME EXTENSION
extension Notification.Name {
    static let timeTurnerRecapSaved = Notification.Name("transcriber.timeTurnerRecapSaved")
    static let timeTurnerTodosChanged = Notification.Name("transcriber.timeTurnerTodosChanged")
}

// MARK: - 4. RECAP SCHEDULE SETTINGS
struct RecapScheduleSettings: View {
    let controller: TranscriberController
    @State private var catalog = SettingsPresentationCatalog()
    @State private var customModel = ""
    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            Text("Recap settings").font(TranscriberTheme.headline())
            SettingsRow(label: "Backend") { TranscriberSettingControl(controller: controller, id: "recap_provider") }
            if let selection = controller.appState.config.recapModelSelection {
                if ["ollama", "lmstudio", "custom_llm"].contains(selection.backend) {
                    SettingsRow(label: "Model") {
                        TextField("Model ID", text: $customModel)
                            .onSubmit {
                                let value = customModel.trimmingCharacters(in: .whitespacesAndNewlines)
                                guard !value.isEmpty, value.utf8.count <= 256 else { return }
                                controller.updateConfig { $0.recapModelSelection?.model = value }
                            }
                    }.task(id: selection.backend + "|" + selection.model) { customModel = selection.model }
                } else {
                    SettingsRow(label: "Model") { TranscriberSettingControl(controller: controller, id: "recap_model") }
                }
                SettingsNote("Uses your existing provider connection. Meeting and Computer Use selections stay unchanged.")
            }
            Divider()
            SettingsRow(label: "Automatic recap") { TranscriberSettingControl(controller: controller, id: "recap_schedule") }
            if controller.appState.config.recapSchedule != "off" {
                SettingsRow(label: "Generate at") { TranscriberSettingControl(controller: controller, id: "recap_schedule_hour") }
            }
            SettingsNote("Runs while \(AppIdentity.displayName) is open. The notification opens your recap.")
        }.padding(rem(18)).frame(width: rem(480))
        .environment(\.transcriberSettingDefinitions, catalog.definitions(for: controller))
    }
}
