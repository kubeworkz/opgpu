# OPGPU-TC1 Controller Register Map (Draft)

> **Status:** draft v0.1 (2026-12-25). Not implemented in RTL yet. Fill every `[TBD]` item when the controller board is selected.
> **Basis:** `OPGPU_TC1_INTERFACE_CONTROL_DOCUMENT.md`, `OPGPU_TC1_TEST_FIXTURE_SPEC.md`, `rtl/opgpu_odd_controller_v2.v`, and `rtl/opgpu_thermal_comp.v`.
> **Scope:** register interface between the TC1 fixture controller and the test fixture. This closes the ICD open item for the controller register map. The controller board and telemetry connector stay open.

## 1. Bus interface and conventions

- Use the same simple register bus as the BAR0 port in `rtl/opgpu_odd_controller_v2.v`: 8-bit address, 32-bit write data, 1-cycle write enable, combinational read, 100 MHz base clock, active-low reset.
- Addresses step by 4 bytes. Unlisted addresses and reserved bits read 0. Writes to reserved bits are ignored.
- Access types: **R** read-only, **R/W** read and write, **W1S** write 1 to start, reads 0.
- Safety: no register can reset or bypass the independent over-temperature cut-off or the enclosure interlock. Hardware gates the heater and read-laser outputs.
- The controller drives the fixture. It does not replace the hard cut-off in the heater supply.

## 2. Register map

| Addr | Name | Access | Reset | Fields / function |
|---:|---|---|---|---|
| 0x00 | `REG_SYS_STATUS` | R | 0x0000_0000 | [1:0] state: 00 INIT, 01 ACTIVE, 10 reserved, 11 SAFETY_CUTOFF. [2] `cutoff_trip` (latched, from the independent cut-off). [3] `interlock_open`. [4] `stage_ready`. [5] `busy`. [6] `sensor_fault`. [31:7] 0. |
| 0x04 | `REG_ODD_DESC` | R | 0x0000_0000 | Kept from ODD controller v2. TC1 has no ODD tank; reads 0. |
| 0x08–0x0C | Reserved | — | 0 | v2 `REG_OMCC_RING` and `REG_LASER_PID` are not used in TC1. Reads 0, writes ignored. |
| 0x10 | `REG_AUX_CTRL` | R/W | 0x0000_0000 | Kept from ODD v2: [0] 638 nm, [1] 365 nm laser enables. Tied off to 0 in TC1: reads 0, writes ignored, outputs held off. |
| 0x14–0x1C | Reserved | — | 0 | Reads 0, writes ignored. |
| 0x20 | `REG_CTRL` | R/W | 0x0000_0000 | [0] `controller_enable`. [2:1] mode: 00 idle, 01 single pulse, 10 duty train, 11 reserved. [3] `read_laser_en` (request to enable the 1550 nm read source or shutter). [8] `start` (W1S). [9] `stop` (W1S). [31:4] 0. |
| 0x24 | `REG_CH_SEL` | R/W | 0x0000_0000 | [3:0] channel 1–12; 0 = none; 13–15 rejected (treated as 0). [31:4] 0. |
| 0x28 | `REG_HEATER_POWER` | R/W | 0x0000_0000 | [15:0] heater power setpoint in mW. Valid 0–100; larger values clamp to 100. [31:16] 0. |
| 0x2C | `REG_PULSE_WIDTH` | R/W | 0x0000_0000 | [15:0] pulse width in µs. Valid 1–20; larger values clamp to 20; 0 = no pulse. [31:16] 0. |
| 0x30 | `REG_TRAIN` | R/W | 0x0000_0000 | [15:0] duty in 0.001 steps (0.001–0.500). [31:16] period in µs (1–1000). Used in duty-train mode. Out-of-range values clamp. |
| 0x34 | `REG_STAGE_SET` | R/W | 0x0000_00FA | [15:0] stage setpoint in 0.1 °C (200–450 = 20.0–45.0 °C; clamp). Reset 250 = 25.0 °C. [31:16] 0. |
| 0x38 | `REG_STAGE_TEMP` | R | — | [15:0] measured stage temperature in 0.1 °C. [16] `at_setpoint`. [31:17] 0. |
| 0x3C | `REG_SENSOR_BIAS` | R/W | 0x0000_0000 | [15:0] sensor bias in mV, 0–5000 (clamp). [16] `bias_en`. [31:17] 0. |
| 0x40 | `REG_SENSOR_DATA` | R | — | [15:0] latest 16-bit ADC code for the selected sensor channel. [31:16] 0. |
| 0x44 | `REG_TC_CTRL` | R/W | 0x0000_0000 | [0] `pilot_en` (accept pilot-tone updates of cos and sin). [1] `manual_en` (use the values in `REG_TC_COS` and `REG_TC_SIN`). [2] `valid` (R, last pilot sample accepted). [31:3] 0. |
| 0x48 | `REG_TC_COS` | R/W | 0x0000_4000 | [15:0] signed Q2.14 cosine coefficient (1.0 = 16384). [31:16] 0. |
| 0x4C | `REG_TC_SIN` | R/W | 0x0000_0000 | [15:0] signed Q2.14 sine coefficient (1.0 = 16384). [31:16] 0. |

## 3. State and safety rules

- State moves from `00 INIT` to `01 ACTIVE` when `controller_enable` is 1, `stage_ready` is 1, and no fault is active. Writing `controller_enable` to 0 returns to INIT and turns the outputs off.
- State `11 SAFETY_CUTOFF` is entered when `cutoff_trip`, `interlock_open`, or `sensor_fault` is true. In this state, the heater drive, `read_laser_en`, and the auxiliary lasers are off. Only a manual cut-off reset and a controller reset return the state to INIT.
- `start` is ignored unless the state is INIT or ACTIVE, `controller_enable` is 1, a valid channel is selected, `cutoff_trip` is 0, `interlock_open` is 0, and `sensor_fault` is 0.
- Heater output = software request AND `controller_enable` AND NOT `cutoff_trip` AND NOT `interlock_open` AND NOT `sensor_fault`. The independent cut-off switch is in series with the heater supply.
- `read_laser_en` is a request only. It is gated by the same safety conditions. The external 1550 nm source and shutter must also enforce the read limit of ≤ -5 dBm at the chip input.
- Energy cap: maximum 100 mW × 20 µs = 2 µJ, which matches the M1 pass limit. The target is ≤ 50 mW and ≤ 5 µs.
- Sensor bias ≤ 5 V. Heater supply ≤ 12 V and current-limited. Heater setpoint ≤ 300 °C, hard test cap 320 °C, set by the independent cut-off.
- The cut-off trip bit and the state are read-only. Writes cannot clear them.

## 4. Relation to existing RTL

- `opgpu_odd_controller_v2.v`: reuses the register-bus timing, the `REG_SYS_STATUS` state encoding at 0x00 (with 11 = safety cut-off), `REG_ODD_DESC` at 0x04, and the auxiliary-laser safety rule at 0x10. It also keeps `laser_main_en` off on link or safety trip; in TC1 this maps to `read_laser_en`.
- `opgpu_thermal_comp.v`: `REG_TC_COS` and `REG_TC_SIN` map to `reg_cos` and `reg_sin` in Q2.14 format (reset 16384 and 0). `REG_TC_CTRL.pilot_en` maps to `pilot_valid` sampling; `manual_en` holds the register values. Output saturation stays at +32767 to -32768 as in the RTL.
- Implemented in `rtl/opgpu_tc1_controller.v` with testbench `rtl/tb_opgpu_tc1_controller.v`. The integrated top `rtl/opgpu_tc1_thermal_top.v` connects `tc_cos_o`, `tc_sin_o`, and the `tc_load` pulse to `opgpu_thermal_comp` (`pilot_valid`, `cos_dphi`, `sin_dphi`), checked by `rtl/tb_opgpu_tc1_thermal_top.v`. Run all benches with `python tools/run_rtl_tests.py`. `opgpu_odd_controller_v2` and `opgpu_thermal_comp` stay unchanged.

## 5. Verification checklist

- [x] Reset values match the table; reserved addresses and bits read 0.
- [x] Writes to 0x10 keep both auxiliary laser outputs off.
- [x] Heater power > 100 mW clamps to 100 mW; pulse width > 20 µs clamps to 20 µs; max pulse energy is 2 µJ.
- [x] Invalid channel (0, 13–15) gives no heater drive and `busy` = 0.
- [x] Cut-off trip, interlock open, and sensor fault each force `SAFETY_CUTOFF`, turn off heater and laser requests, and latch until reset.
- [x] Register writes cannot clear the cut-off trip bit or the state.
- [x] Sensor bias clamps at 5000 mV; stage setpoint clamps at 20.0–45.0 °C.
- [x] `REG_TC_COS` and `REG_TC_SIN` reach the thermal compensation path in Q2.14; output stays inside the signed 16-bit range.
- [x] End-to-end top loads the thermal compensation coefficients from `REG_TC_COS` and `REG_TC_SIN` on register writes and pilot updates; checked by `rtl/tb_opgpu_tc1_thermal_top.v`.
- [x] Existing RTL tests still pass with `python tools/run_rtl_tests.py`.

## 6. Open items

| Item | Needed by | Owner | Status |
|---|---|---|---|
| Controller board (FPGA or MCU) | E2 checks | [ ] | [ ] |
| Telemetry connector | Fixture build | [ ] | [ ] |
| ADC scaling and sensor calibration coefficients | E2 checks | [ ] | [ ] |
| Pilot-tone input mapping for `REG_TC_*` | E2 checks | [ ] | [ ] |
