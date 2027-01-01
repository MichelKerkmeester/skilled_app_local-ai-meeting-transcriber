#!/bin/bash
# repin-frontend.sh -- pin <hub>/sk-code-frontend to a commit of the source repository
#
# Usage:
#   repin-frontend.sh [commit] [--force]  Rebuild the copy from the commit of the
#     checkout that <root>/.skilled resolves to (default: origin/main as known
#     locally). No fetch, committed files only. A commit not reachable from
#     origin/main is refused. Without --force a copy that differs from its
#     recorded hash or has no pin file is refused, changing nothing.
#   repin-frontend.sh --check  Print the pinned commit and exit 0 when the copy
#     matches the hash in <hub>/scripts/frontend-pin.json. Else exit 1. Needs
#     only the hub, not .skilled.
#   repin-frontend.sh --help  Print this text.
# The new copy is built next to the target and swapped in, so a failed run leaves the old copy whole.
# Exit codes: 0 success, 1 refused or check failed, 2 usage or setup error.
set -u -o pipefail
PUBLIC_REPO="https://github.com/MichelKerkmeester/skilled_harness_spec-driven-agent-loops"
SOURCE_PATH=".skilled/skills/sk-code/sk-code-frontend"
EXCLUDE_NAME="manual-testing-playbook"
die() { echo "repin-frontend: $2" >&2; exit "$1"; }
usage() { awk 'NR == 1 { next } /^#/ { sub(/^# ?/, ""); print; next } { exit }' "${BASH_SOURCE[0]}"; }
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)" || die 2 "cannot locate the script folder"
HUB="$(dirname "$SCRIPT_DIR")"; ROOT="$(dirname "$HUB")"
TARGET="$HUB/sk-code-frontend"; PIN="$SCRIPT_DIR/frontend-pin.json"
MODE=pin; COMMIT_ARG=""; FORCE=0
while [ $# -gt 0 ]; do case "$1" in
  --force) FORCE=1 ;; --check) MODE=check ;; --help) usage; exit 0 ;;
  --*) die 2 "unknown flag: $1" ;;
  *) [ -z "$COMMIT_ARG" ] || die 2 "unexpected argument: $1"; COMMIT_ARG="$1" ;;
esac; shift; done
[ "$MODE" = pin ] || { [ -z "$COMMIT_ARG" ] && [ "$FORCE" -eq 0 ]; } || die 2 "--check takes no other arguments"
# Hash the sorted relative paths and the bytes of each file below $1.
hash_copy() {
  python3 -I - "$1" <<'PY'
import hashlib, os, sys
root = sys.argv[1]
entries = []
for dirpath, dirnames, filenames in os.walk(root):
    for name in filenames + [d for d in dirnames if os.path.islink(os.path.join(dirpath, d))]:
        entries.append((os.path.relpath(os.path.join(dirpath, name), root), os.path.join(dirpath, name)))
entries.sort()
h = hashlib.sha256()
for rel, full in entries:
    h.update(rel.encode("utf-8", "surrogateescape") + b"\0" + (os.readlink(full).encode() if os.path.islink(full) else open(full, "rb").read()) + b"\0")
print(h.hexdigest())
PY
}
pin_field() {
  python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1]))[sys.argv[2]])' "$PIN" "$1"
}
if [ "$MODE" = check ]; then
  [ -f "$PIN" ] && [ -d "$TARGET" ] || die 1 "no pin file at $PIN or no copy at $TARGET"
  recorded="$(pin_field sha256 2>/dev/null)" || die 1 "cannot read $PIN"
  pinned="$(pin_field commit 2>/dev/null)" || die 1 "cannot read $PIN"
  [ "$recorded" = "$(hash_copy "$TARGET")" ] || die 1 "copy differs from the recorded hash"
  echo "$pinned"; exit 0
fi
[ -e "$ROOT/.skilled" ] || die 2 "no .skilled link at $ROOT"
SKILLED_DIR="$(cd "$ROOT/.skilled" 2>/dev/null && pwd -P)" || die 2 "cannot resolve $ROOT/.skilled"
SRC="$(dirname "$SKILLED_DIR")"
git -C "$SRC" rev-parse --git-dir >/dev/null 2>&1 || die 2 "$SRC is not a git repository"
git -C "$SRC" rev-parse --verify origin/main >/dev/null 2>&1 || die 2 "origin/main is not known locally in $SRC"
COMMIT="$(git -C "$SRC" rev-parse "${COMMIT_ARG:-origin/main}^{commit}" 2>/dev/null)" || die 2 "not a commit: ${COMMIT_ARG:-origin/main}"
git -C "$SRC" merge-base --is-ancestor "$COMMIT" origin/main || die 1 "refused: $COMMIT is not reachable from origin/main"
git -C "$SRC" cat-file -e "$COMMIT:$SOURCE_PATH" 2>/dev/null || die 2 "no $SOURCE_PATH on commit $COMMIT"
# Refuse to overwrite a copy with local changes unless --force was given.
if [ "$FORCE" -eq 0 ] && [ -e "$TARGET" ]; then
  [ -f "$PIN" ] || die 1 "refused: $TARGET exists but $PIN does not; rerun with --force"
  recorded="$(pin_field sha256 2>/dev/null)" || die 1 "refused: cannot read $PIN; rerun with --force"
  [ "$recorded" = "$(hash_copy "$TARGET")" ] || die 1 "refused: $TARGET differs from $PIN; rerun with --force"
fi
BUILD="$(mktemp -d "$HUB/.repin-frontend.XXXXXX")" || die 2 "cannot create a temporary folder in $HUB"
trap 'rm -rf "$BUILD"' EXIT
mkdir -p "$BUILD/extract"
git -C "$SRC" archive "$COMMIT" "$SOURCE_PATH" | tar -x -f - -C "$BUILD/extract" || die 2 "cannot read $SOURCE_PATH on $COMMIT"
COPY="$BUILD/extract/$SOURCE_PATH"
[ -d "$COPY" ] || die 2 "archive did not contain $SOURCE_PATH"
find "$COPY" -type d -name "$EXCLUDE_NAME" -prune -exec rm -rf {} +
# Symlinks become real files holding the committed text of their target.
# Relative markdown links whose target is not in the copy are rewritten to
# the public repository on the pinned commit. A link resolves from the
# place its text was written, which for a former symlink is the folder of
# its target. Fenced code and inline code are left alone.
python3 -I - "$COPY" "$SOURCE_PATH" "$COMMIT" "$SRC" "$PUBLIC_REPO" <<'PY' || exit 1
import os, posixpath, re, subprocess, sys, urllib.parse
copy, sp, commit, src, public = sys.argv[1:6]
def git(*a): return subprocess.run(["git", "-C", src] + list(a), capture_output=True)
bases, in_copy = {}, {sp}
for dirpath, dirnames, filenames in os.walk(copy):
    for name in dirnames + filenames:
        full = os.path.join(dirpath, name)
        rel = os.path.relpath(full, copy).replace(os.sep, "/")
        in_copy.add(posixpath.join(sp, rel))
        if not os.path.islink(full):
            continue
        if name in dirnames:
            sys.exit("repin-frontend: symlinked folder in the source: " + rel)
        target = posixpath.normpath(posixpath.join(posixpath.dirname(posixpath.join(sp, rel)), os.readlink(full)))
        r = git("show", "%s:%s" % (commit, target))
        if r.returncode: sys.exit("repin-frontend: symlink target not on commit: " + target)
        os.remove(full); open(full, "wb").write(r.stdout)
        bases[rel] = posixpath.dirname(target)
LINK = re.compile(r"!?\[(?:[^\[\]]|\[[^\]]*\])*\]\(\s*<?([^)>\s]+)")
SCHEME = re.compile(r"^[a-zA-Z][a-zA-Z0-9+.-]*:")
CODE = re.compile(r"(`+).+?\1")
cache = {}
def resolve(target, base):
    path, sep, frag = target.partition("#")
    if not path or SCHEME.match(target) or target.startswith(("#", "/")): return None
    resolved = posixpath.normpath(posixpath.join(base, urllib.parse.unquote(path)))
    if resolved in in_copy: return None
    if resolved not in cache:
        r = git("cat-file", "-t", "%s:%s" % (commit, resolved))
        cache[resolved] = r.stdout.decode().strip() if r.returncode == 0 else "missing"
    if cache[resolved] == "missing": sys.exit("repin-frontend: link target not on commit: %s (resolves to %s)" % (target, resolved))
    url = "%s/%s/%s/%s" % (public, "blob" if cache[resolved] == "blob" else "tree", commit, urllib.parse.quote(resolved))
    return url + ("#" + frag if sep else "")
def rewrite_line(line, base):
    ranges = [m.span() for m in CODE.finditer(line)]
    out, last = [], 0
    for m in LINK.finditer(line):
        new = None if any(s <= m.start() < e for s, e in ranges) else resolve(m.group(1), base)
        if new is not None:
            out += [line[last:m.start(1)], new]
            last = m.end(1)
    return "".join(out + [line[last:]])
for dirpath, dirnames, filenames in os.walk(copy):
    for name in [n for n in filenames if n.endswith(".md")]:
        full = os.path.join(dirpath, name)
        rel = os.path.relpath(full, copy).replace(os.sep, "/")
        base = bases[rel] if rel in bases else posixpath.dirname(posixpath.join(sp, rel))
        text = open(full, encoding="utf-8", errors="surrogateescape").read()
        out, fence = [], None
        for line in text.split("\n"):
            s = line.lstrip()
            m = re.match(r"(`{3,}|~{3,})", s)
            if m and (fence is None or (m.group(1)[0] == fence and not s[m.end():].strip())):
                fence = None if fence else m.group(1)[0]
                out.append(line)
                continue
            out.append(line if fence else rewrite_line(line, base))
        if "\n".join(out) != text:
            open(full, "w", encoding="utf-8", errors="surrogateescape").write("\n".join(out))
PY
NEW_HASH="$(hash_copy "$COPY")" || die 2 "cannot hash the new copy"
PIN_TMP="$BUILD/frontend-pin.json"
python3 -I -c 'import json,sys; json.dump(dict(zip(("source_repository","source_path","commit","sha256"), sys.argv[2:6])), open(sys.argv[1],"w"), indent=2)' "$PIN_TMP" "$PUBLIC_REPO" "$SOURCE_PATH" "$COMMIT" "$NEW_HASH" || die 2 "cannot write the pin file"
OLD="$HUB/.repin-frontend-old.$$"
if [ -e "$TARGET" ]; then mv "$TARGET" "$OLD" || die 2 "cannot move the old copy aside"; fi
mv "$COPY" "$TARGET" || { [ -e "$OLD" ] && mv "$OLD" "$TARGET"; die 2 "cannot move the new copy into place"; }
rm -rf "$OLD"
mv "$PIN_TMP" "$PIN" || die 2 "cannot write $PIN"
echo "pinned $COMMIT"
