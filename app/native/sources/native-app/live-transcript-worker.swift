// ───────────────────────────────────────────────────────────────
// MODULE: Live Transcript Worker
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import TranscriberCore

/// What became of one batch of live lines handed to the worker.
enum LiveTranscriptAppendOutcome: Equatable, Sendable {
    /// The lines are saved. Only then may they be shown, so a shown line is never one a crash can take back.
    case committed
    /// The save failed and was logged. The lines are still shown, as they were when the save ran beside them.
    case failed
    /// Stop has drained the worker and the meeting is being completed, which deletes the saved lines.
    /// Nothing more is taken, so no line lands after that deletion.
    case sealed
}

/// Saves the checkpoints of one recording, one batch at a time and in the order the batches arrive.
///
/// The save opens its own connection and commits, which is slow beside a click. It used to run on the
/// main thread in the live callback, so every chunk of transcribed speech held the main thread for
/// that commit. Here the batches wait for each other on this actor instead: the main thread hands a
/// batch over and goes on, and a batch is saved before the caller shows its lines, as before. A
/// failed save is logged and reported, never retried silently and never allowed to lose the lines
/// that follow it. Sealing ends the intake behind every batch already accepted; Stop seals before
/// it completes the meeting, whose completion deletes the checkpoints in the same transaction.
actor LiveTranscriptWorker {
    private let append: @Sendable (Int64, [LiveTranscriptCheckpointEntry]) throws -> Void
    private var isSealed = false

    init(append: @escaping @Sendable (Int64, [LiveTranscriptCheckpointEntry]) throws -> Void) {
        self.append = append
    }

    /// Saves with a store of its own per batch, the way the detached readers in the controller do.
    init(databaseURL: URL) {
        append = { meetingID, entries in
            try DictationStore(databaseURL: databaseURL)
                .appendLiveTranscriptCheckpoints(meetingID: meetingID, entries: entries)
        }
    }

    /// Saves one batch behind every batch accepted before it.
    func appendLiveCheckpoints(
        meetingID: Int64, entries: [LiveTranscriptCheckpointEntry]
    ) -> LiveTranscriptAppendOutcome {
        guard !isSealed else { return .sealed }
        guard !entries.isEmpty else { return .committed }
        do {
            try append(meetingID, entries)
            return .committed
        } catch {
            fputs("[transcriber-native] failed to checkpoint live transcript for meeting \(meetingID): "
                + "\(ContentPrivacy.shared.logDescription(error))\n", stderr)
            return .failed
        }
    }

    /// Takes no batch after this one. Batches already accepted are saved first, because this call
    /// queues behind them on the actor.
    func seal() {
        isSealed = true
    }
}
