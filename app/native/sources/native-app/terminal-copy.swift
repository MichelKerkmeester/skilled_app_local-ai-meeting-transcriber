// ───────────────────────────────────────────────────────────────
// MODULE: Terminal Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0

/// The visible words of the Terminal page and its agent shell, grouped by the part that draws them.
enum TerminalCopy {
    /// The Start shell button shared by the agent setup and the plain shell faces.
    static let startShell = "Start shell"

    /// The Terminal page, its tab head and its action menus.
    enum Page {
        static let title = "Terminal"
        static let newTab = "New tab"
        static let closeTab = "Close tab"
        static let cancel = "Cancel"
        static let closeRunningTitle = "Close this running shell?"
        static let closeRunningMessage = "Its process ends when the tab closes."
        static let meetings = "Meetings"
        static let showList = "Show the meeting list"
        static let hideList = "Hide the meeting list"
        static let tabsLabel = "Terminal tabs"
        static let insertNumber = "Insert number"
        static let insertTitle = "Insert title"
        static let privateTitle = "Terminal is off while Privacy is on"
        static let privateDetail = "A shell can read files and send them outside the app."
        static let turnPrivacyOff = "Turn Privacy off"
        static let openMistralSettings = "Open Mistral settings"

        static func newTabHelp(_ shortcut: String) -> String { "New tab (\(shortcut))" }

        static func tabAccessibilityTitle(_ label: String, running: Bool) -> String {
            label + (running ? ", running" : ", not running")
        }
    }

    /// The setup face of the Agent terminal.
    enum Setup {
        static let title = "Agent terminal"
        static let subtitle = "Run claude, opencode or pi from your agent folder."
        static let agentFolder = "Agent folder"
        static let skillFolder = "Skill folder"
        static let agentFolderName = "agent folder"
        static let skillFolderName = "skill folder"
        static let libraryTitle = "Link your entire meeting library"
        static let libraryDetail = "This adds AGENTS.md and links the skill and all saved meetings. Agents in this folder can read every meeting."
        static let prepareFolder = "Prepare folder"
        static let prepareFolderLabel = "Link your entire meeting library and prepare the folder"
        static let notChosen = "Not chosen"
        static let chooseEllipsis = "Choose…"
        static let changeEllipsis = "Change…"
        static let choosePrompt = "Choose"
        static let startShellInAgentFolder = "Start shell in the agent folder"
        static let alreadyPrepared = "The agent folder was already prepared."
        static let chooseAgentFolderTitle = "Choose the agent folder"

        static func preparedNotice(_ appName: String) -> String {
            "Prepared the agent folder. Agents started there find the \(appName) skill."
        }

        static func chooseSkillFolderTitle(_ appName: String) -> String {
            "Choose the \(appName) skill folder"
        }

        static func chooseFolderLabel(_ folderName: String) -> String { "Choose the \(folderName)" }

        static func changeFolderLabel(_ folderName: String) -> String { "Change the \(folderName)" }
    }

    /// The faces and notices of the shell screen around the setup column.
    enum Screen {
        static let shownOnTerminalPage = "The shell is shown on the Terminal page."
        static let shownInChatWindow = "The shell is shown in the chat window."
        static let exited = "The shell ended."
        static let restart = "Restart"
        static let restartLabel = "Restart the agent terminal"
        static let showPrivacySwitch = "Show Privacy switch"
        static let shellTitle = "Shell"
        static let shellDetail = "Opens a plain login shell in your home folder. No agent folder is needed."
        static let shellStartLabel = "Start shell in the home folder"
        static let shellFooter = "Opens a login shell in your home folder. You choose which agent to run, if any."

        static func exitedWithCode(_ code: Int32) -> String { "The shell ended with exit code \(code)." }

        static func error(_ message: String) -> String { "Error: \(message)" }
    }
}
