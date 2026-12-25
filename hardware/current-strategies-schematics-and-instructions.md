# Schematics and instructions — Current OPGPU strategies (v0.8)

> **Status:** conceptual reference document (v0.8). Integrates the current strategies: families **A–G**, combinations **H1–H5**, prioritization **H3, G2, G3, H1, H4**, minimum manufacturable dimensions with **feasible thermal control**, optical memory hierarchy **M0–M3/OMCC**, and modular interfaces for **C&D isolation**.  
> **Public domain (stated goal):** schematics and instructions intended for **free use by everyone**. They are published as **prior art/defensive disclosure** to make it harder for third parties to register or patent them as their own (see `PUBLIC_DOMAIN_DEDICATION.md`; no absolute guarantee; effective CC0 1.0 dedication requires the adjustments indicated by the rights holders).  
> **Notices:** this is not a design ready for fabrication/certification (PCIe/OpenCL are nominative). Simulations and estimates are conceptual, not measurements. It does not guarantee FTO or prices; consult FTO before fabrication/commercialization. It requires optical validation, 3D thermal validation, SI/PI, laser safety (~300 °C local in Sb₂S₃, 365–800 nm), and compliance.

## 1. System view and platform strategy

```text
+-----------------------------------------------------------------------------------+
| HOST: CPU + OpenCL Runtime/Driver + System memory                                 |
+---------------------------------------+-------------------------------------------+
                                        | PCIe (x16, Gen4/5 target, nominative)
+---------------------------------------v-------------------------------------------+
| CARD (MINIMAL ELECTRONIC EDGE)                                                    |
| [Edge/Retimers/SI] -> [PCIe EP + DMA + BAR0/CSRs + MSI/MSI-X + Cmd Processor]     |
|                         |                                                         |
|                [E/O TX: drivers+lasers+mod]   [O/E RX: PD/TIA/ADC+sync]          |
|                         \                       /                                 |
|                          \                     /    [pkg power/thermal management] |
+---------------------------\-------------------/-----------------------------------+
                             \                 /
                   [OMCC: M0-M3 coherence, DMA/prefetch, queues/events,
                    arbitration, calibration, RAS/ECC, thermal scheduling]
                             \                 /
+-----------------------------v---------------v-------------------------------------+
| PHOTONIC PLANE (SELECTED MODULE / SWAPPABLE CANDIDATE)                            |
|  Core(s): interference compute + WDM + (optional) NV/3D                           |
|  Hierarchy: M0 registers/buffers | M1 weights/state | M2 volatile state/cache    |
|             M3 dense optical memory | buffers/cavities (temporal retention)       |
|  Module interface: optical (waveguides/fibers) + control/thermal + power          |
+-----------------------------------------------------------------------------------+
```

**Current strategies (summary):**
- **Open and modular platform:** reference core A1 + variants/combos selectable by goals; independent repos/candidates for C&D isolation.
- **Manufacturability first in thermal:** sizing by feasible thermal control (micro-heaters, trenches, spreading, TEC/stabilization, OMCC sequencing), not only by theoretical optics.
- **Managed optical hierarchy:** M0–M3/OMCC for stationary weights, volatile cache, buffers, and data movement with minimal E/O–O/E crossings.
- **Candidate prioritization:** **H3** (open/feasible), **G2** (speed/capacity), **G3** (NV+speed balanced), **H1** (volumetric NV), **H4** (capacity ceiling, high risk/integration).

## 2. Families A–G and combinations H1–H5 (logical schematic)

| Family | Mechanism (interference/state) | Reconfig. | State | Typical role |
|---|---|---|---|---|
| **A** | MZI/PCM (phase by Δn, Sb₂S₃/VO₂/photochromics) | slow-medium | NV/partial | Weights/MVM, reference |
| **B** | Resonant/WDM (rings, BIC, selective F–P) | medium | tunable | Spectral density/channels |
| **C** | Electro-optic (Pockels/fast index) | ps–ns | volatile | Fast switching/tuning |
| **D** | Plasmonic/ENZ/localized nonlinear | fast | volatile | Activations/hotspots (optional) |
| **E** | All-optical nonlinear | fast | volatile | Nonlinear functions (emerging) |
| **F** | Diffractive/metasurface/3D | fixed-medium | passive/semi | Global mixing, tensor/volume |
| **G** | Thin-film/F–P membranes ($n·d$, thickness interference) | passive–ns | passive/NV/EO | Vertical WDM, filtering, dense cores |

| Combo | Composition | Goal | Speed | Cap. | Dens. | Rel. | Feasib. | Price | Strategic role |
|---|---|---|---:|---:|---:|---:|---:|---:|---|
| **H1** | A1+G3+3D | Volumetric NV | medium-high | very high | very high | medium | medium | medium-high | **P1** (NV scaling) |
| **H2** | G2+B3+C1 | Dynamic RT core | very high | high (low NV) | high | medium-high* | medium-low | high | High dynamic performance |
| **H3** | A1+G1+B3 | Open/WDM-PCM | medium | medium-high | good | medium | **high** | **low-medium** | **P1** (feasible/accessible) |
| **H4** | G2/G3+F2+A1 | Volumetric tensor | high | **maximum** | high | medium | low-medium | high | **P1** (capacity ceiling) |
| **H5** | B1+G3(+D1) | Dense resonant stack | medium-high | high | very high (area) | medium-low | low | medium-high | Compact exploratory |

\*With thermal/phase control and calibration (OMCC). Conceptual values.

## 3. Schematics per prioritized strategy (blocks and interfaces)

### 3.1 H3 — Open WDM-PCM (priority: open/feasible, P1)
```text
[Optical WDM input] -> [G1: passive λ/4n SiN/SiO2/TiO2 stack, filters/channels]
      -> [B3: tunable microring bank + thermal/resonance stabilization]
      -> [A1: MZI mesh + Sb₂S₃ PCM weights (NV; thermal/electrical or optical programming near 270–300 °C, calibration)
      -> [O/E or optical output]
Control: OMCC (PCM weight loading, ring tuning, thermal sequencing, calibration)
Thermal: localized PCM heaters + trenches + spreader + package TEC; stabilized rings
Modular interfaces: [G1] <-> [B3] <-> [A1] decouplable (optical/ctrl/thermal)
```
- **PCM baseline:** Sb₂S₃ for A1/H3, aligned with `E1_MEASUREMENT_MATRIX.md` and `OPGPU_TC1_TEST_CHIP_SPEC.md`. Polymer PCM (diarylethene/spiropyran) is a documented alternative for a future polymer-platform variant, not the baseline.
- **Why H3:** known dielectric passives + A1 reference, less dependence on sensitive EO/RF, good relative open/FTO profile.
- **Manufacturable (ref. cell):** ~22×79 µm pitch/length, vert. ~19.7 µm, area ~1738 µm², vol. ~34218 µm³ (with thermal control).

### 3.2 G2 — EO Membrane/F–P (priority: speed/capacity, P1)
```text
[Input] -> [Dielectric multilayer cavity/membrane] --(EO field, e.g. TFLN/BTO)--> [Δn -> Δ(n·d)]
      -> [Constructive/destructive interference by λ/channel] -> [Output/WDM]
Control: fast EO drivers, package stabilization, phase calibration
Thermal: electrode/RF load managed by spreading; no 300°C PCM write
Modular interfaces: optical stack | EO/driver block (swappable) | control
```
- **Why G2:** ps–ns reconfiguration, high BW/density, conceptual top overall; EO dependence → isolate.
- **Manufacturable:** ~11×16 µm, vert. ~6.69 µm, area ~176 µm², vol. ~1177 µm³.

### 3.3 G3 — Hybrid PCM+EO membrane (priority: NV+speed, P1)
```text
[Input] -> [Multilayer + Sb2S3 PCM layer (NV state by Δn)] -> [Fine/fast EO tuning]
      -> [Spectral selection n·d] -> [Output]
Control: PCM write (pulsed, OMCC) + EO tuning
Thermal: localized micro-heaters + trenches + spreading (300°C write isolation)
Modular interfaces: dielectric stack | PCM sub-block | EO sub-block (swappable)
```
- **Why G3:** NV persistence with fast tuning; conceptual density/robustness balance.
- **Manufacturable:** ~13×23 µm, vert. ~7.19 µm, area ~299 µm², vol. ~2149 µm³.

### 3.4 H1 — Membrane-Brush NV 3D (priority: volumetric NV capacity, P1)
```text
            (3D bristle/brush, axial stack)
[Input/laser] -> [G3 segment: PCM+EO membrane] -> [A1/PCM voxel] -> ... (N segments)
                              | 45°/waveguide    | 12 µm axial isolation
                           [output/reflection]  [local M1/M3]
Control: OMCC (voxel addressing, weights, 3D thermal sequencing, RAS)
Thermal: segmented heaters, vert./lat. isolation, spreader/manifold; strict sequencing
Modular interfaces: optical segment | thermal/EO actuator | interconnection plane
```
- **Why H1:** high volumetric NV capacity and reduced footprint per function; 3D/yield/thermal complexity.
- **Manufacturable:** pitch ~22 µm, height ~110.8 µm, footprint area ~484 µm², vol. ~53604 µm³ (per element/bristle).

### 3.5 H4 — Volumetric Tensor Membrane (priority: capacity ceiling, P1)
```text
[WDM/tensor inputs] -> [3D G2/G3 cores: local n·d/EO-PCM compute]
      -> [F2 diffractive/metasurface plane: global mixing/spatial interference]
      -> [A1 blocks: selective NV weights] -> [Outputs]
Control: EO drivers + PCM write + phase/alignment calibration; active stabilization
Thermal: distributed heaters/drivers, high-capacity cooling, spreading/manifold
Modular interfaces: membrane core | diffractive plane | A1 plane (swappable/removable)
```
- **Why H4:** maximum conceptual throughput/capacity (TOPS/MB/BW); greater integration, thermal, and FTO risk load.
- **Manufacturable:** pitch ~20 µm, height ~118.1 µm, area ~400 µm², vol. ~47251 µm³.

## 4. Optical memory hierarchy and mapping (M0–M3/OMCC)

```text
M0  Immediate registers/queues/buffers  -> temporal retention (cavities/rings/F-P) + volatile latches
M1  Weights/working state (stationary) -> PCM/NV (Sb2S3) or equivalent persistent state
M2  Volatile cache/state -> VO2/volatile elements, managed refresh
M3  Dense memory/capacity -> stacks/membranes/WDM, NV where applicable
"Optical capacitor" buffers = temporal retention of light/energy in resonators; != charge storage
OMCC: direct/shared access to M0-M3, DMA/prefetch, coherence, arbitration, RAS/ECC, calibration, thermal scheduling
```

| Layer | Function | Typical technologies | Retention | Control |
|---|---|---|---|---|
| M0 | Registers, queues, staging | cavity/ring/F–P, VO₂ | ns–µs / volatile | OMCC, timing |
| M1 | Stationary weights/kernel | PCM (Sb₂S₃), photochromics | NV | OMCC load/verification |
| M2 | Cache/intermediate state | VO₂, resonant buffers | volatile (refresh) | OMCC refresh/scheduling |
| M3 | Dense capacity/data | stacked membranes/WDM/3D | NV or passive | OMCC DMA/prefetch |

See `hardware/optical-memory-hierarchy-l1l2l3.md`.

## 5. Manufacturable dimensions and feasible thermal control

**Principle:** the practical limit is set by heaters/contacts, isolation (PCM ~300 °C vs VO₂ 68 °C), 3D registration/alignment, routing, and cooling, not only by λ/2n or λ/4n.

| Proposal | Lat. pitch (µm) | Length (µm) | Vert. (µm) | Area (µm²) | Vol. (µm³) | Feasible thermal control |
|---|---:|---:|---:|---:|---:|---|
| A1 | 20 | 45.0 | 16.0 | 900 | 14,400 | Micro-heaters, trenches, spreader, sensing, OMCC pulsed write |
| B3 | 28 | 44.0 | 6.0 | 1,232 | 7,392 | Thermo-optic/EO tuning, TEC/substrate, resonance locking |
| G1 | 7.0 | 7.0 | 5.69 | 49 | 279 | Package stabilization (passive, no 300 °C) |
| G2 | 11.0 | 16.0 | 6.69 | 176 | 1,177 | EO/RF load spreading, stabilization |
| G3 | 13.0 | 23.0 | 7.19 | 299 | 2,149 | Localized PCM heaters + trenches + spreading + EO budget |
| H3 | 22 | 79.0 | 19.69 | 1,738 | 34,218 | PCM heaters + ring tuning + TEC/spreader; OMCC planning |
| H1 | 22 | 22 | 110.75 | 484 | 53,604 | Segmented heaters, 3D isolation, spreader/manifold, sequencing |
| H4 | 20 | 20 | 118.13 | 400 | 47,251 | Distributed heating/drivers, high-capacity cooling, active stabilization |

**Thermal design rules (instructions):**
1. Keep VO₂ margin < 68 °C via isolation, trenched regions, and axial/lateral separation.
2. PCM write (Sb₂S₃ ~300 °C) only in localized pulses scheduled by OMCC; never continuous in adjacent cells without a thermal window.
3. Include heat spreading and a path to the heatsink/module cooling interface; validate with a 3D thermal model.
4. Provide thermal sensing/calibration and control loops (especially B3/G2/H2/H4).
5. Budget packaging/thermal overhead (volume/area) from the architecture phase.

See `hardware/manufacturable-dimensions-and-ai-accelerators.md` and `outputs/manufacturable_dimensions.*`.

## 6. Modular interfaces and C&D isolation (project instructions)

**Goal:** a C&D block or withdrawal of one candidate/block must not stop the rest.

```text
[Repo/candidate X] -- documented optical/electrical/thermal/control interface -- [Repo/candidate Y]
         |                                                                              |
   own BOM/design                                                                 own BOM/design
   licenses/NOTICE                                                                licenses/NOTICE
   own history/DOI                                                                own history/DOI
```

**Interfaces to define per candidate (open contracts):**
- **Optical:** wavelength(s), ports/mode-field, losses/budget, polarization, connectors/couplers.
- **Electrical/control:** driver signals, timing, OMCC register/map, telemetry.
- **Thermal:** power map, Tmax per zone, sensing points, and extraction path.
- **Data/protocol:** tensor/weight format, configuration and calibration commands.

**Operating instructions:**
1. Keep each candidate self-contained (README, DESIGN, IP_AND_OPEN_HW, licenses, NOTICE, own data) and independently versioned.
2. Declare sensitive blocks (EO, resonator, ENZ/diffractive, material) and **swappable alternatives**.
3. Do not claim "patent-free"; publish provenance/dates and recommend FTO before fabrication/commercialization.
4. On a possible C&D: pause/withdraw/adjust only the affected repo/block, preserving evidence; continue the others.
5. Prioritize publication/progress in **H3, G2, G3, H1, H4** by risk/value profile.

See `CANDIDATE_REPOS_STRATEGY.md` and `candidates/`.

## 7. Implementation and validation instructions (current strategy)

1. **Select candidate/scenario:** H3 (access/feasible), G2 (RT/speed), G3 (NV+tuning), H1 (volumetric NV), H4 (maximum capacity) according to cost, FTO, thermal, and maturity constraints.
2. **Close the physical budget:** optical (losses, phase, IL), thermal (worst cases 300 °C/68 °C, spreading/cooling), electrical (drivers/energy), and manufacturable dimensions (target process DRC).
3. **Model before fabricating:** FDTD/EM for waveguides/resonators/membranes ($n·d$, MZI), transient 3D thermal FEM, and system simulation (PCIe/OpenCL/OMCC, queues, BW).
4. **Prototype in stages (modular):** G1/passives → A1/B3 → EO/PCM integration → 3D stacking; validate interface by interface.
5. **Calibrate and operate:** phase/power tables per λ/temperature, RAS/ECC, M2 refresh policies, and thermal scheduling in OMCC.
6. **Compliance and safety:** laser (class/packaging), thermal, EMC/SI-PI at the electrical edge; formal tests for any PCIe/OpenCL claim.
7. **Publish openly:** editable sources, parameters, scripts, and reproducible results under CERN-OHL-S v2 / Apache-2.0 / CC BY-SA 4.0 with provenance.

## 8. Internal references

- `hardware/families-and-variants.md`, `hardware/family-combinations-openhw.md` (A–G, H1–H5)
- `hardware/manufacturable-dimensions-and-ai-accelerators.md`, `outputs/manufacturable_dimensions.*` (manufacturable/thermal)
- `hardware/min-dimensions-analysis.md`, `outputs/min_dimensions.*` (theoretical + handicap)
- `hardware/optical-memory-hierarchy-l1l2l3.md` (M0–M3/OMCC)
- `hardware/opencl-compatibility.md`, `hardware/open-photonic-gpu-v1-schematic-pcie.md`, `hardware/schematics-deep-dive.md` (interface/edge/detail)
- `CANDIDATE_REPOS_STRATEGY.md`, `candidates/` (prioritization and isolation)
- `outputs/objective_combo_analysis.md`, `outputs/families_dev_comparison.md` (comparisons)


## OEM Thermal Immersion Stabilizer (OEM)

The photonic module can be immersed in optional thermal immersion tanks:

**Recommended fluids** (for transparency at 650 nm and 1530–1565 nm + polymers):
1. **Novec 7100/7200 (3M):** dielectrics, transparent in visible/NIR, low viscosity (~0.9–1.2 cP), ~0.5–0.7 W/mK.
2. **Deionized water with inhibitors:** transparent at 650 nm (PCM write); not usable for 1550 nm data (high absorption).
3. **Fluid silicone oils:** transparent, Δn ≈ 0.02–0.08.

**Thermal control:** ±0.1–0.5 °C; pump recirculation; PTC/TC sensors; cooling by radiators/board; calibration per block.

**Polymer implication:** open polymers (PMMA, PS, Zeonex, Topas, fluorocarbons) are dielectrics; verify compatibility with the immersion fluid before designing connections.

**Useful tools:** Meep (FDTD, GPL), gdstk (GDSII, BSL-1.0), Simphony (alternative).


## Optical WDM Bit-Slicing (AI precision)
The system supports ternary optical gates (MZI+PCM) combined by WDM channels with calibrated gains beta_i = 2^i*beta_0 -> to run high-precision AI (INT8/FP16) with simple ternary memories. See `hardware/OPGPU_BITSLICING_WDM_OPTICO.md`.


## OEM Brush with Integrated Coolant Channels and Temperature Control (OEM Brush)

The H1 brush (Membrane-Brush NV 3D) integrates an OEM-scale cooling and thermal control system:

**Microfluidic through-vias for coolant flow:**
- Vertical canals inside the segments (Ø 5–8 µm, 10–25 µm spacing) forming a per-segment channel network from face to back.
- Interconnection plane between segments: continuous wider channels (5–8 µm) for manifolds.
- 2–4 inlet/outlet micro-ports (Ø 0.5–1 mm, with micro-valves) at the back face or brush ends, near the fiber connector.
- Coolant: same fluids as the OEM Thermal Immersion Stabilizer (Novec 7100/7200, etc.).

**Temperature control (per segment):**
- Segmented micro-heaters (PTC/Kapton) with 200 nm gap over PCM for efficient writing (PID).
- Integrated thermistors/RTDs (3–5 per segment) for feedback.
- Optional TEC/PTC coolers near the PCM layer for sub-30°C writing (ΔT margins vs VO2 68 °C).
- Thermal barriers: 12 µm axial gaps (as H1) + lateral barriers (ΔT < 2 °C between segments).

**Control architecture:**
- OMCC extension: thermal telemetry (T_i per segment), heater duty cycles, coolant flow rate, write scheduling (extended OMCC protocol per DISAGGREGATED_ARCHITECTURE.md).
- PID per segment: T_target from OEM Thermal Immersion Stabilizer profiles; feedback from integrated thermistors.

**Verification (design-level):**
- CFD of micro-channels: pressure drop, flow velocity.
- IR thermography: ΔT mapping between segments during write/read cycles.
- PCM retention test: continuous coolant flow at T_target.

**Notes:** margins respect the VO2 threshold (68 °C) for buffers and PCM write ≤ 300 °C transient per OEM Thermal Immersion Stabilizer.


## OEM Brush Physics (Strengthened Theory)

1. **Vertical interconnection via 45° TIR at the base:** Brush bases with horizontal optical buses in main channels. 45° bevels (polymer n≈1.57, external cladding n=1.0-1.40): total internal reflection (TIR) – no metal coating – injects light vertically into each fin (MZI+PCM). Bevel path: TIR→90° in each fin; second bevel – return to the base or jump to a neighboring fin.
2. **TIR critical angle (Snell):** θ_c = arcsin(n_clad / n_core). It must be < 45° for the 45° bevel to reflect. Examples: SU-8 n=1.57 + air n=1.0 → θ_c=39.5° (<45° OK); exterior n=1.40 → θ_c=63.1° (light escapes – requires a dielectric/metal reflective coating, e.g. Al/Ag, <-60 dB). Documented as prior art.
3. **Volumetric scaling:** 5×5 cm flat base = 25 cm²; 100 fins 2 cm high on the same base = 400 cm² (16× more compute, same tank).
4. **Laminar convection between fins:** recirculating dielectric coolant flows laminarly between fins (as in radiators); heat from membranes/PCM write at a few µm from coolant; no hotspots.
5. **Molding fabrication (polymers):** monolithic structure: thermal extrusion, hot embossing, or micro-injection (R2R, low cost). Manufacturability metadata: fins 200–500 µm thick; fluid channels 500 µm–1 mm; height 5–20 mm; leveling ΔT < 2 °C (lateral).
6. **Sealed micro-cavities for membranes:** membranes operate in hermetic cavities (vacuum/inert gas) inside each fin: direct contact with coolant on the fin surface, no viscous friction – high-frequency switching without wear.
7. **Passive alignment (V-grooves):** V-grooves molded in the fabrication process to couple input/output SMF-28 fibers in front of the buses – elimination of laser alignment.
8. **Mechanical resilience:** polymer fins (PMMA/PC/SU-8) absorb mechanical energy from the flow without fatiguing (vs. silicon shattering).


## OEM Brush: Assembly strategies (fault tolerance)

### 1. "Expanded Beam" architecture (snap-together block architecture)
**How it works:**
- At the brush base and at the bottom edge of each processor plate, the waveguide ends in an adiabatic expander (taper) followed by a microlens collimator (molded from the same polymer).
- This widens the light beam from 3 µm to 100–200 µm (the thickness of a hair or a grain of salt) before crossing the base-plate joint.
- On entering the plate, another microlens refocuses the beam into the microscopic waveguides and internal membranes.
**Advantages:** ordinary mechanical tolerance (10–20 µm, achievable with dovetail joints or printed/molded guide pins) no longer affects light transmission. Plates snap in with index-matched optical adhesive; they work the first time. Individual replacement of damaged plates. Straight coolant flow between fins.

### 2. "Continuous Folded or Rolled Sheet" architecture (Swiss-Roll, zero inter-plate assembly)
**How it works:**
- Fabrication of a long, thin sheet of flexible polymer (PDMS/SU-8 or optical polycarbonate, ~100 µm thick) via continuous Roll-to-Roll processes (like printing a newspaper).
- The entire waveguide and membrane network is inside the sheet, without cuts or interruptions.
- Fold the sheet in an accordion (zig-zag) or roll it in a spiral leaving spacers (fluid spaces) between turns so the coolant can pass.
**Advantages:** light travels continuously along gentle curves (radii ≥ 5 mm, no losses); zero optical joints between layers; the same huge surface + parallel coolant channels. Flat 2D fabrication and mechanical folding; total elimination of microscopic assembly.

### 3. Comparison

| Architecture | Does it require aligning microscopic channels? | Ease of fabrication | Coolant liquid flow |
|---|---|---|---|
| Separate plates with Expanded Beam | No (~20 µm tolerance thanks to microlenses at the base) | High (allows replacement of damaged plates) | Excellent (straight flow between fins) |
| Continuous Sheet in Accordion/Spiral | Zero (continuous part without joints) | Very high (flat 2D fabrication + mechanical folding) | Very good (flow parallel to the folds) |

**Selection note:** "Expanded Beam" for modular/reconfigurable architectures; "Continuous Sheet" for maximum reduction of assembly and cost. Both without microscopic misalignment.


### Main method: Continuous Folded or Rolled Sheet (Swiss-Roll)

Assembly based on a **continuous folded sheet (accordion/spiral, Swiss-Roll)** is the main method of the OEM Brush.

**Why it is the main method:**
- Zero optical joints between layers: light travels continuously; no need to align microscopic channels.
- Flat 2D fabrication and low-cost mechanical folding (R2R, like printing a newspaper).
- Huge surface + parallel coolant channels in a single part (no individual plate replacement).
- Gentle radii (≥ 5 mm) maintain laminar flow without losses.

**Target design:**
- R2R sheet of flexible polymer (PDMS/SU-8/PC, ~100 µm).
- Waveguide network + membranes inside the sheet (no cuts or interruptions).
- Accordion (zig-zag) or spiral folding with spacers (fluid spaces) between turns.
- Total elimination of tapers, collimating microlenses, and optical adhesives.

**Note on "Expanded Beam":** it remains as an alternative for modular/reconfigurable architectures with individual plate replacement.


## OEM Brush Sheet v1: Sizing calculation and attenuation limit (OPGPU-Sheet-v1)

**1. Physical limit: attenuation budget (Light Attenuation Budget)**
- Polymer waveguides (SU-8/PMMA) in C-band (1550 nm): propagation loss 0.1–0.5 dB/cm.
- Maximum optical budget before signal loss: **15 dB** (consistent with 10–16.5 dB from the OEM Thermal Immersion Stabilizer).
- Maximum in-line light distance without amplification: **25–35 cm** (especially in the brush's polymer base).
- Architectural solution: 10–15 cm transverse passes across the sheet; or lateral parallel bus (input/output through folds) — they allow very long sheets (up to ~10 m) without total attenuation.

**2. Expected capacity per standard sheet (OPGPU-Sheet-v1):**
- Physical dimensions: 10 cm × 100 cm (1,000 cm² total area), accordion folding: 20 folds of 5 cm with bend radii ≥ 5 mm (compact block ~10 × 5 × 12 cm).
- Channel density: conservative 50 µm pitch between channels → **2,000 parallel optical channels** (avoid crosstalk and allow membrane micro-cavities).
- Useful linear length per channel: ~68.6 cm (minus ~31 cm of fold curves). Logic nodes per channel: ~3,430 nodes (200 µm each, cascaded blocks of 15 cm).
- **Total optical nodes per sheet: ~6.86 million optical gates/modulators.**

**3. Estimated compute performance per sheet (regimes):**

| Regime | Frequency / WDM channels | Performance per Sheet | Practical equivalence |
|---|---|---|---|
| Conservative (slow electro-optic actuation, 1 λ) | 100 MHz (1 λ) | ~1,370 TOPS | Comparable to a current data-center GPU (H100 in INT8) |
| Optimized (fast actuation + WDM 16 λ) | 1 GHz | ~219,000 TOPS | Supercomputer level; limited by external DAC/ADC speed |

Critical note: real bottleneck = PCIe 5.0 x16 (800 Gbps) ≈ 100–400 effective TOPS per link (OPGPU-TPU128-OMCC-P1 configuration: 26,300.95 TOPS model).

**4. Sheet scalability in a system (OEM immersion tank):**

| Scale | Number of sheets | Configuration | Processing area |
|---|---|---|---|
| Desktop / startup (5L tank) | 1–4 | Sheets in parallel (3 mm apart, silicone coolant) | 4,000 cm² |
| Server / 4U rack | 16–32 | 4 banks × 8 sheets | 3.2 m² |

**5. Summary of recommended unit (OPGPU-Sheet-v1):**
- Base sheet: 10 × 100 cm, 20 folds, radius ≥ 5 mm. Maximum optical passes: 15 cm.
- Capacity per sheet: ~6.8M interferometric nodes (saturates the 800 Gbps optical link).
- Scalability: 1–4 sheets (desktop) ≤ 32 (4U rack), same immersion tank.


## Interpretation note: primary polymer platform (with silicon-based alternative)

The primary design is **polymer**:
- OEM Brush module (H1) with polymer membranes (SU-8, PDMS, PVDF/ITO) in micro-cavities, accordion-folded sheet, polymer fins.
- Polymer waveguides (PMMA, polystyrene, Zeonex/Topas, fluorocarbons) — acceptable losses 0.1–1 dB/cm in C-band.
- Polymer memories: M1 = organic PCMs (diarylethene, spiropyran, DASA — standard, non-proprietary materials).

The **silicon base** corresponds to the transducer (silicon FPGA + serdes) and the membrane-stack strategies (G2, G3, H3): SiN/SiPh platforms (known dielectric platforms: SiN/SiO2/TiO2) as an open alternative.
