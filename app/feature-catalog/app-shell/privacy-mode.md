---
title: "Privacy mode"
description: "Privacy mode keeps new activity temporary and saves only meetings and their recordings."
trigger_phrases:
  - "privacy mode"
  - "private mode"
  - "stop saving activity"
  - "local content retention"
version: 1.0.0.0
---

# Privacy mode

## 1. OVERVIEW

Privacy mode keeps new activity temporary and saves only meetings and their recordings.

The user meets the control in the gray line under the Meetings search field, on the meetings list and on its activity feed, under the "Privacy" label. The control offers "On" and "Off" for `private_mode`.

---

## 2. HOW IT WORKS

Turning the control on calls `setPrivateMode`. That updates `ContentPrivacy`, stores `transcriber.privateMode` in UserDefaults, clears temporary chat state, refreshes the recap clock, pauses visual memory capture and tells the Cotypist service that the privacy state changed.

While `ContentPrivacy` is enabled, `beginWrite` rejects new writes from captured sessions with `Failure.ephemeralContent`. `mayLogContent` turns false, so log descriptions drop content. The notice under that line says only meetings and their recordings are saved. It adds that Time Turner and Cotypist are paused.

The control's help text notes that switching clears temporary chats. It also says that history from other devices still syncs and that cloud providers still process requests. Skilled Transcriber sends no usage analytics, so there is no separate analytics preference.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `transcriber-native/sources/transcriber-core/content-privacy.swift` | Shared | line 8: ContentPrivacy enforces local content retention |
| `transcriber-native/sources/transcriber-native-app/transcriber-settings-definitions.swift` | Shared | line 25: privateModeDefinition defines the Privacy mode control |
| `transcriber-native/sources/transcriber-native-app/activity-list-components.swift` | Handler | line 396: PrivacyStatlineControl renders the Privacy control in the Meetings gray line |
| `transcriber-native/sources/transcriber-native-app/activity-list-components.swift` | Handler | line 417: PrivacyStatlineNote renders the notice under the line |
| `transcriber-native/sources/transcriber-native-app/design-system/molecules/transcriber-stats-line.swift` | Handler | line 68: TranscriberPrivacyControl renders the Privacy control in the Meetings gray line |
| `transcriber-native/sources/transcriber-native-app/design-system/molecules/transcriber-stats-line.swift` | Handler | line 115: TranscriberPrivacyNote renders the notice under the line |
| `transcriber-native/sources/transcriber-native-app/visual-memory-controller.swift` | Handler | Pauses ambient capture while privacy mode is on |
| `transcriber-native/sources/transcriber-native-app/cotypist-service.swift` | Shared | line 48: privacyChanged clears captured text and cancels suggestion work |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `transcriber-native/tests/transcriber-tests/content-privacy-tests.swift` | Automated test | Covers session revocation, refused writes, private chat storage and the privacy mode retention rules |

---

## 4. SOURCE METADATA

- Group: App shell
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `app-shell/privacy-mode.md`
- Origin: upstream

Related references:
- [clear-history.md](clear-history.md) - Deletes saved history
