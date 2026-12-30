---
title: "Company account: enrolment, custody and the question to send"
description: "Organisation enrolment needs read at run time, key custody and leaver steps, and the three-sentence question to the company"
trigger_phrases:
  - "download and updates company account"
importance_tier: "important"
contextType: "implementation"
---
# Company account: enrolment, custody and the question to send

Stage B belongs to the company: the company enrols, pays, appears as the developer, and holds the keys. This file is filled at run time from Apple's organisation enrolment pages; until a page has been read here, its fee and duration facts stay UNKNOWN and no number from memory may enter. It holds roles and page citations only, never a D-U-N-S number, a personal mail address, a credential or key material.

## What an organisation enrolment needs

To be read from Apple's enrolment pages at run time and cited here with page and date:

| Need | What phase 009 records | Source page and date |
|---|---|---|
| Legal entity | Full legal name of the company and its registered address, exactly as Apple asks for an organisation | Pending run-time read |
| D-U-N-S number | The company's own D-U-N-S number, or the Dun and Bradstreet request path and its shown duration if the company has none | Pending run-time read |
| Authorised signatory | A named person with legal authority to bind the company, as Apple defines the role on the page | Pending run-time read |
| Company website | The company's public website on its own domain, as Apple requires for an organisation | Pending run-time read |
| Contact mail | A mail address on the company domain for enrolment correspondence and verification | Pending run-time read |
| Account Holder | The company-named Apple ID that will hold the account, with two-factor sign-in, and the Admin roles beneath it | Pending run-time read |
| Fee | The amount and currency the enrolment pages show, and who pays it (the company). UNKNOWN until read | Pending run-time read |
| Approval duration | The duration Apple states or the enrolment step shows, UNKNOWN until read; verification calls or document checks are recorded as the pages describe them | Pending run-time read |

## Who can sign, who holds the keys

- **Who may sign for the company:** only the person the company names as legally authorised to bind it. The owner signs only if the company names the owner in that role; otherwise the owner works in the team under whatever developer or admin role the company grants, and nothing in this packet assumes either.
- **Developer ID key:** the certificate is requested for the company team and its private key is generated on a company-controlled Mac. Access sits with the Account Holder and at least one Admin. An encrypted `.p12` escrow copy is held in the company's secret store by at least two named holders, so no single person, and no personal device, is the only copy. The certificate name beyond the company team name never enters a tracked file.
- **Sparkle EdDSA key:** the same pair that signed Stage A continues (phase 004's both-stages rule). Custody moves to named company holders under the same escrow rule at the Stage B move; the public key in the bundle does not change.
- **Renewal:** the company pays yearly. A named company role watches the renewal date; the role is recorded here once the company names it.

## When a person leaves

1. Remove the person's App Store Connect and team access the same day they leave, recorded by role and date.
2. If that person could reach the Developer ID private key, revoke the certificate and reissue it on the same company team. A same-team reissue keeps the team-based designated requirement, so installs keep their permission grants; the escrow copy is replaced under the remaining holders.
3. If that person was a sole holder of the Sparkle EdDSA key, rotate it only through a company-signed transition build (Sparkle accepts a key change when the new signature is valid on its own), rehearsed as in phase 004. The escrow-with-two-holders rule exists so this step should never be needed.
4. If the Account Holder leaves, transfer the role to a named company Admin before removing access; Apple account roles are company property throughout.

## The question to the company

Sendable unchanged on the owner's go-ahead; three sentences:

> We would like to enrol the company in the Apple Developer Program as an organisation so it can sign and notarise the Skilled Transcriber Mac app, with the company shown as its developer. Could you confirm the legal entity details, D-U-N-S number, company website and domain mail address, the authorised signatory, and who should hold the signing keys? Please also confirm you are content for this app, with its existing open-source licence notices and bundled model terms, to ship under the company's name.

Answers are recorded here as roles and facts (entity named yes or no, signatory role, key holders by role), never as credentials, numbers or addresses. Whether the app, its Apache-2.0 and MIT notices, and its bundled model terms fit under the company is a decision for the owner and the company, recorded in phase 001's decision 13 and confirmed before phase 010 signs anything; the notices themselves do not change.
