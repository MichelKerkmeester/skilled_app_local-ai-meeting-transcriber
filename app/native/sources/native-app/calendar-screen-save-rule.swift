// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Save Rule
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The one pure rule for what happens to a draft on every trigger: Return, a click away, choosing
// another event or day, leaving the page, Escape, quitting, the send button. It reads only the
// state of the draft and decides; no model, no gate, no write. The commit gate stays the only
// door to a write.
import Foundation

// MARK: - 1. TRIGGERS

/// What can happen to a draft: the triggers the person can pull.
enum CalendarSaveTrigger: Equatable {
    /// Return in a one-line field: title, date, time, length, place.
    case returnInField
    /// Command-Return anywhere in the form.
    case commandReturn
    /// A click outside the form. Another field, a menu, a calendar popup or the guest list of
    /// the form is inside it and never reaches this trigger.
    case clickAway
    /// Choosing another event or day.
    case chooseOther
    /// Leaving the page: the side nav, Command-1 to 9, another tab.
    case leave
    /// The Escape key.
    case escape
    /// Quitting the app.
    case quit
    /// The Send invite or Send update button at the foot of the form.
    case sendButton
    /// "Save without mail" in the arrow menu beside the send button.
    case saveQuietButton
}

// MARK: - 2. DECISIONS

/// What the rule decides for one trigger on one draft.
enum CalendarSaveDecision: Equatable {
    /// Write the draft now, without mail; the gate asks what it must (series scope).
    case save
    /// Write the draft and send mail; the button was the yes, so no second mail question.
    case send
    /// Ask with the shared dialog: send, save without mail, keep editing, or discard.
    case askLeave
    /// Ask "Discard this event?" with Keep editing and Discard.
    case askDiscard
    /// Put the stored values back and close, without a write.
    case revert
    /// Drop the draft silently; it holds no work.
    case drop
    /// Close silently; an unchanged event has nothing to save.
    case close
    /// Keep the form open; the cursor stands in the field that needs work.
    case stay
    /// A write is running; this trigger waits for it.
    case wait
}

// MARK: - 3. STATE

/// The state of the draft the rule reads. Every input the decision needs, and nothing else.
struct CalendarSaveState: Equatable {
    /// A new draft, not a stored event.
    let isNew: Bool
    /// The event has guests, or guests are being removed from a stored event (they may get mail).
    let hasGuests: Bool
    /// The title is not empty.
    let hasTitle: Bool
    /// A field holds text that cannot be read.
    let hasUnreadText: Bool
    /// The guest field holds a typed address not yet added.
    let hasUnaddedGuest: Bool
    /// A write of this draft is running.
    let isWriteRunning: Bool
    /// The draft differs from the stored event, or holds input a drop would lose.
    let holdsWork: Bool
}

// MARK: - 4. THE RULE

enum CalendarScreenSaveRule {
    /// The one rule for what happens on every trigger, by every state of the draft.
    ///
    /// Without guests a new event with a title, or a changed event, saves itself on Return in a
    /// one-line field, Command-Return, a click away, another choice or leaving. With guests
    /// nothing is saved or sent by itself; the foot button is the yes, and a click away or
    /// leaving asks. An unchanged event closes silently either way. Escape never writes and
    /// never sends. No title or unreadable text never writes and never drops: the form stays.
    /// An unadded guest address blocks every write, and Escape treats it as the work it is.
    static func decide(trigger: CalendarSaveTrigger, state: CalendarSaveState) -> CalendarSaveDecision {
        // Every trigger waits for a running write, including Escape. The write may still land;
        // a second decision must not overtake it.
        if state.isWriteRunning { return .wait }

        switch trigger {
        case .escape:
            // Escape never writes and never sends. Text that cannot be read stays for the person
            // to fix; other work, an unadded guest address among it, asks before it is dropped.
            if state.hasUnreadText { return .stay }
            if state.isNew { return state.holdsWork ? .askDiscard : .drop }
            if state.holdsWork { return .revert }
            return .close
        case .returnInField, .commandReturn:
            // Return in the guest field adds the guest; the form handles that before the rule.
            if state.hasUnreadText || state.hasUnaddedGuest || !state.hasTitle { return .stay }
            if !state.holdsWork { return .close }
            // With guests nothing is saved or sent by itself; the foot button is the yes.
            return state.hasGuests ? .stay : .save
        case .clickAway, .chooseOther, .leave:
            if state.hasUnreadText || state.hasUnaddedGuest { return .stay }
            if !state.holdsWork {
                // Only an untouched new draft goes away without a word. An unchanged stored
                // event closes silently, with or without guests.
                return state.isNew && !state.hasTitle ? .drop : .close
            }
            // A changed draft without a readable title stays; it never writes or drops.
            if !state.hasTitle { return .stay }
            return state.hasGuests ? .askLeave : .save
        case .quit:
            // Quitting never writes half an event and never loses work silently.
            let work = state.holdsWork || state.hasUnreadText || state.hasUnaddedGuest
            return work ? .askDiscard : .drop
        case .sendButton:
            if state.hasUnreadText || state.hasUnaddedGuest || !state.hasTitle { return .stay }
            if !state.holdsWork { return .close }
            return .send
        case .saveQuietButton:
            if state.hasUnreadText || state.hasUnaddedGuest || !state.hasTitle { return .stay }
            if !state.holdsWork { return .close }
            // The quiet arrow action and automatic save are the same write without mail.
            return .save
        }
    }
}
