# Changelog

## [Unreleased] - Repository translated to English (2026-12-25)
### Changed
- Translated the repository to English: root documents, `hardware/`, `candidates/`, `articles/`, wiki pages, artifacts, code comments/strings, and generated `outputs/` and `figures/`. Spanish file and folder names were renamed to English with links updated.
- Kept Spanish originals of filed legal/prior-art disclosures unchanged. Added English copies as `*_EN.md` (disclosures, `PUBLIC_DOMAIN_DEDICATION_EN.md`, `LEGAL_REVIEW_AND_DEFENSIVE_PUBLICATION_EN.md`) and English renderings of archived Spanish binaries in `docs/en/`.
- Fixed mojibake encoding in eight files.
### Added
- Translation tooling: `TRANSLATION_PLAN_EN.md`, `docs/GLOSSARY_EN.md`, `tools/check_spanish.py`, `tools/snapshot_baseline.py`, and `baseline/phase0/manifest.json`.
- Self-checking RTL testbenches for the ODD controller v1/v2 and thermal compensation (`rtl/tb_opgpu_odd_controller.v`, `rtl/tb_opgpu_odd_controller_v2.v`, `rtl/tb_opgpu_thermal_comp.v`) and `tools/run_rtl_tests.py`, which compiles and runs all three in a temporary folder and exits nonzero on failure.
### Fixed
- Added the missing `` `timescale 1ns / 1ps `` directive to `rtl/opgpu_odd_controller.v`, `rtl/opgpu_odd_controller_v2.v`, `rtl/opgpu_thermal_comp.v`, and `rtl/tb_opgpu_odd_controller_v2.v`.
- `rtl/opgpu_thermal_comp.v`: clamp the shifted Q4.28 sum to the signed 16-bit Q2.14 range (+32767 to -32768) instead of wrapping; added positive and negative overflow tests to `rtl/tb_opgpu_thermal_comp.v`.
### Notes
- Numeric values in `outputs/` were checked against the Phase 0 baseline: no numeric changes (floating-point differences of about 1e-11 or less come from the local NumPy/BLAS build and were present before translation).

## [v0.8.6-research] - R&D: exhausting advances with available resources (2026-11-18)
### Added
- `MAX_ADVANCE_STATUS.md`: consolidated synthesis of the maximum advance reachable in simulation/R&D with available resources, S1–S4/extension results, recommendations, external blockers, and reference artifacts.
### Changed
- `model_s4_cost_overhead.py` and `outputs/s4_cost_overhead.*`, `figures/s4_cost_overhead.png`: added **G2 (EO-tuned)** to cost/overhead and effective capacity; updated conclusions.
- `model_duty_throughput_endurance.py` and `outputs/duty_throughput_endurance.*`, `figures/duty_throughput_endurance.png`: refined co-optimization with **weight-stationary mapping** (rewrite fraction per event/pattern) for a more realistic endurance estimate.
- Regenerated with G2 and refinements: `outputs/architecture_operating_envelope.*`, `outputs/pareto_multiobjective.*`, `outputs/power_energy_budget.*`, `outputs/architecture_variant_tests.*` and associated figures (V3 G2 passes the full suite 16/0).

## [v0.8.5-research] - R&D: remaining simulations with reference parameters and realistic policies (2026-11-17)
### Added
- `data/reference_params_supplement.json`: conceptual reference parameters obtained/investigated (Sb₂S₃ PCM, thermo-optic drift of rings, analog precision, OpenVINO graph profiles) to fill missing inputs.
- `model_openvino_realistic_traces.py` and `outputs/openvino_realistic_traces.*`, `figures/openvino_realistic_traces.png`: ResNet50/BERT/MLP/ViT traces with A–D partitioning/fallback and memory policies (host staging, resident weights, tiling/reuse, on-device pipeline).
- `model_thermal_drift_stability.py` and `outputs/thermal_drift_stability.*`, `figures/thermal_drift_stability.png`: transient thermal drift and resonance stability (sensitivity ~80 pm/K, tuning nm/mW) with control strategies.
- `model_laser_eo_ber_sensitivity.py` and `outputs/laser_eo_ber_sensitivity.*`, `figures/laser_eo_sensitivity.png`: laser power/ER/bias sweeps coupled to BER and proxy accuracy.
- `model_duty_throughput_endurance.py` and `outputs/duty_throughput_endurance.*`, `figures/duty_throughput_endurance.png`: duty↔throughput↔endurance co-optimization per profile and load pattern.

## [v0.8.4-research] - R&D: extended simulations and architecture variant tests (2026-11-17)
### Added
- `model_s3_runtime_traces.py` and `outputs/s3_runtime_traces.*`, `figures/s3_runtime_traces.png`: functional runtime simulation on representative traces (CNN/MLP/Transformer) with A–D partitioning/fallback, H2D/D2H copies, and queue/batching/DMA scheduling.
- `model_accuracy_quantization.py` and `outputs/accuracy_quantization.*`, `figures/accuracy_quant_*.png`: analog accuracy proxy + quantization (INT4/6/8, calibration) coupled to S1 margins and S4 statistics.
- `model_reliability_endurance_duty.py` and `outputs/reliability_endurance_duty.*`, `figures/reliability_endurance_duty.png`: endurance/retention projection under S1 thermal duty limits (write-rate/reconfiguration).
- `model_pareto_multiobjective.py` and `outputs/pareto_multiobjective.*`, `figures/pareto_{edge,ws,dc}.png`: multi-objective Pareto selection (cost/TOPS/W/retention/area) per profile.
- `model_power_energy.py` and `outputs/power_energy_budget.*`, `figures/power_{edge,ws,dc}.png`: power/energy budget per profile and mode (proxy, with S4 overheads and fixed E/O/PCIe/control overheads).
- `test_architecture_variants.py` and `outputs/architecture_variant_tests.*`: conceptual tests for suggested architecture variants (V1 H3 base, V2 G3 BW+NV, V3 G2 dynamic EO, V4 H1 3D, V5 H4 3D, V6 common platform).

## [v0.8.3-research] - R&D: S1 layout/duty refinement, S4 cost, and E1 preparation (2026-11-17)
### Added
- `model_s4_cost_overhead.py` and outputs `outputs/s4_cost_overhead.{md,csv,json}`, `figures/s4_cost_overhead.png`: conceptual quantification of redundancy/remapping overhead (area, energy, latency, effective capacity) for optimized H3/G3/H1/H4 configurations.
- `E1_MEASUREMENT_MATRIX.md`: matrix of measurable parameters, test conditions, and recalibration mapping for candidates (E1→E2 preparation).
- `outputs/s1_layout_duty.{md,csv}`, `figures/s1_layout_duty.png`: transient layout/duty-aware sweep (conceptual) for PCM candidates in S1.
### Changed
- `model_s1_link_thermal.py` and `outputs/s1_link_thermal.*`: extension with duty cycle/layout sweep and transient factors to estimate VO₂ thermal margins and maximum feasible duty per candidate/layout (guide for OMCC sequencing; 3D FEM still required).
- `FEASIBILITY_SIMULATION_ROADMAP.md`: updated references to S1 (layout/duty), S4 (cost/overhead), and E1 preparation.

## [v0.8.1-research] - R&D: S1/S2 simulation progress (2026-11-17)
### Added
- `model_s2_system_profiles.py` and outputs `outputs/s2_system_profiles.{md,csv,json}`, `figures/s2_system_profiles.png`: S2 performance profiles (edge/workstation/datacenter) for GPU/NPU/TPU modes with M0–M3/OMCC+P1, queues, batching, and goal compliance.
### Changed
- `model_s1_link_thermal.py` and `outputs/s1_link_thermal.*`: parametric thermal recalibration for PCM candidates (H3, G3, H1, H4) via OMCC sequencing, isolation, spreading/TEC/manifold (viable nominal margins; worst cases improved, 3D FEM still required for closure).
- `FEASIBILITY_SIMULATION_ROADMAP.md`: updated references to S1/S2 artifacts.

## [v0.8.0-research] - Family combinations and Open Hardware/FTO strategy (2026-11-17)
### Added
- `hardware/family-combinations-openhw.md`: candidate **H1–H5** combinations across families A–G (Membrane-Brush NV, RT Membrane-WDM, Open WDM-PCM, Volumetric Tensor Membrane, Dense Resonant Stack) with price/feasibility/speed/reliability/dimensions/capacity profiles and an **open hardware/free** publication strategy that minimizes infringement risks (copyright, patents/FTO, licenses, defensive publication).
- `hardware/optical-memory-hierarchy-l1l2l3.md`: analysis of the **RAM/L3/L2/L1/registers** hierarchy in OPGPU, clarification of "optical capacitor", and mapping of resonant cavities, micro-rings, and F–P membranes (temporal light retention) together with PCM/VO₂/photochromics (state memory) and OMCC management.
- `hardware/min-dimensions-analysis.md` and `model_min_dimensions.py`: minimum theoretical dimensions per proposal (A1, B3, G1–G3, H3, H1, H4) considering confinement/interference ($\lambda/2n$, $\lambda/4n$, phase length), light-compound behavior, and **failure handicap** (performance guardband, alignment, redundancy/spares, thermal/optical crosstalk guards, ECC), with outputs `outputs/min_dimensions.*`.
- `hardware/manufacturable-dimensions-and-ai-accelerators.md`, `model_manufacturable_dimensions.py`: **manufacturable** dimensions with feasible thermal control and OPGPU module estimates, plus scale comparison with current **NPU/TPU/GPU** for advanced AI (`outputs/manufacturable_dimensions.*`, `outputs/ai_module_size_estimates.csv`).
- `hardware/current-strategies-schematics-and-instructions.md`: integrator schematics and instructions for current strategies (A–G, H1–H5, prioritization H3/G2/G3/H1/H4), manufacturable/thermal dimensions, M0–M3/OMCC hierarchy, and modular interfaces for C&D isolation.
- `hardware/pcie-bridge-opencl-openvino.md`: design of **PCIe compatibility electronics** (EP/DMA/BAR/CSRs, E/O-O/E chain, power/SI-PI/thermal), software stack (KMD/ICD/compiler), and **OpenCL** and **OpenVINO** compatibility path (native plugin, via OpenCL backend, heterogeneous/fallback).
- `PUBLIC_DOMAIN_DEDICATION.md`: document to make the original works available to everyone in the **public domain** (via **CC0 1.0**, as far as the law permits), with a review of the current license situation, limitations (patents/FTO, trademarks, third parties, moral rights), needed adjustments, and a transition checklist (monorepo and `candidates/`).
- `FEASIBILITY_SIMULATION_ROADMAP.md` and `model_feasibility_roadmap.py`: feasibility roadmap **simulation first (S1–S4) and experiments after (E1–E4)** for prioritized candidates (H3, G2, G3, H1, H4), with a consolidated scorecard (optics, M0–M3 memory, thermal/control, manufacturability, yield/3D, PCIe/OpenCL/OpenVINO, cost/access, FTO/modularity), recommended sequence, and outputs `outputs/feasibility_roadmap.*` and `figures/feasibility_scorecard_{axes,overall}.png`.
- S1/S3/S4 progress simulations: `model_s1_link_thermal.py` (`outputs/s1_link_thermal.*`, `figures/s1_link_thermal_margins.png`), `model_s3_pcie_openvino.py` (`outputs/s3_pcie_openvino.*`, `outputs/s3_pcie_latency.csv`, `figures/s3_pcie_latency_gen4x8.png`), `model_s4_variability_yield.py` (`outputs/s4_variability_yield.*`, `figures/s4_variability_yield.png`).
- `model_families_development.py`: extension to **19 variants** including H1–H5; regenerated outputs `outputs/families_dev_comparison.{md,csv,json}` and `figures/families_dev_{axes,speed_cost,reliability_feasibility,capacity_speed}.png`.
- `objective_combo_analysis.py`: objective re-analysis of combinations/variants (derived metrics per mm²/cm³ and $/k, throughput scenario simulation: static inference, dynamic reconfiguration, memory/BW-limited, Monte Carlo sensitivity ±30%, and Pareto fronts) with outputs `outputs/objective_combo_analysis.*` and `figures/objective_*`.
- `CANDIDATE_REPOS_STRATEGY.md` and `candidates/` (H3, G2, G3, H1, H4): independent prioritized candidates/repositories (staging) for C&D isolation.
### Changed
- `hardware/*` (families A–G, combinations H1–H5, schematics and instructions, M0–M3/OMCC hierarchy, P1–P3, OpenCL/PCIe-OpenVINO, dimensions/feasibility) and `README.md`: updated to current strategies (v0.8) and marked with **public-domain goal (CC0 1.0) and defensive disclosure/prior art** (universal free use; make third-party registration harder, without absolute guarantee), keeping the current-license notice and transition per `PUBLIC_DOMAIN_DEDICATION.md`.
- `candidates/H3,G2,G3,H1,H4` (README, IP_AND_OPEN_HW, NOTICE): all prioritized strategies/candidates uploaded and marked with public-domain goal (CC0 1.0) and defensive publication for universal free use.

## [v0.7.1-research] - Family development comparison (price, feasibility, speed, reliability, dimensions, capacity) (2026-11-17)
### Added
- `model_families_development.py`: extended conceptual comparison of variants (A–G, 14) by **price**, **feasibility**, **speed**, **reliability**, **dimensions**, and **capacity** (TOPS compute, effective memory/weights, and bandwidth), with rankings and recommendations by priority.
- **Family G (stacked thin-film membranes / Fabry–Pérot):** constructive/destructive interference by optical thickness $n d$ and $\lambda$ (similar to soap film/Young's experiment) applied to cores/bristles for high volumetric density and vertical WDM; variants **G2** (fast EO tuning) and **G3** (PCM+EO hybrid) included in the comparison.
- Regenerated outputs: `outputs/families_dev_comparison.{md,csv,json}` and `figures/families_dev_{axes,speed_cost,reliability_feasibility,capacity_speed}.png`.
### Changed
- `hardware/families-and-variants.md`: **capacity** axis, family/variants **G** and **OPGPU-Membrane**, quantitative development comparison section, and reference to `families_dev_*` outputs.
- `README.md`: reference to `model_families_development.py` and multi-axis family comparisons.

## [v0.7.0-research] - Fast optical families and variants (2026-11-17)
### Added
- `hardware/families-and-variants.md`: families A–F (interferometric, resonant/BIC, electro-optic, plasmonic/ENZ, all-optical nonlinear, diffractive) and reference variants, with emphasis on fast response and additive/destructive interference.
- `model_families_comparison.py`: conceptual comparison (latency, reconfiguration, energy, IL, non-volatility, maturity) with outputs `outputs/families_comparison.*` and `figures/families_*`.

## [v0.6.0-mission] - Mission reframing and open adoption (2026-11-17)
### Added
- `MISSION_AND_ADOPTION.md`: goal aimed at enabling third parties with capacity/capital to implement and fabricate from the open proposals and data, promoting competition and accessibility through open licensing (no price fixing by license).
### Changed
- `README.md`: updated to reflect the open reference design approach and link to the adoption strategy.

## [v0.5.4-research] - P3 variability, 4b/5b mode, and M2 refresh (2026-11-17)
### Added
- `hardware/p3-modeling-data.md` and `model_variability_p3.py`: spatial variability modeling, comparison of 4b/5b modes, and M2 (VO₂) refresh policy with outputs `outputs/p3_*` and `figures/p3_*`.
- System configuration `*-OMCC-P3-4b` in `simulate_opgpu_system.py` (robust 4b mode, M2 refresh, RAS) with updated comparative results in `outputs/opgpu_system_*`.

## [v0.5.3-research] - P2 reliability and RAS system profile (2026-11-17)
### Added
- `hardware/p2-modeling-data.md` and `model_reliability_p2.py`: reliability modeling (read noise/SER/effective bits, endurance and retention per M0–M3 material) with outputs `outputs/reliability_*` and `figures/reliability_*`.
- System configuration `*-OMCC-P2-RAS` in `simulate_opgpu_system.py` (more verification/arbitration, reliability margin) with updated comparative results in `outputs/opgpu_system_*`.

## [v0.5.2-research] - P1 integration in system simulation (2026-11-17)
### Added
- Integration of P1-calibrated parameters (multilevel PCM/IL/energy, thermal margins, and write serialization) in `simulate_opgpu_system.py`, with comparative configurations `*-OMCC-P1` and updated results in `outputs/opgpu_system_*` and `figures/opgpu_system_*`.
- Performance/energy profile under thermally aware operation (OMCC + M1 persistence + PCM calibration), used as sizing backing.

## [v0.5.1-research] - P1 modeling with backing data (2026-11-17)
### Added
- `hardware/p1-modeling-data.md`: results and analysis of P1 modeling (segmented/tapered multilevel Sb₂S₃ PCM and transient thermal/crosstalk 68 °C/300 °C in brush array).
- `model_pcm_multilevel.py`: multilevel PCM cell model (phase, IL, 5-bit levels, assumptions) with outputs `outputs/pcm_multilevel_*` and `figures/pcm_multilevel_*`.
- `model_thermal_brush.py`: radial/axial transient thermal model (peaks, VO₂ margin, pitch sweep) with outputs `outputs/thermal_brush_*` and `figures/thermal_brush_*`.

## [v0.5.0-hardware] - OMCC coprocessor, shared optical RAM, and improvement research (2026-11-17)
### Added
- `hardware/coprocessor-and-improvements.md`: conceptual design of the **OMCC** coprocessor (Optical Memory & Control Coprocessor) with direct/shared access to optical RAM (M0–M3), memory management functions, DMA/prefetch, thermal scheduling, calibration, and RAS.
- In-depth research on improvements: multilevel PCM nanostructuring/segmentation (Sb₂S₃ and variants), VO₂ endurance/switching, spectral/WDM optimization, closed-loop calibration, bottleneck mitigation, and prioritized roadmap with references.
- Extension of `simulate_opgpu_system.py` (v0.5) to model OMCC (DMA/compute overlap, weight persistence in M1, arbitration/verification, queue impact) with updated results in `outputs/opgpu_system_*` and figures.

## [v0.4.0-hardware] - OpenCL, NPU/TPU, and system simulation (2026-11-16)
### Added
- `hardware/opencl-compatibility.md`: OpenCL compatibility model (device/compute units/queues/events), memory mapping to the optical hierarchy (M0–M3), BAR/MMIO spaces, and command flow PCIe→microsequencer→photonic plane→O/E.
- `hardware/schematics-deep-dive.md`: detailed system schematics, PCIe/transducer edge (E/O, O/E, DMA, command processor), compute tile, extruded-brush bristle/voxel, and temporal pipeline.
- `hardware/npu-tpu-extensions.md`: architecture extensions for NPU modes (inference, VO₂ activations, stationary weights) and TPU-like modes (optical systolic GEMM/matmul, tiling, and accumulation).
- `simulate_opgpu_system.py`: system simulation (PCIe/OpenCL queues, tile-based optical execution, GPU/NPU/TPU modes) with outputs `outputs/opgpu_system_*` and figures `figures/opgpu_system_*`.

## [v0.3.0-hardware] - hardware integration (2026-11-16)
### Added
- **OPGPU v0.3** open hardware concept integrated into the repository: mostly optical architecture with integrated optical memory, host coupling via PCIe (E/O–O/E transduction), and 3D "extruded brush" topology (channels per bristle, 45° reflection, addressable voxels).
- Design documentation in `hardware/open-photonic-gpu-v1.md` and `hardware/open-photonic-gpu-v1-schematic-pcie.md` (includes provenance/IP review and open-hardware publication guide).
- Explicit hardware licensing: `LICENSE-HARDWARE` (CERN-OHL-S v2) and `LICENSE-docs` (CC BY-SA 4.0) for hardware documentation, keeping Apache 2.0 for simulation code.

## [0.1.0-preprint] - 2026-11-15
### Added
- Linear model of the multiplexed photonic voxel and 4x4 response matrix with inversion decoding.
- MZI simulations (Δφ per level), noise/robustness sweeps, and extended robustness with calibration error.
- Parametric sensitivity analysis (L, Γ, Δn scale, crosstalk) and simplified SNR budget (shot + thermo-optic drift).
- Thermal/optical crosstalk models vs layer separation.
- Energy/CO2 scenarios with explicit assumptions (illustrative comparison).
- Reproducible outputs in `outputs/` and figures in `figures/`.
- Drafts/documentation: `ARTICLE1_SKELETON.md`, multi-journal strategy, informative legal/defensive guide, archiving, risk notes, and AI authorship note.
- Structure of independent drafts in `articles/A-E` (ES).

### Notes
- Simulation/scenario package; it contains no experimental results or measured performance claims.
- Material parameters and energy references must be replaced/cited from primary sources before journal submission.

## OPGPU design history (before integration into this repository)
### v0.3
- Provenance/IP review, PCIe coupling, "extruded brush" architecture (45°), voxel scalability estimate, and publication guide.

### v0.2
- Architecture aimed at mostly optical compute and memory (Sb2S3, VO2, azobenzene, spiropyran).

### v0.1
- Initial conceptual proposal and material roles.
