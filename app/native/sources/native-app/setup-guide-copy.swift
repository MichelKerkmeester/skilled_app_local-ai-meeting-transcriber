// ───────────────────────────────────────────────────────────────
// MODULE: Setup Guide Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

/// The words the setup guides say, grouped by the guide that speaks them.
enum SetupGuideCopy {
    /// Words that more than one setup guide says with one meaning.
    enum Shared {
        static let close = "Close"
    }

    /// The words of the accessibility permission guide.
    enum Accessibility {
        static let dragUpInstruction = "Drag this row up into this list"
        static let dragDownInstruction = "Drag this row down into this list"
        static let screenRecordingUpInstruction = "Turn on the app above, or drag this row up if missing"
        static let screenRecordingDownInstruction = "Turn on the app below, or drag this row down if missing"

        static func attemptedDropTitle(appName: String) -> String {
            "Turn \(appName) on"
        }

        static let attemptedDropDetail = "If it appears above, turn on its switch"
    }

    /// The words of the Cotypist setup guide.
    enum Cotypist {
        static let title = "Turn on Cotypist"
        static let closeAccessibilityLabel = "Close Cotypist setup guide"
        static let stepInputSources = "Next to **Input Sources**, click **Edit…**"
        static let stepAddInputSource = "Click **+** at the bottom left, then **English**"
        static let emptyListNote = "List empty? Click another language, then English again."
        static let stepChooseSource = "Choose this, then click **Add**:"
        static let logOutNote = "Not in the list? macOS lists new input sources after you log out and back in. Then turn Cotypist on again."
        static let turnsOnNote = "Cotypist turns on as soon as it's added"
    }

    /// The words of the iPhone and iPad sync card and its pairing sheet.
    enum IPhoneBridge {
        static let cancel = "Cancel"
        static let tryAgain = "Try again"
        static let hideCompanionPrompt = "Hide iOS companion prompt"
        static let setupExpired = "Setup expired."
        static let copySetupLink = "Copy setup link"
        static let copied = "Copied"
        static let setupLinkCopied = "Setup link copied"
        static let noCameraHeading = "No camera?"
        static let retryForNewCode = "Try again to get a new code."
        static let openCopiedLink = "Open the copied link on your iPhone or iPad to finish setup."
        static let reconnectQuestion = "Reconnect iCloud sync?"
        static let reconnectICloudSync = "Reconnect iCloud sync"
        static let resetQuestion = "Reset iCloud sync?"
        static let resetICloudSync = "Reset iCloud sync"
        static let finishingDeviceSetup = "Finishing device setup"
        static let iCloudSyncActive = "iCloud sync active"
        static let signInToICloud = "Sign in to iCloud"
        static let syncNeedsAttention = "Sync needs attention"
        static let syncCouldNotFinish = "Sync couldn't finish"
        static let syncWithDevice = "Sync with iPhone or iPad"
        static let connectAnotherDevice = "Connect another device to sync text."
        static let signInOnThisMac = "Sign in on this Mac, then try again."
        static let reconnectToKeepSyncing = "Reconnect to keep syncing."
        static let resetSyncToStartAgain = "Reset sync to start again."
        static let tryAgainFromSyncSettings = "Try again from Sync settings."
        static let resetSyncForAccount = "Reset sync to use this iCloud account."
        static let tryAgainWithPeriod = "Try again."
        static let turnOnSyncToStart = "Turn on iCloud sync to get started."
        static let setUpSync = "Set up sync"
        static let continueSetup = "Continue setup"
        static let connectDevice = "Connect device"
        static let checking = "Checking…"
        static let syncNow = "Sync now"
        static let reconnect = "Reconnect"
        static let reset = "Reset"
        static let working = "Working…"
        static let reconnectLegacyHelp = "Reconnect this legacy library to the current iCloud account"
        static let resetLocalStateHelp = "Reset local iCloud sync state, then set up the current account"
        static let syncTextWithICloud = "Sync text with iCloud"
        static let repairPrivateSync = "Repair private iCloud text sync"
        static let setUpPrivateSync = "Set up private iCloud text sync"
        static let connectIPhoneOrIPad = "Connect iPhone or iPad"
        static let scanCodeDetail = "Scan the code with the iPhone or iPad camera. This window closes when your device connects."
        static let sameICloudAccount = "Same iCloud account"
        static let textSyncOnly = "Text sync only"
        static let audioStaysLocal = "Audio stays local"
        static let qrCodeAccessibilityLabel = "iPhone sync setup QR code"

        static func waitingStatus(seconds: Int) -> String { "Waiting for iPhone or iPad… \(seconds)s" }

        static let settingUpSync = "Setting up sync"
        static let syncing = "Syncing"
        static let connectingToICloud = "Connecting to iCloud…"
        static let uploadingChanges = "Uploading and downloading changes…"
        static let syncSetupInProgress = "Sync setup is in progress"
        static let textSyncInProgress = "Text sync is in progress"

        static func title(isActivationPending: Bool) -> String {
            isActivationPending ? settingUpSync : syncing
        }

        static func subtitle(isActivationPending: Bool) -> String {
            isActivationPending ? connectingToICloud : uploadingChanges
        }

        static func buttonHelp(isActivationPending: Bool) -> String {
            isActivationPending ? syncSetupInProgress : textSyncInProgress
        }
    }
}
