# OPGPU-TC1 E1/E2 Test-Plan Template

> **Status:** template v0.1 (2026-12-25). Fill every `[bracket]` and approve this plan before tape-out or the first measurement.
> **Basis:** limits, methods, and rules follow `OPGPU_TC1_TEST_CHIP_SPEC.md` sections 6.1–6.3 and 7 and `E1_MEASUREMENT_MATRIX.md`. E2 thermal-control checks follow `FABRICATION_AND_CERTIFICATION_PLAN.md` Phase 2.
> **Rule:** limits in this plan are pre-registered. Do not change them after the first measurement. If a limit must change, update the spec first and record the reason.

## 1. Run record

| Field | Value |
|---|---|
| Run ID | `TC1-[YYYYMMDD]-[nn]` |
| Chip S/N, wafer/lot, GDS revision | `[ ]` |
| Post-process lot and PCM deposition date | `[ ]` |
| Date, operator, lab | `[ ]` |
| Fiber arrays (FA1/FA2/FA3), stage, source, OSA/power meter, SMU, IR camera, oven, controller/FPGA bitstream | `[ ]` |
| Calibration IDs and expiry dates | `[ ]` |
| Script commit and software versions | `[ ]` |
| Ambient T/RH and Class 1 enclosure check | `[ ]` |

## 2. Order of work and stop rules

1. Visual check, then electrical continuity and leakage on heaters and sensors. Do this before any heater pulse.
2. E1 passives: P1, P1b, P2, P3, then R1.
3. E1 PCM and MZI: T1 calibration and survival, M2 (no PCM), then M1.
4. E1 thermal and process: T2, T4, T3 witness coupons.
5. E2 thermal-control checks (section 6) after the E1 thermal pass limits hold.

Stop rules (spec section 6): a failed pass limit stops the next phase. Stop at once on an open, short, delamination, uncontrolled heating, or a sensor reading over 320 °C. Record the event and get review before the next run.

## 3. Sample counts and repeats

Spec rule: measure at least 3 cells per condition unless the row says otherwise. Report all samples. Do not drop an outlier without a recorded cause. Single-instance structures use at least 3 repeated sweeps or fiber reconnects; note this in the report.

| Structure | Conditions | Minimum n | Notes |
|---|---|---|---|
| P1 straight | 4 lengths: 0.5, 1, 2, 4 mm | 4 structures × 3 repeats | Cutback fit |
| P1b bends | R = 25, 50, 100 µm | 3 loops × 3 repeats | Divide by 20 half-turns |
| P2 couplers | DC1, DC2 | 2 couplers × 3 repeats | Both outputs |
| P3 grating | 3 pairs | 3 pairs × 3 repeats | Loss and bandwidth |
| R1 rings | 3 ring types | 3 types × 3 repeats | FSR, Q, ER, loss, drift, tuning, step response |
| M1 MZI-PCM | state sweep, levels, latency, energy, retention, endurance | 1 cell × 3 sweeps; ≥ 10 writes per level; retention and cycling on M1 + ≥ 3 T1 cells | 10 repeats for levels is fixed in spec section 6.2 |
| M2 reference MZI | Pπ sweep; 1 h bias | 1 cell × 3 sweeps; 1 h run | |
| T1 cells | material, heater/sensor calibration, survival | 4 cells | |
| T2 array | 2 sites no trench (1–2), 2 sites with trench (3–4) | 4 sites; drive site 1 and site 3 at each duty step | Duties 0.03, 0.05, 0.08, 0.12, 0.18 |
| H/S monitors | resistance, calibration, leakage | ≥ 3 sites | |
| T3 coupons | layer thickness; witness spectrum | ≥ 3 coupons per material (SiN, SiO₂, TiO₂); ≥ 3 filter coupons | Off-chip |
| T4 monitors | overlay, thickness, sheet resistance, film quality | ≥ 3 sites per monitor | |

## 4. Pre-registered E1 limits (spec sections 6.1–6.3)

Format: pass limit (target). Use the method in the spec row.

- **P1** straight loss: ≤ 1.0 dB/cm (≤ 0.5 dB/cm).
- **P1b** bend loss: ≤ 0.2 dB per 180° turn for at least one tested R ≤ 100 µm (≤ 0.05 dB for at least one tested R ≤ 50 µm).
- **P2** split: 50:50 ± 10% (50:50 ± 5%); excess loss: ≤ 0.5 dB (≤ 0.2 dB).
- **P3** grating loss: ≤ 5.0 dB/port (≤ 3.0 dB/port); 1 dB bandwidth: ≥ 30 nm (≥ 40 nm).
- **R1** FSR: 5–7 nm at R = 30 µm (fit error < 5%); loaded Q: ≥ 5,000 (≥ 10,000); ER: ≥ 10 dB (≥ 15 dB); off-resonance loss: ≤ 1.0 dB (≤ 0.5 dB); drift: ≤ 100 pm/K (≤ 80 pm/K); tuning: ≥ 0.05 nm/mW (≥ 0.08 nm/mW); response time: ≤ 200 µs (≤ 50 µs).
- **M1** cell loss: ≤ 2.0 dB (≤ 1.0 dB); patch loss: ≤ 1.0 dB (≤ 0.5 dB); phase swing: ≥ 1.0 rad (≥ 2.5 rad); ER: ≥ 10 dB (≥ 15 dB); levels: ≥ 8 (≥ 16) with gaps ≥ 2σ (≥ 3σ); latency: ≤ 20 µs (≤ 5 µs); write energy: ≤ 2 µJ (≤ 250 nJ); retention: ≤ 10% drift, ≥ 1 year at 40 °C extrapolated (≤ 5%, ≥ 10 years); endurance: ≥ 10⁴ cycles with ≤ 10% swing loss and ≤ 0.5 dB loss change (≥ 10⁶ cycles).
- **M2** Pπ: ≤ 10 mW and stable bias over 1 h (≤ 5 mW, drift ≤ 5%).
- **T2** neighbor at 20 µm pitch: ≤ 68 °C (≤ 60 °C); trench drop: ≥ 20% (≥ 35%); duty: ≤ 68 °C up to duty 0.12 (up to duty 0.18); heater power at 300 °C: ≤ 100 mW (≤ 50 mW).
- **H/S** heater resistance: ± 20% of design (± 10%); sensor fit error: ≤ 5% (≤ 2%); leakage: ≤ 10 nA (≤ 1 nA); T1 survival after 10⁴ pulses: no open, short, or visible damage (drift ≤ 5%).
- **T4** PCM overlay: ≤ ± 0.5 µm (≤ ± 0.25 µm); thickness: ± 5% SiN and ± 10% Sb₂S₃/SiO₂ (± 2% SiN, ± 5% Sb₂S₃/SiO₂); heater sheet resistance: ± 15% (± 10%); film quality: no voids or delamination (no cracks after 10⁴ cycles).
- **T3** witness thickness: SiN ≈ 194 nm, SiO₂ ≈ 268 nm, TiO₂ ≈ 168 nm, ± 5% each (± 2%); witness spectrum: within ± 10 nm of design (± 5 nm).

## 5. E1 results log

Store one summary file at `data/measurements/tc1/[run_id]/processed/results.csv`. Use one row per spec row in sections 6.1–6.3.

| Column | Content |
|---|---|
| `spec_row` | Row ID and parameter from spec section 6.1, 6.2, or 6.3 |
| `n`, `median`, `min`, `max` | Sample count and statistics in stated units |
| `uncertainty_k2` | Expanded uncertainty (k = 2, about 95%), same units |
| `pass`, `notes` | `Y` or `N` against the pass limit; conditions, defects, exclusions |
| `raw_file` | Relative path to the raw data file |

Pass rule (spec section 6): the median meets the pass limit and no sample has an open, short, delamination, or uncontrolled over-temperature event.

## 6. E2 thermal-control checks

| Check | Method | Pass criterion | Minimum n | Result | File |
|---|---|---|---|---:|---|---|
| E2.1 Static thermal map | Stage at 25 °C; drive site 1 and site 3 to 300 °C; read S10/S12 and IR camera | Matches T2: neighbor ≤ 68 °C (target ≤ 60 °C) | 2 sites × 3 repeats | | |
| E2.2 Trench and duty sweep | Duty 0.03, 0.05, 0.08, 0.12, 0.18 on site 1 and site 3 | Matches T2: neighbor ≤ 68 °C to duty 0.12 (target 0.18); trench drop ≥ 20% (target ≥ 35%) | 2 sites × 5 duties × 3 repeats | | |
| E2.3 Heater power at 300 °C | 4-wire power measurement | ≤ 100 mW (target ≤ 50 mW) | ≥ 3 sites | | |
| E2.4 Closed-loop stabilization | Hold M2 or R30 ring setpoint for 1 h with the controller | No thermal runaway or trip; M2 bias drift ≤ 5% (spec target) | 3 runs | | |
| E2.5 Safe duty sequencing | Run M1 write/read sequence at duty 0.12 with the thermal controller | Neighbor ≤ 68 °C; no event over 320 °C | 3 runs | | |
| E2.6 Fail-safe cut-off | Force an over-temperature trip and a fiber/control-link loss on a test site | Heater power turns off at or below 320 °C and on link loss; alarm logged; no sample damage | 1 test each, 3 repeats | | |

## 7. Uncertainty and decision rules

- Report n, median, min, max, and expanded uncertainty (k = 2, about 95%) with units and conditions.
- Type A: standard error of repeats. Type B: calibration and instrument limits (laser wavelength, power meter, SMU, stage/oven, ellipsometer, IR camera, overlay tool). Combine by root-sum-square. State k and coverage.
- Fits: Lorentzian fit for Q; state the FSR fit error; Arrhenius fit for retention with confidence interval and model stated.
- Compare at the measurement resolution. If a result is near a limit, add repeats and report all values.
- The pass decision uses the median and the no-defect rule. Record every failed sample.

## 8. Data storage and provenance

- Root folder: `data/measurements/tc1/[run_id]/` (spec section 7; create it with the first run).
- Layout: `raw/`, `cal/`, `processed/`, `scripts/`, `summary.md`, `run_metadata.yaml`, `manifest.sha256`.
- Raw data is write-once. Do not edit raw files. Put any re-analysis in `processed/` with the script commit.
- File names: `[run_id]_[structure]_[test]_[sample]_[condition].[ext]`.
- Link every `results.csv` row to its raw file. Keep analysis scripts in the repository under version control.
- Put the run record (section 1), sample map, conditions, calibration, and uncertainty inputs in `run_metadata.yaml`.
- Do not overwrite simulated outputs in `outputs/`. Mark all measured values as measured.
- Keep a read-only backup copy off the instrument PC. Log each copy or transfer.

## 9. Exit gate and approval

- [ ] Every row in spec sections 6.1–6.3 is measured and logged with n, median, min–max, uncertainty, pass flag, and raw file.
- [ ] M1 gate: ≥ 8 levels, ≥ 1.0 rad swing, ≤ 1.0 dB patch loss, ≤ 20 µs latency, ≤ 2 µJ write energy, retention pass, and ≥ 10⁴ cycles.
- [ ] T2 gate: neighbor ≤ 68 °C for a 300 °C write and up to duty 0.12.
- [ ] E2.1–E2.6 pass.
- [ ] Safety checks pass: no uncontrolled heating, no leak above 10 nA, no laser exposure outside the enclosure.
- [ ] S1–S4 models are updated with the measured values; mismatches and uncertainty are recorded.
- [ ] Independent review held; go/no-go decision recorded.

| Role | Name | Date | Decision / notes |
|---|---|---|---|
| Test lead | | | |
| Design lead | | | |
| Safety / EHS | | | |
| Independent reviewer | | | |
| Final decision | | | GO / NO-GO |
