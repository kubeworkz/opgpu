# Article A (draft): Mathematical model of multilevel optical memory by linear superposition and matrix decoding

**Type:** theoretical/numerical simulation (no experimental data).  
**Own contribution:** parametric formulation `y = A c + e`, conditioning analysis, discrete capacity, and numerical sensitivity of decoding.

## Abstract
We present a mathematical model for an optical memory voxel with `M` materials and `L` discrete levels per material, where the state is represented as `c ∈ [0,1]^M`. Under a linear regime, the readout response is modeled as `y = A c + e`, with `A ∈ R^{M×M}` depending on effective physical parameters. We analyze the invertibility/conditioning of `A`, state quantization, and the sensitivity of decoding error to perturbations (noise and calibration error). Reproducible simulation results illustrate a capacity of `M·log2(L)` bits/voxel and numerical conditions for stable recovery.

## 1. Introduction
- General motivation: multilevel encoding and multichannel readout as a linear estimation problem.
- Scope boundary: no fabricated device is proposed and no experimental metrics are claimed.

## 2. Model
- State: `c_i ∈ {0, 1/(L-1), ..., 1}`.
- Superposition: `Δn_i = c_i · Δn_i,max` (effective parameter) and linear readout `y = A c + e`.
- Matrix `A`: dominant diagonal terms and off-diagonal terms as effective leakage/crosstalk.
- Decoding: `ĉ = argmin ||Ac - y||` (in the square case, `A^{-1}y`) + quantization to the nearest level.

## 3. Numerical methods (reproducible)
- State enumeration/sampling, linear inversion, quantization.
- Metrics: word accuracy, symbol error rate, condition number `cond(A)`.
- Sensitivity: relative perturbations in `A` and additive Gaussian noise in `y`.
- Code/data: `../../model.py`, `../../sensitivity.py`, `../../outputs/sensitivity_*`, `../../outputs/response_matrix_A.csv`.

## 4. Results (from the package)
- Base case (M=4, L=4): 256 states, `cond(A)=1.196` (base scenario), 100% ideal decoding without noise.
- Parametric sweeps: 60 design points and 30 crosstalk/noise points show margin dependence on the effective step (function of equivalent physical parameters).
- Report own tables/figures derived from `outputs/sensitivity_*` and conditioning analysis.

## 5. Discussion and limitations
- Validity of the linear regime, nonlinearities/saturation, model errors, and the need for experimental calibration in real systems.
- Theoretical capacity does not imply physical feasibility without parameter validation.

## 6. Conclusions
- The matrix framework provides a transparent basis to evaluate capacity and numerical readout requirements for multilevel readout under explicit assumptions.

## Availability
- Simulations and data: project repository (see `../../README.md`, `../../CITATION.cff`).

## Declarations
- Conflicts of interest: declare those that apply.
- Funding: declare if applicable.
- Use of tools: describe any computational/AI assistance per editorial policy.
