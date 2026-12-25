# Phase 1 — Design Closure and Test-Chip Design Workbook

> **Status:** working draft v0.1 (2026-12-25). Fill every `[ ]` field. This is a planning worksheet, not a design review record.
> **Basis:** `FABRICATION_AND_CERTIFICATION_PLAN.md` Phase 1 and section 6; `OPGPU_TC1_TEST_CHIP_SPEC.md` section 9; `OPGPU_TC1_E1_E2_TEST_PLAN_TEMPLATE.md`.
> **Exit rule:** Phase 1 ends when the independent design review passes, DRC/LVS is clean, simulation margins are positive, safety review passes, quotes are approved, and the test plan with pass/fail limits is accepted.

## 1. Exit-gate tracker

| Deliverable | Owner | Status | Evidence / link | Due (M2–M9) |
|---|---|---|---|---|
| Phase 0 inputs locked (roles, EHS/legal, budget) | [ ] | [ ] | `PHASE_0_SETUP_AND_COMPLIANCE_WORKBOOK.md` | [ ] |
| Foundry/PDK inputs locked | [ ] | Blocked: no foundry; starter values only | TC1 spec section 9 step 1 | [ ] |
| FDTD checks complete | [ ] | Can start with Meep or Tidy3D | TC1 spec section 9 step 2 | [ ] |
| 3D thermal FEM complete | [ ] | Blocked: no thermal FEM tool listed | TC1 spec section 9 step 3 | [ ] |
| Link model updated with cited values | [ ] | [ ] | [ ] | [ ] |
| RTL bring-up on FPGA board | [ ] | Simulation done; board bring-up pending | `rtl/opgpu_tc1_controller.v`, `rtl/opgpu_tc1_thermal_top.v` | [ ] |
| TC1 ICD released | [ ] | Draft v0.1 started | [`OPGPU_TC1_INTERFACE_CONTROL_DOCUMENT.md`](OPGPU_TC1_INTERFACE_CONTROL_DOCUMENT.md) | [ ] |
| Test fixture specification released | [ ] | Draft v0.1 started | [`OPGPU_TC1_TEST_FIXTURE_SPEC.md`](OPGPU_TC1_TEST_FIXTURE_SPEC.md) | [ ] |
| PCM post-process route approved | [ ] | [ ] | TC1 spec section 9 step 4 | [ ] |
| TC1 layout, GDS tag, DRC/LVS clean | [ ] | [ ] | [ ] | [ ] |
| Mechanical coupons measured | [ ] | [ ] | [ ] | [ ] |
| Test plan pre-registered and approved | [ ] | Run draft ready for design review | [`OPGPU_TC1_E1_E2_TEST_PLAN_RUN_DRAFT.md`](OPGPU_TC1_E1_E2_TEST_PLAN_RUN_DRAFT.md) | [ ] |
| Safety review passed | [ ] | [ ] | [ ] | [ ] |
| Independent design review passed | [ ] | [ ] | [ ] | [ ] |
| Measurement data structure ready | [ ] | Structure draft ready | [`data/measurements/tc1/README.md`](data/measurements/tc1/README.md) | [ ] |

## 2. Simulation closure

| Item | Input | Check / pass criterion | Status | Evidence |
|---|---|---|---|---|
| FDTD: passives | 1550 nm TE; SiN 400 nm starter; width 1.0 µm starter | P1 ≤ 1.0 dB/cm; P1b ≤ 0.2 dB per 180° turn at one tested R ≤ 100 µm; P2 split 50:50 ± 10% and excess loss ≤ 0.5 dB; P3 loss ≤ 5.0 dB/port and 1 dB bandwidth ≥ 30 nm. Update geometry or limits if a check fails. | [ ] | [ ] |
| FDTD: MZI and rings | M1/M2 layout; R1 rings at R = 20/30 µm | M1 phase swing ≥ 1.0 rad and patch loss ≤ 1.0 dB; R1 FSR 5–7 nm, loaded Q ≥ 5,000, ER ≥ 10 dB; H3 path IL near 10.4 dB. | [ ] | [ ] |
| 3D thermal FEM | M1/T1/T2 heater, PCM, and trench layout; layer stack F0–F5, P1–P2 | Neighbor ≤ 68 °C at 20 µm pitch for 300 °C drive; 3 µm trench cuts neighbor ΔT by ≥ 20%; heater power at 300 °C ≤ 100 mW; duty 0.12 stays ≤ 68 °C. Set final heater gap and trench rules. | [ ] | [ ] |
| Link model | Datasheet or cited values for lasers, detectors, noise, quantization (`DATA_ACQUISITION_PLAN.md`) | Replace illustrative data; check margins against H3 IL ~10.4 dB. | [ ] | [ ] |
| RTL bring-up | `opgpu_odd_controller_v2`, `opgpu_thermal_comp`; FPGA board [ ] | Synthesis, timing, pinout, and register map check. Add thermal saturation tests. Keep `python tools/run_rtl_tests.py` passing. | [ ] | [ ] |

Tool access (current):

- FDTD: Meep (open source) and Tidy3D (cloud service; not open source, check license terms before use).
- Digital place and route: OpenROAD (open source). Its open PDKs are CMOS, not SiN photonics, so it is not a TC1 photonics PDK.
- Thermal FEM: no tool selected yet. Needed for the 3D thermal check.
- Foundry and photonics PDK: none yet. Use the TC1 starter values for simulation only; confirm all values with a foundry before tape-out.

## 3. TC1 design and layout

| Item | Requirement | Status | Evidence |
|---|---|---|---|
| Layer map | F0–F5 foundry layers and P1–P2 post-foundry layers mapped to PDK layer numbers | [ ] | [ ] |
| Optical ports | 40 ports per TC1 spec section 5.1; FA1/FA2 top edge, FA3 bottom edge; 127 µm pitch | [ ] | [ ] |
| Pad map | 100 pads; 50 per side at 150 µm pitch; 12 heater + 12 sensor channels, 4-wire; pads 97–100 ground/guard | [ ] | [ ] |
| Layout rules | PCM pitch ≥ 20 µm (H3 ref 22 µm); axial PCM gap ≥ 12 µm; trench 3 µm; keepout 10 µm; heater gap ≥ 6 µm; routing keepout 5 µm per side; overlay 0.5 µm | [ ] | [ ] |
| GDS generator | Script kept in the repo; revision tag recorded | [ ] | [ ] |
| DRC/LVS | Clean report with no open items | [ ] | [ ] |
| Process route | SiN MPW run plus partner cleanroom Sb₂S₃ post-process; written contamination approval; cap ≤ 150 °C | [ ] | [ ] |
| Mechanical coupons | Tank, comb, and V-groove coupler. Redesign the V-groove coupler to 127 µm pitch (archived OpenSCAD version is 500 µm). Check dimensions, watertightness, and material compatibility. | [ ] | [ ] |

## 4. Interface control document

The TC1 ICD draft is [`OPGPU_TC1_INTERFACE_CONTROL_DOCUMENT.md`](OPGPU_TC1_INTERFACE_CONTROL_DOCUMENT.md).

The TC1 test-fixture specification is [`OPGPU_TC1_TEST_FIXTURE_SPEC.md`](OPGPU_TC1_TEST_FIXTURE_SPEC.md). It covers the 3 fiber-array holders, the 100-pad breakout, the controller interface, and the independent over-temperature cut-off.

The TC1 controller register map draft is [`OPGPU_TC1_CONTROLLER_REGISTER_MAP.md`](OPGPU_TC1_CONTROLLER_REGISTER_MAP.md). It closes the ICD register-map item.

Open items to close before design review: fiber-array connector and angle, pad access method, fixture connector, controller board and telemetry connector, PDK layer map, GDS revision, die package and attach.

The system-level PCIe/OpenCL/OpenVINO interface stays at a modest rate and is not part of TC1. Use `OPGPU_TRANSCEIVER_PCIE5_STANDARD.md` and `hardware/pcie-bridge-opencl-openvino.md` as references.

## 5. Test plan and data readiness

Run-specific draft for design review: [`OPGPU_TC1_E1_E2_TEST_PLAN_RUN_DRAFT.md`](OPGPU_TC1_E1_E2_TEST_PLAN_RUN_DRAFT.md) (copied from the template, with sample counts and fixture details filled).

- [ ] Approve the run-specific plan at design review and fill calibration and operator details at run start.
- [ ] Confirm every limit in TC1 spec sections 6.1–6.3; do not edit limits after the first measurement.
- [ ] Add the safety review result and calibration plan.
- [x] Prepare `data/measurements/tc1/` structure and provenance rules (see [`data/measurements/tc1/README.md`](data/measurements/tc1/README.md)); fill run metadata at the first run.
- [ ] Record the chip serial, wafer/lot, and GDS revision link scheme.

## 6. Blockers and prerequisites

| Blocker | Needed from | Impact | Status |
|---|---|---|---|
| Phase 0 sign-offs | EHS, legal, budget owner | Safety, compliance, and funding baseline | [ ] |
| Foundry/PDK values (SiN, width, bends, GC, heater metal, layer map) | Foundry partner | Layout and FDTD inputs | Blocked: no foundry yet |
| FDTD and FEM tool access | Team or partner | Simulation closure | Partial: Meep and Tidy3D for FDTD; no thermal FEM tool |
| FPGA board and toolchain | Project lead | RTL bring-up and E2 controller | [ ] |
| Cleanroom contamination approval | Partner cleanroom | Sb₂S₃ post-process route | [ ] |
| Quotes for MPW, post-process, packaging | Vendors | Budget and schedule | [ ] |

## 7. First 90 days (Phase 1 items)

- [ ] Pick the TC1 layout and process route. Run the thermal FEM and FDTD checks. Replace illustrative material data with cited values.
- [ ] Produce the TC1 GDS, DRC/LVS report, and the E1/E2 test plan with pass/fail limits. Fabricate the mechanical coupons.
- [ ] Bring up the ODD controller and thermal compensation RTL on an FPGA board. Define the optical/electrical test fixture.
- [ ] Set up the measurement data folder and provenance rules before the first measurement.

## 8. Exit-gate sign-off

Sign-off authority: Gridworkz can sign all approval roles.

- [ ] Simulation gaps are closed with positive margins, or the gap and plan are accepted.
- [ ] TC1 GDS, layer map, port map, pad map, and ICD agree with the TC1 spec.
- [ ] DRC/LVS is clean and the layout revision is tagged.
- [ ] Process route and contamination approval are in writing.
- [ ] Mechanical coupons meet the tolerances.
- [ ] Test plan with pass/fail limits is pre-registered and accepted.
- [ ] Safety review is passed.
- [ ] Independent design review is passed; findings are closed or accepted.

| Role | Name | Date | Decision / notes |
|---|---|---|---|
| Design lead | | | |
| Process engineer | | | |
| Test engineer | | | |
| Quality/compliance owner | | | |
| Independent reviewer | | | |
