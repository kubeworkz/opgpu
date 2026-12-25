#!/usr/bin/env python3
"""Validate the TC1 mock run layout, metadata fields, and results columns.

This is a format check only. Every value in the mock run is a placeholder.
Run with --write-manifest to rebuild manifest.sha256 from raw/ and cal/.
"""
from __future__ import annotations

import csv
import hashlib
import pathlib
import sys

RUN_DIR = pathlib.Path(__file__).resolve().parent.parent

EXPECTED_DIRS = ["raw", "cal", "processed", "scripts"]
EXPECTED_FILES = [
    "run_metadata.yaml",
    "manifest.sha256",
    "summary.md",
    "processed/results.csv",
]
METADATA_KEYS = [
    "mock",
    "note",
    "run_id",
    "date",
    "operator",
    "lab",
    "chip_serial",
    "wafer_lot",
    "gds_revision",
    "post_process_lot",
    "fixture_rev",
    "icd_rev",
    "instruments",
    "cal_dates",
    "conditions",
    "software_commit",
    "ambient_t",
    "ambient_rh",
    "safety_check",
]
RESULT_COLUMNS = [
    "spec_row",
    "n",
    "median",
    "min",
    "max",
    "uncertainty_k2",
    "pass",
    "notes",
    "raw_file",
]


def sha256(path: pathlib.Path) -> str:
    """Hash text content with LF line endings so CRLF checkouts match."""
    data = path.read_bytes().replace(b"\r\n", b"\n").replace(b"\r", b"\n")
    return hashlib.sha256(data).hexdigest()


def write_manifest() -> None:
    lines = []
    for folder in ("raw", "cal"):
        for path in sorted((RUN_DIR / folder).glob("*")):
            if path.is_file():
                rel = path.relative_to(RUN_DIR).as_posix()
                lines.append(f"{sha256(path)}  {rel}")
    with (RUN_DIR / "manifest.sha256").open(
        "w", encoding="utf-8", newline="\n"
    ) as handle:
        handle.write("\n".join(lines) + "\n")


def main() -> int:
    if "--write-manifest" in sys.argv[1:]:
        write_manifest()
        print("manifest.sha256 written with LF-normalized hashes")
        return 0

    errors: list[str] = []

    for name in EXPECTED_DIRS:
        if not (RUN_DIR / name).is_dir():
            errors.append(f"missing folder: {name}/")
    for name in EXPECTED_FILES:
        if not (RUN_DIR / name).is_file():
            errors.append(f"missing file: {name}")

    if not errors:
        meta_text = (RUN_DIR / "run_metadata.yaml").read_text(encoding="utf-8")
        top_keys = {
            line.split(":", 1)[0].strip()
            for line in meta_text.splitlines()
            if line and not line.startswith((" ", "-", "#")) and ":" in line
        }
        for key in METADATA_KEYS:
            if key not in top_keys:
                errors.append(f"metadata key missing: {key}")
        if "mock: true" not in meta_text.lower():
            errors.append("metadata does not have mock: true")
        if "TC1-MOCK-01" not in meta_text:
            errors.append("metadata run_id does not match folder name TC1-MOCK-01")

        summary_text = (RUN_DIR / "summary.md").read_text(encoding="utf-8")
        if "MOCK" not in summary_text.upper() or "NOT" not in summary_text.upper():
            errors.append("summary.md is not clearly marked as mock data")

        with (RUN_DIR / "processed" / "results.csv").open(
            newline="", encoding="utf-8"
        ) as handle:
            reader = csv.DictReader(handle)
            if reader.fieldnames != RESULT_COLUMNS:
                errors.append(
                    f"results.csv columns mismatch: {reader.fieldnames} "
                    f"!= {RESULT_COLUMNS}"
                )
            rows = list(reader)

        if not rows:
            errors.append("results.csv has no rows")
        for line_no, row in enumerate(rows, start=2):
            joined = " ".join(str(value) for value in row.values()).upper()
            if "MOCK" not in joined:
                errors.append(f"results.csv line {line_no} is not marked MOCK")
            if str(row.get("pass", "")).strip().upper() != "MOCK":
                errors.append(f"results.csv line {line_no} pass column is not MOCK")
            raw_rel = str(row.get("raw_file", "")).strip()
            if not raw_rel or not (RUN_DIR / raw_rel).is_file():
                errors.append(
                    f"results.csv line {line_no} raw_file missing: {raw_rel}"
                )

        manifest_lines = [
            line.strip()
            for line in (RUN_DIR / "manifest.sha256").read_text(
                encoding="utf-8"
            ).splitlines()
            if line.strip()
        ]
        listed: set[str] = set()
        for line in manifest_lines:
            parts = line.split(None, 1)
            if len(parts) != 2:
                errors.append(f"bad manifest line: {line}")
                continue
            expected_hash, rel = parts[0], parts[1].lstrip("*")
            path = RUN_DIR / rel
            listed.add(rel)
            if not path.is_file():
                errors.append(f"manifest file missing: {rel}")
            elif sha256(path) != expected_hash:
                errors.append(f"manifest hash mismatch: {rel}")
        for folder in ("raw", "cal"):
            for path in sorted((RUN_DIR / folder).glob("*")):
                rel = path.relative_to(RUN_DIR).as_posix()
                if path.is_file() and rel not in listed:
                    errors.append(f"manifest does not list: {rel}")

    if errors:
        for error in errors:
            print(f"[FAIL] {error}")
        return 1
    print("[PASS] required folders and files")
    print("[PASS] metadata fields and mock marker")
    print("[PASS] results.csv columns, mock markers, and raw links")
    print("[PASS] manifest hashes cover raw/ and cal/")
    print("MOCK-RUN FORMAT CHECK PASSED (format only; no measurements)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
