# OPGPU — Disaggregated Architecture: PCIe Transceiver + Remote Photonic Module

> **Date:** 2026-11-19 (v0.9-disaggregated)
> **Status:** conceptual/simulated. Not a design ready for fabrication.
> **Strategic change:** from "PCIe card with everything integrated" to "compact PCIe transceiver + remote photonic module connected by fiber with liquid cooling".

---

## 1. Motivation

The original architecture (PCIe card with integrated photonic module) faces critical risks:
- **Thermal:** PCM duty cycle limited to ~0.12 in the worst case (VO2 margin 68 °C).
- **Form factor:** space restriction (75 W slot or 300 W with aux), limits heat dissipation.
- **Yield:** large 3D chips have low yield.
- **Fiber-chip coupling:** requires <1 µm alignment on a PCIe card.

**The disaggregated architecture resolves:**
- **Thermal:** the remote module can use liquid cooling (Fluorinert, cold plates); the feasible duty cycle rises to **0.5–1.0**.
- **Form factor:** the remote module can be rack-mount or standalone, with no PCIe restrictions.
- **Yield:** larger 2.5D modules or multiple small chips interconnected optically.
- **Coupling:** with room for lenses/GRIN, alignment margin is ±5 µm (IL 0.5–1.5 dB vs 2–5 dB).

---

## 2. System architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│ HOST (CPU + RAM)                                                            │
│   └── PCIe Gen4/5 x8/x16 (electrical, <0.5 m)                               │
│        └──┐                                                                  │
└───────────┼─────────────────────────────────────────────────────────────────┘
            │
┌───────────┼─────────────────────────────────────────────────────────────────┐
│ PCIe-to-Optical TRANSCEIVER (compact card or SFF module)                    │
│                                                                             │
│   [PCIe edge connector]                                                     │
│        └── [PCIe PHY/SerDes + Controller/EP]                                │
│               └── [FPGA/SoC: DMA, Command Processor, Scheduler]             │
│                      ├── [Staging memory: DDR4/DDR5]                        │
│                      ├── [TX E/O: WDM lasers + modulators]                  │
│                      └── [RX O/E: PDs + TIA + ADC]                          │
│                                                                             │
│   Form factor: low-profile card or SFF module (e.g. OCP NIC 3.0)           │
│   Power: 25–75 W (no full-slot limit)                                       │
└─────────────────────────────────────────────────────────────────────────────┘
            │
            │ Optical fiber (single-mode, 0.5–5 m)
            │ Loss: <0.01 dB/m + connectors (0.2–0.5 dB each)
            │ Latency: ~5 ns/m (round trip: 10 ns/m)
            │
┌───────────┼─────────────────────────────────────────────────────────────────┐
│ REMOTE PHOTONIC MODULE (rack/standalone, optional liquid cooling)           │
│                                                                             │
│   [Optical backplane: WDM MUX/DEMUX, splitters, couplers]                   │
│        └── [2.5D/3D photonic chips: MZI tiles, PCM, EO, resonators]        │
│               ├── [M0: MZI/crossbar (compute)]                              │
│               ├── [M1: PCM (NV weights)]                                    │
│               ├── [M2: VO2 (volatile buffer)]                               │
│               └── [M3: azobenzene/spiropyran (trim/mask)]                   │
│                                                                             │
│   [Local control: FPGA/MCU for autonomous calibration, OMCC, telemetry]    │
│   [Sensors: temperature, optical power, BER proxy]                          │
│   [Actuators: TEC, PCM heaters, EO drivers]                                 │
│                                                                             │
│   Form factor: rack module (1U–4U) or standalone with cold plate            │
│   Power: 100–500 W (with liquid cooling)                                    │
│   Cooling: air (fans) or liquid (Fluorinert, cold plate)                    │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 3. PCIe transceiver (updated design)

### 3.1 Function
Convert electrical PCIe signals (host data) to optical signals (WDM) and vice versa. **It does not contain the photonic compute module.**

### 3.2 Key components

| Block | Function | Implementation |
|---|---|---|
| **PCIe Controller/EP** | PCIe endpoint, DMA, MSI-X | FPGA (Xilinx/AMD UltraScale+, Intel Agilex) or future ASIC |
| **Command Processor (CP)** | Interpret queue descriptors, generate microsequences | Logic in FPGA/SoC |
| **Staging memory** | Queue buffers, temporary weights, firmware | DDR4/DDR5 SODIMM or on-board (4–16 GB) |
| **TX E/O** | Convert data to optics (WDM) | DFB/VCSEL lasers + modulators (MZI or EO) + drivers |
| **RX O/E** | Convert optics to electrical signals | Photodetectors + TIA + ADC + CDR |
| **WDM MUX/DEMUX** | Multiplex/demultiplex λs | Arrayed Waveguide Grating (AWG) or tunable filters |
| **Fiber interface** | Fiber connectors (LC/APC or MPO) | Lenses/GRIN for tolerant coupling (±5 µm) |
| **Control/telemetry** | T/V/I sensors, power management | Integrated MCU or logic in FPGA |

### 3.3 Target specifications

| Parameter | Target value | Notes |
|---|---|---|
| **PCIe** | Gen4 x8 (bring-up), Gen4/5 x16 (production) | BW: 16 GB/s (Gen4 x8), 64 GB/s (Gen5 x16) |
| **WDM channels** | 8–16 λs | Depends on candidate (H3/G3/G2) |
| **TX optical power** | 0–10 dBm per λ | Depends on remote module IL |
| **RX sensitivity** | -20 to -10 dBm | Depends on ER and noise |
| **Transceiver latency** | <100 ns | Includes DMA, E/O, O/E, queues |
| **Electrical power** | 25–75 W | Depends on number of λs and drivers |
| **Form factor** | Low-profile or SFF (OCP NIC 3.0) | Fits a standard slot or external module |

### 3.4 Host interface (OpenCL/OpenVINO)

The transceiver exposes an **accelerator device** to the host via:

1. **Kernel driver (KMD):** manages PCIe BARs, DMA, MSI-X, resets.
2. **OpenCL runtime:** exposes platform/device, queues, memory, events.
3. **OpenVINO plugin (optional):** translates supported subgraphs into OPGPU microsequences.

**Command flow:**
```
OpenCL/OpenVINO App
   └── Runtime/Plugin
        └── Command descriptor (GEMM, conv, etc.)
             └── DMA to transceiver staging memory
                  └── MMIO doorbell → Command Processor
                       └── Optical microsequences → TX E/O
                            └── Fiber → Remote module
                                 └── Photonic compute
                                      └── RX O/E → DMA → Host
                                           └── Event/IRQ → App
```

**Memory model:**
- **M0 (compute):** in the remote module (MZI/crossbar).
- **M1 (NV weights):** in the remote module (PCM).
- **M2 (volatile buffer):** in the remote module (VO2) + staging in the transceiver (DDR).
- **M3 (trim/mask):** in the remote module (azobenzene/spiropyran).

The host sees **unified memory** (OpenCL API), but it is physically in the remote module. The transceiver manages H2D/D2H DMA transfers transparently.

---

## 4. Remote photonic module (updated design)

### 4.1 Function
Execute photonic compute (MVM, conv, activations) with integrated memory (M0–M3). **It has no direct PCIe interface.**

### 4.2 Internal architecture

| Submodule | Function | Technology |
|---|---|---|
| **Optical backplane** | WDM distribution, couplers, splitters | SiPh (SiN/Si) |
| **MZI tiles (M0)** | Compute (MVM, conv) | MZIs with PCM/EO |
| **PCM cells (M1)** | NV weights (Sb2S3) | Photonic PCM |
| **VO2 cells (M2)** | Volatile buffer, gating | Thermal VO2 |
| **Trim cells (M3)** | Calibration, masks | Azobenzene/spiropyran |
| **Local control** | OMCC, autonomous calibration, telemetry | FPGA/MCU + firmware |
| **Cooling** | Heat dissipation | Cold plate + Fluorinert or forced air |

### 4.3 Optical interface to the transceiver

- **Input:** single-mode fiber with data λs (e.g. 1550 nm C-band) and control λs (365/450/520/650/800 nm).
- **MUX/DEMUX:** separates data and control λs, distributes to tiles.
- **Couplers:** lenses/GRIN for ±5 µm alignment margin (IL 0.5–1.5 dB).

### 4.4 Cooling

| Option | Dissipation capacity | Complexity | Cost |
|---|---|---|---|
| **Forced air** | 100–200 W | Low | $50–200 |
| **Cold plate (water)** | 200–500 W | Medium | $200–1000 |
| **Immersion (Fluorinert)** | 500–1000 W | High | $1000–5000 |

**Recommendation:** cold plate for the prototype (cost/complexity balance). Immersion for production if PCM duty cycle >0.5.

### 4.5 Autonomous local control

The remote module has its own **FPGA/MCU** that runs:
- **OMCC:** thermal scheduling, wear-leveling, re-mapping.
- **Closed-loop calibration:** adjusts actuators (TEC, PCM heaters, EO) without host intervention.
- **Telemetry:** reports temperature, optical power, BER proxy, and PCM wear to the transceiver every N ms.

**Advantage:** reduces control latency (no fiber round trip is needed for each adjustment).

---

## 5. Impact on candidates

| Candidate | Change with disaggregated | Previous success prob. | New success prob. |
|---|---|---|---|
| **H3** 2.5D | Thermal resolved (liquid cooling), high yield (large chip or multiple small ones) | 55–70% | **70–85%** |
| **G3** 2.5D | Thermal resolved, but PCM+EO co-integration is still a challenge | 45–65% | **60–75%** |
| **G2** 2.5D | Was already good thermally (EO), smaller benefit | 50–65% | **55–70%** |
| **H1** 3D | 3D is still a challenge, but less urgent (you can use multiple H3 in parallel) | 25–45% | **35–55%** |
| **H4** 3D | Similar to H1 | 15–35% | **25–45%** |

---

## 6. New risks of the disaggregated architecture

| # | Risk | Impact | Prob. | Mitigation |
|---|---|---|---|---|
| D1 | **Fiber latency** (~10 ns/m round trip) | Medium | Low | Negligible vs E2E latency (0.16–12 ms). Local control in the remote module for fast loops. |
| D2 | **Connector losses** (0.2–0.5 dB each, 2–4 connections) | Low-Medium | Medium | Total 0.4–2 dB. Low-loss APC/UPC connectors, strict cleaning. |
| D3 | **Mechanical fiber reliability** (dirt, bending, vibration) | Low | Medium | Latched connectors, cable management, periodic inspection. |
| D4 | **Cost of fiber + transceivers** | Low | Low | $200–2000 additional (vs $3600–12000 for the module). <20% of total cost. |
| D5 | **Host-module synchronization** | Medium | Low | PTP/SyncE protocols or asynchronous design with buffers. |
| D6 | **Complexity of two subsystems** | Medium | Medium | Transceiver + remote module require separate integration and testing. |

---

## 7. Updated implementation plan

### Phase 1: PCIe transceiver (6–12 months)
1. **Specification:** BAR/CSR map, descriptor format, queue protocol.
2. **FPGA platform:** PCIe Gen4 x8, DMA, DDR4, MSI-X.
3. **E/O-O/E:** eval modules with WDM lasers + PDs.
4. **Firmware:** Command Processor, scatter-gather DMA, queues.
5. **Driver/Runtime:** Linux KMD, minimal OpenCL runtime.

### Phase 2: Remote photonic module (12–24 months)
1. **Optical backplane:** WDM MUX/DEMUX, couplers.
2. **2.5D photonic chips:** MZI tiles + PCM (H3) or PCM+EO (G3).
3. **Local control:** FPGA/MCU with OMCC, autonomous calibration.
4. **Cooling:** cold plate + thermal sensors.
5. **Integration:** transceiver + fiber + remote module.

### Phase 3: Complete system (18–30 months)
1. **End-to-end:** host → transceiver → fiber → module → host.
2. **OpenCL/OpenVINO:** working OpenCL ICD, OpenVINO plugin (heterogeneous or native).
3. **Validation:** SI/PI, thermal, numerical accuracy, RAS, PCIe/DMA stress.
4. **Optimization:** PCM duty cycle, calibration, yield.

---

## 8. Updated link budget

With the disaggregated architecture:

| Component | IL (dB) | Notes |
|---|---|---|
| Transceiver → fiber coupler | 0.5–1.5 | Lenses/GRIN, ±5 µm |
| Fiber (1–5 m) | <0.01–0.05 | Single-mode, low loss |
| Connectors (2–4) | 0.4–2.0 | APC/UPC |
| MUX/DEMUX in module | 1.0–3.0 | AWG or filters |
| Optical path in module (H3) | 8.0–10.0 | MZIs + PCM + crossings |
| **Total IL (H3)** | **10.0–16.5** | vs 10.4 dB original (integrated card) |
| **Link margin (H3)** | **8.6–14.6 dB** | vs 10.6 dB original (still >3 dB) |

**Conclusion:** IL increases by 0–6 dB due to connectors/fiber/MUX, but the margin is still sufficient (>3 dB). If IL >14 dB, increase laser power or improve couplers.

---

## 9. Recommendations

1. **Adopt the disaggregated architecture as the baseline design.**
2. **Prioritize H3 2.5D** with a remote module and liquid cooling (success probability 70–85%).
3. **Develop the PCIe transceiver first** (6–12 months, lower risk, validates the host interface).
4. **Remote module in parallel** (12–24 months, higher risk, requires mature photonics).
5. **Postpone 3D (H1/H4)** until the disaggregated 2.5D design is validated.
6. **Specific FTO search** before fabrication (transceiver + photonic module).

---

*Conceptual document; it is not legal advice, a design ready for fabrication, or a guarantee of performance/FTO.*


## 5. OEM Thermal Immersion Stabilizer (OEM: Optical Engine Module)

Based on the disaggregated architecture, the photonic module can be submerged in an immersion tank to thermally stabilize its operation. The transceiver (Level 1, electronic) is referenced conventionally inside the server; the optical module (Level 3) is submerged. The module is purely passive/optical: heat is generated in:
1. Memory writing and calibration (heat pulse to the PCM/VO2 state).
2. Data flow produces minimal n changes, but thermal drift of polymer waveguides (high dn/dT) can detune MZIs.

### Technical requirements of the immersion tank

| Parameter | Requirement | Notes |
|---|---|---|
| Optical transparency | ≥99% at 650 nm (PCM write) and 1530–1565 nm (data), 800/365/450/520 nm (control/trim) | Novec 7100/7200: transparent in visible/NIR; deionized water: transparent at 650 nm, not at 1550 nm. |
| Dielectric | σ < 10⁻⁴ S/m (ideally >10⁵ Ω·cm) | No short circuits from condensation. |
| Viscosity | ≤ 2 cP | Low for effective cooling. |
| Thermal conductivity | ≥ 0.6 W/mK | (Novec 7100/7200 ~0.5–0.7 W/mK). |
| Polymer compatibility | Δn against waveguides (PMMA, PS, Zeonex, Topas, fluorocarbons) | Verify before designing connections; fluorinated fluids: Δn ≈ 0. |
| Operating temperature | Module: 10–50 °C (Sb2S3/VO2; VO2 68 °C); ±0.1–0.5 °C stability | Setpoint by profile. |
| Dissipation | PID control: recirculation speed + heater power | Target values: 3-8 W/mod est. ρPTC. |
| Environmental | Optional N2 blanket; dry filters | Reduce water absorption in joints. |

Candidates (verify specifications in the sources):
- **3M Novec 7100/7200:** dielectrics, transparent in visible/NIR, low viscosity (~0.9–1.2 cP), ~0.5–0.7 W/mK.
- **Deionized water + inhibitors (modules without 1550 nm lasers in immersion):** transparent at 650 nm (PCM write).
- **Fluid silicone oils:** transparent, Δn ≈ 0.02–0.08 (give margin).

### Thermal control

1. **Operating margin:** module at 10–50 °C; ±0.1–0.5 °C parameter stability.
2. **Sensors:** RTD/TC plugged into the tank; PID loop with recirculation speed + heater.
3. **Hermetic optical connections:** sealed MPO/APC connectors; no liquid drop on optical joints.
4. **Heat rejection:** tank fans; radiator heat rejection; ambient temperature sensor.
5. **Calibration protocols:** PCM memory state (M1) checked periodically; reset if deviation >5%.

### Operating interface

1. **Optical data:** length 0.5–5 m; coupling 90–95% — varies with fluid.
2. **Thermal profiles:** connectable reference point parameters (profile logging for each mode, calibrated ±0.5 °C).
3. **Alerts:** remote telemetry (module temperature, flow rate, phase detuning), calibration interface.


## 6. OEM Brush: Integrated Coolant + Thermal Control

The OEM Brush (H1 Membrane-Brush NV 3D) includes an OEM-scale cooling system:
- Microfluidic through-vias in segments for refrigerant flow (per OEM Thermal Immersion Stabilizer fluids).
- Segmented micro-heaters + integrated thermistors for per-segment PCM writing control (OMCC extension).
- Optional TEC/PTC coolers near PCM layers.
- CFD + IR thermography verification.
See `hardware/current-strategies-schematics-and-instructions.md` (OEM Brush section) for the full design.


## 7. OEM Brush Physics (Strengthened Theory)

The OEM Brush (H1 Membrane-Brush NV 3D) is a 3D extruded brush of polymeric fins over a common base:

- **Vertical interconnection via TIR at 45° bevels:** Light travels horizontally in main base channels; 45° bevels redirect it vertically via total internal reflection (TIR) into each fin (MZI+PCM). Critical angle: θ_c = arcsin(n_clad/n_core); must be < 45° for TIR at 45° (e.g., SU-8 n=1.57 + air n=1.0 → 39.5° OK; exterior n=1.40 → 63.1° escapes – requires reflective dielectric/metal coating, e.g. Al/Ag, <-60 dB). Second 45° bevel at the fin end returns light to the base or jumps to the next fin.
- **Volumetric area scaling:** 100 vertical fins of 2 cm height on a 5×5 cm base = 400 cm² of active compute area (16× flat), same footprint.
- **Laminar convection between fins:** Refrigerant flows laminarly between thin fins (like radiators); heat from membranes/PCM to coolant over µm distances; no hotspots.
- **Manufacturing by molding (polymers):** Monolithic via thermal extrusion, hot embossing, or micro-injection molding (R2R at low cost). Fins 200–500 µm thick; fluid channels 500 µm–1 mm; heights 5–20 mm.
- **Sealed membrane cavities:** Membranes operate in hermetic (vacuum/inert gas) micro-cavities inside fins: direct coolant contact, no viscous drag during high-frequency switching.
- **Passive alignment (V-grooves):** V-shaped grooves molded in the process for SMF-28 fiber alignment to main channels (no laser alignment).
- **Mechanical resilience:** Polymer fins absorb mechanical energy from fluid flow without fatigue (unlike brittle silicon).

See `hardware/current-strategies-schematics-and-instructions.md` (OEM Brush Physics section) for the full theory.


## 8. OEM Brush: Assembly strategies (fault tolerance)

Two assembly architectures for the OEM Brush without the need to align microscopic channels:

1. **"Expanded Beam" architecture (snap-in blocks):** adiabatic expanders + collimating micro-lenses at the base/plates (expand light 3 µm → 100–200 µm before the joint); micro-lenses inside the plate refocus toward microscopic waveguides; index-matched optical adhesive; tolerance 10–20 µm.
2. **"Continuous Folded/Rolled Sheet" (Swiss-Roll) architecture:** flexible R2R sheet (PDMS/SU-8/PC); waveguide+membrane network inside; accordion/spiral folding with spacers; continuous light (radii ≥ 5 mm); flow parallel to the folds.

See `hardware/current-strategies-schematics-and-instructions.md` (OEM Brush Assembly Strategies section).


## 10. OEM Brush: Main Assembly Method — Continuous Folded or Rolled Sheet

The OEM Brush (H1 Membrane-Brush NV 3D) adopts as its main assembly method: **Continuous Folded or Rolled Sheet (Swiss-Roll)**:
- R2R sheet of flexible polymer (PDMS/SU-8/PC, ~100 µm) with an integrated waveguide+membrane network.
- Accordion or spiral folding with spacers (flow parallel to the folds).
- No optical joints between layers; no tapers/micro-lenses; no optical adhesives.
- See `hardware/current-strategies-schematics-and-instructions.md` (OEM Brush Assembly Strategies section).


## 11. OEM Brush Sheet v1: Sizing calculation and attenuation limit (OPGPU-Sheet-v1)

- Physical limit: attenuation budget — polymer waveguides (SU-8/PMMA) in C-band (1550 nm) have 0.1–0.5 dB/cm loss; optical budget of 15 dB → maximum 25–35 cm of in-line light without amplification; solution: transverse passes of 10–15 cm (very long sheet without attenuation).
- Capacity per standard sheet: 10 × 100 cm sheet, 20 folds ≥ 5 mm, 2,000 optical channels, ~68.6 linear cm → ~3,430 nodes/channel → **~6.86 million optical nodes per sheet**.
- Throughput: conservative 1 λ ≈ 1,370 TOPS; optimized 16 λ (C-band WDM) ≈ 219,000 TOPS; real bottleneck: PCIe 5.0 x16 800 Gbps ≈ 100–400 effective TOPS.
- Sheet scalability in the system: desktop 1–4 sheets (5 L tank, area ≈ 4,000 cm²); 4U rack 16–32 sheets (≈ 3.2 m², same tank).
See `hardware/current-strategies-schematics-and-instructions.md` (OEM Brush Sheet v1 section).


## 13. OEM Brush + OPGPU-TX-V1: PCIe Electro-Optical Transducer (Level 1, FPGA + QSFP28/QSFP-DD)

Level 1 (transceiver) is an affordable, accessible PCIe card:
- **Internal architecture (4 logic blocks in FPGA):** Chameleon PCIe (SR-IOV + CXL: RAM/GPU/NPU per function) + OMCC/Bit-Slicing + DDR4-5 buffer + QSFP28/QSFP-DD front-end.
- **OpenCL 3.0 support** (PoCL/Rusticl, no monopolies) and **OpenVINO** (Apache 2.0, OPGPU plugin for MatMul/convolutions).
- **BOM ≈ $280–590** (vs $400–600 original; accessible reduction with mid-range FPGA + standard transceivers).
- See `hardware/OPGPU_TX_V1.md`.


## 14. OEM Brush + OPGPU-TX-V1: Optical Switch Matrix and Cross Self-Test

Level 1 (PCIe transceiver) includes an internal optical switch matrix (Cross-Connect & Loopback):
- 2x2 optical switch (MEMS/solid-state, public domain) between QSFP28 outputs and the sheet tank.
- Normal state: TX1→ext A | ext B→RX1; TX2→ext C | ext D→RX2 (configurable).
- Test state (self-test): TX1 ══(Internal Cross-Loopback + Attenuator)══→ RX2; TX2 ══(Internal Cross-Loopback + Attenuator)══→ RX1.
- Function: BER/power self-test without the tank; PID and Bit-Slicing calibration before module connection; hardware emulation (HIL) for OpenCL/OpenVINO.
- Prior-art shielding: protocol decoupling (standard transceivers injecting PAM-4), cross-loopback with simulated attenuation, multiplexing of roles (CXL + OpenCL + OpenVINO).
See `hardware/OPGPU_TX_V1.md` (sections 4–6).


## Interpretation note: primary polymer platform (with a silicon-base alternative)

The primary design is **polymer**:
- OEM Brush module (H1) with polymer membranes (SU-8, PDMS, PVDF/ITO) in micro-cavities, accordion-folded sheet, polymer fins.
- Polymer waveguides (PMMA, polystyrene, Zeonex/Topas, fluorocarbons) — acceptable losses 0.1–1 dB/cm in C-band.
- Polymer memories: M1 = organic PCM (diarylethene, spiropyran, DASA — standard, non-proprietary materials).

The **silicon base** corresponds to the transducer (silicon FPGA + serdes) and to the membrane-stack strategies (G2, G3, H3): SiN/SiPh platforms (known dielectric platforms: SiN/SiO2/TiO2) as an open alternative.
