// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Save Rule Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// One table walks every trigger and draft state and checks the rules that must always hold.
import Foundation
import Testing
@testable import TranscriberApp

@Suite("CalendarSaveRule table")
struct CalendarSaveRuleTests {
    @Test("every combination keeps the safety rules")
    func safetyRules() {
        let triggers: [CalendarSaveTrigger] = [
            .returnInField, .commandReturn, .clickAway, .chooseOther, .leave,
            .escape, .quit, .sendButton, .saveQuietButton,
        ]
        let automatic: [CalendarSaveTrigger] = [
            .returnInField, .commandReturn, .clickAway, .chooseOther, .leave, .escape, .quit,
        ]
        var count = 0
        for trigger in triggers {
            for isNew in [true, false] {
                for hasGuests in [true, false] {
                    for hasTitle in [true, false] {
                        for hasUnreadText in [true, false] {
                            for hasUnaddedGuest in [true, false] {
                                for isWriteRunning in [true, false] {
                                    for holdsWork in [true, false] {
                                        let state = CalendarSaveState(
                                            isNew: isNew, hasGuests: hasGuests, hasTitle: hasTitle,
                                            hasUnreadText: hasUnreadText,
                                            hasUnaddedGuest: hasUnaddedGuest,
                                            isWriteRunning: isWriteRunning, holdsWork: holdsWork)
                                        let decision = CalendarScreenSaveRule.decide(trigger: trigger, state: state)
                                        if isWriteRunning {
                                            #expect(decision == .wait, "\(trigger) \(state) gave \(decision)")
                                        }
                                        if [.escape, .quit, .clickAway].contains(trigger) {
                                            #expect(decision != .send, "\(trigger) \(state) gave send")
                                        }
                                        if hasGuests && holdsWork && automatic.contains(trigger) {
                                            #expect(decision != .save, "\(trigger) \(state) gave save")
                                        }
                                        if !hasTitle || hasUnreadText || hasUnaddedGuest {
                                            #expect(decision != .save && decision != .send,
                                                    "\(trigger) \(state) gave \(decision)")
                                        }
                                        if holdsWork {
                                            #expect(decision != .drop && decision != .close,
                                                    "\(trigger) \(state) gave \(decision)")
                                        }
                                        count += 1
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        #expect(count == 1152)
    }

    @Test("Escape asks before dropping a draft whose hold is a guest address not added")
    func escapeAsksForUnaddedGuest() {
        // A new draft with a title and a half-typed address in the guest field: the address is
        // work like any other, so Escape asks instead of refusing silently.
        let state = CalendarSaveState(
            isNew: true, hasGuests: false, hasTitle: true, hasUnreadText: false,
            hasUnaddedGuest: true, isWriteRunning: false, holdsWork: true)
        #expect(CalendarScreenSaveRule.decide(trigger: .escape, state: state) == .askDiscard)
        // Every other trigger still stays: the address blocks the write until it is added.
        for trigger in [CalendarSaveTrigger.returnInField, .commandReturn, .clickAway, .chooseOther, .leave] {
            #expect(CalendarScreenSaveRule.decide(trigger: trigger, state: state) == .stay, "\(trigger)")
        }
        // A stored event puts its stored values back, as with any other work.
        let stored = CalendarSaveState(
            isNew: false, hasGuests: false, hasTitle: true, hasUnreadText: false,
            hasUnaddedGuest: true, isWriteRunning: false, holdsWork: true)
        #expect(CalendarScreenSaveRule.decide(trigger: .escape, state: stored) == .revert)
    }
}
