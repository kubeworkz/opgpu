# Article B (draft): Parametric simulation of phase-interferometric readout and SNR budget for multilevel optical memory

**Type:** device/readout simulation (first-order model, no prototype).  
**Own contribution:** parametric analysis of `Δφ`, quantization margins, and a simplified phase-noise budget under different power/bandwidth regimes and effective geometry.

## Abstract
We study readout by phase in an equivalent interferometric scheme by simulation, where the effective phase change is modeled as `Δφ = (2π/λ)·Γ·Δn·L`. For a set of readout channels and discrete levels, we evaluate the phase steps per level, robustness against additive noise and calibration mismatch, and a simplified SNR budget (shot noise and thermo-optic drift) as a function of optical power and bandwidth. The results bound operating margins in parametric scenarios and highlight the need for complete physical budgets for system predictions.

## 1. Introduction
- Phase readout in integrated interferometers as a transduction mechanism for effective index changes.
- Scope: parametric simulation; no measurements are reported.

## 2. Phase and readout model
- `Δφ_i(λ_j,L,Γ,Δn_i) = (2π/λ_j)·Γ·Δn_i·L` (effective approximation).
- Step per level: `Δφ_i/(L-1)` for `L` levels; quantization margin ≈ half a step.
- Readout and decoding matrix (summary) with effective leakage terms.

## 3. Methods
- Sweeps of L, Γ, Δn scale, and effective crosstalk.
- Monte Carlo for Gaussian phase noise and relative calibration error.
- SNR budget: `σ_shot ≈ 1/sqrt(N_ph)` (simplified), thermo-optic drift `σ_th ~ (2π/λ)·Γ·(dn/dT)·ΔT·L`, `σ_total = sqrt(σ_shot^2 + σ_th^2)`.
- Code/data: `../../mzi_sim.py`, `../../sensitivity.py`, `../../snr_budget.py`, `../../outputs/mzi_*`, `../../outputs/sensitivity_*`, `../../outputs/snr_budget.*`, `../../figures/*.png`.

## 4. Results
- Base case (L=100 µm, Γ=0.35, Δn assumptions): steps ~2.6–3.0 rad/level per channel.
- Sensitivity: the mean step varies ~0.20–12.02 rad in the design sweep; decoding margins depend critically on these parameters.
- SNR budget (simplified model): 48 scenarios evaluated; feasibility conditioned on visibility, RIN, NEP, and thermal-control assumptions not included.

## 5. Discussion
- Difference between ideal phase margins and practical limitations (losses, visibility, 1/f noise, electronic quantization, drift).
- Requirements for future validation: electromagnetic simulation and experimental characterization.

## 6. Conclusions
- Phase readout can offer wide margins in certain parametric regimes, but system feasibility requires more complete noise and manufacturing models.

## Availability and declarations
- See `../../README.md`, `../../CITATION.cff`. Declare conflicts, funding, and tool use per editorial policy.
