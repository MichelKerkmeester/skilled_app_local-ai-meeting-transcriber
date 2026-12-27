# Sessions and rankings

This guide explains what Insights counts as a session and how rankings group and sort.

## In short

- One saved, non-deleted dictation counts as one session in the chosen range.
- Quill and computer-use records never count in session rankings.
- Meetings count separately from dictations.
- App rankings group by bundle ID and fall back to app name.
- Model rankings group by backend, model and endpoint.

## Sessions

### Dictation sessions

- A short utterance and a long dictation both count once.
- Counts describe saved records, not time in an app or model retries.
- Streaming partials are not separate saved sessions.
- Deleted dictations do not count.
- Synced records can count, while a missing model attribution counts as not recorded.
- The overview, app breakdown and model rankings share this one count.
- Lifetime totals and the first-dictation view use the same rule.

### Meetings

- Meetings count completed meeting records in the range.
- Meeting minutes come from the recorded length of those meetings.
- Meeting words and meeting totals keep their own figures beside dictation words.

## Rankings

### App rankings

- App rankings group by destination bundle ID.
- A record without a bundle ID falls back to the lowercased app name.
- A record with neither reads as No destination recorded.
- Rows sort by session count, then word count, then id.
- The percentage uses the selected dictation session count as its base.

### Model rankings

- Model rankings group by backend, model and recorded endpoint.
- A missing model name falls back to model, then Not recorded.
- The route line names the maker and endpoint host, or On-device and the backend.
- Unrecorded model sessions stay out of ranked shares and are named in a note.

### Meeting rankings

- People rankings count recorded meeting seconds for each person.
- Talk time divides a person's speech by measured speech when voice data exists.
- A person without voice data reads Not measured.
- Folders group by folder and use Unfiled when none stands.
- Templates group by lowercased template name and use Unclassified when none stands.
- A person who is You is left out of people rows only.
- Rows sort by recorded seconds first and name second.

## Related

- [Insights](README.md)
- [People](../people/README.md)
- [Folders](../folders/README.md)
