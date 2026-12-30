// ───────────────────────────────────────────────────────────────
// MODULE: Pending Delete
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// A delete that can still be taken back. It is held in memory only: the library, the settings and
// the files stay as they are until the seconds are over. So a crash brings the item back, undo has
// nothing to rebuild, no list of deleted things is kept, and iCloud hears of nothing early. The
// pages leave the item out while it waits.
import Foundation
import Observation
import SwiftUI

// MARK: - 1. TYPES
enum PendingDeleteKind: Hashable {
    case meeting, folder, dictation, word, template, cleanupPrompt, formattingTemplate, formattingRule
    case theme, chat, voiceSample, failedDictation
}

struct PendingDelete {
    let serial = UUID()
    let kind: PendingDeleteKind
    /// Every stored id that leaves. A dictionary word holds one for each of its forms.
    let ids: Set<String>
    /// How many things the person deleted, which the notice says.
    var count = 1
    /// The real delete.
    let commit: @MainActor () -> Void
    /// Puts the selection and the place back after an undo.
    var restore: @MainActor () -> Void = {}
}

// MARK: - 2. PENDING DELETES
@MainActor
@Observable
final class PendingDeletes {
    static let seconds: Double = 8

    private(set) var batch: [PendingDelete] = []
    /// Goes up with every change, so a page that reads elsewhere knows to read again.
    private(set) var generation = 0
    /// Called after the set of hidden items changed, so the pages read again.
    @ObservationIgnored var changed: @MainActor () -> Void = {}
    @ObservationIgnored var undoManager: @MainActor () -> UndoManager? = { nil }
    /// The suspending clock stands still while the Mac sleeps, so no delete runs out unseen.
    @ObservationIgnored var wait: @Sendable (Double) async throws -> Void = {
        try await Task.sleep(for: .seconds($0), clock: .suspending)
    }
    @ObservationIgnored private var timer: Task<Void, Never>?
    @ObservationIgnored private var holders: Set<String> = []
    @ObservationIgnored private weak var registeredIn: UndoManager?
    @ObservationIgnored private var isCommitting = false
    /// The delete that runs right now, which an undo can no longer take back.
    @ObservationIgnored private var running: UUID?

    var isEmpty: Bool { batch.isEmpty }

    var message: String? {
        guard !batch.isEmpty else { return nil }
        return PendingDeleteCopy.message(kinds: Set(batch.map(\.kind)), count: batch.reduce(0) { $0 + $1.count })
    }

    func ids(_ kind: PendingDeleteKind) -> Set<String> {
        batch.reduce(into: []) { if $1.kind == kind { $0.formUnion($1.ids) } }
    }

    func hides(_ kind: PendingDeleteKind, _ id: some CustomStringConvertible) -> Bool {
        let id = id.description
        return batch.contains { $0.kind == kind && $0.ids.contains(id) }
    }

    /// A second delete within the seconds joins the first: one notice, one undo, a fresh count.
    func add(_ delete: PendingDelete) {
        guard !delete.ids.isEmpty, !delete.ids.isSubset(of: ids(delete.kind)) else { return }
        let isFirst = batch.isEmpty
        batch.append(delete)
        if isFirst { registerUndo() }
        announceChange()
        restart()
    }

    /// Takes back everything that has not run yet, also while a commit waits on an alert.
    func undo() {
        let undone = batch.filter { $0.serial != running }
        guard !undone.isEmpty else { return }
        stop()
        batch.removeAll { $0.serial != running }
        announceChange()
        for delete in undone.reversed() { delete.restore() }
    }

    /// Takes back the one delete that holds this item and leaves the others waiting. False when
    /// no delete of it can still be taken back.
    @discardableResult
    func undo(_ kind: PendingDeleteKind, id: some CustomStringConvertible) -> Bool {
        let id = id.description
        guard let delete = batch.first(where: { $0.kind == kind && $0.ids.contains(id) && $0.serial != running })
        else { return false }
        batch.removeAll { $0.serial == delete.serial }
        if batch.isEmpty { stop() }
        announceChange()
        delete.restore()
        return true
    }

    /// Runs the waiting deletes now: when the seconds are over and before the app quits. With a
    /// kind, only those run and the others keep their seconds.
    func commit(only kind: PendingDeleteKind? = nil) {
        let due = batch.filter { kind == nil || $0.kind == kind }
        guard !due.isEmpty, !isCommitting else { return }
        isCommitting = true
        if due.count == batch.count { stop() }
        // One at a time: a failed delete can hold an alert open, and whatever is added or taken
        // back meanwhile must count. An item stays hidden until its own delete has run.
        for delete in due where batch.contains(where: { $0.serial == delete.serial }) {
            running = delete.serial
            delete.commit()
            batch.removeAll { $0.serial == delete.serial }
            running = nil
        }
        isCommitting = false
        if batch.isEmpty {
            stop()
        } else if kind == nil {
            // These were added during the commit and have their seconds still.
            registerUndo()
            restart()
        }
        // A delete that failed is in the library still and shows again.
        announceChange()
    }

    /// Lets go of what another writer has already removed, so no Undo is offered for it.
    func forgetVanished(_ isGone: (PendingDelete) -> Bool) {
        guard !isCommitting, batch.contains(where: isGone) else { return }
        batch.removeAll(where: isGone)
        if batch.isEmpty { stop() }
        announceChange()
    }

    private func announceChange() {
        generation &+= 1
        changed()
    }

    /// The seconds do not run while the pointer or VoiceOver is on the notice.
    func hold(_ held: Bool, by holder: String) {
        let wasHeld = !holders.isEmpty
        if held { holders.insert(holder) } else { holders.remove(holder) }
        if wasHeld != !holders.isEmpty { restart() }
    }

    private func restart() {
        timer?.cancel()
        timer = nil
        guard !batch.isEmpty, holders.isEmpty else { return }
        let wait = wait
        timer = Task { [weak self] in
            do { try await wait(Self.seconds) } catch { return }
            guard !Task.isCancelled else { return }
            self?.commit()
        }
    }

    private func stop() {
        timer?.cancel()
        timer = nil
        holders = []
        if let registeredIn, !registeredIn.isUndoing { registeredIn.removeAllActions(withTarget: self) }
        registeredIn = nil
    }

    /// Command-Z answers through the window's undo history, so typing in a field keeps its own undo.
    private func registerUndo() {
        guard let manager = undoManager(), !manager.isUndoing else { return }
        manager.registerUndo(withTarget: self) { target in
            MainActor.assumeIsolated { target.undo() }
        }
        manager.setActionName(PendingDeleteCopy.undoActionName)
        registeredIn = manager
    }
}

// MARK: - 3. NOTICE
/// The card that says what was just deleted and offers Undo, as wide as its words.
struct PendingDeleteBar: View {
    let pending: PendingDeletes
    @State private var holder = UUID().uuidString
    @State private var isHovering = false
    @AccessibilityFocusState private var hasVoiceOver: Bool

    var body: some View {
        if let message = pending.message {
            TranscriberNotice(style: .info, presentation: .outcome, message: message,
                              actionTitle: PendingDeleteCopy.undo, action: { pending.undo() })
                .fixedSize()
                .transcriberElevation(.floating)
                .accessibilityFocused($hasVoiceOver)
                .onHover { isHovering = $0 }
                .onChange(of: isHovering || hasVoiceOver) { _, held in pending.hold(held, by: holder) }
                .onDisappear { pending.hold(false, by: holder) }
                .onChange(of: message, initial: true) { _, words in
                    TranscriberToastSpeech.announce("\(words). \(PendingDeleteCopy.undo)")
                }
        }
    }
}

// MARK: - 4. PLACE
/// The height of a bar along the foot of a page, which the notice stands above.
private struct PendingDeleteClearanceKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}

/// Floats the notice over the foot of a window's content. Nothing under it moves, and while it
/// stands the lists can scroll their last row clear of it.
private struct PendingDeleteFloat: ViewModifier {
    let pending: PendingDeletes
    @State private var clearance: CGFloat = 0
    @State private var height: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.transcriberReducedMotion) private var hostReducedMotion

    func body(content: Content) -> some View {
        let stands = pending.message != nil
        let reduced = reduceMotion || TranscriberMotion.isReduced(host: hostReducedMotion)
        content
            .contentMargins(.bottom, stands ? height + TranscriberTheme.spacing16 : nil, for: .scrollContent)
            .onPreferenceChange(PendingDeleteClearanceKey.self) { clearance = $0 }
            .overlay(alignment: .bottom) {
                ZStack {
                    if stands {
                        PendingDeleteBar(pending: pending)
                            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
                            .transition(reduced ? .identity : .move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .padding(.bottom, clearance + TranscriberTheme.spacing16)
                .animation(TranscriberMotion.animation(TranscriberMotion.reveal, reduceMotion: reduced), value: stands)
                .zIndex(TranscriberLayer.toast.zIndex)
            }
    }
}

extension View {
    /// For the content of a window or sheet that can delete.
    func pendingDeleteNotice(_ pending: PendingDeletes) -> some View {
        modifier(PendingDeleteFloat(pending: pending))
    }

    /// For a bar along the foot of a page. `stands` is false while the bar is folded away.
    func keepsDeleteNoticeAbove(_ stands: Bool = true) -> some View {
        background {
            GeometryReader { proxy in
                Color.clear.preference(key: PendingDeleteClearanceKey.self, value: stands ? proxy.size.height : 0)
            }
        }
    }
}
