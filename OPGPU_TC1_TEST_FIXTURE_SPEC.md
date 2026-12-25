# OPGPU-TC1 Test-Fixture Specification (Draft)

> **Status:** draft v0.1 (2026-12-25). Not build-ready. Fill every `[TBD]` item before fixture build.
> **Basis:** `OPGPU_TC1_INTERFACE_CONTROL_DOCUMENT.md`, `OPGPU_TC1_TEST_CHIP_SPEC.md` sections 2, 5, 6, and 7, and `OPGPU_TC1_E1_E2_TEST_PLAN_TEMPLATE.md`.
> **Scope:** bench test fixture for one TC1 die. It holds the 3 fiber arrays, breaks out the 100 pads, connects to the controller, and provides a hard over-temperature cut-off.

## 1. Fixture overview

| Block | Function |
|---|---|
| Stage and clamp | Hold the TC1 die at 25 °C ± 1 °C; keep 1 mm edge keepout clear |
| Fiber-array holders (3) | Align FA1, FA2, and FA3 to the grating couplers at 127 µm pitch |
| Pad breakout | Connect all 100 pads with 4-wire force and sense wiring |
| Heater drive | Supply 12 heater channels from a current-limited source |
| Sensor readout | Bias and read 12 sensor channels at ≤ 5 V |
| Controller | Run E2 checks and test sequences after FPGA bring-up |
| Cut-off | Remove heater power at or below 320 °C, independent of the controller |
| Enclosure | Class 1 laser enclosure with fiber feedthroughs and an interlock |

## 2. Fiber-array holders

- Three holders: FA1 (16 ch) and FA2 (16 ch) on the top edge; FA3 (8 ch) on the bottom edge.
- Channel pitch: 127 µm. Signal: 1550 nm, TE nominal, read power ≤ -5 dBm at the chip input.
- Fiber type [confirm SMF-28], polish and angle [TBD from grating-coupler design], connector [TBD].
- Each holder needs X/Y/Z adjustment, tip/tilt to match the grating-coupler angle, and a lock that keeps alignment during a sweep.
- Keep all fibers connected or terminated inside the enclosure. Add strain relief at each holder.
- The clamp and holder parts near the die must stay outside the 300 °C hot zone. Keep the 1 mm edge keepout clear for seals and alignment.
- Wafer-level probing is allowed before fiber-array attach. Edge couplers are deferred to TC2.

| Holder | Array | Channels | Edge | Pitch | Connector / angle |
|---|---|---:|---|---:|---|
| FA1 holder | FA1 | 16 | Top | 127 µm | [TBD] |
| FA2 holder | FA2 | 16 | Top | 127 µm | [TBD] |
| FA3 holder | FA3 | 8 | Bottom | 127 µm | [TBD] |

## 3. 100-pad electrical breakout

- Pad geometry: 100 pads, 100 µm × 100 µm, 150 µm pitch, 50 pads per side on the left and right edges.
- Pad access method (probe card or wire-bonded package): [TBD]. Fixture connector: [TBD].
- Keep force and sense wires separate from the pad to the source-measure unit or switch matrix. Do not join them at the fixture.
- Use shielded or guarded wiring for sensor channels. The leakage pass limit is 10 nA; the target is 1 nA. Connect pads 99–100 to the guard/shield.
- Put a series current limit on each heater path and a voltage limit of ≤ 12 V on the heater supply.

| Pads | Signal group | Pins |
|---:|---|---|
| 1–48 | Heaters H1–H12 | 4 pads each: `Hn_F+`, `Hn_F-`, `Hn_S+`, `Hn_S-` |
| 49–96 | Sensors S1–S12 | 4 pads each: `Sn_I+`, `Sn_I-`, `Sn_V+`, `Sn_V-` |
| 97–100 | Ground and guard | 97–98 common ground; 99–100 guard/shield |

Channel map: ch 1 M1 arm, ch 2 M2 arm, ch 3 R1 all-pass R = 30 µm, ch 4 R1 add-drop R = 30 µm, ch 5–8 T1 cells 1–4, ch 9–12 T2 sites 1–4. Each channel has one heater and one sensor.

## 4. Controller interface

- Controller board: [TBD, FPGA or MCU]. Use the RTL blocks `opgpu_odd_controller_v2` and `opgpu_thermal_comp` after FPGA bring-up.
- Register map: [`OPGPU_TC1_CONTROLLER_REGISTER_MAP.md`](OPGPU_TC1_CONTROLLER_REGISTER_MAP.md) (draft v0.1). Telemetry connector: [TBD].
- The controller must read back heater voltage and current, sensor voltage, and the cut-off state for each run.

| Signal group | Count | Requirement |
|---|---:|---|
| Heater drive | 12 | Current-limited, ≤ 12 V, setpoint ≤ 300 °C; pulse width and duty per test plan |
| Sensor bias and readout | 12 | 4-wire, bias ≤ 5 V; sample rate [TBD] |
| Cut-off state | 1 per trip group | Latched trip flag and heater-power status readback |
| Enclosure interlock | 1 | Run stops when the interlock opens |
| Stage temperature | 1 | 25 °C ± 1 °C control and readback |
| Controller to cut-off link | — | Status only. The controller cannot reset or bypass the cut-off. |

## 5. Independent over-temperature cut-off

- Function: open the heater power path at or below 320 °C, without help from the controller software.
- Hardware: a separate sensor path and comparator with a latch drive a series switch or relay in the heater supply. In the trip state, or with loss of cut-off power or a sensor fault (open or short), the switch opens and heater power is removed.
- Sensor coverage: monitor the heated sites used in T1, T2, M1, and M2, or a set of sites agreed at design review. Coverage plan: [TBD].
- Setpoint: normal heater setpoint ≤ 300 °C. Trip threshold ≤ 320 °C. Response time: [TBD] ms.
- Reset: manual only, after the site cools and the fault is cleared. No automatic restart.
- Indication: local light or buzzer plus a logged trip flag with time stamp.
- The cut-off test must prove the trip on each monitored site, plus an open sensor, a shorted sensor, and loss of cut-off power.

| Requirement | Value |
|---|---|
| Trip threshold | ≤ 320 °C |
| Normal setpoint cap | ≤ 300 °C |
| Sensor fault action | Open heater supply |
| Power-loss action | Open heater supply |
| Reset | Manual, latched |
| Response time | [TBD] ms |
| Monitored sites | [TBD] |

## 6. Stage, enclosure, and wiring

- Stage: 25 °C ± 1 °C, with an IR camera or reference thermometer check on the die.
- Enclosure: target Class 1 for 1550 nm. Use fiber feedthroughs, an interlock, warning labels, and an emergency stop.
- No UV sources and no free-beam lasers in the TC1 fixture.
- Route heater and sensor cables away from fiber bends. Label every cable at both ends with its pad or channel number.
- Ground the fixture to the enclosure. Keep the guard path separate from the heater return until the measurement point.

## 7. Fixture verification checklist

- [ ] Pad map check: continuity on all 100 pads and all 24 four-wire channels.
- [ ] Leakage check at 5 V to substrate and guard: ≤ 10 nA pass.
- [ ] Sensor bias check: ≤ 5 V; heater voltage limit ≤ 12 V and current limit set.
- [ ] Optical mapping check on the P3 loopback and each array channel.
- [ ] Fiber-array alignment, pitch (127 µm), and angle check.
- [ ] Heater and sensor calibration check at 25 °C.
- [ ] Cut-off trip test on each monitored site: trip ≤ 320 °C and heater power off.
- [ ] Cut-off fault tests: open sensor, shorted sensor, loss of supply.
- [ ] Enclosure interlock test and emergency-stop test.
- [ ] Stage control check at 25 °C ± 1 °C.
- [ ] Record fixture revision, ICD revision, and GDS revision in the run record.

## 8. Open items

| Item | Needed by | Owner | Status |
|---|---|---|---|
| Fiber-array connector, polish, and angle | Holder design | [ ] | [ ] |
| Pad access method (probe or package) | Breakout design | [ ] | [ ] |
| Fixture connector and cable plan | Breakout build | [ ] | [ ] |
| Controller board and telemetry connector | E2 checks | [ ] | [ ] |
| Cut-off sites and response time | Safety review | [ ] | [ ] |
| Stage package and clamp design | Fixture build | [ ] | [ ] |
| Spare parts and consumables list | Fixture build | [ ] | [ ] |
