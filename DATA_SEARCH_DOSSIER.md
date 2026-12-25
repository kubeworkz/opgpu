# Spectroscopic data search dossier (spectral shape and quantitative data)

**Status:** **real spectral shapes (ε(λ), shape)** were identified in PhotochemCAD for 2 species/conditions; **third-party data files are not redistributed in this repository** (to avoid rights/redistribution conflicts in public-domain/defensive publications) — see `data/spectra/photochemcad/README.md` for provenance links and external download subject to the source terms. States/conformers and key compounds of the target set are missing. The concentration `C` (and thickness/path `l` when applicable) is provided independently and applied through Beer-Lambert (`A=εCl`, `α_cm=ln(10)·ε·C`). Live web/NIST search is limited in this environment.

## 0. Identified spectra (external reference, not included)

| Compound/state | Condition | λ range (nm) | Peak | Source (provenance/download) |
|---|---|---:|---:|---|
| Azobenzene, trans (predominant) | benzene, 12/11/1997 (J. Li), Cary 3, PhotochemCAD J01 | 280–600 | ε=22400 L·mol⁻¹·cm⁻¹ @ 319 nm | [page](https://photochemcad.com/databases/common-compounds/heterocycles/azobenzene), [txt](https://photochemcad.com/downloads/databases/common-compounds/J01/J01.absorption.txt) |
| Merocyanine 540 | ethanol, 6/13/1995 (R. W. Wagner, J. S. Lindsey), Cary 3, PhotochemCAD K17 | 220–700 | ε=138000 L·mol⁻¹·cm⁻¹ @ 559.5 nm | [page](https://photochemcad.com/databases/common-compounds/cyanine-dyes/merocyanine-540), [txt](https://photochemcad.com/downloads/databases/common-compounds/K17/K17.absorption.txt) |

- Expected columns (if downloaded locally, in accordance with the terms): `wavelength_nm, epsilon_L_mol_cm` (spectral shape). Use: normalize the shape or combine with external `C`/`l` (`spectral_data_loader.load_epsilon_spectrum_csv`, `epsilon_to_alpha_per_um`).
- **Note:** Merocyanine 540 is a reference for the spectral shape of merocyanine, not necessarily the SP/MC pair (6-nitroBIPS) of the set; azobenzene is the trans state, cis/PSS is missing.

## 1. Findings of the search performed

- **NIST Chemistry WebBook (azobenzene, CAS 103-33-3, UV/Vis):** https://webbook.nist.gov/cgi/cbook.cgi?ID=C103333&Mask=400 — spectrum available as an image/JCAMP, but the page states that **there is no concentration information** for that spectrum, so molar absorptivity cannot be derived directly from that entry. Useful for spectral shape/λ, not for quantitative `ε`.
- **NIST (other azo/aromatic entries consulted):** frequent similar pattern ("molar absorptivity values cannot be derived"). Conclusion: NIST is useful for identification/shape, but `ε` and quantification usually require primary literature or calibrated databases.
- **Specific searches (open/closed DTE, 6-nitroBIPS SP/MC, colored/cyclized DASA, cis-azobenzene in a digital table):** did not return raw/processable digital spectrum files in this session; figures/SI in PDF are abundant. Sources and direct strategies are listed below.

## 2. Target parameters (extract per state/conformer and conditions)

For each compound/material `M*` and state/conformer `s` (A/B, and sub-isomers if applicable, e.g. transoid MC):

| Data | Symbol | Units | Use |
|---|---|---|---|
| Calibrated absorption spectrum | `ε(λ)` or `α(λ)` | L·mol⁻¹·cm⁻¹ or cm⁻¹ | Beer-Lambert, selectivity, concentration quantification |
| Maxima and tails | `λ_max`, band shape | nm | Write/erase/read orthogonality |
| Concentration and optical path (from the measurement) | `C`, `l` | mol·L⁻¹, cm/µm | Validate `A=εCl`, convert to α in film |
| Quantum yield | `Φ_{A→B}(λ)`, `Φ_{B→A}(λ)` | — | Photostationary state, write/erase dose |
| Thermal kinetics | `t1/2(T)`, `k(T)`, `Ea` | s, s⁻¹, J·mol⁻¹ | Retention, T-dependent model |
| Photostationary state (PSS) | A/B composition at λ | fraction/% | Real conformer populations |
| Index/thermo-optics | `Δn(λ,c)`, `dn/dT` | RIU, K⁻¹ | Phase and drift |
| Matrix and conditions | solvent/polymer, T | — | Transfer to device |

## 3. Priority sources per compound (where to look for quantitative data)

### M1 — Diarylethenes (DAE/DTE)
- **Irie, M. et al.** (2000) *Chem. Rev.* 100, 1685–1716. DOI: 10.1021/cr980069d — photochromic property tables (λ_max, ε, Φ) for multiple derivatives.
- **Irie, M. et al.** (2014) *Chem. Rev.* 114, 12174–12277. DOI: 10.1021/cr500249p — updated review, fatigue, and applications.
- **Data to extract:** `ε_open(λ_max)`, `ε_closed(λ_max)` (typically 10³–10⁴ L·mol⁻¹·cm⁻¹ in visible for the closed form depending on the derivative), cyclization/cycloreversion Φ, complete spectra in SI.
- **Concrete derivatives to prioritize:** 1,2-bis(2,4-dimethyl-5-phenyl-3-thienyl)perfluorocyclopentene; 1,2-bis(2-methyl-5-phenyl-3-thienyl)perfluorocyclopentene (search by name + "absorption spectrum epsilon").
- **Databases:** PhotochemCAD (http://www.photochemcad.com/) — spectra and ε for selected chromophores; check for entries of specific diarylethenes.

### M2 — Azobenzene and derivatives
- **Bandara, H. M. D., & Burdette, S. C.** (2012) *Chem. Soc. Rev.* 41, 1809–1825. DOI: 10.1039/C1CS15179G — representative values of ε and thermal kinetics per azobenzene class.
- **Classic reference:** values often reported for trans-azobenzene (π–π*, ~320 nm, high ε) and cis (n–π*, ~440 nm, lower ε) in ethanol/hexane — **extract the exact values and conditions** from the original article/table (do not assume without citation).
- **NIST:** spectral shape at https://webbook.nist.gov/cgi/cbook.cgi?ID=C103333&Mask=400 (no concentration) — combine with ε from the literature.
- **Data to extract:** `ε_trans(λ)`, `ε_cis(λ)` or the PSS spectrum; Φ; `t1/2(T)` and Ea; solvent/matrix dependence.

### M3 — Spiropyran / Merocyanine
- **Klajn, R.** (2014) *Chem. Soc. Rev.* 43, 148–184. DOI: 10.1039/C3CS60181A — compendium of SP/MC properties and environment effects.
- **Anchor compound:** 6-nitroBIPS (CAS 1498-88-0) — widely quantified; search "6-nitroBIPS molar extinction coefficient merocyanine 540 nm" and tables in articles/theses/SI (MC ε is often reported on the order of 10⁴ L·mol⁻¹·cm⁻¹, **confirm the exact value and solvent**).
- **Data to extract:** `ε_SP(λ)`, `ε_MC(λ)` (and isomers if distinguished), MC→SP kinetics `k(T)`/`t1/2(T)`, Φ, influence of polarity/matrix.

### M4 — DASA (Donor–Acceptor Stenhouse Adducts)
- **Helmy, S. et al.** (2014) *JACS* 136, 8169–8172. DOI: 10.1021/ja503016b — first generation, spectra/ε and switching.
- **Lerch, M. M. et al.** (2018) *Chem. Soc. Rev.* 47, 1910–1937. DOI: 10.1039/C7CS00772H — review of generations, kinetics, and environment.
- **Data to extract:** `ε_colored(λ_max)` (high in visible, order 10⁴–10⁵ in some reports — **confirm**), cyclized-form spectrum, `t1/2(T)` in solid matrix, PSS.

### M5–M9 (alternatives)
- **Fulgides/fulgimides:** Yokoyama, Y. (2000) *Chem. Rev.* 100, 1717–1740. DOI: 10.1021/cr980070c; search ε and Φ per derivative (Aberchrome 670, etc.).
- **Dihydropyrenes/naphthopyrans/oxazines:** search reviews and SI by compound name + "molar absorptivity UV-Vis".

## 4. Search strategy (practical recommendations)

1. **Search by identifier:** use the IUPAC name, CAS, or SMILES/InChIKey of the specific compound + terms: `"molar extinction coefficient"`, `"molar absorptivity"`, `"ε"`, `"UV-Vis spectrum"`, `"quantitative"`, `"concentration"`.
2. **Supplementary material (SI):** many articles include CSV/Excel spectrum tables (`λ, A, ε`) — check the SI of the listed DOIs and of recent citations.
3. **Databases:**
   - **NIST WebBook:** https://webbook.nist.gov/chemistry/ (spectral shape, gas/condensed phase; ε not always available).
   - **PhotochemCAD:** http://www.photochemcad.com/ (downloadable spectra and ε for included compounds).
   - **PubChem:** https://pubchem.ncbi.nlm.nih.gov/ (links to spectra/literature per compound).
   - **SpectraBase / institutional repositories:** when available.
4. **Theses and reports:** searches in university repositories with "UV-Vis characterization of [compound]" often contain calibrated spectra and concentrations.
5. **Inverse calculation when ε is missing:** if absorbance `A`, concentration `C`, and path `l` are reported, calculate `ε = A/(C·l)`; if reported in film, record `α`/thickness and conditions.

## 5. Template to consolidate found data

Create/fill `data/extracted_spectra_values.csv` with rows per measurement:

```csv
material,compound_name,state_conformer,lambda_nm,epsilon_L_mol_cm,alpha_per_cm,absorbance,concentration_mol_L,path_cm,temperature_C,matrix,phi,source_doi,source_note
M1,"1,2-bis(... )perfluorocyclopentene",closed,520,,,,,,25,"hexane",,"10.1021/cr500249p","table/fig X"
M2,"azobenzene",trans,316,,,,,,25,"ethanol",,"10.1039/C1CS15179G","representative value"
M3,"6-nitroBIPS",MC,540,,,,,,25,"toluene",,"10.1039/C3CS60181A","confirm"
M4,"DASA gen1 ...",colored,,,,,,,25,"toluene",,"10.1021/ja503016b",""
```

And complete spectra in `data/spectra/<material>_<state>.csv` (see `data/spectra/README.md`, `DATA_ACQUISITION_PLAN.md`).

## 6. Missing items for the target set (obtain spectral shape per state)

| Target material | Required states | Current state | Priority sources to extract/digitize |
|---|---|---|---|
| M1 DTE/DAE | open and closed (same derivative) | **Both missing** | Irie 2000/2014 (SI/tables ε(λ), Φ); search for a concrete derivative in PhotochemCAD or digitize figures |
| M2 Azobenzene | trans and cis (or PSS) under comparable conditions | **trans obtained** (J01, benzene); cis/PSS missing | Bandara & Burdette 2012 (spectra/citations of ε); Vetráková 2017 (pure cis, methodology) |
| M3 6-nitroBIPS SP/MC | SP and MC (+isomers if applicable) | **Merocyanine 540 as shape reference**; SP/MC of the same pair missing | Klajn 2014; SI of quantitative 6-nitroBIPS studies (ε(λ), C,l or tables) |
| M4 DASA | colored and cyclized | **Both missing** | Helmy 2014, Lerch 2018 (spectra in SI/figures; digitize) |

## 7. Integration into the model (shape + independent concentration)
- Save per species: `data/spectra/<material>_<state>.csv` with `wavelength_nm,epsilon_L_mol_cm` (or `alpha_*`).
- Load shape: `load_epsilon_spectrum_csv`; apply the user's `C` (and `l`): `alpha_per_um = epsilon_to_alpha_per_um(eps, C_mol_L)` → use in `spectral_beer_lambert`/mixtures.
- To enable real spectra in `spectral_beer_lambert.build_spectral_library`, provide `M1_A.csv..M4_B.csv` with `concentration_mol_L` (in the file or as an argument) and data usable as α.
- `spectral_data_loader.summarize_available` already recursively detects spectra in `data/spectra/` (including those obtained in `photochemcad/`).

## 8. Recommended next steps
- Digitize/extract the SI of the DOIs in section 3 to complete A/B pairs (priority: one concrete derivative per family in a solid matrix if it exists).
- When the 4 pairs are available, regenerate: Beer-Lambert selectivity/crosstalk, effective `A` matrix, and nonlinear/thermal analysis with traceable parameters (`run_simulations.py` + spectral modules).
