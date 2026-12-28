#!/usr/bin/env python3
"""Check that Quill and Cotypist left the tree and only the named history stays.

Exit 1 while any tracked text file outside the allowed list still names either feature,
or while the neutral preservation test is absent. The allowed list is printed with the
reason of each entry, so the report can quote it.
"""
import re
import subprocess
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[5]
PATTERN = r"quill|cotypist|quil"
ALLOWED = (
    ("specs/", "old packets and this packet keep their history"),
    ("app/changelog/v0.1.0.0.md", "published changelog entry"),
    ("app/changelog/v0.1.1.0.md", "published changelog entry"),
    ("THIRD-PARTY-NOTICES", "licence and credit line of code that remains"),
    ("LICENSE", "licence text"),
    ("NOTICE", "licence text"),
    ("app/docs/models/licences/", "licence text of a model"),
)
CHANCE = re.compile(r"quillet\w*|quilt\w*|tranquil\w*", re.I)


def allowed(path):
    for prefix, reason in ALLOWED:
        if path == prefix or path.startswith(prefix):
            return reason
    return None


def main():
    result = subprocess.run(
        ["git", "-C", str(REPO), "grep", "-I", "-i", "-n", "-E", PATTERN],
        capture_output=True, text=True)
    hits = result.stdout.splitlines()
    bad, kept = [], {}
    for line in hits:
        parts = line.split(":", 2)
        if len(parts) < 3:
            continue
        path, _, rest = parts
        reason = allowed(path)
        if reason:
            kept.setdefault(reason, 0)
            kept[reason] += 1
            continue
        text = rest.split(":", 1)[-1]
        cleaned = CHANCE.sub("", text)
        if not re.search(r"quill|cotypist|quil", cleaned, re.I):
            continue
        bad.append(line)
    neutral = REPO / "app/native/tests/transcriber-tests/legacy-data-preservation-tests.swift"
    if not neutral.exists():
        bad.append("missing app/native/tests/transcriber-tests/legacy-data-preservation-tests.swift")
    elif "LegacyDataPreservationTests" not in neutral.read_text(errors="replace"):
        bad.append("legacy-data-preservation-tests.swift names no LegacyDataPreservationTests")
    for reason, count in sorted(kept.items()):
        print(f"kept {count} line(s): {reason}")
    for line in bad[:40]:
        print(f"left: {line}")
    print(f"removal violations={len(bad)} kept_groups={len(kept)}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
