---
title: "Shared dialog"
description: "Every question and message of the app draws one shared dialog card, centred in its window, with the same anatomy, the same button order and keys that never start a delete on Return."
trigger_phrases:
  - "shared dialog"
  - "confirmation dialog"
  - "one dialog"
  - "alert card"
version: 1.0.0.0
---

# Shared dialog

## 1. OVERVIEW

Every question and message of the app draws the same card. A delete question, a stop question, a failure, a sharing question and a message with no answer look and speak the same, and each says what happens in plain words. The system panels for opening and saving a file and for permissions stay out of this.

The card stands centred in its window, a little above the middle, over a dim that fades in unless Reduce Motion is on. A card drawn inside a page stands where a window sheet would stand. A message with no window to stand on opens in a window of its own.

The anatomy is one everywhere. A header with the title, a glyph tile where the dialog has a glyph and a subtitle where it names the thing it is about. The message says what follows from the answer. A long text stands in a box that scrolls. A field where the dialog asks for words. The buttons stand together in one row at the right, or stack at full width where one row does not hold them. The order from left to right is the other ways, then Cancel, then the main action.

The keys are one everywhere. Escape answers Cancel, or what the dialog names as its escape. Return takes the main action, never a delete: a destructive choice takes Command Delete and its key cap says so, and a delete question keeps Return on Cancel. A choice may give the delete key away or take it, so no habit deletes a recording. The width follows what the dialog holds: a narrow card for a short question, the standard width, and a reading width for a long text.

An `NSAlert` still carries the buttons, keys and answers under the card, so a caller reads the answer as it always did and a caller that watches the alert's window keeps working.

## 2. HOW IT WORKS

`TranscriberConfirmationContent` holds what a dialog says and offers as plain values, so a test can pin each dialog: the glyph, the title, the message, the choices with their roles and keys, the field, the document and the escape answer. Its `rowChoices` orders the buttons, and its `width` follows the content.

`TranscriberConfirmationAlert` is an `NSAlert` subclass that draws the card in the alert's own window. Without set content the card reads the alert's own title, text, buttons and keys. `TranscriberDialogModifier` presents a dialog from a view through `TranscriberDialogHost`, which keeps one alert and presents it in the view's window.

`TranscriberDialogPlacement` centres every dialog, with 0.4 of the free height above it, and answers the window delegate's sheet positioning for the dialog's own identifier. `TranscriberDialogDim` draws the scrim over the window.

The shared anatomy is `TranscriberDialogSurface` for the raised surface with its corner and hairline border, `TranscriberDialogHeader` for the title with its glyph tile, `TranscriberDialogMessage` for balanced text, `TranscriberDialogButtonLabel` for a button's words with its key cap, and `TranscriberDialogButtonRow` for the row or the stack. `TranscriberConfirmationCard` composes them with the keep-notes checkbox, the field and the scrolling text. `TranscriberDialogCentered` stands a card inside a page. `TranscriberDialogMetrics` holds the widths.

The Calendar page's question card is built on the same anatomy, so the question before a calendar write looks like every other question.

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/design-system/organisms/dialog.swift` | Shared | line 13: TranscriberConfirmationContent holds a dialog as plain values |
| `native/sources/native-app/design-system/organisms/dialog.swift` | Handler | line 155: TranscriberConfirmationAlert draws the card in the alert's own window |
| `native/sources/native-app/design-system/organisms/dialog.swift` | Shared | line 300: TranscriberDialogPlacement centres every dialog |
| `native/sources/native-app/design-system/organisms/dialog.swift` | Shared | line 322: TranscriberDialogCentered stands a card inside a page |
| `native/sources/native-app/design-system/organisms/dialog.swift` | Shared | line 339: TranscriberDialogSurface draws the raised surface |
| `native/sources/native-app/design-system/organisms/dialog.swift` | Shared | line 447: TranscriberDialogButtonRow draws the buttons in one row or stacked |
| `native/sources/native-app/design-system/organisms/dialog.swift` | Handler | line 479: TranscriberConfirmationCard composes the anatomy with the field and the checkbox |
| `native/sources/native-app/design-system/organisms/dialog.swift` | Handler | line 753: TranscriberDialogHost presents one alert in the view's window |
| `native/sources/native-app/calendar-screen-question-card.swift` | Handler | line 9: CalendarScreenQuestionCard builds the calendar question on the same anatomy |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/dialog-shots.swift` | Automated test | Draws the dialog cards of the fixture questions and messages |
| `native/tests/transcriber-tests/calendar-screen-commit-tests.swift` | Automated test | Pins the calendar question cards built on the same anatomy |

---

## 4. SOURCE METADATA

- Group: App shell
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `app-shell/shared-dialog.md`
- Origin: fork-added (one-dialog)

Related references:
- [undo-after-delete.md](undo-after-delete.md) - The notice that takes a delete back
- [calendar-commit-gate.md](../meetings-library/calendar-commit-gate.md) - The calendar question built on this anatomy
- [custom-menu-panel.md](custom-menu-panel.md) - The other shared surface of the app
