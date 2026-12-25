# Skeleton draft — Article 1 (theory + simulations)

> **Status:** draft generated from repository simulations. Numerical values marked as *simulation assumption* must be replaced by cited literature values or experimental measurements before submission.

## Tentative title
**Wavelength-multiplexed optical memory in a single voxel using orthogonal photoswitches and phase readout: theoretical model and simulation**

## Abstract (draft)
We propose a multibit-per-voxel optical memory architecture based on the linear superposition of refractive index changes induced by four wavelength-orthogonal photoswitches, with interferometric phase readout. We model the voxel state as a vector `c ∈ [0,1]^4` with `Δn_i = c_i Δn_i,max` and `Δn_total = Σ c_i Δn_i,max`, and define a 4×4 response matrix `A` that maps states to phase readings, allowing decoding by inversion/calibration. Using Python simulations we show: (i) 4 discrete levels per material (8 bits/voxel) with phase steps on the order of ~2.6–3.0 rad per level under design assumptions (L=100 µm, Γ=0.35), (ii) ideal decoding of 100% of the 256 states in the linear noiseless regime and robustness analysis against noise and calibration error, and (iii) first-order estimates of thermal/optical crosstalk suggesting layer spacing ≥ ~4 µm in the simulated scenario. We include a sustainability discussion with energy-efficiency scenarios for inference and an open-access ethics statement (defensive publication).

## 1. Introduction
- Context: energy consumption of AI/datacenters and the need for more efficient compute/memory.
- Motivation: photonics, weight non-volatility, spectral multiplexing for density.
- Contribution: linear model, readout matrix, MZI simulation, crosstalk, candidate compound table.
- Scope: theoretical/simulated work (no own experimental data).

## 2. Model
### 2.1 Linear superposition
- `Δn_i = c_i · Δn_i,max`, `c_i ∈ {0, 1/(L-1), ..., 1}` for `L=4` levels.
- `Δn_total = Σ_i c_i · Δn_i,max` (effective aggregate) and response per readout channel.
- Limitations of the linear regime: saturation, real spectral dependence of `Δn(λ)`, thermal effects.

### 2.2 Response matrix and decoding
- Differential readout: `y = A c + e`, with `A_{ji} ≈ (2π/λ_{r,j}) Γ Δn_i,max L` (dominant diagonal) + leakage terms.
- Inversion: `ĉ = A⁻¹ y`, quantization to the nearest discrete level.
- Proposed experimental calibration to obtain the real `A`.

## 3. Candidate materials (simulation)
Use the table generated in `outputs/compounds.csv`.

| Material | Write (nm) | Erase (nm) | Read (nm) | Δn_max (sim.) | Thermal t1/2 (s) |
|---|---:|---:|---:|---:|---:|
| DTE (M1) | 313 | 530 | 1550 | +0.060 | 1e7 |
| Azobenzene (M2) | 365 | 450 | 1310 | -0.050 | 1e5 |
| Spiropyran (M3) | 405 | 590 | 980 | +0.040 | 5e4 |
| DASA (M4) | 660 | 700 | 850 | -0.030 | 2e4 |

*Note: simulation values; replace with cited/measured data.*

## 4. MZI simulation and capacity
- Parameters: `L=100 µm`, `Γ=0.35`, 4 readout channels.
- Result: 8 bits/voxel, `cond(A)=1.196`, 256/256 states decoded without noise.
- Figures: `figures/mzi_phase_per_level.png`, matrix `outputs/response_matrix_A.csv`.
- Noise analysis: `figures/noise_robustness.png`, `outputs/noise_sweep.csv`.
- Extended robustness (calibration + noise): `outputs/robustness_calibration_sweep.csv`.

## 5. Thermal and optical crosstalk
- Thermal model: effective 1D diffusion, threshold `ΔT=5 K` → minimum distance ~4.11 µm (scenario).
- Optical model: phenomenological spectral/geometric isolation.
- Figures: `figures/thermal_crosstalk.png`, `figures/optical_crosstalk.png`.
- Initial design recommendation: layer separation ≥ ~4–5 µm with margin (to be validated).

## 6. Sustainability and efficiency discussion (scenarios)
- Reference scenario and scaling by efficiency (TOPS/W): `outputs/sustainability_scenarios.csv/.json`.
- Qualitative argument: weight non-volatility (zero state-retention power) and higher density per voxel can reduce data movement and device count for the same task; final quantification requires a complete prototype/system.
- Include explicit assumptions: utilization, PUE, grid mix, ADC/DAC/control/host overhead, fabrication impact.

## 7. Ethics, open access, and defensive publication (draft)
> This work is published with the goal of promoting open research in efficient photonic computing/memory. The authors plan to release the simulation code, procedures, and (in later stages) hardware designs under open licenses (e.g. CERN-OHL-S for hardware, Apache 2.0/MIT for software, CC BY for documentation), with low-cost versions for educational purposes when technically viable. This manuscript is intended as a defensive publication to keep the described architecture and method in the public domain of prior art, with no declared intent to exclude through patents on the results presented here. Assumptions and limitations are reported to avoid over-interpreting unmeasured scenarios.

## 8. Limitations and future work
- Real spectral validation and orthogonality of 4 compounds.
- Measurement of `Δn(λ)`, linearity, fatigue, speed, and thermal stability.
- Experimental calibration of `A`, real source/detector noise, thermal drift.
- 3D electromagnetic simulation (Meep/Lumerical/COMSOL) and prototype.
- Full-system energy model.

## Availability
- Simulation code and outputs: folder `articulo1_memoria_fotonica_sim/`.
- Reproducibility: run `py -3 run_simulations.py`.

## References (to complete)
- Irie et al. (diarylethenes, Δn/stability) — complete citation.
- Hecht/Bandara et al. (azobenzenes) — complete citation.
- Klajn et al. (spiropyrans) — complete citation.
- Read de Alaniz et al. / DASA works — complete citation.
- GPU/datacenter consumption and carbon footprint reports — complete citation.
- Photonic memory/computing and MZI weight-bank works — complete citation.
