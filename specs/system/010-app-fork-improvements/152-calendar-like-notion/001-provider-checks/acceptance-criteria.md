---
title: "Acceptance Criteria: Provider checks"
description: "Evidence for provider checks."
trigger_phrases:
  - "calendar provider checks acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Provider checks

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/152-calendar-like-notion/001-provider-checks`
**Level:** 2
**Status:** Complete
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given invented data, when the phase is checked, then REQ-001 holds: Every row of the provider table in the proposal has a status, a source and the sentence the page shows when the function is missing. | A reader check: no row lacks a status, every Yes or No has a page, every Not documented has a safe behaviour. Read at provider-facts.md:32 and provider-facts.md:103. | Met | - | 2026-12-29 |
| AC-002 | REQ-002 | Given invented data, when the phase is checked, then REQ-002 holds: These start as open and stay Not documented until a document settles them: save without mail on Microsoft create, change and delete; mail Google may still send with `sendUpdates=none`; this and following on Google and Microsoft; focus time and out of office by account type; move between calendars; restore of a deleted Google event; reminders count on Microsoft; the Mac's span choices for a repeating event. | A reader check: no row lacks a status, every Yes or No has a page, every Not documented has a safe behaviour. Read at provider-facts.md:32. | Met | - | 2026-12-29 |
| AC-003 | REQ-003 | Given invented data, when the phase is checked, then REQ-003 holds: A row that is Not documented names the safe behaviour: the control is off or the question says mail may go out. | A reader check: no row lacks a status, every Yes or No has a page, every Not documented has a safe behaviour. Read at provider-facts.md:142. | Met | - | 2026-12-29 |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** Yes

All three were checked by reading [provider facts](provider-facts.md). Documents only, no code or test ran.
<!-- /ANCHOR:closure -->
