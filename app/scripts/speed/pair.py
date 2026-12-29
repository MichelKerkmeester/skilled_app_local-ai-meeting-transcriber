#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# MODULE: Speed Pair
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
"""Compare one budget step between two built test bundles, with the base against itself as control.

    pair.py --base CACHE_A --candidate CACHE_B --step NAME [--rounds 3] [--seed 155] [--out DIR]
            [--plant THOUSANDS] [--pool POOL_PY] [--suite PerformanceBudgetTests] [--one-by-one]
    pair.py replay DIR/pair.json

A cache is a lane cache with `src/native` and `spm/test/out/Products/Debug/TranscriberTests.xctest`.
Every round starts three fresh processes, A, A and B, side by side, so all three meet the same load.
Each process measures the step six times in the performance budget test and reports the median of
the last five, in millions of instructions, which a busy Mac hardly moves, and in milliseconds,
which it does. `--one-by-one` runs them after each other in an order drawn from the seed instead.
The two A runs of a round give the control gap. B differs only when every round puts B beyond the
largest control gap, in the same direction. A busy moment widens the gap and so can only hide a
difference, never invent one. `--plant` adds known work to B's step, to prove a slowdown is found.
"""
import argparse
import hashlib
import json
import os
import random
import re
import shutil
import statistics
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor

DEV = "/Applications/Xcode.app/Contents/Developer"
HELPER = DEV + "/Toolchains/XcodeDefault.xctoolchain/usr/libexec/swift/pm/swiftpm-testing-helper"
ANSI = re.compile(r"\x1b\[[0-9;]*m")


def products(cache):
    return os.path.join(cache, "spm/test/out/Products/Debug")


def executable(cache):
    return os.path.join(products(cache), "TranscriberTests.xctest/Contents/MacOS/TranscriberTests")


def digest(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def builds():
    out = subprocess.run(["ps", "-axo", "comm="], capture_output=True, text=True).stdout
    return sum(os.path.basename(x.strip()) in ("swift-build", "xcodebuild", "swiftc") for x in out.splitlines())


def measure(cache, step, suite, plant, log):
    """One fresh process in a home of its own. Returns the step's readings or raises."""
    bundle = executable(cache)
    home = tempfile.mkdtemp(prefix="speed-pair-")
    os.makedirs(os.path.join(home, "Library/Preferences"))
    env = dict(os.environ,
               DYLD_FRAMEWORK_PATH=DEV + "/Platforms/MacOSX.platform/Developer/Library/Frameworks",
               DYLD_LIBRARY_PATH=DEV + "/Platforms/MacOSX.platform/Developer/usr/lib",
               TRANSCRIBER_BUDGET_HOME=home, HOME=home, CFFIXED_USER_HOME=home,
               TRANSCRIBER_BUDGET_ONLY=step, TRANSCRIBER_BUDGET_PLANT=str(plant))
    metallib = os.path.join(products(cache), "transcriber-test.metallib")
    if os.path.exists(metallib):
        env["TRANSCRIBER_MLX_EVAL_METALLIB"] = metallib
    cmd = [HELPER, "--test-bundle-path", bundle, "--no-parallel", "--filter", suite, bundle,
           "--testing-library", "swift-testing"]
    load = os.getloadavg()[0]
    started = time.time()
    try:
        with open(log, "w") as h:
            rc = subprocess.run(cmd, stdout=h, stderr=subprocess.STDOUT, env=env,
                                cwd=os.path.join(cache, "src/native"), timeout=900).returncode
    except subprocess.TimeoutExpired:
        rc = "timeout"
    finally:
        shutil.rmtree(home, ignore_errors=True)
    text = ANSI.sub("", open(log, errors="replace").read())
    name = re.escape(step)
    found = {k: re.findall(r"BUDGET %s %s (.+)" % (k, name), text) for k in ("instructions", "milliseconds", "counts", "samples")}
    if rc != 0 or "BUDGET done" not in text or not found["instructions"] or not found["milliseconds"]:
        raise SystemExit(f"FAILED: a process ended with rc={rc} or without the step '{step}', see {log}")
    return {
        "instructions": float(found["instructions"][-1].split()[0]),
        "milliseconds": float(found["milliseconds"][-1].split()[0]),
        "counts": found["counts"][-1] if found["counts"] else "",
        "samples": found["samples"][-1] if found["samples"] else "",
        "one_step": "BUDGET done, one step" in text,
        "seconds": round(time.time() - started, 1),
        "load_before": round(load, 2), "load_after": round(os.getloadavg()[0], 2), "builds": builds(),
    }


def decide(rounds, metric):
    """Percent gaps per round. Positive means B costs more."""
    control, effect = [], []
    for r in rounds:
        a1, a2, b = r["A1"][metric], r["A2"][metric], r["B"][metric]
        mean = (a1 + a2) / 2
        if mean == 0:
            return {"verdict": "undecided, zero base"}
        control.append(round(100 * (a2 - a1) / mean, 2))
        effect.append(round(100 * (b - mean) / mean, 2))
    noise = max(abs(x) for x in control)
    if all(e > noise for e in effect):
        verdict = "B costs more"
    elif all(e < -noise for e in effect):
        verdict = "B costs less"
    else:
        verdict = "no difference shown"
    return {"verdict": verdict, "control_pct": control, "effect_pct": effect, "noise_pct": noise,
            "median_effect_pct": statistics.median(effect)}


def replay(path):
    """Decides again from a saved pair.json, so a verdict can be checked without a new run."""
    saved = json.load(open(path))
    for m in ("instructions", "milliseconds"):
        again = decide(saved["rounds"], m)
        same = again["verdict"] == saved[m]["verdict"]
        print(f"{m}: {again['verdict']}, saved verdict {'matches' if same else 'DIFFERS'}")
        if not same:
            raise SystemExit(1)


def main():
    if sys.argv[1:2] == ["replay"]:
        return replay(sys.argv[2])
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--base", required=True)
    p.add_argument("--candidate", required=True)
    p.add_argument("--step", required=True)
    p.add_argument("--rounds", type=int, default=3)
    p.add_argument("--seed", type=int, default=155)
    p.add_argument("--out", required=True)
    p.add_argument("--plant", type=int, default=0, help="thousands of loop turns added to B's step")
    p.add_argument("--pool", help="pool.py of the lanes: wait until no page build runs")
    p.add_argument("--suite", default="PerformanceBudgetTests")
    p.add_argument("--one-by-one", action="store_true", help="no side by side processes, for milliseconds")
    a = p.parse_args()
    if a.rounds < 3:
        raise SystemExit("at least 3 rounds: with 2, a version against itself shows a difference in 6 of 100")
    os.makedirs(a.out, exist_ok=True)
    if a.pool:
        subprocess.run([sys.executable, a.pool, "quiet", str(os.getpid())], check=False)
    sides = {"A": os.path.abspath(a.base), "B": os.path.abspath(a.candidate)}
    ids = {k: digest(executable(v)) for k, v in sides.items()}
    rng = random.Random(a.seed)
    rounds = []
    began = time.time()
    for i in range(a.rounds):
        order = ["A", "A", "B"]
        rng.shuffle(order)
        labels = [s if s == "B" else f"A{order[:k + 1].count('A')}" for k, s in enumerate(order)]

        def one(label):
            side = label[0]
            return measure(sides[side], a.step, a.suite, a.plant if side == "B" else 0,
                           os.path.join(a.out, f"round{i + 1}-{label}.log"))
        if a.one_by_one:
            readings = [one(x) for x in labels]
        else:
            with ThreadPoolExecutor(3) as pool:
                readings = list(pool.map(one, labels))
        r = {"order": "".join(order), "side_by_side": not a.one_by_one, **dict(zip(labels, readings))}
        for label in labels:
            print(f"round {i + 1} {label}: {r[label]['instructions']} M, {r[label]['milliseconds']} ms, "
                  f"load {r[label]['load_before']}, {r[label]['seconds']} s", flush=True)
        rounds.append(r)
    after = {k: digest(executable(v)) for k, v in sides.items()}
    if after != ids:
        raise SystemExit("FAILED: a test bundle changed during the comparison")
    counts = {s: sorted({r[k]["counts"] for r in rounds for k in r if k.startswith(s)}) for s in ("A", "B")}
    result = {
        "step": a.step, "seed": a.seed, "plant": a.plant, "base": sides["A"], "candidate": sides["B"],
        "base_sha256": ids["A"], "candidate_sha256": ids["B"], "same_binary": ids["A"] == ids["B"],
        "seconds": round(time.time() - began, 1),
        "busy": any(r[k]["load_before"] > 8 or r[k]["load_after"] > 8 for r in rounds for k in ("A1", "A2", "B")),
        "instructions": decide(rounds, "instructions"), "milliseconds": decide(rounds, "milliseconds"),
        "counts_equal": counts["A"] == counts["B"] and len(counts["A"]) == 1, "counts": counts,
        "rounds": rounds,
    }
    json.dump(result, open(os.path.join(a.out, "pair.json"), "w"), indent=2)
    for m in ("instructions", "milliseconds"):
        d = result[m]
        print(f"{m}: {d['verdict']}, B vs A per round {d.get('effect_pct')} %, "
              f"control gaps {d.get('control_pct')} %, median {d.get('median_effect_pct')} %")
    print("counts", "equal" if result["counts_equal"] else "DIFFER", counts)
    print(f"busy {result['busy']}, same binary {result['same_binary']}, {result['seconds']} s, {a.out}/pair.json")


if __name__ == "__main__":
    main()
