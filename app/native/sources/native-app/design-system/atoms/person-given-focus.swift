// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Person Given Focus
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

// MARK: - 1. PERSON GIVEN FOCUS
/// The gate that keeps a focusable part from taking the keyboard by itself. The part accepts
/// focus from an edit press or Tab only, so it never takes the keyboard when a window opens
/// or when the view that held it leaves. A focus arrival counts as given by a person from a
/// press on the part, from a Tab arrival, from assistive focus landing on it, or from a code
/// move the caller marks through `codeGaveFocus`. Any other arrival hands the keyboard back
/// on the next turn, when a press that began with the arrival has had its say. A mark ends
/// after a short wait and a code mark also ends when the focus leaves, so a mark that brings
/// no arrival cannot arm a later one.
private struct TranscriberPersonGivenFocusModifier: ViewModifier {
    /// Whether this part holds the keyboard focus now, as the caller binding reads it.
    let isFocused: Bool
    /// Gives the keyboard up. The caller clears its own focus binding in this closure.
    let clearFocus: () -> Void
    /// Whether assistive focus stands on this part, read live from the caller binding. The
    /// caller keeps its own accessibility focus binding beside this call, at the place its
    /// chain already had it. The gate calls this at decision time, so an assistive arrival
    /// that lands with the keyboard focus counts.
    var axFocused: () -> Bool = { false }
    /// Set true before a code move that means to take the focus, such as a press closure that
    /// sets focus, a move to the next tag or a picked tab. The gate accepts that arrival and
    /// clears the flag, so one meant move never covers a later arrival.
    var codeGaveFocus: Binding<Bool>? = nil
    /// A part that cannot move takes no focus.
    var isEnabled: Bool = true
    /// Runs while the part holds the keyboard, so a host page can leave its keys to the part.
    var onFocusChange: ((Bool) -> Void)? = nil
    @State private var pressGaveFocus = false
    @State private var pressMarkGeneration = 0
    @State private var codeMarkGeneration = 0
    @State private var modality = TranscriberFocusModality.shared

    /// Whether a person gave this part the keyboard: a press on it, a Tab arrival, assistive
    /// focus landing on it, or a code move the caller marked as meant.
    private var personGaveFocus: Bool {
        pressGaveFocus || axFocused() || modality.lastKeyWasTab || codeGaveFocus?.wrappedValue == true
    }

    func body(content: Content) -> some View {
        content
            // This part accepts focus from a press or Tab only. The zero distance drag says
            // so on a press, with or without keyboard navigation, and the pull says so at
            // its first step, as the pane edges already did beside their own gestures.
            .focusable(isEnabled, interactions: .edit)
            .simultaneousGesture(DragGesture(minimumDistance: 0).onChanged { _ in pressGaveFocus = true })
            // A mark lives only long enough to cover the arrival and the decision wait
            // beside it. A press that never brings the focus, and a code mark set again
            // while the part already holds it, end here instead of arming a later arrival.
            // Ending a mark never takes the focus: a part that holds it by an accepted
            // arrival keeps it, as a held pull keeps its focus to its end.
            .onChange(of: pressGaveFocus) { _, pressed in
                guard pressed else { return }
                pressMarkGeneration += 1
                let generation = pressMarkGeneration
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(300))
                    if pressMarkGeneration == generation {
                        pressGaveFocus = false
                    }
                }
            }
            .onChange(of: codeGaveFocus?.wrappedValue == true) { _, marked in
                guard marked, let codeGaveFocus else { return }
                codeMarkGeneration += 1
                let generation = codeMarkGeneration
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(300))
                    if codeMarkGeneration == generation {
                        codeGaveFocus.wrappedValue = false
                    }
                }
            }
            .onChange(of: isFocused) { _, focused in
                if focused && !personGaveFocus {
                    // Decide after a short wait, when a press that began with this arrival
                    // and an assistive landing that arrived with it have both said so.
                    Task { @MainActor in
                        try? await Task.sleep(for: .milliseconds(50))
                        if isFocused && !personGaveFocus {
                            clearFocus()
                        } else if isFocused {
                            accept()
                        }
                    }
                    return
                }
                if focused {
                    accept()
                } else {
                    pressGaveFocus = false
                    endCodeMarkOnLoss()
                    onFocusChange?(false)
                }
            }
            // A focused part that leaves the page reports its focus loss here, so its host
            // stops keeping its keys for a part it no longer shows.
            .onDisappear { if isFocused { onFocusChange?(false) } }
    }

    /// Ends a code mark when the focus leaves, on the next turn. A move from one tag to the
    /// next sets the mark and the next tag in the same change, so the next tag still sees
    /// the mark at its arrival and spends it there. This turn then ends the mark, so no
    /// later arrival can use it.
    private func endCodeMarkOnLoss() {
        guard let codeGaveFocus else { return }
        let generation = codeMarkGeneration
        Task { @MainActor in
            await Task.yield()
            if codeMarkGeneration == generation {
                codeGaveFocus.wrappedValue = false
            }
        }
    }

    /// Accepts an arrival a person gave and spends a marked code move.
    private func accept() {
        codeGaveFocus?.wrappedValue = false
        onFocusChange?(true)
    }
}

extension View {
    /// Gates the keyboard focus of a part that a person may give the focus by Tab, by press
    /// or by assistive focus, and never by itself. The caller keeps its own `.focused` and
    /// accessibility focus bindings beside this call and clears the keyboard binding in
    /// `clearFocus` when the gate hands the keyboard back. A press closure that sets focus
    /// marks the arrival through `codeGaveFocus` first, and so does any other code move
    /// that means to take the focus.
    func transcriberPersonGivenFocus(
        isFocused: Bool,
        clearFocus: @escaping () -> Void,
        axFocused: @escaping () -> Bool = { false },
        codeGaveFocus: Binding<Bool>? = nil,
        isEnabled: Bool = true,
        onFocusChange: ((Bool) -> Void)? = nil
    ) -> some View {
        modifier(TranscriberPersonGivenFocusModifier(
            isFocused: isFocused, clearFocus: clearFocus, axFocused: axFocused,
            codeGaveFocus: codeGaveFocus, isEnabled: isEnabled, onFocusChange: onFocusChange))
    }
}
