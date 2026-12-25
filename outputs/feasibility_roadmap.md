# Feasibility roadmap (simulation first, then experiments)

> Generated: 2026-12-25T00:50:40.489182+00:00 (UTC). Conceptual consolidation based on repository outputs; not measurements.

## 1. Priority and goal

Prioritized candidates (current strategy): **H3** (open/feasible), **G2** (speed/BW), **G3** (balanced NV+tuning), **H1** (volumetric NV), **H4** (capacity ceiling).
Goal: reach demonstrable feasibility per class (edge/workstation/datacenter) through simulations that close physical and system budgets, and derive specific experiments.

## 2. Feasibility scorecard (0–1, heuristic)

| Candidate | Name | Scorecard | Optics/compute | M0-M3 memory | Thermal/control | Manufacturability | Yield/packaging/3D | PCIe/OpenCL/OpenVINO | Cost/access | FTO/mod. risk | Bal. TOPS | Mem (MB) | BW (TB/s) | Cell area (µm²) | Edge footprint | WS footprint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| H3 | Open WDM-PCM (A1+G1+B3) | 0.676 | 0.65 | 0.7 | 0.6 | 0.65 | 0.75 | 0.55 | 0.8 | 0.8 | 3.47 | 160 | 1.6 | 1738.0 | ~8.5 x 8.5 (2D equiv.) | ~20.8 x 20.8 (2D equiv.) |
| G2 | Thin-film membrane stack (EO-tuned) | 0.656 | 0.75 | 0.45 | 0.75 | 0.7 | 0.8 | 0.55 | 0.55 | 0.55 | 5.4159 | 192 | 3.2 | 176.0 | ~7.4 x 7.4 (2D equiv.) | ~18.0 x 18.0 (2D equiv.) |
| G3 | Thin-film membrane stack (PCM+EO hybrid) | 0.630 | 0.72 | 0.75 | 0.55 | 0.6 | 0.7 | 0.55 | 0.55 | 0.6 | 5.248 | 256 | 2.8 | 299.0 | ~7.7 x 7.7 (2D equiv.) | ~18.8 x 18.8 (2D equiv.) |
| H1 | Membrane-Brush NV (A1+G3+3D) | 0.531 | 0.7 | 0.85 | 0.45 | 0.4 | 0.35 | 0.5 | 0.45 | 0.55 | 8.1727 | 640 | 2.6 | 484 | ~6.6 x 6.6 (2D equiv.) | ~16.1 x 16.1 (2D equiv.) |
| H4 | Volumetric Tensor Membrane (G2/G3+F2+A1) | 0.483 | 0.78 | 0.85 | 0.35 | 0.35 | 0.3 | 0.45 | 0.35 | 0.4 | 9.4921 | 720 | 3.5 | 400 | ~6.0 x 6.0 (2D equiv.) | ~14.7 x 14.7 (2D equiv.) |

## 3. Simulation milestones (first) and experiments (later)

### S1 — Optical/thermal/link budgets per candidate (Simulation (now))
- **Candidates:** H3,G2,G3,H1,H4
- **Description:** Loss/IL, phase, and SNR model per path (G1/G2/G3/A1/B3), laser/detector power budget, transient 3D thermal map (PCM write 300C, VO2 <68C, EO/ring drivers), and margins vs manufacturable dimensions.
- **Outputs:** margin tables (dB, °C), sensitivities, safe operating points
- **Exit criterion:** Positive margins in nominal and parametric worst-case; pitch/isolation consistent with manufacturable dimensions

### S2 — System and memory performance (M0-M3/OMCC) (Simulation (now))
- **Candidates:** H3 (base), G2/G3, H1/H4
- **Description:** Extend simulate_opgpu_system and hierarchy models: effective throughput under DMA/PCIe queues, E2E latency, weight persistence, M2 refresh, thermal scheduling policies, and OMCC arbitration per profile (GPU/NPU/TPU, OpenCL).
- **Outputs:** effective TOPS, utilization, BW, thermal contention, edge/ws/dc scenarios
- **Exit criterion:** Class goals met (edge/ws/dc) within modeled uncertainty or gaps quantified

### S3 — Electronics and software compatibility (PCIe/OpenCL/OpenVINO) (Simulation (now))
- **Candidates:** Common platform + modules
- **Description:** Model edge latency/bandwidth (PCIe/DMA/MSI-X, queues), microsequence cost, and kernel partitioning; define operator coverage and quantization/calibration for analog precision (heterogeneous OpenVINO path/plugin).
- **Outputs:** E2E latency budget, supported-ops/fallback map, ICD/plugin requirements
- **Exit criterion:** Level 1→2 OpenCL path and OpenVINO demo (C/D) viable in functional simulation

### S4 — Reliability, variability, and yield (Simulation (now))
- **Candidates:** H3,G2,G3 (2.5D) and H1,H4 (3D)
- **Description:** Monte Carlo of process variations (n, d, coupling, phase, thermal), drift, endurance/retention, ECC/RAS, and redundancy; estimate functional yield vs overhead (manufacturable handicap).
- **Outputs:** performance distributions, failure rates, calibration/RAS policies
- **Exit criterion:** Modeled yield acceptable for a lab prototype and improvement path defined

### E1 — Cells and materials (proof of concept) (Experiments (later))
- **Candidates:** G1→B3/A1→G2/G3
- **Description:** Characterize unit elements: λ/4n membranes (G1), EO tuning (G2), PCM switching/write and retention (A1/G3), WDM rings (B3), losses, and thermal stability.
- **Outputs:** n, Δn, IL, ER, speed, energy, cycles, retention, thermal dependence
- **Exit criterion:** Measured parameters within ranges used in S1-S4 or updated model

### E2 — 2.5D integration and thermal control (Experiments (later))
- **Candidates:** H3, G3
- **Description:** Sub-module prototype (e.g. H3 or G3) with thermal/EO actuators, sensing, and OMCC sequencing; validate 300C/68C isolation, calibration, and basic RAS.
- **Outputs:** measured thermal maps, stability, eye/SNR, consumption, repeatability
- **Exit criterion:** Stable operation under defined write/reconfiguration profiles

### E3 — Electronic edge and system link (Experiments (later))
- **Candidates:** Common platform
- **Description:** PCIe/DMA/MSI-X bring-up on FPGA, E/O-O/E chain, E2E latency, and kernel demo (GEMM/conv) with runtime; test heterogeneous OpenVINO path.
- **Outputs:** link up, measured throughput/latency, functional accuracy vs reference
- **Exit criterion:** Correct end-to-end execution with telemetry and reported metrics

### E4 — Integrated module and 3D scaling (Experiments (later))
- **Candidates:** H3/G3 → H1/H4
- **Description:** Integration of the selected candidate (H3/G3 and, if applicable, H1/H4) into a module with packaging/thermal management; evaluation of performance, density, and reliability at scale.
- **Outputs:** TOPS/W, capacity, long-term stability, yield
- **Exit criterion:** Demonstrated feasibility for the target class (edge/ws) with reproducible data

## 4. Recommended sequence

1. **H3** as the lowest-risk path to close S1–S4 and E1–E3 (passives + ref A1, bounded thermal control).
2. **G3/G2** in parallel to mature NV+tuning memory and the high-speed EO path (EO/RF dependencies isolated modularly).
3. **H1/H4** after validating 3D thermal behavior, yield, and packaging (3D thermal and alignment simulation as a precondition for E4).
4. Keep a common interface (optical/electrical/thermal/OMCC) and modular repos/candidates to isolate blocks.

## 5. Assumptions and limitations

- Conceptual consolidation based on existing outputs (objective, manufacturable, P1-P3, system); not measurements or a fabrication-ready design.
- Axis scores (0-1) are heuristic and must be recalibrated with simulation/experiment results.
- Feasible thermal control (PCM ~300C, VO2 <68C, spreading/TEC, OMCC sequencing) is an enabling condition.
- OpenCL/OpenVINO compatibility depends on runtime/compiler/ICD maturity and analog precision; PCIe/OpenCL/OpenVINO are nominative.
