#!/usr/bin/env python3
"""Capture and verify the Phase 0 baseline snapshot of outputs/ and figures/.

Usage:
    python tools/snapshot_baseline.py capture
    python tools/snapshot_baseline.py verify

capture:
    Writes baseline/phase0/manifest.json with:
      * sha256 + size of every file in outputs/ and figures/
      * for CSV and JSON: the list of numeric values (normalized) and a digest
        of that list, so translation can be checked to change no numbers.

verify:
    Recomputes the snapshot and compares it with the manifest.
    * numeric digest changes in CSV/JSON are failures (exit 1)
    * PNG/SVG figure hash changes are reported as warnings (matplotlib or
      font changes can alter bytes without changing content)
    * non-numeric file changes (e.g. translated Markdown) are reported as info.
"""
from __future__ import annotations

import csv
import hashlib
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SNAPSHOT_DIRS = ("outputs", "figures")
MANIFEST = ROOT / "baseline" / "phase0" / "manifest.json"


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def normalize_number(x) -> str:
    # bool is a subclass of int; keep booleans out of numeric extraction
    if isinstance(x, bool):
        return str(x)
    f = float(x)
    return repr(f)


def extract_csv_numbers(path: pathlib.Path):
    nums = []
    with path.open("r", encoding="utf-8", newline="") as f:
        reader = csv.reader(f)
        for row in reader:
            for cell in row:
                c = cell.strip()
                if c == "":
                    continue
                try:
                    v = float(c)
                except ValueError:
                    continue
                nums.append(normalize_number(v))
    return nums


def extract_json_numbers(path: pathlib.Path):
    nums = []

    def walk(obj):
        if isinstance(obj, bool):
            return
        if isinstance(obj, (int, float)):
            nums.append(normalize_number(obj))
        elif isinstance(obj, str):
            # numeric strings are not data numbers; ignore
            return
        elif isinstance(obj, list):
            for v in obj:
                walk(v)
        elif isinstance(obj, dict):
            for k in sorted(obj.keys()):
                walk(obj[k])

    data = json.loads(path.read_text(encoding="utf-8"))
    walk(data)
    return nums


def numbers_digest(nums) -> str:
    return sha256_bytes(json.dumps(nums, separators=(",", ":")).encode("utf-8"))


def build_snapshot():
    snap = {}
    for d in SNAPSHOT_DIRS:
        base = ROOT / d
        for p in sorted(base.rglob("*")):
            if not p.is_file():
                continue
            rel = p.relative_to(ROOT).as_posix()
            data = p.read_bytes()
            entry = {"sha256": sha256_bytes(data), "size": len(data)}
            suf = p.suffix.lower()
            if suf == ".csv":
                nums = extract_csv_numbers(p)
                entry["numeric_count"] = len(nums)
                entry["numeric_digest"] = numbers_digest(nums)
                entry["numbers"] = nums
            elif suf == ".json":
                try:
                    nums = extract_json_numbers(p)
                except (json.JSONDecodeError, UnicodeDecodeError) as e:
                    entry["numeric_error"] = str(e)
                else:
                    entry["numeric_count"] = len(nums)
                    entry["numeric_digest"] = numbers_digest(nums)
                    entry["numbers"] = nums
            snap[rel] = entry
    return snap


def capture():
    snap = build_snapshot()
    MANIFEST.parent.mkdir(parents=True, exist_ok=True)
    # keep manifest compact: numbers are stored indented at top level is large;
    # write compact JSON (one file entry per line is not needed).
    MANIFEST.write_text(
        json.dumps({"snapshot": "phase0", "dirs": list(SNAPSHOT_DIRS), "files": snap},
                   ensure_ascii=False, separators=(",", ":")),
        encoding="utf-8",
    )
    numeric_files = sum(1 for e in snap.values() if "numeric_digest" in e)
    total_numbers = sum(e.get("numeric_count", 0) for e in snap.values())
    print(f"wrote {MANIFEST.relative_to(ROOT).as_posix()}: {len(snap)} files, "
          f"{numeric_files} with numbers, {total_numbers} numeric values")


def verify():
    if not MANIFEST.exists():
        print("manifest missing; run 'capture' first")
        return 1
    old = json.loads(MANIFEST.read_text(encoding="utf-8"))["files"]
    new = build_snapshot()
    failures = []
    warnings = []
    infos = []
    for rel in sorted(set(old) | set(new)):
        if rel not in new:
            failures.append(f"missing file: {rel}")
            continue
        if rel not in old:
            warnings.append(f"new file (not in baseline): {rel}")
            continue
        o, n = old[rel], new[rel]
        if "numeric_digest" in o:
            if o.get("numeric_digest") != n.get("numeric_digest"):
                failures.append(
                    f"numeric change: {rel} "
                    f"(baseline {o.get('numeric_count')} values, now {n.get('numeric_count')})")
            if o["sha256"] != n["sha256"]:
                infos.append(f"text/bytes changed (numbers match): {rel}")
        elif rel.lower().endswith((".png", ".svg")):
            if o["sha256"] != n["sha256"]:
                warnings.append(f"figure bytes changed (check by eye): {rel}")
        else:
            if o["sha256"] != n["sha256"]:
                infos.append(f"file changed: {rel}")
    print(f"verify: {len(failures)} failure(s), {len(warnings)} warning(s), {len(infos)} info")
    for m in failures:
        print("  FAIL ", m)
    for m in warnings:
        print("  WARN ", m)
    for m in infos:
        print("  INFO ", m)
    return 1 if failures else 0


def main() -> int:
    if len(sys.argv) != 2 or sys.argv[1] not in ("capture", "verify"):
        print(__doc__)
        return 2
    if sys.argv[1] == "capture":
        capture()
        return 0
    return verify()


if __name__ == "__main__":
    sys.exit(main())
