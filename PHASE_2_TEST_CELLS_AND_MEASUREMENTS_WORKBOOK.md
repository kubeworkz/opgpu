# Phase 2 — Test Cells and Measurements Workbook

> **Status:** working draft v0.1 (2026-12-25). **Phase 2 fabrication and lab work are blocked until the Phase 1 exit gate passes.** This workbook records the entry gate, the Phase 2 tracker, and the preparation work that can start now.
> **Basis:** `FABRICATION_AND_CERTIFICATION_PLAN.md` Phase 2, `OPGPU_TC1_TEST_CHIP_SPEC.md`, `OPGPU_TC1_E1_E2_TEST_PLAN_TEMPLATE.md`, and `E1_MEASUREMENT_MATRIX.md`.

## 1. Entry gate (Phase 1 exit)

| Phase 1 exit item | Status | Evidence |
|---|---|---|
| Phase 0 sign-offs (roles, EHS/legal, compliance, budget) | Pending | `PHASE_0_SETUP_AND_COMPLIANCE_WORKBOOK.md` |
| Foundry/PDK inputs locked | Blocked: no foundry; starter values only | TC1 spec section 9 step 1 |
| FDTD checks complete | Pending (Meep or Tidy3D available) | TC1 spec section 9 step 2 |
| 3D thermal FEM complete | Pending (no thermal FEM tool listed) | TC1 spec section 9 step 3 |
| Link model updated with cited values | Pending | — |
| RTL bring-up on FPGA board | Pending (simulation only) | `rtl/opgpu_tc1_controller.v`, `rtl/opgpu_tc1_thermal_top.v` |
| TC1 ICD, fixture spec, register map | Draft ready | `OPGPU_TC1_INTERFACE_CONTROL_DOCUMENT.md`, `OPGPU_TC1_TEST_FIXTURE_SPEC.md`, `OPGPU_TC1_CONTROLLER_REGISTER_MAP.md` |
| PCM post-process route approved | Pending | TC1 spec section 9 step 4 |
| TC1 layout, GDS tag, DRC/LVS clean | Pending | — |
| Mechanical coupons measured | Pending | — |
| Test plan pre-registered and approved | Run draft ready, not approved | [`OPGPU_TC1_E1_E2_TEST_PLAN_RUN_DRAFT.md`](OPGPU_TC1_E1_E2_TEST_PLAN_RUN_DRAFT.md) |
| Safety review passed | Pending | — |
| Independent design review passed | Pending | — |

Do not order the foundry run, post-process, or assembly until every entry item is closed or accepted at a go/no-go review. Preparation items in sections 5–7 can start now.

## 2. Phase 2 tracker

| Deliverable | Owner | Status | Evidence | Due (M8–M16) |
|---|---|---|---|---|
| TC1 foundry run and dicing | [ ] | Blocked | [ ] | [ ] |
| Sb₂S₃ post-process and cap | [ ] | Blocked | [ ] | [ ] |
| Fiber-array attach and packaging | [ ] | Blocked | [ ] | [ ] |
| Heater driver PCB and sensor readout board | [ ] | [ ] | [ ] | [ ] |
| Safe enclosure and fixture build | [ ] | [ ] | [ ] | [ ] |
| Fixture verification checklist | [ ] | [ ] | `OPGPU_TC1_TEST_FIXTURE_SPEC.md` section 7 | [ ] |
| E1 measurements (passives, rings, MZI-PCM, thermal, process) | [ ] | Blocked | [`OPGPU_TC1_E1_E2_TEST_PLAN_RUN_DRAFT.md`](OPGPU_TC1_E1_E2_TEST_PLAN_RUN_DRAFT.md) | [ ] |
| E2 thermal-control checks (E2.1–E2.6) | [ ] | Blocked | Test-plan template section 6 | [ ] |
| E3 electronics work in parallel | [ ] | Can start | [ ] | [ ] |
| Measurement data and provenance | [ ] | Structure ready | `data/measurements/tc1/README.md` | [ ] |
| S1–S4 models updated with measured values | [ ] | Blocked | `E1_MEASUREMENT_MATRIX.md` | [ ] |
| Recompute margins and scorecard | [ ] | Blocked | `model_feasibility_roadmap.py` | [ ] |
| Go/no-go review | [ ] | [ ] | Section 9 | [ ] |

## 3. E1 measurement readiness

- [x] Run-specific plan draft: [`OPGPU_TC1_E1_E2_TEST_PLAN_RUN_DRAFT.md`](OPGPU_TC1_E1_E2_TEST_PLAN_RUN_DRAFT.md) (sample counts and fixture details filled).
- [ ] Approve the run plan at design review and fill calibration and operator details at run start.
- [ ] Confirm every pass/fail limit in TC1 spec sections 6.1–6.3; freeze them before the first measurement.
- [ ] Calibrate the laser source, power meter, OSA, source-measure units, stage, IR camera, and ellipsometer.
- [ ] Prepare the sample map: chip serial, test structure, channel, and optical port for each measurement.
- [ ] Verify fixture safety: enclosure interlock, independent cut-off trip test, and heater limits.
- [ ] Dry-run the result log and raw-file naming with a mock run.

## 4. E2 thermal-control readiness

Run the six E2 checks in the test-plan template section 6: static thermal map, trench and duty sweep, heater power, closed-loop stabilization, safe duty sequencing, and fail-safe cut-off. Confirm the independent cut-off trips at or below 320 °C before any powered thermal test.

## 5. E3 electronics work in parallel (can start before the chip)

- [ ] Bring up the RTL blocks (`opgpu_odd_controller_v2`, `opgpu_thermal_comp`, `opgpu_tc1_controller`, `opgpu_tc1_thermal_top`) on the FPGA board. Check synthesis, timing, pinout, and register map.
- [ ] Check driver loopback, register tests, and telemetry.
- [ ] Run a simple kernel demo and record the hardware/software interface.
- [ ] Keep `python tools/run_rtl_tests.py` passing and update the testbenches with any board changes.

## 6. Data storage and provenance

Use [`data/measurements/tc1/README.md`](data/measurements/tc1/README.md). Store each run under `data/measurements/tc1/<run_id>/` with raw files, calibration, processed results, scripts, metadata, checksum manifest, and summary. Do not overwrite simulated outputs in `outputs/`. Mark measured values as measured.

## 7. Model update and exit gate

- [ ] Update S1–S4 with measured values. Record the model version and data link.
- [ ] Recompute margins and the scorecard. Record every mismatch.
- [ ] Identify the dominant limiter and the mitigation plan.
- [ ] Show safe thermal operation under the agreed duty limits.
- [ ] Run the go/no-go review.

Exit gate: measured values are within the S1–S4 ranges, or the updated models show positive margins; the dominant limiter is identified; safe thermal operation is shown; and the go/no-go review is recorded.

## 8. Blockers

| Blocker | Needed from | Impact | Status |
|---|---|---|---|
| Phase 1 exit gate | Design lead, independent reviewer | No foundry run or lab work | [ ] |
| Foundry/PDK values and quotes | Foundry partner, project lead | Layout, tape-out, and budget | Blocked: no foundry yet |
| Cleanroom contamination approval | Partner cleanroom | Sb₂S₃ post-process | [ ] |
| EHS and laser safety sign-off | Lab/EHS officer | Fixture build and powered tests | [ ] |
| Lab access and calibrated instruments | Test lab | E1/E2 measurements | [ ] |
| FPGA board and toolchain | Project lead | RTL bring-up and E3 work | [ ] |

## 9. Exit-gate sign-off

Sign-off authority: Gridworkz can sign all approval roles.

| Role | Name | Date | Decision / notes |
|---|---|---|---|
| Test lead | | | |
| Design lead | | | |
| Safety / EHS | | | |
| Quality/compliance owner | | | |
| Independent reviewer | | | |
