# Candidate compound list for multiplexed optical memory (and spectra to obtain)

> **Goal:** select 4+ photoswitches with activation/write/erase/read bands as orthogonal as possible, good `Δn`, suitable stability, and characterizable response. The ranges shown are **typical/indicative** (they vary with substituents and matrix); the Beer-Lambert and phase models require **measured/cited spectra** of each state/conformer under the conditions of use.

## 1. Priority candidates (families and examples)

| # | Family | Concrete examples (starting point) | State A (conformer 1) – typical absorption | State B (conformer 2) – typical absorption | Advantages for this purpose | Challenges / what to watch | Spectra/data to obtain (per state) |
|---|---|---|---|---|---|---|---|
| M1 | **Diarylethenes (DAE/DTE)** (P-type, thermally stable) | 1,2-bis(2,4-dimethyl-5-phenyl-3-thienyl)perfluorocyclopentene; 1,2-bis(2-methyl-5-phenyl-3-thienyl)perfluorocyclopentene; substituted derivatives to shift λ | Open ring: strong UV (≈250–330 nm), low visible absorption | Closed ring: visible (≈450–650 nm depending on derivative), different UV profile | High thermal stability of both states (in many derivatives), good fatigue, relevant `Δn` in polymers/crystals, well-studied response | Possible saturation/nonlinearity, tail overlap, matrix dependence; Φ and λ depend on the derivative | `ε_A(λ)`, `ε_B(λ)` 250–1700 nm; Φ_cyclization/Φ_opening(λ); `Δn(λ,c)`; fatigue; (T) |
| M2 | **Azobenzenes** (T-type, thermal return) | Azobenzene; 4-(dimethylamino)azobenzene; "push-pull" or heteroaryl azobenzenes (e.g. arylazopyrazoles) to tune half-life | trans: intense π–π* band (≈320–380 nm, tunable) and weak n–π* (≈440 nm) | cis: reduced/shifted π–π* (≈280–320 nm) and more intense n–π* (≈430–450 nm) | Large catalog, accessible synthesis, geometric/index changes, tunable by substitution | Thermal return (half-life sensitive to T/substituent/matrix), possibly lower retention; linearity and Δn depend on the system | `ε_trans(λ)`, `ε_cis(λ)`; Φ_t→c, Φ_c→t(λ); `t1/2(T)` and Ea; `Δn(λ,c)` in matrix; photostationary state |
| M3 | **Spiropyran / Merocyanine (SP/MC)** | 1',3',3'-trimethyl-6-nitrospiro[chromene-2,2'-indoline] (6-nitroBIPS); derivatives with substituents for spectral stability | SP (closed): UV (≈260–380 nm), almost colorless in visible | MC (open, zwitterion): intense visible (≈500–620 nm, strongly dependent on polarity) | Large spectral contrast between conformers, potentially high `Δn`/polarity | Thermal MC→SP return (depends on T/matrix), fatigue/solvatochromism, accumulation of sub-states | `ε_SP(λ)`, `ε_MC(λ)` (and MC conformers if applicable); `t1/2(T)`, Ea; Φ; `Δn(λ,c)`; matrix effect |
| M4 | **DASA** (Donor–Acceptor Stenhouse Adducts) | 1st/2nd/3rd generation DASA (e.g. based on Meldrum/barbituric and indoline/aniline; recent more stable derivatives) | Extended colored form (triene): visible/near-NIR (≈450–700 nm depending on generation) | Cyclized/colorless form: UV/violet (≈300–360 nm), bleached in visible | Visible activation, high visible contrast, potential separation from UV-switches | Strong solvent/matrix and T dependence, thermal return, early generations with fatigue; requires careful selection | `ε_colored(λ)`, `ε_cyclized(λ)`; `t1/2(T)`, Ea; Φ(λ); stability in solid film; `Δn` if available |
| M5 | **Fulgides / Fulgimides** (P-type) | Aberchrome 670 (classic fulgide); N-substituted fulgimides (better stability/fatigue) | Open form (E/Z): UV (≈300–400 nm) | Closed form (C): visible (≈450–550 nm) | Thermally stable in many variants, good fatigue (fulgimides), solid alternative to DAE | Possible UV overlap, variable quantum yields; commercial availability depends on derivative | `ε_E/Z(λ)`, `ε_C(λ)`; Φ; `Δn(λ,c)`; thermal/photochemical stability |
| M6 | **Dihydropyrenes (DHP) / Cyclophane-dienes (CPD)** (negative) | Dihydropyrene derivatives (e.g. substituted DHP) | DHP (colored): broad visible (≈400–700 nm) | CPD (colorless): UV (≈280–350 nm) | Large conjugation/spectral changes, some with good thermal stability | More specialized synthesis, kinetics/Φ depend on substitution | `ε_DHP(λ)`, `ε_CPD(λ)`; Φ; `t1/2(T)`; `Δn` |
| M7 | **Oxazines / Oxazolidines**, photo/thermochromic | Spiro oxazines (e.g. nitrospiropyran-oxazine) and indoline-oxazine systems | Closed: UV (≈300–380 nm) | Colored open form: visible (≈550–650 nm), often with fast return | Fast switching, visible contrast | Frequently fast thermal return (short retention), fatigue in some systems | `ε_closed(λ)`, `ε_open(λ)`; `t1/2(T)` very relevant; Φ |
| M8 | **Naphthopyrans / Chromenes** | 3H-naphthopyrans (photochromic lens family), derivatives with different λ | Closed: UV (≈320–380 nm) | Open (merocyanines): visible (≈420–620 nm, sometimes multiple isomers) | Commercially available, good UV response | Multiple open isomers with different kinetics, thermal return, overlap | `ε_closed(λ)`, `ε_open(λ)`; multi-component kinetics `t1/2(T)`; Φ |
| M9 | **Stilbenes / Indigos / Hemithioindigos / Heteroaryl-ethenes** (as applicable) | Stilbene, stiff-stilbene, hemithioindigo (HTI) | trans/E: UV (≈280–340 nm typical) | cis/Z: shifted UV (≈240–300 nm, lower ε) | HTI and modern derivatives improve visible response/stability | Simple stilbene: overlap and secondary photochemistry; HTI more promising but requires selection | E/Z spectra, Φ, `t1/2(T)`, `Δn` in matrix |

## 2. Selection criteria for a set of 4 (practical orthogonality)

- **Spectral separation:** maximize the distance between the **write** bands of each material and between write/erase, minimizing tail overlap at the other materials' λ (evaluate with `A(λ)=l Σ ε_{i,s}C_{i,s}`).
- **Non-destructive readout:** choose the read λ in a region of low `ε` for all states/conformers present (NIR/telecom usually helps, e.g. 850/980/1310/1550 nm, if the materials do not absorb there).
- **Retention:** prefer at least 1–2 P-type components (e.g. DAE, fulgimide) for stability; if T-type components are used (azo, SP, DASA), characterize `t1/2(T)` and compensate.
- **Δn and linearity:** prioritize families with reported `Δn` in the target matrix and characterize `Δn(c,λ,T)` for multilevel calibration.
- **Matrix/compatibility:** use the same solid matrix or compatible layers; spectra and kinetics change in solution vs film.

## 3. Example orthogonal set (hypothesis to validate with spectra)

| Role | Suggested family | Write (approx.) | Erase (approx.) | Candidate read | Comment |
|---|---|---:|---:|---:|---|
| M1 | DTE (specific visible closed form) | ~313 nm (UV) | ~530 nm | 1550 nm | P-type, good stability base |
| M2 | Azobenzene (chosen derivative) | ~365 nm | ~450 nm | 1310 nm | Verify `t1/2(T)` |
| M3 | Spiropyran/MC | ~365–405 nm (depending on derivative) | ~560–590 nm | 980 nm | Tune to avoid overlap with M1/M2 |
| M4 | DASA or Fulgimide (depending on spectrum) | ~600–660 nm | thermal/specific λ | 850 nm | Choose for minimum tail at the read wavelengths |

> **Important:** this set is illustrative (like the one used in simulations). Orthogonality must be confirmed with real superimposed spectra of both states/conformers.

## 4. What to deliver to the model when you have the spectra
- Files per species: `data/spectra/<material>_<state>.csv` with columns `wavelength_nm` and `alpha_per_um` (or `alpha_per_cm` / `epsilon_L_mol_cm` + concentration), see `data/spectra/README.md`.
- Kinetics and photochemistry: `data/kinetics_template.csv` (`Φ`, `t1/2(T)`, `Ea`).
- Index/thermo-optics: `data/refractive_index_template.csv` (`Δn(λ,c)`, `dn/dT`).
- With this, the following are recalculated: Beer-Lambert selectivity, effective `A` matrix, nonlinearity, thermal retention, and margins (see `spectral_data_loader.py`, `DATA_ACQUISITION_PLAN.md`).

## 5. Starting references (verify in the original)
- Irie et al., *Chem. Rev.* 2014, 114, 12174 (DAE) — DOI: 10.1021/cr500249p
- Bandara & Burdette, *Chem. Soc. Rev.* 2012, 41, 1809 (azobenzene) — DOI: 10.1039/C1CS15179G
- Klajn, *Chem. Soc. Rev.* 2014, 43, 148 (spiropyran) — DOI: 10.1039/C3CS60181A
- Helmy et al., *JACS* 2014, 136, 8169 (DASA) — DOI: 10.1021/ja503016b; Lerch et al., *Chem. Soc. Rev.* 2018, 47, 1910 — DOI: 10.1039/C7CS00772H
- Yokoyama, *Chem. Rev.* 2000, 100, 1717 (fulgides) — DOI: 10.1021/cr980070c
- Ríos et al., *Nature Photonics* 2015, 9, 725 (multilevel photonic memory context) — DOI: 10.1038/nphoton.2015.182
