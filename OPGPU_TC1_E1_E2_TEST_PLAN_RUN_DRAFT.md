# OPGPU-TC1 E1/E2 Test Plan — Run Draft (TC1-DRAFT-01)

> **Status:** run-specific draft v0.1 (2026-12-25), submitted for design review. Not yet approved. Final run ID is set on the run date in the form `TC1-YYYYMMDD-nn`.
> **Basis:** copied from [`OPGPU_TC1_E1_E2_TEST_PLAN_TEMPLATE.md`](OPGPU_TC1_E1_E2_TEST_PLAN_TEMPLATE.md). Limits, methods, and rules follow `OPGPU_TC1_TEST_CHIP_SPEC.md` sections 6.1–6.3 and 7 and `E1_MEASUREMENT_MATRIX.md`. Fixture details follow `OPGPU_TC1_TEST_FIXTURE_SPEC.md` and `OPGPU_TC1_CONTROLLER_REGISTER_MAP.md`.
> **Rule:** limits in this plan are pre-registered. Do not change them after the first measurement. If a limit must change, update the spec first and record the reason.

## 1. Run record

| Field | Value |
|---|---|
| Run ID | `TC1-DRAFT-01` (final ID `TC1-YYYYMMDD-nn` at run start) |
| Chip S/N, wafer/lot, GDS revision | Record at run start from the die label, wafer lot record, and layout tag |
| Post-process lot and PCM deposition date | Record at run start from the partner cleanroom lot record |
| Date, operator, lab | Record at run start. Planned lab: TC1 photonics test bench in a controlled-access laser lab; room assigned at design review |
| Fiber arrays | FA1 16 ch, FA2 16 ch, FA3 8 ch; 127 µm pitch; SMF-28 single-mode fiber (confirm at design review); 1550 nm TE; read power ≤ -5 dBm at the chip input |
| Source, OSA, power meter, SMU, IR camera, oven, ellipsometer | Tunable C-band source 1530–1565 nm, OSA, power meter, 4-wire source-measure units, IR camera, reference thermometer, 85 °C oven, ellipsometer; model and calibration recorded at run start |
| Fixture controller and bitstream | Fixture controller board with `opgpu_tc1_controller.v` and `opgpu_tc1_thermal_top.v` (wrapper based on `opgpu_odd_controller_v2.v`, plus `opgpu_thermal_comp.v`); register map `OPGPU_TC1_CONTROLLER_REGISTER_MAP.md`; 100 MHz register bus; bitstream and script commit recorded at run start |
| Fixture and ICD revisions | Record at run start; baseline: fixture spec draft v0.1 and ICD draft v0.1 |
| Calibration IDs and expiry dates | Record at run start for every instrument; an expired calibration blocks the run |
| Script commit and software versions | Record the repository commit at run start and after any change. Baseline: repository `main` at design review |
| Ambient T/RH and Class 1 enclosure check | Planned lab 23 °C ± 2 °C and RH < 60%; record actual values at run start. Class 1 enclosure, interlock, and cut-off trip check signed by EHS before power |

### 1.1 Fixture and setup (planned)

| Item | Configuration for this run |
|---|---|
| Fixture | `OPGPU_TC1_TEST_FIXTURE_SPEC.md` draft v0.1; fixture revision recorded at run start |
| Optical ports | FA1: P3 reference loopback ch 0–1, P1 straight ch 2–9, P1b bends ch 10–15. FA2: M1 ch 0–1, M2 ch 2–3, R1 rings ch 4–11, DC1 ch 12–15. FA3: P3 baseline/variant ch 0–3, DC2 ch 4–7 |
| Fiber-array holders | FA1 holder 16 ch on the top edge, FA2 holder 16 ch on the top edge, FA3 holder 8 ch on the bottom edge; X/Y/Z and tip/tilt adjustment with lock; connector, polish, and angle as locked at layout freeze |
| Electrical breakout | 100 pads, 100 µm × 100 µm, 150 µm pitch, 50 pads per side. 4-wire force and sense wiring. Pads 1–48: heaters H1–H12; pads 49–96: sensors S1–S12; pads 97–98: ground; pads 99–100: guard/shield |
| Chip access | Probe card for die screening, then wire-bonded die in the fixture for full E1/E2. Final choice recorded at design review |
| Controller | Heater drive: 12 ch, current-limited, ≤ 12 V, power clamp 100 mW, pulse width clamp 20 µs, single-pulse and duty-train modes. Sensor bias: ≤ 5000 mV, 4-wire. Stage setpoint: 20.0–45.0 °C |
| Safety | Class 1 enclosure for 1550 nm with interlock and fiber feedthroughs. Normal heater setpoint ≤ 300 °C. Independent over-temperature cut-off ≤ 320 °C in series with the heater supply; latched, manual reset; opens on sensor fault or power loss. No UV and no free-beam lasers |
| Stage and thermal | Stage at 25 °C ± 1 °C with IR camera or reference thermometer check. T2 at 20 µm pitch: sites 1–2 no trench, sites 3–4 with 3 µm trench. 85 °C oven for retention |
| Readout | OSA, power meter, 4-wire SMUs, source-measure bias and readout, IR camera, reference thermometer, ellipsometer, and optical or SEM microscope for overlay and film checks |

## 2. Order of work and stop rules

1. Fixture verification per `OPGPU_TC1_TEST_FIXTURE_SPEC.md` section 7: pad map continuity, leakage ≤ 10 nA, interlock, cut-off trip tests, stage control, and optical mapping. Then visual check and electrical continuity and leakage on heaters and sensors. Do this before any heater pulse.
2. E1 passive structures: P1, P1b, P2, P3, then R1.
3. E1 PCM and MZI: T1 calibration and survival, M2 (no PCM), then M1.
4. E1 thermal and process: T2, T4, and T3 witness coupons.
5. E2 thermal-control checks (section 6) after the E1 thermal pass limits hold.

Stop rules (spec section 6): a failed pass limit stops the next phase. Stop at once on an open, short, delamination, uncontrolled heating, or a sensor reading over 320 °C. Record the event and get review before the next run.

## 3. Sample counts, repeats, and channel map

Spec rule: measure at least 3 cells per condition unless the row says otherwise. Report all samples. Do not drop an outlier without a recorded cause. Single-instance structures use at least 3 repeated sweeps or fiber reconnects; note this in the report.

| Structure | Conditions | Planned samples | Total records | Notes |
|---|---|---|---|---|
| P1 straight | 4 lengths: 0.5, 1, 2, 4 mm; 1550 nm TE | 4 structures × 3 repeats | 12 sweeps | Cutback fit; FA1 ch 2–9 |
| P1b bends | R = 25, 50, 100 µm; 1550 nm TE | 3 loops × 3 repeats | 9 sweeps | Divide total loss by 20 half-turns; FA1 ch 10–15 |
| P2 couplers | DC1 (gap 200 nm, Lc 10 µm); DC2 (gap 300 nm, Lc 20 µm) | 2 couplers × 3 repeats | 6 sweeps | Both outputs; FA2 ch 12–15, FA3 ch 4–7 |
| P3 grating | Reference, baseline, variant pairs | 3 pairs × 3 repeats | 9 measurements | Loss and bandwidth; FA1 ch 0–1, FA3 ch 0–3 |
| R1 rings | All-pass R = 20 µm; all-pass R = 30 µm; add-drop R = 30 µm | 3 ring types × 3 repeats | 9 sweeps | FSR, Q, ER, loss, drift, tuning, step response; FA2 ch 4–11 |
| M1 MZI-PCM | State sweep, levels, latency, energy, retention, endurance | 1 cell × 3 state sweeps; 10 repeats per level (8 levels minimum = 80 writes; 16 levels = 160 writes for target); retention and cycling on M1 + T1 cells 1–3 | 3 sweeps + 80–160 writes | H1/S1; FA2 ch 0–1; 10 repeats per level fixed in spec section 6.2 |
| M2 reference MZI | Pπ sweep; 1 h bias | 1 cell × 3 sweeps + 1 h run | 4 records | H2/S2; FA2 ch 2–3 |
| T1 cells | Heater/sensor calibration, survival, material retention backup | 4 cells; 10⁴ pulses per cell for survival | 4 cells | H5–H8/S5–S8; cells 1–3 backup retention |
| T2 array | Sites 1–2 no trench (20 µm pitch); sites 3–4 with 3 µm trench; duties 0.03, 0.05, 0.08, 0.12, 0.18 | Drive site 1 (read S10) and site 3 (read S12) × 5 duties × 3 repeats | 30 runs | H9–H12/S9–S12 |
| H/S monitors | Heater resistance, leakage, sensor calibration | All 12 channels for resistance and leakage; calibration on ≥ 3 sites (T1 cells 1–3) | 12 + 12 + 3 | Leakage at 5 V bias; sensors ≤ 5 V |
| T3 coupons | Layer thickness; witness spectrum | 3 coupons each for SiN, SiO₂, TiO₂ (9) + 3 filter coupons | 12 coupons | Off-chip; nominal 194 nm SiN, 268 nm SiO₂, 168 nm TiO₂ |
| T4 monitors | Overlay, thickness, heater sheet resistance, film quality | 3 sites per monitor | 12 checks | On-die process control monitors |

Channel map: ch 1 M1 arm (H1/S1), ch 2 M2 arm (H2/S2), ch 3 R30 all-pass ring (H3/S3), ch 4 R30 add-drop ring (H4/S4), ch 5–8 T1 cells 1–4 (H5–H8/S5–S8), ch 9–12 T2 sites 1–4 (H9–H12/S9–S12).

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

Store one summary file at `data/measurements/tc1/TC1-DRAFT-01/processed/results.csv` (rename the folder to the final run ID at run start). Use one row per spec row in sections 6.1–6.3.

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
| E2.1 Static thermal map | Stage at 25 °C; drive site 1 (H9) and site 3 (H11) to 300 °C; read S10/S12 and IR camera | Matches T2: neighbor ≤ 68 °C (target ≤ 60 °C) | 2 sites × 3 repeats | | |
| E2.2 Trench and duty sweep | Duty 0.03, 0.05, 0.08, 0.12, 0.18 on site 1 (read S10) and site 3 (read S12) | Matches T2: neighbor ≤ 68 °C to duty 0.12 (target 0.18); trench drop ≥ 20% (target ≥ 35%) | 2 sites × 5 duties × 3 repeats | | |
| E2.3 Heater power at 300 °C | 4-wire power measurement on T2 sites 1–3 (H9–H11) at 300 °C, checked by S9–S11 | ≤ 100 mW (target ≤ 50 mW) | ≥ 3 sites | | |
| E2.4 Closed-loop stabilization | Hold M2 arm (H2/S2) or R30 ring (H3/S3) setpoint for 1 h; host software closes the loop through `REG_SENSOR_DATA` and `REG_HEATER_POWER` | No thermal runaway or trip; M2 bias drift ≤ 5% (spec target) | 3 runs | | |
| E2.5 Safe duty sequencing | Run M1 write/read sequence at duty 0.12 with the fixture controller and cut-off active | Neighbor ≤ 68 °C; no event over 320 °C | 3 runs | | |
| E2.6 Fail-safe cut-off | Force an over-temperature trip on T1 cell 1 (H5) and open the enclosure interlock (fiber feedthrough) | Heater power turns off at or below 320 °C and on interlock open; alarm logged; no sample damage | 1 test each, 3 repeats | | |

## 7. Uncertainty and decision rules

- Report n, median, min, max, and expanded uncertainty (k = 2, about 95%) with units and conditions.
- Type A: standard error of repeats. Type B: calibration and instrument limits (laser wavelength, power meter, SMU, stage/oven, ellipsometer, IR camera, overlay tool). Combine by root-sum-square. State k and coverage.
- Fits: Lorentzian fit for Q; state the FSR fit error; Arrhenius fit for retention with confidence interval and model stated.
- Compare at the measurement resolution. If a result is near a limit, add repeats and report all values.
- The pass decision uses the median and the no-defect rule. Record every failed sample.

## 8. Data storage and provenance

- Root folder: `data/measurements/tc1/TC1-DRAFT-01/` (spec section 7; rename to the final run ID at run start). Rules are in [`data/measurements/tc1/README.md`](data/measurements/tc1/README.md).
- Layout: `raw/`, `cal/`, `processed/`, `scripts/`, `summary.md`, `run_metadata.yaml`, `manifest.sha256`.
- Copy the approved run plan into the run folder before the first measurement.
- Raw data is write-once. Do not edit raw files. Put any re-analysis in `processed/` with the script commit.
- File names use the run ID, structure, test, sample ID, and condition separated by underscores. Example: `TC1-DRAFT-01_P1_straight_WG0p5mm_1550nmTE.csv`.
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
