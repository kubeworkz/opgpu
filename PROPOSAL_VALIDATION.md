# Proposal validation and literature evidence (support/refutation)

> **Scope:** technical evaluation of the proposed strategy based on the models/simulations in this repository and established scientific literature. It is not experimental proof or a guarantee of device viability. The cited references are widely known; **verify DOI, figures, and conditions in the original sources** before using them in manuscripts.

## 1. Summary of the evaluated proposal

Strategy: multilevel optical memory in one voxel through **wavelength-division multiplexing** of 4 photoswitches (treating states/conformers as species with distinct spectra), effective-index model `Δn_i = c_i·Δn_{i,max}` and `y = A c + e` with interferometric phase readout and matrix inversion, scalable in levels/bits, with crosstalk and temperature/non-linearity analysis and open/defensive publication.

## 2. Technical validation with the repository results

| Proposal element | What the models/simulations show | Status (under assumptions) | Risks / conditions |
|---|---|---|---|
| Linear superposition `Δn_total = Σ c_i Δn_{i,max}` | Mathematically consistent; matrix `A` well conditioned in the base scenario (`cond≈1.196`), 256/256 states decodable without noise. | **Valid as a first approximation** | Requires a regime without saturation and with stable response; real Δn depends on λ, matrix, and degree of conversion. |
| Phase readout and inversion `c = A^{-1}y` | Phase steps ~2.6–3.0 rad/level (base case) give wide margins; MC with uncertainty keeps high accuracy in that regime. | **Valid if Δn·L·Γ and calibration are achieved** | Sensitive to drops in Δn/L/Γ, real noise (RIN/NEP/visibility), drift, and calibration error; experimental calibration of `A` is key. |
| Spectral orthogonality / low crosstalk (Beer-Lambert in the mixture) | Spectral model with 2 states/conformers per material: average write selectivity ~0.792 and non-zero parasitic/read absorption (e.g. max ~7.8e-2 in the evaluated cases, illustrative). | **Partial / conditional** | Real orthogonality depends on measured `ε_{i,s}(λ,T)`, absorption tails, concentrations, and quantum yields; without real data, low crosstalk is not guaranteed. |
| Multilevel (4 levels, 8 bits/voxel) and scaling | Level scaling shows margin drop (degree 4→8→16 reduces the half-step margin and requires lower σ; e.g. σ_3σ ~0.467, 0.200, 0.093 rad). | **Feasible in principle, demanding when scaling** | More levels increase SNR, linearity, and thermal-control requirements. |
| Non-linear response | Fits and comparison: saturating response + linear decoder degrades severely (accuracy ~0.058 in the test), recoverable with a non-linear inverse/calibration; polynomial fit with T suggests degree ~4 (BIC/RMSE) and T-dependent coefficients. | **Pure linear is not enough in general** | Characterization of `Δn_eff(c,λ,T,history)` and calibration (LUT/inverse) are needed. |
| Temperature influence | Thermo-optic drift (model) consumes phase margin; Arrhenius-type kinetics show a strong drop in retention with T (e.g. factors ×8.14 at +20 K, ×51.5 at +40 K, ×264 at +60 K, illustrative). | **Must be included** | Real `dn/dT`, Ea, and rates are specific to material/matrix; requires thermal management/compensation and T calibration. |
| Thermal/optical crosstalk and array scaling | Thermal separation ≥~4.11 µm (1D model); aggregate crosstalk in the array grows with neighbors (proxy margin decreases). | **Qualitatively reasonable** | First-order models; 3D EM/thermal validation and real layout effects are missing. |
| First-principles estimate (1D/2D PIB) | Captures the qualitative trend: greater conjugation → larger λ between conformers. | **Qualitative support** | Not quantitative for `ε(λ)`/Δn; requires a real structure or TD-DFT/measured spectra. |
| Energy/CO₂ claims | Arithmetic calculations consistent as **scenarios** (same useful work, relative efficiency). | **Valid as a scenario** | Not measured performance; depends on system efficiency, PUE, utilization, and mix. |

**Validation conclusion (model):** the proposal is **conceptually coherent and mathematically demonstrable in an idealized regime**, but its practical viability depends critically on (i) real spectral orthogonality and low parasitic absorption, (ii) achievable and stable `Δn`, (iii) effective linearity/calibration, and (iv) temperature and noise control. Without experimental characterization, it must not be claimed as achieved performance.

## 3. References: support and refutation by strategy element

> Verify details in the original sources. Orientational list (see also `REFERENCES_AND_BIBLIOGRAPHY.md`).

### 3.1 Multilevel photonic memory and optical readout (conceptual support, different mechanism)
- **Ríos, C. et al. (2015).** *Integrated all-photonic non-volatile multi-level memory.* Nature Photonics, 9, 725–732. DOI: 10.1038/nphoton.2015.182  
  - **Supports:** viability of integrated, multilevel, non-volatile photonic memory with optical readout.  
  - **Qualifies/Refutes (partial):** uses phase change (GST) with a strongly non-linear response dependent on thermal history; it does not validate linearity in photoswitches or orthogonality through spectral multiplexing of molecules.
- **Feldmann, J. et al. (2019).** *All-optical spiking neurosynaptic networks...* Nature, 569, 208–214. DOI: 10.1038/s41586-019-1157-8  
  - **Supports:** interest in integrated optical weights/states.  
  - **Qualifies:** variability, control, and accumulation require calibration and thermal management.
- **Wuttig, M., Bhaskaran, H., & Taubner, T. (2017).** *Phase-change materials for non-volatile photonic applications.* Nature Photonics, 11, 465–476. DOI: 10.1038/nphoton.2017.126  
  - **Supports:** non-volatile optical modulation.  
  - **Qualifies:** large responses are usually non-linear and sensitive to temperature/history.

### 3.2 Photoswitch materials (Δn, spectra, conformers/states)
- **Irie, M. et al. (2014).** *Photochromism of diarylethene molecules and crystals...* Chemical Reviews, 114(24), 12174–12277. DOI: 10.1021/cr500249p (and Irie 2000, DOI: 10.1021/cr980069d)  
  - **Supports:** diarylethenes with high thermal stability (in many closed forms), variable but improvable fatigue, and changes in optical properties useful for memory/switching; it justifies treating states as distinct spectral species.  
  - **Qualifies/Refutes:** Δn and linearity depend on derivative/matrix/λ; saturation and fatigue can limit ideal multilevel operation.
- **Bandara, H. M. D., & Burdette, S. C. (2012).** *Photoisomerization in different classes of azobenzene.* Chemical Society Reviews, 41, 1809–1825. DOI: 10.1039/C1CS15179G  
  - **Supports:** photoisomerization and spectral changes (trans/cis) as a basis for modulation.  
  - **Refutes/Challenges:** significant cis→trans thermal relaxation dependent on T/substituents/matrix → threatens "zero-energy" retention and multilevel stability if not controlled.
- **Klajn, R. (2014).** *Spiropyran-based dynamic materials.* Chemical Society Reviews, 43, 148–184. DOI: 10.1039/C3CS60181A  
  - **Supports:** large SP↔MC changes (species with very different spectra), useful for contrast.  
  - **Refutes/Challenges:** stability, fatigue, and strong dependence on environment/thermal kinetics complicate stable and linear operation.
- **Helmy, S. et al. (2014).** *Photoswitching using visible light: a new class of organic photochromic molecules.* JACS, 136(23), 8169–8172. DOI: 10.1021/ja503016b; **Lerch, M. M. et al. (2018).** *The (photo)chemistry of Stenhouse photoswitches...* Chem. Soc. Rev., 47, 1910–1937. DOI: 10.1039/C7CS00772H  
  - **Supports:** visible-light activation and spectral diversity (potential orthogonality).  
  - **Refutes/Challenges:** thermal reversion and sensitivity to environment/T; it requires memory-specific characterization.

### 3.3 Temperature, thermo-optics, and stability
- **Arbabi, A., & Goddard, L. L. (2013).** *Measurements of the refractive indices and thermo-optic coefficients of Si3N4 and SiOx...* Optics Letters, 38(19), 3878–3881. DOI: 10.1364/OL.38.003878  
  - **Supports:** the need to include `dn/dT` (on the order of ~10⁻⁵ K⁻¹ typical in integrated platforms) in phase readout.  
  - **Qualifies:** the effective value depends on the full stack/mode.
- **Bogaerts, W., & Chrostowski, L. (2018).** *Silicon photonics circuit design...* Laser & Photonics Reviews, 12(4), 1700237. DOI: 10.1002/lpor.201700237  
  - **Supports:** inherent thermal sensitivity in integrated photonics and the need for control/compensation.  
  - **Qualifies:** it implies power and complexity trade-offs at the system level.

### 3.4 Non-linearity and multilevel calibration
- **Ríos et al. (2015)** and practice in multilevel storage (e.g. discrete-level schemes with calibration in optical/PCM media, and earlier work such as Parthenopoulos & Rentzepis, 1989, Science 245:843, DOI: 10.1126/science.245.4920.843)  
  - **Supports:** viability of multilevel with defined margins.  
  - **Refutes/Challenges:** ideal linearity is rarely met; calibration curves, dose/history control, and drift management are required.

## 4. Strategic verdict (synthesis)

- **Strengths of the strategy:** clear mathematical framework (superposition + matrix inversion), species/conformer decomposition compatible with Beer-Lambert, and conceptual alignment with multilevel photonic memory evidence.
- **Main weaknesses/conditions:** (1) real spectral orthogonality not demonstrated with measured data; (2) probable non-linearity/saturation/fatigue; (3) temperature-dependent retention and phase; (4) energy performance only at scenario level.
- **Scientifically defensible strategy if:** it is presented as a model/simulation with explicit assumptions, measured/cited `ε(λ,T)`, `Φ`, `t1/2/Ea`, `Δn(λ,T)`, and `dn/dT` are included, T-dependent non-linear decoding/calibration is adopted, and margins are validated with experimental characterization.
- **Refutable strategy in its strong form (today):** claiming high density/efficiency/retention without practical losses without evidence of orthogonality, effective linearity, and thermal stability in the integrated system.

## 5. Immediate recommendations
1. Parameterize with measured/cited data (`data/` + `spectral_data_loader.py`) and recalculate Beer-Lambert selectivity and `A`.
2. Use calibrated/non-linear, T-dependent decoding models (extend polynomial fits to real data).
3. Include a complete noise/loss budget and, if possible, EM/thermal validation.
4. In publications, clearly separate **simulated result** from **hypothesis pending verification** and cite the references above according to support/refutation.
