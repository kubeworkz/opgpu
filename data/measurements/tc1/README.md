# TC1 Measurement Data — Storage and Provenance

> **Status:** folder structure ready (2026-12-25). No TC1 measurements exist yet. These are measured-data rules; they do not replace the lab risk assessment or quality procedures.

## 1. Rules

- Raw data is write-once. Do not edit raw files after capture.
- Record conditions, units, sample count, uncertainty (k = 2), instrument settings, and operator for every run.
- Do not overwrite simulated outputs in `outputs/`. Mark measured values as measured in all documents.
- Keep measured and simulated values separate. A failed result stays in the record.
- Put any new analysis in `processed/` with the script commit that made it.

## 2. Run folder layout

Create one folder per run or chip under `data/measurements/tc1/<run_id>/`:

```text
data/measurements/tc1/<run_id>/
  raw/                  instrument files, vendor formats, and CSV exports
  cal/                  calibration records and reference measurements
  processed/            results.csv, fitted curves, summaries
  scripts/              analysis scripts and notebook exports used for this run
  run_metadata.yaml     run record and conditions
  manifest.sha256       file list with SHA-256 checksums
  summary.md            short summary with pass/fail flags and links
```

Run ID form: `TC1-YYYYMMDD-nn` (for example `TC1-20270115-01`).

File names: `<run_id>_<structure>_<test>_<sample>_<condition>.<ext>`.

## 3. Run metadata

Fill these fields in `run_metadata.yaml` before the first measurement:

| Field | Content |
|---|---|
| `run_id` | `TC1-YYYYMMDD-nn` |
| `date`, `operator`, `lab` | Run owner and location |
| `chip_serial`, `wafer_lot`, `gds_revision` | Chip traceability |
| `post_process_lot` | Sb₂S₃ deposition and cap lot |
| `fixture_rev`, `icd_rev` | Fixture and interface revisions |
| `instruments`, `cal_dates` | Source, OSA, power meter, SMU, stage, IR camera, ellipsometer |
| `conditions` | Wavelength, power, polarization, stage temperature, duty, pulse width |
| `software_commit` | Script and controller RTL/firmware commit |
| `ambient_t`, `ambient_rh` | Lab temperature and humidity |
| `safety_check` | Enclosure, interlock, and cut-off check result |

## 4. Processed results

Use one `processed/results.csv` row per test row in TC1 spec sections 6.1–6.3:

| Column | Content |
|---|---|
| `spec_row` | Row ID and parameter from TC1 spec section 6.1, 6.2, or 6.3 |
| `n`, `median`, `min`, `max` | Sample count and statistics in stated units |
| `uncertainty_k2` | Expanded uncertainty (k = 2, about 95%) |
| `pass`, `notes` | `Y` or `N` against the pass limit; conditions and defects |
| `raw_file` | Relative path to the raw data file |

Pass rule: the median meets the pass limit and no sample has an open, short, delamination, or uncontrolled over-temperature event.

## 5. Manifest and backup

- Generate `manifest.sha256` from `raw/` and `cal/` after the run. Keep the listing with the run folder.
- Store a read-only backup copy off the instrument PC. Log each copy or transfer.
- Link the run folder from the summary and from the model update notes.
- Mark the data as measured in `summary.md` and any document that cites it.

## 6. First-run checklist

- [ ] Create `data/measurements/tc1/<run_id>/` and subfolders.
- [ ] Fill `run_metadata.yaml` and copy the approved run plan into the folder.
- [ ] Capture raw files and calibration records.
- [ ] Generate `manifest.sha256`.
- [ ] Write `processed/results.csv` and `summary.md`.
- [ ] Record the run in the E1/E2 tracker.
