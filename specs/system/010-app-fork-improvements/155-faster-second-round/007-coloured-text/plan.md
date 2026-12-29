---
title: "Implementation Plan: Edit a coloured line in one pass"
description: "Consume the existing shifted spans in order and emit each gap once."
trigger_phrases:
  - "coloured text plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Edit a coloured line in one pass

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
Swift arrays and Foundation NSRange/NSString on macOS 14.2. No new framework.

### Overview
Consume the existing shifted spans in order and emit each gap once.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
Pin a reference copy in tests. Edit inside the middle run using the real rendered block path.

### Definition of Done
Meet all gates with identical editor and serialized output.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Keep unchangedEnds, surrogate boundaries, anchor mapping, prefix exceptions, shifted offsets and the empty case. Derive and shift spans exactly as now. Check monotonic non-overlap and bounds while walking. Preserve each boundary including equal adjacent marks. On an unexpected interval discard partial output and run the existing union algorithm from the start. Never emit zero-length runs from the new loop.

The common input is already flattened by derivedSpans. Every marked range needs only its own styles, link and stored colour. Use NSString ranges into the edited string. Preserve plain text before, between and after spans.

### Key Components

```swift
var cursor = 0
for span in mappedSpans {
    let r = span.contentRange
    guard r.location >= cursor, NSMaxRange(r) <= length else {
        return referenceRuns()
    }
    emitGap(cursor, r.location)
    emitMarked(r, span)
    cursor = NSMaxRange(r)
}
emitGap(cursor, length)
```

### Data Flow
Use existing takeEdit and publishIfChanged (notes-block-editor.swift:1771–1804,1829–1842). Leave the editor's decision to redraw untouched.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Rendered notes, list items, selected words, links and manual draft edits.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Measure loop work.
2. Implement ordered emission.
3. Compare complete edit sequences.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Run InlineCost, NotesTextColor, NotesBlockEditorRandom and NotesMarkdownCorpus. Compare runs, styles, anchors, raw Markdown bytes, attributed ranges and selection after each edit, undo, redo and reload.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Retain existing storage and composition guards. Use 001 for the hidden editor host.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Below 15%, with one changed byte or any later publication, route all edits through the original mapper. Remove the fast path and repeat the corpus.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

May overlap 002–006 and 008–010. 154/004 owns notes-block-editor.swift.
<!-- /ANCHOR:phase-deps -->
