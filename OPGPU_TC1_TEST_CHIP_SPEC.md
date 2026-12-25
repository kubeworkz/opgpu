# OPGPU-TC1 Test-Chip Starter Specification

> **Status:** draft v0.1 for review (2026-12-25). Not fabrication-ready. No GDS layout exists yet.
> **Scope:** first test chip for the H3 Open WDM-PCM path (A1 + G1 + B3) from `FABRICATION_AND_CERTIFICATION_PLAN.md`.
> **Test plan:** see [`OPGPU_TC1_E1_E2_TEST_PLAN_TEMPLATE.md`](OPGPU_TC1_E1_E2_TEST_PLAN_TEMPLATE.md) for the E1/E2 test-plan template.
> **Notice:** all numbers here are starter targets for design review. Confirm them with the chosen foundry/PDK, process engineer, packaging vendor, laser safety officer, and test lab before layout or fabrication. This is not a certified design and not safety advice.

## 1. Purpose

TC1 proves the building blocks before a full module is built:

1. Measure passive SiN waveguide, coupler, and ring losses at 1550 nm.
2. Measure Sb₂S₃ PCM cells: multilevel states, phase shift, loss, write energy/time, retention, and endurance.
3. Measure a MZI-PCM weight cell and a reference MZI.
4. Measure heater/sensor behavior and thermal crosstalk at H3 layout rules.
5. Produce traceable measured data to recalibrate the S1–S4 and E1 models.

Out of scope for TC1:

- Full MVM mesh, 160 MB module capacity, PCIe/OpenCL integration, and system benchmarks.
- VO₂, azobenzene, spiropyran, EO polymers, and 3D stacks. These go to later chips (TC2+).
- Edge-coupler (inverse taper) packaging tests. These need facet polish and a second fiber setup; defer to TC2.
- Optical 650 nm PCM writing. TC1 uses integrated electrical microheaters for PCM write/erase and 1550 nm low-power light for read. Optical writing is a later option.

## 2. Base platform and die

| Item | Starter value | Notes |
|---|---|---|
| Base wafer | Si (100), 100 mm or 200 mm MPW wafer | Prime grade; final size set by foundry |
| Photonic platform | Si₃N₄ (SiN) on SiO₂ | Open dielectric passive platform for H3 (G1/B3/A1 base) |
| Signal band | 1550 nm C-band, 1530–1565 nm sweep | TE polarization nominal |
| Die size | 10 mm × 10 mm target | One MPW block; 1 mm edge keepout for seals and alignment |
| Minimum feature | 150 nm | Matches `hardware/manufacturable-dimensions-and-ai-accelerators.md` |
| Fiber interface | 3 fiber arrays, 127 µm channel pitch | FA1: 16 ch, FA2: 16 ch, FA3: 8 ch (40 grating-coupler ports) |
| Read power | ≤ -5 dBm at the chip input | Low enough not to change the PCM state; confirm by test |
| Test temperature | 25 °C ± 1 °C stage | Thermal tests sweep the heater setpoint |

## 3. Layer stack

Numbers are nominal values. The process engineer must map them to the chosen PDK and cleanroom tools.

| Stage | Level | Layer | Material | Nominal thickness | Nominal pattern | Notes |
|---|---|---|---|---:|---|---|
| Foundry | F0 | Substrate | Si (100) | 525–725 µm | Blanket | Handle wafer |
| Foundry | F1 | Lower cladding | Thermal SiO₂ | 2.5 µm (2.0–3.0) | Blanket | n ≈ 1.445 at 1550 nm |
| Foundry | F2 | Waveguide core | LPCVD Si₃N₄ | 400 nm ± 5% | Width 1.0 µm (0.8–1.5 µm); full strip; min gap 200 nm | Single-mode TE at 1550 nm; confirm with PDK/FDTD |
| Foundry | F3 | Upper cladding | PECVD SiO₂ | 1.5 µm (1.2–1.8) | Blanket; PCM windows etched to leave 20 nm oxide over the core | Oxide layer |
| Foundry | F4 | Heater and sensor metal | Ti/TiN (or W) | 150 nm (100–200 nm) | Heater 5 µm × 50 µm; ≥ 6 µm edge-to-waveguide gap; 200 nm SiO₂ isolation | 4-wire heater and 4-wire resistance sensor |
| Foundry | F5 | Routing and pads | Al/TiN or Ti/Au | 0.8 µm (0.5–1.0 µm) | Pad 100 µm × 100 µm, 150 µm pitch | Passivation SiO₂ 0.5 µm with pad openings |
| Post-foundry | P1 | PCM layer | Sb₂S₃ | 30 nm (20–40 nm) | Patch 2 µm wide × 10 µm long (5–20 µm range) in the windows | Deposited and patterned after the foundry run; 20 nm SiO₂ interface |
| Post-foundry | P2 | PCM protection | Al₂O₃ (ALD) + low-temp SiO₂ | 20 nm + 200 nm | Covers PCM windows only; keep pads and probe openings clear | Keep process temperature ≤ 150 °C so the PCM is not annealed |

The table is in physical stack order. The Stage column gives the build order: foundry first (F0–F5, including PCM windows), then post-foundry PCM in the windows (P1–P2).

Process sequence:

1. Foundry run: F0–F5, PCM windows, routing, pads, and process control monitors. Do not put Sb₂S₃ in the shared foundry line.
2. Partner cleanroom post-processing: deposit and pattern Sb₂S₃ only in the PCM windows (P1), then apply the low-temperature cap (P2). Check contamination rules in writing first.
3. G1 witness coupons (off-chip): deposit SiN/SiO₂/TiO₂ quarter-wave layers for ellipsometry and transmission tests. Target thickness depends on index: SiN ≈ 194 nm (n ≈ 2.0), SiO₂ ≈ 268 nm (n ≈ 1.445), TiO₂ ≈ 168 nm (n ≈ 2.3). Confirm the indices with the chosen process.
4. Optional fiber-array attach. Grating couplers allow wafer-level probing; TC1 needs no facet polish because edge couplers are deferred to TC2.
5. Metrology and electrical/optical test.

## 4. Test structures

| ID | Structure | Count and key dimensions | Optical ports | Electrical channels | Purpose |
|---|---|---|---|---|---|
| P1 | Straight cutback waveguides | 4 lengths: 0.5, 1, 2, 4 mm; width 1.0 µm; 2 grating couplers each | FA1 ch 2–9 | — | Propagation loss by cutback |
| P1b | Bend testers | 3 radii: R = 25, 50, 100 µm; 10 full turns (20 × 180°) per loop; 2 grating couplers each | FA1 ch 10–15 | — | Bend loss vs radius |
| P2 | Directional couplers | 2 cells: DC1 gap 200 nm, coupling length 10 µm; DC2 gap 300 nm, coupling length 20 µm; 4 ports each | FA2 ch 12–15; FA3 ch 4–7 | — | Splitting ratio and excess loss |
| P3 | Grating couplers | 3 pairs: reference loopback, baseline pair, variant pair | FA1 ch 0–1; FA3 ch 0–3 | — | Coupling loss, bandwidth, alignment tolerance |
| R1 | Microrings (B3) | All-pass R = 20 µm (no heater); all-pass R = 30 µm (H3/S3); add-drop R = 30 µm (H4/S4); bus gap 200 nm all-pass, 300 nm add-drop; width 1.0 µm | FA2 ch 4–11 | H3, S3, H4, S4 | FSR, Q, ER, drift, tuning |
| M1 | MZI-PCM weight cell (A1) | 2×2 MZI with 50:50 couplers; one arm has a 2 µm × 10 µm Sb₂S₃ patch; heater H1 and sensor S1; unused input and cross output terminated on die | FA2 ch 0–1 | H1, S1 | PCM phase shift, levels, ER, loss, energy, retention, endurance |
| M2 | Reference MZI | Same layout as M1 without PCM; heater H2 and sensor S2 on the reference arm; unused input and cross output terminated on die | FA2 ch 2–3 | H2, S2 | Reference phase, thermal tuning, Pπ |
| T1 | Isolated PCM cells | 4 Sb₂S₃ pads (10 µm × 10 µm) on SiO₂ with heaters H5–H8 and sensors S5–S8 | — | H5–H8, S5–S8 | Material/thermal tests, heater/sensor calibration, cycling |
| T2 | Thermal crosstalk array | 4 sites at 20 µm pitch, each with a heater and sensor (H9–H12, S9–S12): sites 1–2 without trench; sites 3–4 with a 3 µm isolation trench between them | — | H9–H12, S9–S12 | Hot-site control and neighbor ΔT vs power, trench, and duty cycle |
| T3 | G1 witness coupons | Off-chip SiN/SiO₂/TiO₂ quarter-wave stacks (section 3); no on-chip optical port | — | — | Layer thickness and witness transmission of the G1 stack |
| T4 | Process control monitors | Sheet resistance, overlay verniers, alignment marks, thickness witnesses | — | — | Process and overlay check |

Additional layout rules (from the H3 manufacturable assumptions):

- PCM cell pitch ≥ 20 µm (H3 reference: 22 µm); axial PCM separation ≥ 12 µm.
- Isolation trench width 3 µm where used; thermal keepout 10 µm.
- Heater edge-to-waveguide gap ≥ 6 µm; electrical routing keepout 5 µm per side.
- Layer alignment margin 0.5 µm; PCM window overlay limit is a pass/fail item (section 6).

## 5. Port map

### 5.1 Optical ports

Three surface fiber arrays with 127 µm channel pitch couple to grating couplers. TE polarization is nominal.

| Array | Channel | Port name | Structure | Direction | Notes |
|---|---:|---|---|---|---|
| FA1 | 0 | OPT_P3_REF_IN | P3 reference loopback | In | Back-to-back with ch 1 |
| FA1 | 1 | OPT_P3_REF_OUT | P3 reference loopback | Out | Measures two grating couplers |
| FA1 | 2 | OPT_P1_0P5_IN | P1 straight 0.5 mm | In | |
| FA1 | 3 | OPT_P1_0P5_OUT | P1 straight 0.5 mm | Out | |
| FA1 | 4 | OPT_P1_1_IN | P1 straight 1 mm | In | |
| FA1 | 5 | OPT_P1_1_OUT | P1 straight 1 mm | Out | |
| FA1 | 6 | OPT_P1_2_IN | P1 straight 2 mm | In | |
| FA1 | 7 | OPT_P1_2_OUT | P1 straight 2 mm | Out | |
| FA1 | 8 | OPT_P1_4_IN | P1 straight 4 mm | In | |
| FA1 | 9 | OPT_P1_4_OUT | P1 straight 4 mm | Out | |
| FA1 | 10 | OPT_P1B_R25_IN | P1b bends R = 25 µm | In | |
| FA1 | 11 | OPT_P1B_R25_OUT | P1b bends R = 25 µm | Out | |
| FA1 | 12 | OPT_P1B_R50_IN | P1b bends R = 50 µm | In | |
| FA1 | 13 | OPT_P1B_R50_OUT | P1b bends R = 50 µm | Out | |
| FA1 | 14 | OPT_P1B_R100_IN | P1b bends R = 100 µm | In | |
| FA1 | 15 | OPT_P1B_R100_OUT | P1b bends R = 100 µm | Out | |
| FA2 | 0 | OPT_M1_IN | M1 MZI-PCM | In | |
| FA2 | 1 | OPT_M1_OUT | M1 MZI-PCM (bar output) | Out | Unused input and cross output terminated on die |
| FA2 | 2 | OPT_M2_IN | M2 reference MZI | In | |
| FA2 | 3 | OPT_M2_OUT | M2 reference MZI (bar output) | Out | |
| FA2 | 4 | OPT_R30_IN | R1 all-pass ring R = 30 µm | In | |
| FA2 | 5 | OPT_R30_THRU | R1 all-pass ring R = 30 µm | Out | |
| FA2 | 6 | OPT_R20_IN | R1 all-pass ring R = 20 µm | In | |
| FA2 | 7 | OPT_R20_THRU | R1 all-pass ring R = 20 µm | Out | |
| FA2 | 8 | OPT_R30AD_IN | R1 add-drop ring R = 30 µm | In | |
| FA2 | 9 | OPT_R30AD_THRU | R1 add-drop ring R = 30 µm | Out | |
| FA2 | 10 | OPT_R30AD_ADD | R1 add-drop ring R = 30 µm | In | Add port |
| FA2 | 11 | OPT_R30AD_DROP | R1 add-drop ring R = 30 µm | Out | Drop port |
| FA2 | 12 | OPT_P2_DC1_IN1 | P2 DC1 (gap 200 nm, Lc 10 µm) | In | |
| FA2 | 13 | OPT_P2_DC1_IN2 | P2 DC1 | In | |
| FA2 | 14 | OPT_P2_DC1_OUT1 | P2 DC1 | Out | |
| FA2 | 15 | OPT_P2_DC1_OUT2 | P2 DC1 | Out | |
| FA3 | 0 | OPT_P3_BASE_IN | P3 baseline coupler pair | In | |
| FA3 | 1 | OPT_P3_BASE_OUT | P3 baseline coupler pair | Out | |
| FA3 | 2 | OPT_P3_VAR_IN | P3 variant coupler pair | In | |
| FA3 | 3 | OPT_P3_VAR_OUT | P3 variant coupler pair | Out | |
| FA3 | 4 | OPT_P2_DC2_IN1 | P2 DC2 (gap 300 nm, Lc 20 µm) | In | |
| FA3 | 5 | OPT_P2_DC2_IN2 | P2 DC2 | In | |
| FA3 | 6 | OPT_P2_DC2_OUT1 | P2 DC2 | Out | |
| FA3 | 7 | OPT_P2_DC2_OUT2 | P2 DC2 | Out | |

Port placement: FA1 and FA2 on the top edge; FA3 on the bottom edge; electrical pads on the left and right edges (50 pads per side at 150 µm pitch = 7.5 mm, inside the 8 mm usable edge). All 40 optical channels are assigned. The archived OpenSCAD V-groove coupler uses a 500 µm pitch; do not reuse it for TC1 without redesign to 127 µm.

### 5.2 Electrical pad map

Pad size 100 µm × 100 µm, pitch 150 µm, 100 pads total. Use 4-wire measurements for all heaters and sensors.

| Pads | Signal group | Function |
|---:|---|---|
| 1–48 | Heater channels H1–H12 | 4 pads per channel: Hn_F+, Hn_F-, Hn_S+, Hn_S- (force and sense) |
| 49–96 | Sensor channels S1–S12 | 4 pads per channel: Sn_I+, Sn_I-, Sn_V+, Sn_V- (current bias and voltage sense) |
| 97–100 | Ground and guard | Pads 97–98: common ground returns; pads 99–100: guard/shield |

Channel map:

| Channel | Heater | Sensor | Block |
|---|---|---|---|
| 1 | H1 | S1 | M1 MZI-PCM arm |
| 2 | H2 | S2 | M2 reference MZI arm |
| 3 | H3 | S3 | R1 all-pass ring R = 30 µm |
| 4 | H4 | S4 | R1 add-drop ring R = 30 µm |
| 5–8 | H5–H8 | S5–S8 | T1 isolated PCM cells 1–4 |
| 9–12 | H9–H12 | S9–S12 | T2 crosstalk array sites 1–4 (each site has its own heater and sensor) |

Drive limits: sensors ≤ 5 V; heaters from a current-limited source ≤ 12 V, with the setpoint capped so the cell stays ≤ 300 °C (hard test limit 320 °C).

## 6. Pass/fail measurement limits

Rules:

- These are **starter gates** for the TC1 review, not product specifications.
- Measure at least 3 cells per condition unless the row says otherwise. Report median, min, max, conditions, and uncertainty.
- A row passes when the median meets the pass limit and no sample has an open, short, delamination, or uncontrolled over-temperature event.
- A failed pass limit stops the next phase until the team updates the models or the design and repeats the test.

### 6.1 Passives and WDM rings

| ID | Parameter | Method | Pass limit | Target |
|---|---|---|---|---|
| P1 | Straight waveguide loss | Cutback, 0.5/1/2/4 mm, 1550 nm TE | ≤ 1.0 dB/cm | ≤ 0.5 dB/cm |
| P1b | Bend excess loss | 10 full turns (20 × 180°) per loop; divide total excess loss by 20; R = 25/50/100 µm | ≤ 0.2 dB per 180° turn for at least one tested R ≤ 100 µm | ≤ 0.05 dB per 180° turn for at least one tested R ≤ 50 µm |
| P2 | Coupler splitting ratio | 1550 nm, both outputs | 50:50 ± 10% (40–60%) | 50:50 ± 5% |
| P2 | Coupler excess loss | Compare with straight reference | ≤ 0.5 dB | ≤ 0.2 dB |
| P3 | Grating coupler loss | Fiber-array-to-chip at 1550 nm | ≤ 5.0 dB per port | ≤ 3.0 dB per port |
| P3 | Grating coupler bandwidth | 1 dB roll-off from peak | ≥ 30 nm | ≥ 40 nm |
| R1 | Ring FSR | Sweep 1530–1565 nm | 5–7 nm (R = 30 µm) | 5–7 nm with fit error < 5% |
| R1 | Loaded Q | Sweep, Lorentzian fit | ≥ 5,000 | ≥ 10,000 |
| R1 | Extinction ratio | Through/drop at resonance | ≥ 10 dB | ≥ 15 dB |
| R1 | Off-resonance loss | Compare with straight bus | ≤ 1.0 dB | ≤ 0.5 dB |
| R1 | Thermal drift | Stage or heater step, 25–45 °C | ≤ 100 pm/K | ≤ 80 pm/K |
| R1 | Tuning efficiency | Heater power sweep | ≥ 0.05 nm/mW | ≥ 0.08 nm/mW |
| R1 | Thermal response time | 10–90% step response | ≤ 200 µs | ≤ 50 µs |

### 6.2 PCM and MZI-PCM cells

| ID | Parameter | Method | Pass limit | Target |
|---|---|---|---|---|
| M1 | Cell excess loss | Exclude grating couplers; amorphous state | ≤ 2.0 dB | ≤ 1.0 dB |
| M1 | PCM patch loss | 10 µm patch vs reference arm | ≤ 1.0 dB | ≤ 0.5 dB |
| M1 | Phase shift, full swing | Interferometric readout at 1550 nm | ≥ 1.0 rad (Δn_eff ≥ 0.025) | ≥ 2.5 rad (Δn_eff ≥ 0.06) |
| M1 | Extinction ratio between states | Bar-output power ratio between states (cross port terminated) | ≥ 10 dB | ≥ 15 dB |
| M1 | Distinguishable levels | Step-and-measure sweep, 10 repeats | ≥ 8 levels (3 bits), gaps ≥ 2σ | ≥ 16 levels (4 bits), gaps ≥ 3σ |
| M1 | Write latency | One complete level write | ≤ 20 µs | ≤ 5 µs |
| M1 | Write energy per cell | Heater pulse energy (power × width) | ≤ 2 µJ | ≤ 250 nJ |
| M1 | Retention, accelerated | Level drift after 24 h at 85 °C | ≤ 10% of full swing; extrapolated ≥ 1 year at 40 °C | ≤ 5%; extrapolated ≥ 10 years at 40 °C |
| M1 | Endurance | Cycle between two states | ≥ 10⁴ cycles with ≤ 10% swing loss and ≤ 0.5 dB loss change | ≥ 10⁶ cycles |
| M2 | Reference MZI tuning power Pπ | Reference MZI heater sweep | Pπ ≤ 10 mW; stable bias over 1 h | Pπ ≤ 5 mW; drift ≤ 5% |

Write-energy limits match the section 6.3 heater power limits: 100 mW × 20 µs = 2 µJ (pass); 50 mW × 5 µs = 250 nJ (target).

### 6.3 Thermal, electrical, and process

| ID | Parameter | Method | Pass limit | Target |
|---|---|---|---|---|
| T2 | Neighbor temperature at 20 µm pitch | Drive site 1 or 3 to 300 °C (checked by its own sensor); read neighbor sensor S10 or S12 | ≤ 68 °C | ≤ 60 °C |
| T2 | Thermal crosstalk vs trench | Compare no-trench pair (sites 1–2) with trench pair (sites 3–4) | 3 µm trench lowers neighbor ΔT by ≥ 20% | ≥ 35% |
| T2 | Duty-cycle thermal test | Drive site 1 or 3; duty 0.03, 0.05, 0.08, 0.12, 0.18; read neighbor sensor | Neighbor ≤ 68 °C up to duty 0.12 | Neighbor ≤ 68 °C at duty 0.18 |
| T2 | Heater power at 300 °C | 4-wire power measurement | ≤ 100 mW steady state | ≤ 50 mW |
| H/S | Heater resistance | 4-wire, 25 °C | Within ± 20% of design | Within ± 10% |
| H/S | Sensor calibration | Compare with stage/IR camera | Sensitivity measurable; fit error ≤ 5% | Fit error ≤ 2% |
| H/S | Leakage current | 5 V bias to substrate/guard | ≤ 10 nA | ≤ 1 nA |
| T1 | Heater/sensor survival | 10⁴ heating pulses | No open/short or visible damage | Drift ≤ 5% |
| T4 | PCM overlay to waveguide | SEM/optical metrology | ≤ ± 0.5 µm | ≤ ± 0.25 µm |
| T4 | Film thickness | Ellipsometry: SiN 400 nm, Sb₂S₃ 30 nm, oxides | ± 5% (SiN), ± 10% (Sb₂S₃, SiO₂) | ± 2% (SiN), ± 5% (Sb₂S₃, SiO₂) |
| T4 | Heater sheet resistance | 4-wire Kelvin structures | Within ± 15% of target | Within ± 10% |
| T4 | PCM film quality | Visual/optical check; tape/adhesion check after cap | No voids or delamination | No cracks after 10⁴ cycles |
| T3 | G1 witness layer thickness | Ellipsometry on witness coupons | SiN ≈ 194 nm, SiO₂ ≈ 268 nm, TiO₂ ≈ 168 nm; ± 5% each | ± 2% each |
| T3 | G1 witness spectrum | Transmission on witness filter coupon, 1530–1565 nm | Passband/stopband within ± 10 nm of design | Within ± 5 nm |

### 6.4 TC1 exit gate

TC1 passes when every pass limit in sections 6.1–6.3 holds, plus:

1. M1 shows ≥ 8 levels, ≥ 1.0 rad swing, ≤ 1.0 dB PCM patch loss, ≤ 20 µs write latency, ≤ 2 µJ write energy, retention pass, and ≥ 10⁴ cycles.
2. T2 keeps neighbor cells ≤ 68 °C for a 300 °C write and up to the H3 baseline worst-case duty of 0.12.
3. All safety checks pass: no uncontrolled heating, no leak above 10 nA, and no laser exposure outside the enclosure.
4. Raw data, uncertainty, and scripts are stored with provenance, and S1–S4 models are updated with the measured values.

If any gate fails, stop TC2 and module work. Record the failed result, update the model or process, and get an independent review before the next run.

## 7. Measurement conditions and safety

- Optical read: fiber-coupled 1550 nm source, sweep 1530–1565 nm, TE polarization, chip input power ≤ -5 dBm. Keep all fibers connected or terminated inside a Class 1 enclosure.
- Electrical: current-limited source-measure units. Use 4-wire sensing for heaters and sensors. Never apply more than 12 V or exceed the 320 °C test cap.
- Thermal: calibrated stage at 25 °C ± 1 °C; cross-check integrated sensors with an IR camera or reference thermometer. Record the calibration and uncertainty.
- Retention: 85 °C oven test for 24 h, then re-measure levels at 25 °C. Extrapolate with an Arrhenius fit and state the uncertainty.
- Safety: no UV sources and no free-beam lasers in TC1. Sb₂S₃ handling needs a risk assessment, SDS, gloves, and waste rules. Hot stages and 300 °C heaters need guards, interlocks, and a fire-safe setup. Stop immediately on smoke, delamination, or a sensor reading over 320 °C.
- Data: store raw files, calibration, and analysis scripts in `data/measurements/tc1/` (to be created with the first run). Mark measured values clearly and do not overwrite simulated outputs.

## 8. PCM material decision

The repository had two H3/A1 PCM descriptions: `candidates/H3-open-wdm-pcm/DESIGN.md` listed polymer PCM (diarylethene/spiropyran), while most hardware docs, `E1_MEASUREMENT_MATRIX.md`, `data/reference_params_supplement.json`, the filed H3 disclosure copy, and this TC1 spec use Sb₂S₃. Compare the options:

| Criterion | Sb₂S₃ (baseline, recommended) | Polymer PCM (diarylethene/spiropyran/DASA) |
|---|---|---|
| Switching mechanism | True amorphous ↔ crystalline phase change | Photochromic isomerization; not a phase change |
| Index contrast and band | Δn ≈ 0.6 at 1550 nm (n 2.7 ↔ 3.3); low telecom loss (k < 1e-2, conceptual) | Large Δn claimed (0.3–0.6) in polymer waveguides; weak data at 1550 nm on SiN |
| Write method | Local electrical microheater (TC1) or optical pulse near 270–300 °C | Optical 365–650 nm; thermal annealing; needs extra UV/visible lasers and safety controls |
| Multilevel, retention, endurance | Multilevel operation reported; non-volatile; endurance and retention still need measurement in this stack | Fatigue, photodegradation, and thermal stability are open concerns |
| Fit with current models and docs | Matches the S1 thermal model (300 °C PCM vs VO₂ 68 °C), E1 matrix, H3 disclosure copy, and TC1 stack | Not in `data/reference_params_supplement.json`; needs new optical sources and risk analysis |
| Process | Post-foundry deposition and patterning in windows plus a low-temperature cap | Organic layer adds contamination, outgassing, encapsulation, and UV-sensitivity issues |

**Recommendation:** use **Sb₂S₃ as the baseline PCM for H3's A1 M1 weights and for TC1**. Keep polymer PCM (diarylethene/spiropyran) as a documented alternative for a future polymer-platform variant. This decision covers H3 and TC1; the G2, G3, H1, and H4 candidate notes still list polymer PCM for their own variants and are not changed here. Spiropyran stays an M0 configuration material and azobenzene an M3 trim material, not M1 weight storage. `candidates/H3-open-wdm-pcm/DESIGN.md` and the H3 schematic in `hardware/current-strategies-schematics-and-instructions.md` are aligned to this choice. The old v0.2 polymer entries in `hardware/open-photonic-gpu-v1.md` are marked as the historical alternative.

## 9. Tape-out preparation checklist

Complete these steps in order before layout freeze. Replace the starter values in this document with the confirmed results.

1. **Lock the foundry/PDK inputs.** Confirm the SiN thickness (400 nm starter), waveguide width (1.0 µm starter; the manufacturable-dimensions doc assumes 500 nm), minimum bend radius, grating coupler design, heater metal, and layer map with the foundry. Record the PDK revision.
2. **Run FDTD checks.** Simulate the straight waveguide, R = 25/50/100 µm bends, both directional couplers, and the grating couplers at 1550 nm TE. Confirm the loss, splitting, and bandwidth targets against the section 6 limits. Update the geometry or limits if a target fails.
3. **Run the 3D thermal FEM.** Model the M1/T1/T2 heater, PCM, and trench layout with the real layer stack. Check neighbor temperature at 20 µm pitch, trench effect, heater power at 300 °C, and duty 0.12 ≤ 68 °C. Set the final heater gap and trench rules from this result.
4. **Agree the PCM post-process.** Confirm Sb₂S₃ deposition, patterning, 20 nm SiO₂ interface, cap process at ≤ 150 °C, and contamination rules with the partner cleanroom. Keep Sb₂S₃ out of the shared foundry line.
5. **Confirm packaging.** Check 127 µm fiber-array availability, grating-coupler angle, and pad/fiber keepouts. Update the OpenSCAD V-groove coupler pitch if needed. Edge couplers stay deferred to TC2.
6. **Freeze the test plan.** Confirm every pass/fail limit in sections 6.1–6.3, sample counts, uncertainty method, safety rules, and data storage with the design review. Pre-register the E1/E2 test plan with [`OPGPU_TC1_E1_E2_TEST_PLAN_TEMPLATE.md`](OPGPU_TC1_E1_E2_TEST_PLAN_TEMPLATE.md).
7. **Run the design review and freeze the layout.** Get an independent review, update this document with the PDK, FDTD, and FEM results, tag the layout revision, and complete DRC/LVS and the exit-gate check.
