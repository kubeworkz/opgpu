# OPGPU-TC1 Interface Control Document (Draft)

> **Status:** draft v0.1 (2026-12-25). Not fabrication-ready. Fill every `[TBD]` item before layout freeze.
> **Scope:** interfaces between the TC1 test chip, fiber arrays, electrical fixture, and safety enclosure. Authoritative port names and limits are in `OPGPU_TC1_TEST_CHIP_SPEC.md` sections 2, 5, 6, and 7. System-level PCIe/OpenCL interfaces are out of scope for TC1.

## 1. Revision control

| Field | Value |
|---|---|
| ICD revision | v0.1 (draft) |
| Date | 2026-12-25 |
| TC1 GDS revision | [TBD] |
| PDK / foundry revision | [TBD] |
| Owner | [ ] |
| Approvals (design, test, safety) | [ ] |

## 2. Optical interface

- Band and polarization: 1550 nm C-band, sweep 1530–1565 nm, TE nominal.
- Read power: ≤ -5 dBm at the chip input. Confirm that the state does not change.
- Fiber arrays: 3 surface arrays, 127 µm channel pitch, single-mode fiber [confirm fiber type], polish and angle [TBD from grating-coupler design], connector [TBD].
- Placement: FA1 and FA2 on the top edge; FA3 on the bottom edge. Keep the 1 mm edge keepout for seals and alignment.
- Coupling: grating couplers only. Edge couplers are deferred to TC2; TC1 needs no facet polish.

| Array | Channels | Channel assignment | Edge | Connector / angle |
|---|---:|---|---|---|
| FA1 | 16 | ch 0–1: P3 reference loopback; ch 2–9: P1 straight waveguides; ch 10–15: P1b bends | Top | [TBD] |
| FA2 | 16 | ch 0–1: M1 MZI-PCM; ch 2–3: M2 reference MZI; ch 4–11: R1 rings; ch 12–15: P2 DC1 | Top | [TBD] |
| FA3 | 8 | ch 0–3: P3 baseline and variant pairs; ch 4–7: P2 DC2 | Bottom | [TBD] |

- Port names follow `OPT_<structure>_<function>` as listed in the TC1 spec section 5.1.
- All 40 channels are assigned. Unused MZI inputs and cross outputs are terminated on the die.
- Exact grating-coupler coordinates, rotation, and array offsets: [TBD layout].

## 3. Electrical interface

Pad size 100 µm × 100 µm, pitch 150 µm, 100 pads total. Pads are on the left and right edges, 50 pads per side.

| Pads | Signal group | Pins |
|---:|---|---|
| 1–48 | Heater channels H1–H12 | 4 pads per channel: `Hn_F+`, `Hn_F-`, `Hn_S+`, `Hn_S-` |
| 49–96 | Sensor channels S1–S12 | 4 pads per channel: `Sn_I+`, `Sn_I-`, `Sn_V+`, `Sn_V-` |
| 97–100 | Ground and guard | 97–98 common ground returns; 99–100 guard/shield |

| Channel | Heater | Sensor | Block |
|---:|---|---|---|
| 1 | H1 | S1 | M1 MZI-PCM arm |
| 2 | H2 | S2 | M2 reference MZI arm |
| 3 | H3 | S3 | R1 all-pass ring, R = 30 µm |
| 4 | H4 | S4 | R1 add-drop ring, R = 30 µm |
| 5–8 | H5–H8 | S5–S8 | T1 isolated PCM cells 1–4 |
| 9–12 | H9–H12 | S9–S12 | T2 crosstalk sites 1–4 |

Electrical limits and rules:

- Use 4-wire force and sense connections for every heater and sensor.
- Sensor bias: ≤ 5 V. Heater supply: current-limited, ≤ 12 V.
- Heater setpoint: ≤ 300 °C. Hard test cap: 320 °C.
- Heater power at 300 °C: ≤ 100 mW pass limit, ≤ 50 mW target.
- Leakage to substrate or guard: ≤ 10 nA pass limit; ≤ 1 nA target.
- Pad access method (probe card or wire-bonded package): [TBD]. Fixture connector: [TBD].
- Guard pads 99–100 must connect to the fixture shield or guard drive.

## 4. Test fixture and controller interface

The test fixture must provide:

- Three fiber-array holders with 127 µm pitch that align to FA1, FA2, and FA3.
- A 100-pad electrical breakout with separate force and sense wires for all 24 channels.
- Ground returns and guard/shield connections at pads 97–100.
- A current-limited heater supply and a sensor bias and readout path.
- An independent over-temperature cut-off at or below 320 °C, separate from test software.
- A temperature-controlled stage at 25 °C ± 1 °C and an IR camera or reference thermometer check point.
- A Class 1 enclosure with fiber feedthroughs and an interlock.

Controller board for E2 checks: [TBD board and FPGA]. It uses the RTL blocks `opgpu_odd_controller_v2` and `opgpu_thermal_comp` after FPGA bring-up. Controller register map: [`OPGPU_TC1_CONTROLLER_REGISTER_MAP.md`](OPGPU_TC1_CONTROLLER_REGISTER_MAP.md) (draft v0.1). Telemetry connector: [TBD].

## 5. Thermal and safety interface

- Test stage: 25 °C ± 1 °C. Oven retention test: 85 °C for 24 h, outside normal optical test.
- Keep all 300 °C PCM zones inside the enclosure. Use guards and a fire-safe setup.
- Laser enclosure: target Class 1 in normal use for 1550 nm. Use interlocks, beam stops, and warning labels.
- No UV sources and no free-beam lasers in TC1.
- Stop at once on smoke, delamination, an open or short, uncontrolled heating, or a sensor reading over 320 °C.
- Keep all fibers connected or terminated inside the enclosure.

## 6. Mechanical and packaging interface

- Die size: 10 mm × 10 mm target; 1 mm edge keepout.
- Die attach and package: [TBD]. Wafer-level probing with grating couplers is allowed before fiber-array attach.
- Fiber-array attach: optional in TC1; check the grating-coupler angle first.
- The archived OpenSCAD V-groove coupler uses a 500 µm pitch. Redesign it to 127 µm before any TC1 use.

## 7. Interface verification checklist

- [ ] Pad map check: continuity on all 100 pads and 4-wire pairs; leakage ≤ 10 nA.
- [ ] Optical loopback check on the P3 reference pair; confirm all port assignments.
- [ ] Fiber-array alignment, pitch, and angle check.
- [ ] Heater and sensor calibration check at 25 °C.
- [ ] Over-temperature cut-off check at or below 320 °C.
- [ ] Enclosure and interlock check.
- [ ] Record ICD revision, GDS revision, and PDK revision in the run record.

## 8. Open items

| Item | Needed by | Owner | Status |
|---|---|---|---|
| Fiber-array connector, polish, and angle | Layout freeze | [ ] | [ ] |
| Pad access method | Layout freeze | [ ] | [ ] |
| Fixture connector and breakout | Test fixture build | [ ] | [ ] |
| Controller board and telemetry connector | E2 checks | [ ] | [ ] |
| PDK layer map | Layout start | [ ] | [ ] |
| GDS revision | Layout freeze | [ ] | [ ] |
| Die package and attach | Test fixture build | [ ] | [ ] |
