# Feasibility roadmap — simulation first, experiments after

> **Goal:** make the OPGPU goal possible in an open and reproducible way: **first with simulations** (close the physical and system budgets), **then with experiments** (validate parameters, integrate, and scale).  
> **Public domain (declared goal):** documentation/schematics/instructions for free use by everyone, published as **prior art/defensive disclosure** to make it harder for third parties to register ownership (see `PUBLIC_DOMAIN_DEDICATION.md`; no absolute guarantee).  
> **Status:** conceptual reference plan (v0.8). Based on repository outputs/simulations; these are **not measurements and not designs ready for fabrication/certification**.  
> **Reproducible model:** `py -3 model_feasibility_roadmap.py` → `outputs/feasibility_roadmap.*`, `figures/feasibility_scorecard_{axes,overall}.png`.

## 1. Prioritization (current strategy)

| Priority | Candidate | Role | Key strengths | Main challenge |
|---|---|---|---|---|
| **P1 (base path)** | **H3** Open WDM-PCM (A1+G1+B3) | Open/feasible | Dielectric passives + A1 material, NV, less dependence on sensitive EO/RF, best open access | Heat from PCM writes and ring stabilization |
| **P1** | **G2** EO-tuned membrane | Speed/BW | Fast reconfiguration, high density/BW | Limited NV capacity, dependence on EO platform/driver |
| **P1** | **G3** Hybrid PCM+EO membrane | NV + fast tuning | Balance of NV memory and fast tuning, good density | Localized PCM heat (300 °C) with EO co-integration |
| **P1** | **H1** 3D Membrane-Brush NV (A1+G3+3D) | 3D NV volumetric capacity | High capacity/footprint per function in 3D | 3D alignment/yield and heat extraction (sequencing, spreader/manifold) |
| **P1** | **H4** Volumetric tensor (G2/G3+F2+A1) | Capacity ceiling | Maximum potential throughput/capacity | Very demanding integration/thermal/alignment and FTO sensitivity |

> Keep modularity and common interfaces (optical/electrical/thermal/OMCC control) and isolate each candidate/block (see `CANDIDATE_REPOS_STRATEGY.md`, `candidates/`).

## 2. Feasibility scorecard (consolidated, 0–1 heuristic)

Source: `outputs/feasibility_roadmap_scorecard.csv`, `outputs/feasibility_roadmap.json` (consolidates `objective_combo_analysis.json`, `manufacturable_dimensions.json`, P1–P3/system context).

| Candidate | Scorecard | Optics | M0–M3 memory | Thermal/control | Manufacturability | Yield/packaging/3D | PCIe/OpenCL/OpenVINO | Cost/access | FTO/mod. risk | Balanced TOPS | Mem (MB) | BW (TB/s) | Edge footprint |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| **H3** Open WDM-PCM | **0.676** | 0.65 | 0.70 | 0.60 | 0.65 | 0.75 | 0.55 | 0.80 | 0.80 | 3.47 | 160 | 1.6 | ~8.5×8.5 cm |
| **G2** EO membrane | **0.656** | 0.75 | 0.45 | 0.75 | 0.70 | 0.80 | 0.55 | 0.55 | 0.55 | 5.42 | 192 | 3.2 | ~7.4×7.4 cm |
| **G3** PCM+EO membrane | **0.630** | 0.72 | 0.75 | 0.55 | 0.60 | 0.70 | 0.55 | 0.55 | 0.60 | 5.25 | 256 | 2.8 | ~7.7×7.7 cm |
| **H1** 3D Membrane-Brush NV | **0.531** | 0.70 | 0.85 | 0.45 | 0.40 | 0.35 | 0.50 | 0.45 | 0.55 | 8.17 | 640 | 2.6 | ~6.6×6.6 cm |
| **H4** 3D volumetric tensor | **0.484** | 0.78 | 0.85 | 0.35 | 0.35 | 0.30 | 0.45 | 0.35 | 0.40 | 9.49 | 720 | 3.5 | ~6.0×6.0 cm |

Figures: `figures/feasibility_scorecard_axes.png`, `figures/feasibility_scorecard_overall.png`.

**Reading:** H3 offers the best integrated feasibility (access/cost, modularity, 2.5D) as the base for closing risks; G2/G3 add performance/memory with EO/PCM thermal challenges; H1/H4 maximize potential capacity/compactness but need mature 3D thermal, yield, and packaging.

## 3. Phase A — Simulations (make the goal possible)

Cross-cutting enabling condition: **feasible thermal control** (PCM ~300 °C local, VO₂ < 68 °C, spreading/TEC/trenches and OMCC sequencing) consistent with manufacturable dimensions.

| ID | Simulation milestone | Candidates | What to close (outputs) | Exit criterion | Base scripts/models |
|---|---|---|---|---|---|
| **S1** | Optical/thermal/link budgets | H3,G2,G3,H1,H4 | IL/losses, phase/SNR per path (G1/G2/G3/A1/B3), laser power/detectors, 3D transient thermal (300 °C/68 °C, EO/rings), margins vs manufacturable; OMCC layout/duty sweep | Positive nominal/worst-case margins; feasible duty/layout identified (validate with 3D FEM) | `model_s1_link_thermal.py` (recalibration + transient layout/duty sweep: `outputs/s1_layout_duty.*`, `figures/s1_layout_duty.png`), `model_min_dimensions.py`, `model_manufacturable_dimensions.py`, `model_pcm_multilevel.py`, `model_thermal_brush.py`, `spectral_beer_lambert.py`, `snr_budget.py`, `mzi_sim.py`, `crosstalk.py` |
| **S2** | System performance and M0–M3/OMCC memory | H3 (base), G2/G3, H1/H4 | Effective TOPS, utilization, BW, E2E latency, weight persistence, M2 refresh, thermal scheduling/arbitration per GPU/NPU/TPU-OpenCL profile | Edge/ws/dc targets met or gaps quantified | `model_s2_system_profiles.py`, `simulate_opgpu_system.py`, `model_reliability_p2.py`, `model_variability_p3.py` |
| **S3** | Electronics/software (PCIe/OpenCL/OpenVINO) | Common platform + modules | Edge latency/BW (PCIe/DMA/MSI-X, queues), microsequence cost, op partition/coverage, quantization/calibration and analog precision; OpenVINO path (heterogeneous/plugin) | OpenCL Level 1→2 path and OpenVINO demo (C/D) viable in functional simulation | `model_s3_pcie_openvino.py` (E2E + queue/DMA contention + OpenVINO partition/coverage), `simulate_opgpu_system.py`, `model_s2_system_profiles.py`; design `hardware/pcie-bridge-opencl-openvino.md` |
| **S4** | Reliability, variability, and yield | H3,G2,G3 (2.5D), H1,H4 (3D) | Process Monte Carlo (n,d,coupling,phase,thermal), drift, endurance/retention, ECC/RAS, redundancy; functional yield vs overhead/cost | Modeled yield acceptable for a lab prototype and improvement path | `model_s4_variability_yield.py` (calibrated by profiles + optimizations), `model_s4_cost_overhead.py` (area/energy/latency/effective capacity: `outputs/s4_cost_overhead.*`, `figures/s4_cost_overhead.png`), `sensitivity.py`, `robustness_extended.py`, `scaling_robustness.py`, `model_reliability_p2.py`, `model_variability_p3.py`, `model_feasibility_roadmap.py` |

**Recommended simulation extensions (next iterations):** FDTD/EM of MZI/ring membranes (n·d, coupling parameters), 3D thermal FEM per candidate (worst cases of co-location and duty cycle), E/O-O/E link model with noise and quantization, and a functional runtime/ICD+OpenVINO plugin simulator over kernel traces (GEMM/conv/attention).

## 4. Phase B — Experiments (after closing simulations)

| ID | Experiment | Candidates | Measurements/outputs | Exit criterion |
|---|---|---|---|---|
| **E1** | Cells and materials (PoC) | G1→B3/A1→G2/G3 (matrix: H3,G2,G3,H1,H4) | n, Δn, IL, ER, speed, energy, cycles, retention, thermal dependence; measurement plan in `E1_MEASUREMENT_MATRIX.md` | Measured parameters within S1–S4 ranges or recalibrated model |
| **E2** | 2.5D integration and thermal control | H3, G3 | Measured thermal maps, stability, eye/SNR, power consumption, repeatability; OMCC sequencing | Stable operation under write/reconfiguration profiles |
| **E3** | Electronic edge and system link | Common platform | PCIe/DMA/MSI-X bring-up (FPGA), E/O-O/E chain, E2E latency, GEMM/conv kernel, heterogeneous OpenVINO demo | Correct E2E execution with telemetry and reported accuracy |
| **E4** | Integrated module and 3D scaling | H3/G3 → H1/H4 | TOPS/W, capacity, long-term stability, yield, packaging/thermal | Viability demonstrated for the target class (edge/ws) with reproducible data |

## 5. Recommended sequence

1. **H3** as the lowest-risk path to close **S1–S4** and **E1–E3** (passives + A1 material, 2.5D, bounded thermal control).  
2. **G3/G2** in parallel to mature NV+fast tuning and the high-speed EO path (EO/RF dependencies isolated by module).  
3. **H1/H4** after validating 3D thermal, yield, and packaging (3D thermal and alignment as a precondition for **E4**).  
4. Keep common interfaces and modular repos/candidates so that blocks/C&D affect only the block/candidate involved.

## 6. Artifacts and references

- **Roadmap (reproducible):** `model_feasibility_roadmap.py`, `outputs/feasibility_roadmap.{md,json}`, `outputs/feasibility_roadmap_scorecard.csv`, `figures/feasibility_scorecard_{axes,overall}.png`
- **Comparisons and dimensions:** `outputs/objective_combo_analysis.*`, `outputs/families_dev_comparison.*`, `outputs/min_dimensions.*`, `outputs/manufacturable_dimensions.*`, `outputs/ai_module_size_estimates.csv`
- **System and reliability:** `outputs/opgpu_system_*`, `outputs/s2_system_profiles.*`, `outputs/pcm_multilevel_*`, `outputs/thermal_brush_*`, `outputs/reliability_*`, `outputs/p3_*`
- **S1 link/thermal:** `outputs/s1_link_thermal.*`, `outputs/s1_layout_duty.*`, `figures/s1_layout_duty.png` (recalibration and transient layout/duty-aware sweep, conceptual)
- **S4 yield/cost:** `outputs/s4_variability_yield.*`, `outputs/s4_cost_overhead.*`, `figures/s4_cost_overhead.png`
- **E1 preparation:** `E1_MEASUREMENT_MATRIX.md`
- **Design/strategy:** `hardware/current-strategies-schematics-and-instructions.md`, `hardware/pcie-bridge-opencl-openvino.md`, `hardware/manufacturable-dimensions-and-ai-accelerators.md`, `hardware/optical-memory-hierarchy-l1l2l3.md`, `CANDIDATE_REPOS_STRATEGY.md`
- **Public domain (proposal):** `PUBLIC_DOMAIN_DEDICATION.md`

*Conceptual planning document; requires recalibration with simulation and experimental results. It is not legal advice and does not guarantee FTO/performance.*
