# Plan: Calendar additions

Five points, one commit each, in the order the owner named them. Each point is the smallest change that does it, in the shared part, with one test. No new layer, no new part: the foot, the form foot, the strip, the shared menu trigger and the capability table already exist.

1. Panel foot: a quiet Add to meetings beside the foot icons, shown by a flag the panel model sets for a plain event.
2. Form foot: a quiet trash at the leading edge, submitting the same delete proposal the panel foot sends.
3. Strip: when no bar stands, draw one empty row whose free space starts an all day draft on the clicked day.
4. Zone: the word beside All day becomes a `TranscriberMenuTrigger` with a search field; the draft carries a zone; the three backends write and read it.
5. Type: the draft carries an event type; the form shows the choice only where the capability table allows it; Google encodes and reads it.
