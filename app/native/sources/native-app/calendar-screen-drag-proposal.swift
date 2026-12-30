// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Drag Proposal
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Where a finished drag goes. A drag knows nothing of questions or writing: it hands over what was
// asked for, and this is the one place to change when the way to the commit gate changes.
import Foundation

@MainActor
protocol CalendarDragReceiver {
    func take(_ proposal: CalendarEditProposal)
}

/// A new block becomes the draft the panel fills, so nothing is written before it has been seen and
/// Escape still drops it. A change to an event goes to the commit gate.
struct CalendarDragPageReceiver: CalendarDragReceiver {
    let model: CalendarScreenModel
    let gate: any CalendarCommitGate

    func take(_ proposal: CalendarEditProposal) {
        if proposal.kind == .create, let slot = proposal.new {
            model.drag.countNewBlock()
            model.startDraft(in: slot)
        } else {
            gate.submit(proposal)
        }
    }
}

extension CalendarScreenContext {
    var dragReceiver: any CalendarDragReceiver { CalendarDragPageReceiver(model: model, gate: gate) }
}
