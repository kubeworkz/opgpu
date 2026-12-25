# Analysis: linear model validity and temperature dependence

## 1. Does the linear model work, or is nonlinearity required?

**Conclusion:** the linear model is a useful first-order approximation, but **it must not be assumed universally**. In real photosensitive materials it is plausible to find saturation/nonlinearity in the control/state → effective Δn relation, plus hysteresis, fatigue, or spectral dependence.

Comparison (decoder assuming linearity vs illustrative nonlinear effective response):

| Effective response | Decoder assumption | Word accuracy | SER | State MSE |
|---|---|---:|---:|---:|
| linear | linear | 1.000 | 0.000 | 0.0000 |
| saturating_k2 | linear | 0.058 | 0.512 | 0.0894 |
| logistic_s6 | linear | 1.000 | 0.000 | 0.0159 |
| saturating_k2 | calibrated_nonlinear_inverse | 1.000 | 0.000 | 0.0000 |
| logistic_s6 | calibrated_nonlinear_inverse | 1.000 | 0.000 | 0.0000 |

Implication: if the real response is nonlinear and the decoder uses the linear model without calibration, quantization/decoding errors appear. With **calibration and nonlinear inverse** (characterized mapping), performance can be recovered as long as the response is monotonic and stable.

**Recommendation:** measure/fit `Δn_eff(c, λ, T, history)`; use a LUT or calibrated inverse model per channel/material; verify linearity over operating ranges.

## 2. Must temperature be considered?

**Conclusion: yes.** Temperature affects at least (i) the **read phase** via the thermo-optic effect (drift) and (ii) **retention/state** via thermal kinetics (back-reaction).

- Thermo-optic drift (model, dn/dT=1e-05/K, L=100 µm, Γ=0.35): to keep drift ≤ 10% of the half-step, the worst case across channels requires temperature stability better than about **50.00 K** (see `temperature_stability_budget.csv`).
- Retention (illustrative Arrhenius, assumed Ea): half-life decreases rapidly as T increases; real values depend on the material/matrix and must be measured (see `temperature_retention_arrhenius.csv`, `figures/thermal_retention_arrhenius.png`).

**Recommendation:** thermal control/stabilization or readout compensation; temperature-dependent calibration; characterization of dn/dT and kinetics (Ea, rates) per compound.

## Artifacts
- `outputs/nonlinear_model_comparison.csv`
- `outputs/temperature_thermo_optic.csv`, `outputs/temperature_retention_arrhenius.csv`, `outputs/temperature_stability_budget.csv`
- `outputs/nonlinear_temperature_summary.json`
- `figures/nonlinear_response_curves.png`, `figures/thermo_optic_drift.png`, `figures/thermal_retention_arrhenius.png`
