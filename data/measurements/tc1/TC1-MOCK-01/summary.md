# MOCK RUN — TC1-MOCK-01 (Not Measurements)

> **WARNING: MOCK DATA.** This folder is a synthetic placeholder for layout and format validation only. No TC1 chip exists, no instrument was used, and no value here is a measurement. Do not cite these values. Delete or replace this folder when the real run starts.

## Purpose

Validate the run folder layout, `run_metadata.yaml` fields, and `processed/results.csv` columns defined in [`data/measurements/tc1/README.md`](../README.md) and the run draft [`OPGPU_TC1_E1_E2_TEST_PLAN_RUN_DRAFT.md`](../../../../OPGPU_TC1_E1_E2_TEST_PLAN_RUN_DRAFT.md). All values are the word `MOCK`.

## Files

| Path | Content |
|---|---|
| `run_metadata.yaml` | All required metadata keys, marked `mock: true` |
| `raw/TC1-MOCK-01_P1_straight_WG0p5mm_1550nmTE.csv` | Placeholder raw file; no data |
| `cal/TC1-MOCK-01_calibration.csv` | Placeholder calibration records; no calibration done |
| `processed/results.csv` | Required columns with `MOCK` values and `MOCK` pass flags |
| `scripts/validate_mock_run.py` | Format validator for this folder |
| `manifest.sha256` | SHA-256 hashes for `raw/` and `cal/` |
| `summary.md` | This mock notice |

## Validation

Run the format check:

```bash
python data/measurements/tc1/TC1-MOCK-01/scripts/validate_mock_run.py
```

It checks the required folders and files, metadata keys, mock markers, `results.csv` columns and raw links, and the manifest checksums. The manifest hashes LF-normalized file bytes, so LF and CRLF checkouts both pass.

To rebuild the manifest after editing raw or calibration files:

```bash
python data/measurements/tc1/TC1-MOCK-01/scripts/validate_mock_run.py --write-manifest
```

## Pass/fail

No pass/fail decision applies. This is not a test run. All `pass` values are `MOCK`.
