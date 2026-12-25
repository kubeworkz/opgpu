> English translation of `DISCLOSURE_CONSOLIDADA_v0.8.md`. The Spanish version is the filed record.

# Defensive disclosure / prior art — OPGPU v0.8 (consolidated)

- **Title:** Open Photonic GPU (OPGPU) — Strategies, schematics, instructions, and design of photonic memory/compute (A–G, H1–H5, M0–M3/OMCC, PCIe/OpenCL/OpenVINO)
- **Version/status:** v0.8.0-research (conceptual/simulated), commit `cd58339` (base `ed4b8fe`), [DATE of preparation/update]: 2026-11-19 (v0.8 base: 2026-11-17)  
- **Authors/rights holders (rights in the original work):** [TO FILL: names, ORCID/affiliation, consent to dedication] / "Open Photonic GPU contributors" (provisional)  
- **Source repository:** https://github.com/Eremosisima/multilambda-voxel-sim (`open-photonic-gpu/`)  
- **Identifiers:** Concept DOI [ ], version DOI [ ], ip.com ID [ ], Wayback [ ]
- **License/dedication:** Goal of **public domain (CC0 1.0)** for universal free use and **defensive disclosure/prior art** of what is disclosed, to the extent permitted by law and subject to rights-holder consent. Current snapshot status: mixed licenses (Apache-2.0 code, CERN-OHL-S v2 hardware, CC BY-SA 4.0 docs) until transition (see `PUBLIC_DOMAIN_DEDICATION.md`). No warranty; no FTO; nominative trademarks.

## 1. Purpose and nature of the disclosure
**Enabling** public technical disclosure of the architectures, strategies, schematics, instructions, parameters, variants, and simulation results of a mostly optical compute/memory unit (OPGPU), with a PCIe interface and OpenCL/OpenVINO compatibility. It is published to: (a) allow use, study, fabrication, and improvement by anyone, and (b) serve as **prior art** that makes registered ownership/patenting by third parties of what is described here harder. It is **not** a fabricated or experimentally validated device.

## 2. Principle of operation (enabling summary)
- **Optical compute:** MVM/MAC and tensor-type operations through coherent constructive/destructive interference ($E_{out}\propto E_1 \pm E_2 e^{i\Delta\phi}$), modulating amplitude/phase/polarization/wavelength (MZI, meshes, resonators, thin film/F–P, diffraction/metasurfaces).
- **Optical memory/state:** weights/state in PCM (e.g. Sb₂S₃, non-volatile, multilevel), fast switching/buffering (e.g. VO₂), photochemical/tuning elements (azobenzene, spiropyran), and storage/delay by resonance/cavities/rings/F–P (M0–M3).
- **Modes:** GPU (general parallel MVM), NPU (inference, stationary weights, activations), TPU-like (GEMM/systolic/tensor by blocks).
- **Interface:** PCIe host (EP) + DMA/BAR/CSRs + command processor + E/O–O/E chain; exposure as an OpenCL-type accelerator and OpenVINO execution paths (native plugin, via OpenCL backend, heterogeneous/fallback).
- **Management:** OMCC coprocessor with access/arbitration to optical memory (M0–M3), queues, calibration/RAS.

## 3. System architecture and schematic (platform level)

```text
HOST (CPU) ── PCIe Gen4/5 x8/x16 ── [PCIe EP + DMA/Bridge + BAR/CSRs + Cmd Processor + OMCC]
                                              │ control/config/queues        │ data
                                       [TX: SerDes→E/O modulation (λ/WDM)]
                                              │  waveguides/fibers  (optical domain)
        ┌────────────────────────  SWAPPABLE PHOTONIC PLANE  ────────────────────────┐
        │  WDM/broadcast network + compute mesh/tiles (A–G / H1–H5) + M0–M3 memory     │
        │  Thermal/bias/actuation control + sensing/telemetry                          │
        └──────────────────────────────────────────┬───────────────────────────────────┘
                                              │  waveguides/fibers
                                       [RX: photodetection O/E→ADC/TIA→buffers]
                                              │ DMA/IRQ/events → HOST
```

Module interface: optics (waveguides/fibers/couplers), control/thermal, power. Photonic plane replaceable per candidate (modular isolation).

## 4. Strategies and families (A–G) and combinations (H1–H5)

**Base families (principle):** A1 non-volatile MZI/PCM (phase weights), A2 thermo-optic MZI, B1/B3 resonators/rings (WDM, density), C1 photochemical, D1/D2 VO₂/plasmonic (fast switching), E1 coherent networks/MZI-mesh, F1/F2 diffractive/metasurface, G1/G2/G3 thin-film membranes/cavities (F–P, interference by optical thickness $n\cdot d$, passive/EO/PCM+EO variants).

**Candidate combinations:** H1 Membrane-Brush NV (A1+G3+3D, volumetric NV capacity), H2 RT Membrane-WDM (G2+B3+D1, fast reconfiguration), H3 Open WDM-PCM (A1+G1+B3, open/feasible), H4 Volumetric Tensor Membrane (G2/G3+F2+A1, capacity ceiling, high risk), H5 Dense Resonant Stack (G1+B1, dense passive).

**Prioritized (P1):** H3 (open/feasible), G2 (speed/BW), G3 (NV+speed), H1 (3D NV scaling), H4 (capacity ceiling, isolate).

## 5. Schematics per prioritized candidate (blocks and instructions)

### H3 — Open WDM-PCM (A1 + G1 + B3)
```text
λ1..λn ─ MUX/WDM ─┬─ microring bank/filters (B3, selective) ─┐
                  └─ MZI-PCM Sb₂S₃ cells (A1, weight/retention) ─┤─ combiner ─ PD/TIA (O/E)
Fixed-thickness passive filters/membranes (G1, n·d) provide selection/stabilization.
Control: PCM writing (pulses), thermal bias, calibration; coherent readout.
```
Instructions: calibrate the multilevel PCM phase-weight map; operate with NV stationary weights; prefer passive dielectric processes; C&D isolation per module.

### G2 — Fast EO membrane (G2, stacked F–P tuned by EO index)
```text
Optical/WDM input → stack of F–P membranes/cavities (thickness d, n adjustable by EO)
                  → selective interference (constructive/destructive by n·d, λ)
                  → output/PD. EO driver + per-channel phase control.
```
Instructions: define the stack (d,n) per channel, EO bias, thermal/RF management, decouple the EO driver as a replaceable block.

### G3 — Hybrid PCM+EO membrane
```text
Input → F–P cavities (n·d): base PCM layer/state (NV) + EO fine tuning (fast) → output/PD.
Modes: NV base (PCM) + dynamic reconfiguration (EO); thermal control for PCM.
```
Instructions: partition NV state (PCM) vs EO tuning; sequence PCM writes to limit thermal crosstalk.

### H1 — 3D Membrane-Brush NV (A1 + G3 + brush)
```text
       ┌─ G3 membrane layer (channels by n·d) ─┐
λ/WDM ─┼─ A1 MZI-PCM layer (NV weights)        ├─ 3D brush/bristle stack ─ optical vias ─ O/E
       └─ repeated layer(s), thermal partition ┘
```
Instructions: thermal partition between layers, pitch/crosstalk guards, redundancy (spares), and calibration per plane.

### H4 — Volumetric Tensor Membrane (G2/G3 + F2 + A1)
```text
Input → 3D stack of membranes (G2/G3) → F2 diffractive/metasurface stage (global mixing)
       → A1 PCM cells where suitable (NV) → output/PD. Strict 3D integration/alignment.
```
Instructions: treat as a high-risk candidate; isolate completely; validate alignment, losses, and yield before scaling.

## 6. Optical memory hierarchy and mapping (M0–M3/OMCC)
```text
M0 (analog/immediate state, ps–ns): coherence/field in waveguides, delay/resonance.
M1 (fast buffer, ns–µs): cavities/rings, VO₂/optical latches, "optical capacitors" as temporal retention.
M2 (working set, µs–ms, medium volatility): switchable states (VO₂/photochemicals) and resonant buffers.
M3 (non-volatile, weights/config): multilevel PCM (Sb₂S₃), long retention. OMCC: arbitration, DMA, coherence, RAS.
```
Capacities/latencies depend on technology and validation; see `hardware/optical-memory-hierarchy-l1l2l3.md`.

## 7. Edge electronics, PCIe, and OpenCL/OpenVINO compatibility
- **PCIe:** Endpoint (target Gen4/5 x8/x16), BARs (control/status/queues/doorbells), descriptor-based DMA, MSI/MSI-X, resets/telemetry.
- **Chain:** host SerDes/PHY ↔ bridge/FPGA/ASIC ↔ laser drivers/modulators (E/O) and TIA/ADC/photodetectors (O/E).
- **Software:** KMD (queues, memory, interrupts) + OpenCL UMD/ICD (platform/device/queue/buffer/kernel NDRange) + compiler/lowering for supported kernels; OpenVINO paths: native EP plugin, device OpenCL backend, or heterogeneous CPU/GPU/NPU partition + fallback.
- **Power/SI-PI/thermal:** PDN with regulation for optics/drivers, SerDes signal integrity, sensors, and thermal control (operation within phase/retention margins). Details in `hardware/pcie-bridge-opencl-openvino.md`.

## 8. Manufacturable dimensions, thermal, and reliability (indicative, simulated)
- Feature scale guided by confinement/interference ($\sim\lambda/2n$, $\lambda/4n$, interaction length); tiles/cells and pitch with crosstalk guards, alignment, and redundancy (spares) per `hardware/manufacturable-dimensions-and-ai-accelerators.md` and `hardware/min-dimensions-analysis.md`.
- Thermal: power budgets per PCM/VO₂ write, isolation and heat extraction; sequencing to limit crosstalk.
- Reliability (P1–P3): multilevel PCM levels, noise/effective precision, endurance/retention, spatial variability, and 4b/5b policy + M2 refresh (data in `outputs/*p1*`, `*reliability_p2*`, `*p3*`).

## 9. Feasibility simulations (S1–S4, conceptual)
- **S1 (link/thermal):** phase/loss margins and thermal window (`model_s1_link_thermal.py`, `outputs/s1_link_thermal.*`).
- **S2 (system):** M0–M3/OMCC profiles and throughput/latency (`simulate_opgpu_system.py`, `outputs/opgpu_system_*`).
- **S3 (PCIe/OpenVINO):** end-to-end latency and operator/route coverage (`model_s3_pcie_openvino.py`, `outputs/s3_pcie_*`).
- **S4 (variability/yield):** Monte Carlo variation and relative yield (`model_s4_variability_yield.py`, `outputs/s4_variability_yield.*`).
- Roadmap: `FEASIBILITY_SIMULATION_ROADMAP.md` (S1–S4 before E1–E4). Results are not measurements.

## 10. Variants, reproduction instructions, and use
- Variants: sweeps of $n,d,\lambda$, PCM levels, per-channel WDM, M0–M3 partitioning, tile size, topologies (mesh/MZI, resonant, F–P, diffractive), and OpenVINO heterogeneous partitioning.
- Reproduction: Python 3.10+ (`numpy`, `matplotlib`); run `run_simulations.py`, `simulate_opgpu_system.py`, `model_feasibility_roadmap.py`, `model_s1_link_thermal.py`, `model_s3_pcie_openvino.py`, `model_s4_variability_yield.py`, `objective_combo_analysis.py`, etc. (see `README.md`).
- Safety: UV/visible/NIR lasers and localized thermal gradients (PCM) require safety controls and compliance in any prototype.

## 11. Public domain and defensive statement
The rights holders state the intent to dedicate the original works described here to the **public domain (CC0 1.0)** and to publish them as **prior art/defensive disclosure** to prevent, as far as possible, registered ownership by third parties and to allow free fabrication/use by anyone. This disclosure is made in good faith, with a verifiable date and enabling content. It is not a patent license, warranty, or legal advice.
