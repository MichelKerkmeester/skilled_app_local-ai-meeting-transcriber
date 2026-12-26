#!/usr/bin/env python3
"""Compare the approved drawings of a layout phase with pictures of the built app, and its criteria with the code.

  drawing-check.py list   <phase>                          the drawings of the phase and its check state
  drawing-check.py sheet  <phase> <pictures dir> <run>...  start a round: copy the live pictures and draw the sheets
  drawing-check.py prompt <phase>                          print the question for the reviewer of the last round
  drawing-check.py review <phase> <session id>             name the reviewer session of the last round, then check
  drawing-check.py answer <phase> <session id>             name the session in which the operator answered, then check
  drawing-check.py check  <phase> [build]                  exit 1 until the phase passes. build: without the operator

The pictures dir holds one PNG for each drawing, named as the drawing, and `views/` with one PNG for each
window size and zoom step. Every PNG must come from one of the run folders, unchanged. A phase without a
drawing starts a round with a run alone: `sheet <phase> - <run>`.

The record `<phase>/drawing-check.json` holds no verdict. The reviewer runs as `claude -p` with the printed
question and the tools Read, Grep and Glob. The operator answers in the question dialog. `check` reads both from
the session files that the program writes, so a verdict typed into the record counts for nothing.
"""
import hashlib
import json
import re
import shutil
import sys
from pathlib import Path

sys.dont_write_bytecode = True
from common import ROOT, digest, git, packet, run_commit, session, short, tested_too_early, trailer  # noqa: E402

MAP = json.loads((ROOT / "mockups/drawings.json").read_text())
OPERATOR = json.loads((ROOT / "scripts/criteria.json").read_text())
POINTS = ["parts", "order", "alignment", "sizes", "type", "colour", "words", "state"]
VIEWS = ["smallest", "1000", "1920", "150-percent", "200-percent"]
APPROVED = ROOT / "mockups/approved"


def drawings(folder):
    return MAP["phases"].get(folder.name, {"drawings": []})["drawings"]


def views(folder):
    return MAP["views"].get(folder.name, VIEWS) if drawings(folder) else []


def load(folder):
    path = folder / "drawing-check.json"
    return json.loads(path.read_text()) if path.exists() else {"rounds": [], "design_system": {}, "code_skill": {}}


def save(folder, record):
    (folder / "drawing-check.json").write_text(json.dumps(record, indent=1, ensure_ascii=False) + "\n")


def criteria(folder):
    """Criteria the reviewer judges: all but the one that asks for this very check."""
    rows = []
    for line in re.findall(r"^\| (AC-\d+ \| .+) \|\s*$", (folder / "acceptance-criteria.md").read_text(), re.M):
        cells = line.split(" | ")
        rows.append((cells[0], cells[2], " | ".join(cells[3:-3])))
    own = OPERATOR.get(folder.name[:3], {}).get("answer")
    return [row for row in rows if row[0] != own]


def wording(folder):
    """Digest of what the criteria ask for. Status, evidence and the proof column may change, this may not."""
    return hashlib.sha256("\n".join(f"{number} {text}" for number, text, _ in criteria(folder)).encode()).hexdigest()


def same_pixels(one, two):
    from PIL import Image

    left, right = Image.open(one).convert("RGB"), Image.open(two).convert("RGB")
    return left.size == right.size and left.tobytes() == right.tobytes()


def draw_sheet(folder, name, live, target):
    from PIL import Image, ImageChops, ImageDraw

    left = Image.open(APPROVED / f"{name}.png").convert("RGB")
    right = Image.open(live).convert("RGB")
    if left.size != right.size and name not in MAP["scaled"]:
        sys.exit(f"{name}: the drawing is {left.size} and the picture {right.size}, draw both at {MAP['frame']}")
    shown = right.resize(left.size) if left.size != right.size else right
    width, height = left.size
    page = Image.new("RGB", (width * 2 + 20, height * 2 + 70), (60, 60, 60))
    page.paste(left, (0, 25))
    page.paste(shown, (width + 20, 25))
    page.paste(Image.blend(left, shown, 0.5), (0, height + 70))
    page.paste(ImageChops.difference(left, shown), (width + 20, height + 70))
    pen = ImageDraw.Draw(page)
    for text, spot in (("Approved drawing", (6, 7)), ("Live", (width + 26, 7)),
                       ("One over the other", (6, height + 52)), ("Difference", (width + 26, height + 52))):
        pen.text(spot, text, fill=(255, 255, 255))
    target.parent.mkdir(exist_ok=True)
    page.save(target)
    print(target)


def sheet(folder, source, runs):
    record = load(folder)
    number = len(record["rounds"]) + 1
    entry = {"round": number, "runs": [short(run.resolve()) for run in runs], "drawings": {}, "views": {},
             "proposed": [], "reviewer": ""}
    for name in drawings(folder):
        picture = source / f"{name}.png"
        if not picture.exists():
            sys.exit(f"no live picture for {name}")
        live = folder / "live" / f"{name}.png"
        live.parent.mkdir(exist_ok=True)
        shutil.copyfile(picture, live)
        draw_sheet(folder, name, live, source / "sheets" / f"{folder.name}-{name}-round-{number}.png")
        entry["drawings"][name] = {"picture": digest(live), "drawing": digest(APPROVED / f"{name}.png")}
    for view in views(folder):
        picture = source / "views" / f"{view}.png"
        if not picture.exists():
            sys.exit(f"no picture views/{view}.png")
        entry["views"][view] = {"path": short(picture.resolve()), "picture": digest(picture)}
    record["rounds"].append(entry)
    save(folder, record)
    print(f"round {number}. Write each difference the phase wants to keep into `proposed` of the round, "
          "with drawing, point, reason and source, then print the prompt")


def round_commit(entry):
    commits = {run_commit(Path(run).expanduser()) for run in entry["runs"]}
    return commits.pop() if len(commits) == 1 else None


def prompt(folder, entry):
    """The question for the reviewer. `check` builds it again, so it binds the answer to these files."""
    lines = [f"You review the built layout phase {folder.name} of a macOS app. You did not build it. Judge what you see and "
             "read, not what a document claims. Finding a real fault is worth more than a pass. Use Read, Grep and Glob only.",
             f"Phase folder: {folder}", f"Commit under review: {round_commit(entry)}"]
    if entry["drawings"]:
        lines += ["", "PART 1. Open both pictures of every pair with Read and compare them on eight points: "
                  + ", ".join(POINTS) + ". A difference counts from about two points or one visible step of colour or weight."]
        lines += [f"PAIR {name} approved {APPROVED / (name + '.png')} {seen['drawing'][:16]} live "
                  f"{folder / 'live' / (name + '.png')} {seen['picture'][:16]}" for name, seen in entry["drawings"].items()]
        lines += [f"PROPOSED {one['drawing']} {one['point']} reason: {one['reason']} source: {one['source']}"
                  for one in entry["proposed"]]
        lines += ["A PROPOSED line asks to keep a difference. Open its source. Answer accepted only when the source really "
                  "asks for that difference and nothing else differs on that point. Else answer differs.",
                  "", "PART 2. Open each view of the page with Read. good means that nothing is cut, overlaps, is lost or "
                  "stands empty without a reason."]
        lines += [f"VIEW {name} {Path(seen['path']).expanduser()} {seen['picture'][:16]}" for name, seen in entry["views"].items()]
    lines += ["", "LAST PART. Judge each criterion in the code and the tests under app/. met means that the code does it and "
              "a test or a picture would fail if it did not. Where a criterion also names a try by a person, "
              "with VoiceOver, a microphone or a reset Mac, judge the rest of it. A list that is walked by hand is walked by you, "
              "line by line, in the code. Read the scripts and logs that the criterion names where they exist."]
    lines += [f"CRITERION {number}: {text} PROOF: {proof}" for number, text, proof in criteria(folder)]
    lines += ["", "Answer with one line for each verdict, in exactly these forms and without other marks around them, "
              "then one short paragraph for each fault:"]
    if entry["drawings"]:
        lines += ["POINT <drawing> <point> same|accepted|differs", "VIEW <view> good|bad"]
    lines += ["CRITERION <id> met|unmet"]
    return "\n".join(lines)


def reviewed(folder, entry):
    """Faults of the last round as its reviewer wrote them, and the time of the answer."""
    entries = session(entry["reviewer"])
    if not entries:
        return ["no reviewer session for the last round"], None
    faults = []
    asked = [e for e in entries if e.get("type") == "user" and isinstance(e["message"]["content"], str)]
    said = [e for e in entries if e.get("type") == "assistant"]
    blocks = [b for e in said for b in e["message"]["content"] if isinstance(b, dict)]
    if not said or any(e.get("entrypoint") != "sdk-cli" for e in asked + said):
        faults.append("the reviewer is not a run of its own")
    if any("sonnet" not in (e["message"].get("model") or "") for e in said):
        faults.append("the reviewer is not Sonnet")
    if len(asked) != 1 or asked[0]["message"]["content"].strip() != prompt(folder, entry).strip():
        faults.append("the reviewer was asked something else, or the criteria, pictures or proposals changed since")
    used = {b["id"]: b for b in blocks if b.get("type") == "tool_use"}
    if {b["name"] for b in used.values()} - {"Read", "Grep", "Glob"}:
        faults.append("the reviewer had other tools than Read, Grep and Glob")
    failed = {b["tool_use_id"] for e in entries if e.get("type") == "user" and isinstance(e["message"]["content"], list)
              for b in e["message"]["content"] if b.get("type") == "tool_result" and b.get("is_error")}
    opened = {b["input"].get("file_path") for i, b in used.items() if b["name"] == "Read" and i not in failed}
    text = "\n".join(b["text"] for b in blocks if b.get("type") == "text")
    needed = [path for name in entry["drawings"] for path in (APPROVED / f"{name}.png", folder / "live" / f"{name}.png")]
    needed += [Path(seen["path"]).expanduser() for seen in entry["views"].values()]
    faults += [f"the reviewer never opened {short(path)}" for path in needed if str(path) not in opened]
    proposed = {(one["drawing"], one["point"]) for one in entry["proposed"]}

    def verdict(words, good):
        found = re.findall(rf"^{re.escape(words)} (\w+)\s*$", text, re.M)
        if len(found) != 1 or found[0] not in good:
            faults.append(f"{words}: {'/'.join(found) or 'no verdict'}")

    for name in entry["drawings"]:
        for point in POINTS:
            verdict(f"POINT {name} {point}", {"same", "accepted"} if (name, point) in proposed else {"same"})
    for view in entry["views"]:
        verdict(f"VIEW {view}", {"good"})
    for number, _, _ in criteria(folder):
        verdict(f"CRITERION {number}", {"met"})
    return faults, said[-1]["timestamp"] if said else None


def answered(folder, record, since):
    """Fault text unless the last answer of the operator on these pictures accepts the phase and its tries."""
    number, tries = folder.name[:3], OPERATOR.get(folder.name[:3], {}).get("tries", [])
    answers = []
    for name in record.get("operator", []):
        for entry in session(name) or []:
            result = entry.get("toolUseResult")
            if entry.get("entrypoint") in ("sdk-cli", "sdk-ts", "sdk-py") or entry.get("isSidechain") or not isinstance(result, dict):
                continue
            for question, answer in (result.get("answers") or {}).items():
                if re.search(rf"\bphase {number}\b", question):
                    answers.append((entry["timestamp"], question, str(answer)))
    if not answers:
        return "the operator has not answered on the live comparison"
    when, question, answer = max(answers)
    if when < since:
        return "the operator answered on earlier pictures"
    if not answer.startswith("Accepted"):
        return f"the operator did not accept: {answer[:80]}"
    missing = [one for one in tries if one not in question]
    return f"the operator was not asked about {', '.join(missing)}" if missing else ""


def upkeep(folder, record, key, faults):
    entry = record.get(key) or {}
    if entry.get("changed"):
        faults += [f"{key}: no commit of this phase changed {path}" for path in entry["changed"]
                   if not git("log", "-1", "--format=%h", trailer(folder), "--", f":/{path}").stdout.strip()]
    elif not entry.get("unchanged"):
        faults.append(f"{key}: name the changed files, or say in `unchanged` why none had to change")


def check(folder, build=False):
    record = load(folder)
    if not record["rounds"]:
        print(f"{folder.name}: no check yet\nRESULT: FAILED")
        return 1
    last = record["rounds"][-1]
    faults = []
    commit = round_commit(last)
    faults += tested_too_early(folder, commit) if commit else ["the runs of the round did not pass or name no single commit"]
    shots = {digest(path) for run in last["runs"] for path in Path(run).expanduser().rglob("*.png")}
    for name in drawings(folder):
        seen, live = last["drawings"].get(name), folder / "live" / f"{name}.png"
        if not seen or not live.exists():
            faults.append(f"{name}: no live picture in the last round")
            continue
        if digest(live) != seen["picture"]:
            faults.append(f"{name}: the picture changed after the review")
        if seen["picture"] not in shots:
            faults.append(f"{name}: the picture does not come from the named runs")
        if not digest(APPROVED / f"{name}.png") == seen["drawing"] == MAP["digests"][name]:
            faults.append(f"{name}: the drawing is not the approved one")
        if same_pixels(live, APPROVED / f"{name}.png"):
            faults.append(f"{name}: the live picture is the drawing itself")
    for view in views(folder):
        seen = last["views"].get(view)
        path = Path(seen["path"]).expanduser() if seen else None
        if not seen or not path.exists() or digest(path) != seen["picture"] or seen["picture"] not in shots:
            faults.append(f"view {view}: no unchanged picture from the named runs")
    for one in last["proposed"]:
        source = re.match(r"[\w./-]+", one.get("source") or "")
        if not one.get("reason") or not source or not git("ls-files", "--", f":/{source.group()}").stdout.strip():
            faults.append(f"{one.get('drawing')} {one.get('point')}: a kept difference needs a reason and a source file of this repository")
    said, when = reviewed(folder, last)
    faults += said
    if wording(folder) != OPERATOR[folder.name[:3]]["wording"]:
        faults.append("the wording of a criterion is not the agreed one")
    for earlier in reversed(record["rounds"][:-1]):
        if earlier["drawings"] != last["drawings"]:
            break
        when = reviewed(folder, earlier)[1] or when
    answer = answered(folder, record, when or "")
    if answer and build:
        print(f"{folder.name}: open, {answer}")
    elif answer:
        faults.append(answer)
    upkeep(folder, record, "design_system", faults)
    upkeep(folder, record, "code_skill", faults)
    for fault in faults:
        print(f"{folder.name}: {fault}")
    print(f"rounds={len(record['rounds'])} drawings={len(drawings(folder))} faults={len(faults)}")
    print("RESULT: FAILED" if faults else "RESULT: PASSED")
    return 1 if faults else 0


def main():
    words = sys.argv[1:]
    if len(words) < 2 or words[0] not in ("list", "sheet", "prompt", "review", "answer", "check"):
        sys.exit(__doc__)
    verb, folder, rest = words[0], packet(words[1]), words[2:]
    if verb == "check":
        if rest not in ([], ["build"]):
            sys.exit("the only stage is build")
        return check(folder, bool(rest))
    if verb == "sheet":
        if len(rest) < 2 or (rest[0] == "-") != (not drawings(folder)):
            sys.exit("name the folder of the live pictures, or - for a phase without drawings, and the run folders")
        sheet(folder, Path(rest[0]).expanduser(), [Path(run).expanduser() for run in rest[1:]])
        return 0
    record = load(folder)
    if verb == "list":
        for name in drawings(folder):
            print(f"{name}: {MAP['titles'][name]}")
        print(f"checked rounds: {len(record['rounds'])}")
        return 0
    if not record["rounds"]:
        sys.exit("start a round with sheet first")
    if verb == "prompt":
        print(prompt(folder, record["rounds"][-1]))
        return 0
    if len(rest) != 1 or session(rest[0]) is None:
        sys.exit("name one session id that has a session file on this machine")
    if verb == "review":
        record["rounds"][-1]["reviewer"] = rest[0]
    else:
        record["operator"] = [*(one for one in record.get("operator", []) if one != rest[0]), rest[0]]
    save(folder, record)
    return check(folder, True)


if __name__ == "__main__":
    sys.exit(main())
