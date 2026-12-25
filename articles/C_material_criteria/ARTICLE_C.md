# Article C (draft): Selection criteria and spectral orthogonality of photoactive switches for multichannel optical memory (methodological framework)

**Type:** methodological / bounded literature-based review (to be completed with primary citations).  
**Own contribution:** framework of criteria and evaluation matrix to select candidate material/chromophore sets by orthogonality, effective Δn, stability, and compatibility.

## Abstract
We propose a methodological framework to evaluate sets of photoactive switches intended for conceptual multichannel storage/readout schemes. The framework considers: spectral activation and readout windows, effective refractive index change, thermal stability, fatigue, kinetics, and integration compatibility. A table of parameters **for simulation work** (not experimental) is included and must be replaced by values reported in cited literature. The goal is to standardize comparison criteria and make uncertainties explicit, without claiming a specific material or set as a validated invention.

## 1. Introduction
- Importance of spectral orthogonality and stability to reduce crosstalk in multichannel systems.
- Scope: selection and evaluation criteria; no new synthesis or measurements are presented.

## 2. Evaluation criteria
- **Spectral orthogonality:** separation between write/erase/read bands; overlap and risk of parasitic activation.
- **Optical response:** effective Δn(λ), linearity, dynamic range, and achievable levels.
- **Stability and reliability:** thermal half-life, photo-fatigue, cycle repeatability.
- **Integration:** compatibility with matrix/waveguide, process temperature, uniformity.
- **Safety and availability:** practical and handling considerations per data sheets and applicable regulations (to be documented with sources).

## 3. Proposed methodology
- Multicriteria decision matrix (weights defined by application) and sensitivity analysis to parameter uncertainty.
- Documentation rules: each parameter accompanied by source, measurement conditions, and reported variability range.

## 4. Illustrative set for simulation (to be replaced by cited literature)
- Use `../../outputs/compounds.csv` and `../../compounds.py` **only as a parametric example**. In the submission version: replace with a table with primary references per material/family, conditions (matrix, wavelength, temperature), and reported values.

## 5. Discussion
- Risks of inferring orthogonality from nominal values without full spectra.
- Need to standardize metrics (Δn, t1/2, cycles) for comparability.

## 6. Conclusions
- An explicit framework of criteria and source traceability supports rigorous comparisons and avoids overinterpretation of simulation parameters.

## Mandatory pending work for submission
- Complete the literature search and primary citations; adjust or remove any unsupported value.
- Declare conflicts, funding, and review method.
