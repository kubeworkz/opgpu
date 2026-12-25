# Data acquisition plan to strengthen the model (Beer-Lambert, nonlinearity, temperature)

Goal: replace illustrative assumptions with **measured or cited values** (with source, conditions, and units) for spectra `ε(λ,T)`, kinetics, `Δn`, and thermal parameters.

## 1. Minimum data per material and per state/conformer

For each material `i` (M1–M4) and each stable state/conformer `s` (e.g. A = open/trans/spiro/colorless; B = closed/cis/mero/colored — depending on family), collect:

| Parameter | Symbol / form | Suggested units | Use in the model | Notes |
|---|---|---|---|---|
| Absorption spectrum | `ε_{i,s}(λ)` or `α_{i,s}(λ)` | L·mol⁻¹·cm⁻¹ or cm⁻¹ (state which) | Beer-Lambert `A(λ)=l Σ εC`, selectivity/crosstalk | Ideal: λ–ε table (nm, value) per state; include T |
| Absorption maxima | `λ_max,abs` | nm | Define write/erase/read bands | Report shoulders/tails (important for overlap) |
| Quantum yield | `Φ_{A→B}(λ)`, `Φ_{B→A}(λ)` | dimensionless | Photoconversion rates and photostationary state | Depends on λ and environment |
| Thermal kinetics | `k(T)` or `t1/2(T)` | s⁻¹ or s | Retention/stability | Measure at several T |
| Activation energy | `Ea` (if Arrhenius applies) | J·mol⁻¹ or eV | `k(T)=A·exp(-Ea/RT)` | Specify validity range |
| Index change | `Δn_{i}(λ, state or c)` | RIU | Phase `Δφ=(2π/λ)ΓΔnL`, matrix `A` | State the read λ and degree of conversion |
| Thermo-optic coefficient | `dn/dT` (material/stack) | K⁻¹ | Phase drift with T | Depends on the effective waveguide/matrix |
| Concentration / density | `C` or mass/volume fraction | mol·L⁻¹, %wt, etc. | ε↔α conversion and mixture | Include film thickness `l` |
| Thickness / optical path | `l`, `L`, `Γ` | µm, dimensionless | Beer-Lambert and phase | `Γ` effective modal confinement |
| Conditions | solvent/matrix, T, atmosphere | — | Comparability | Critical for kinetics and spectra |

## 2. Recommended sources (by family) and what to extract

> Verify the DOI/conditions in the original source. Prioritize data in a **solid matrix/film** if the device is in the solid state.

| Family (candidate) | Suggested starting sources | Extract |
|---|---|---|
| **Diarylethenes (DTE, M1)** | Irie et al., *Chem. Rev.* 2014 (10.1021/cr500249p) and 2000 (10.1021/cr980069d); tables of ε, Φ, fatigue for specific derivatives | `ε_open/closed(λ)`, Φ_cyc/Φ_rev, thermal stability (usually very high for closed forms), examples of n modulation |
| **Azobenzenes (M2)** | Bandara & Burdette, *Chem. Soc. Rev.* 2012 (10.1039/C1CS15179G); data on derivatives and azo polymers | `ε_trans/cis(λ)` (π–π*, n–π*), Φ, `t1/2(T)` and Ea of thermal relaxation, Δn in films |
| **Spiropyran/Merocyanine (M3)** | Klajn, *Chem. Soc. Rev.* 2014 (10.1039/C3CS60181A); studies in PMMA/films | `ε_SP/MC(λ)`, thermal MC→SP kinetics vs T, matrix/polarity effects |
| **DASA (M4)** | Helmy et al., *J. Am. Chem. Soc.* 2014 (10.1021/ja503016b); Lerch et al., *Chem. Soc. Rev.* 2018 (10.1039/C7CS00772H) | Open/colored-closed `ε(λ)`, `t1/2(T)`, strong environment/temperature dependence |
| **Thermo-optics / photonics** | Arbabi & Goddard, *Opt. Lett.* 2013 (10.1364/OL.38.003878) for SiN/SiOx; Bogaerts & Chrostowski, 2018 (10.1002/lpor.201700237) | `dn/dT` of the stack, thermal sensitivity of MZI/waveguides |
| **Multilevel/photonics context** | Ríos et al., *Nature Photonics* 2015 (10.1038/nphoton.2015.182) | Levels, margins, calibration/nonlinearity (different mechanism but useful) |

**Complementary databases/resources:** Photochromism Database (academic databases), article supplementary data (CSV/spectra), authors' repositories, PhotochemCAD (when applicable), NIST Chemistry WebBook (general properties; specific spectra subject to availability).

## 3. Recommended format for entering data into the repository

### 3.1 Spectra (one file per species or a long table)
Suggested file: `data/spectra/<material>_<state>.csv`
```csv
wavelength_nm,epsilon_L_mol_cm,alpha_per_cm,temperature_C,source,notes
300,12000,,25,"Author et al. 20XX DOI:...","PMMA matrix"
...
```
- Use `epsilon_L_mol_cm` or `alpha_per_cm` (state which); include concentration/thickness if an effective α is reported.

### 3.2 Kinetics and photochemistry parameters
Suggested file: `data/kinetics.csv`
```csv
material,state_from,state_to,parameter,value,units,temperature_C,wavelength_nm,source,conditions
M1,A,B,phi,0.5,,25,313,"DOI:...","film"
M2,B,A,t_half,3600,s,25,,"DOI:...","..."
M2,B,A,Ea,95000,J/mol,,,"DOI:...","Arrhenius fit 20-60C"
```

### 3.3 Index and thermo-optics
Suggested file: `data/refractive_index.csv`
```csv
material,state_or_c,wavelength_nm,delta_n,dn_dT_per_K,confinement_gamma,source,conditions
M1,B,1550,0.04,,0.35,"DOI:...","..."
stack,effective,1550,,1.0e-5,,"DOI:...","SiN+polymer"
```

## 4. Integration into the code (when data is available)

- `spectral_beer_lambert.py`: replace `build_spectral_library()`/Gaussian bands with a loader that reads `data/spectra/*.csv` (interpolation to the λ grid) and builds `α_{i,s}(λ,T)`.
- `compounds.py`: update `delta_n_max`, λ, and notes with cited values.
- `polynomial_temperature_fit.py` / `nonlinear_temperature_analysis.py`: fit models with measured curves `(c,T)->Δn` or `(c,T)->φ`.
- Always record: **source (DOI), conditions (matrix, T, λ), uncertainty/range**.

## 5. Data acceptance criteria
- Traceable to a primary source or published dataset.
- Explicit units and conditions.
- For mixtures: solvent/matrix compatibility and absence (or quantification) of interactions that change spectra/kinetics.
- Distinguish solution vs solid-film data (prefer those representative of the device).

## 6. Current status
- The repository uses **illustrative spectra and parameters** to demonstrate the method (see `outputs/beer_lambert_summary.json`, `REFERENCES_AND_BIBLIOGRAPHY.md`). This plan defines the path to replace them with real data and recalculate selectivity, margins, and nonlinear/thermal models.
