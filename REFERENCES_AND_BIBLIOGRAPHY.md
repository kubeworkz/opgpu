# Suggested bibliographic references (to confirm/refute model assumptions)

> **Note:** This list was compiled as a technical guide from widely known literature in the field (live web search was not available in this session). **Verify metadata, DOI, figures, and conclusions in the original sources** before citing them in a manuscript. It indicates how each reference relates to the project assumptions (support, nuance, or possible refutation).

## 1. Molecular switches and Δn / multilevel optical storage

| Reference | Why it is relevant | What it may support | What it may qualify/refute |
|---|---|---|---|
| Irie, M., Fukaminato, T., Matsuda, K., & Kobatake, S. (2014). Photochromism of diarylethene molecules and crystals: memories, switches, and actuators. *Chemical Reviews*, 114(24), 12174–12277. DOI: 10.1021/cr500249p | Fundamental review of diarylethenes (thermal stability of states, fatigue, photochemical response). | Feasibility of stable switching and potential for distinguishable states; basis for assuming appreciable Δn in some families. | Does not guarantee Δn linearity vs dose/state nor absence of saturation/fatigue; Δn values strongly depend on derivative/matrix/λ. |
| Irie, M. (2000). Diarylethenes for memories and switches. *Chemical Reviews*, 100(5), 1685–1716. DOI: 10.1021/cr980069d | Early foundations and memory applications. | Motivates the use of diarylethenes in optical memory. | Real film/device conditions may differ from molecular/crystalline examples. |
| Bandara, H. M. D., & Burdette, S. C. (2012). Photoisomerization in different classes of azobenzene. *Chemical Society Reviews*, 41(5), 1809–1825. DOI: 10.1039/C1CS15179G | Photoisomerization and thermal relaxation of azobenzenes. | Supports the possibility of optical/index modulation induced by photoisomerization. | **Challenges** long-term stability without energy input: cis→trans thermal relaxation is sensitive to temperature/substituents/matrix; linearity and retention must be demonstrated. |
| Klajn, R. (2014). Spiropyran-based dynamic materials. *Chemical Society Reviews*, 43(1), 148–184. DOI: 10.1039/C3CS60181A | Spiropyrans/merocyanines: switching, environment, stability. | Supports large property changes (potential Δn) and tunable response. | **Challenges** thermal stability, fatigue, and reproducibility; kinetics and state depend on the environment (polarity, matrix), affecting linearity and retention. |
| Helmy, S., Leibfarth, F. A., Oh, S., Poelma, J. E., Hawker, C. J., & Read de Alaniz, J. (2014). Photoswitching using visible light: a new class of organic photochromic molecules. *Journal of the American Chemical Society*, 136(23), 8169–8172. DOI: 10.1021/ja503016b | Introduction of DASA (switching with visible light). | Supports spectral diversity/potential orthogonality (visible activation). | **Challenges** thermal reversion and stability depending on derivatives/conditions; requires characterization of Δn and kinetics for multilevel memory. |
| Lerch, M. M., Szymański, W., & Feringa, B. L. (2018). The (photo)chemistry of Stenhouse photoswitches: guiding principles and system design. *Chemical Society Reviews*, 47(6), 1910–1937. DOI: 10.1039/C7CS00772H | DASA/Stenhouse mechanisms and design. | Guide for tuning kinetics/absorption (useful for orthogonality and temperature). | Emphasizes sensitivity to environment/temperature/solvent, reinforcing the need for a condition-dependent model. |

## 2. Multilevel optical/photonic memory and phase readout (architecture context)

| Reference | Why it is relevant | What it may support | What it may qualify/refute |
|---|---|---|---|
| Ríos, C., Stegmaier, M., Hosseini, P., Wang, D., Scherer, T., Wright, C. D., Bhaskaran, H., & Pernice, W. H. P. (2015). Integrated all-photonic non-volatile multi-level memory. *Nature Photonics*, 9, 725–732. DOI: 10.1038/nphoton.2015.182 | Integrated non-volatile multilevel photonic memory (PCM) with optical readout. | **Supports** the conceptual feasibility of multilevel photonic memory and optical readout in waveguides; key state-of-the-art reference. | Different mechanism (GST phase change, nonlinear response/crystallization) — does not directly validate linear Δn in photoswitches; suggests that nonlinearity and calibration are common. |
| Feldmann, J., Youngblood, N., Wright, C. D., Bhaskaran, H., & Pernice, W. H. P. (2019). All-optical spiking neurosynaptic networks with self-learning capabilities. *Nature*, 569, 208–214. DOI: 10.1038/s41586-019-1157-8 | Integrated optical/synaptic weights (photonic context). | Supports interest in optical weights/states and co-integration. | Emphasizes control, variability, and accumulation challenges — consistent with the need for calibration and thermal control. |
| Wuttig, M., Bhaskaran, H., & Taubner, T. (2017). Phase-change materials for non-volatile photonic applications. *Nature Photonics*, 11, 465–476. DOI: 10.1038/nphoton.2017.126 | Phase-change materials for photonics. | Context of large, non-volatile index/absorption modulation. | Reinforces that strong responses are usually nonlinear and history/temperature dependent. |

## 3. Temperature: thermo-optics, phase drift, and thermal stability

| Reference | Why it is relevant | What it may support | What it may qualify/refute |
|---|---|---|---|
| Bogaerts, W., & Chrostowski, L. (2018). Silicon photonics circuit design: methods, tools and challenges. *Laser & Photonics Reviews*, 12(4), 1700237. DOI: 10.1002/lpor.201700237 (and associated integrated photonics literature) | Thermal sensitivity in photonic circuits (drift, need for control). | **Supports** the fact that temperature must be considered in phase/interferometer readout. | Magnitudes of dn/dT and strategies depend on the platform (Si, SiN, polymer); the value used in the model is illustrative. |
| Arbabi, A., & Goddard, L. L. (2013). Measurements of the refractive indices and thermo-optic coefficients of Si3N4 and SiOx using microring resonances. *Optics Letters*, 38(19), 3878–3881. DOI: 10.1364/OL.38.003878 | Measurement of dn/dT in SiN/SiOx (order ~10⁻⁵ K⁻¹ typical in SiN, depending on conditions). | Anchors orders of magnitude for thermo-optic drift in waveguides. | **Qualifies** the parameter: effective dn/dT of the photosensitive stack + waveguide may differ from pure SiN. |
| Dong, P., et al. (indices of works on thermal control in MZI/microrings, e.g. IEEE J. Sel. Top. Quantum Electron., various years) | Thermal control and compensation in integrated interferometers. | Supports the need for phase stabilization/compensation. | Implies a power/complexity cost that must be included in system models. |
| Eyring/Arrhenius applied to photochemicals (e.g. discussions in Bandara & Burdette 2012; Klajn 2014; and family-specific kinetic studies) | Dependence of thermal return rates on T. | **Supports** modeling retention with temperature-dependent kinetics (Arrhenius as a first approximation). | **Challenges** the use of a single Ea: Ea/rates are specific to molecule, matrix, and mechanism; they may not be simple Arrhenius over the whole range. |

## 4. Nonlinearity, saturation, and multilevel calibration

| Reference | Why it is relevant | What it may support | What it may qualify/refute |
|---|---|---|---|
| Parthenopoulos, D. A., & Rentzepis, P. M. (1989). Three-dimensional optical storage memory. *Science*, 245(4920), 843–845. DOI: 10.1126/science.245.4920.843 (and later works on photochemical multilevel storage) | Background on multilevel optical storage in photoactive media. | Supports the idea of multiple distinguishable levels. | Historically shows sensitivity to dose, saturation, and stability, implying calibration. |
| Literature on multilevel recording in optical/photochromic media and in PCM (e.g. level schemes in Ríos 2015 and multilevel cell storage works) | Practice of discrete levels with margins. | Supports discretization and the need for SNR margins. | **Challenges** assuming a linear response: the write→state→read relation usually requires calibration curves/LUT and drift control. |

## 5. How to use these references in the project (quick guide)

- **To support:** feasibility of photochemical switching and multilevel photonic memory (Irie, Ríos) as motivation and context.
- **To bound/refute strong assumptions:** perfect linearity (replace with characterized/calibrated response), temperature-independent retention (include measured kinetics/Arrhenius), and negligible phase drift (include dn/dT and thermal control).
- **Recommended action:** extract values/ranges of Δn(λ), t½(T), Ea, dn/dT, and experimental conditions from the original sources; add them to `compounds.py`/models with explicit citation and update the sensitivity/nonlinearity/temperature analyses with those parameters.

## Related project artifacts
- Linear model and matrix: `model.py`, `outputs/response_matrix_A.csv`
- Linear vs nonlinear and temperature comparison: `nonlinear_temperature_analysis.py`, `outputs/nonlinear_model_comparison.csv`, `outputs/nonlinear_temperature_report.md`
- Polynomial fit and coefficients vs T: `polynomial_temperature_fit.py`, `outputs/polynomial_model_selection.csv`, `outputs/polynomial_coefficients_vs_temperature.csv`, `figures/polynomial_*`
- Sensitivity/SNR/crosstalk: `outputs/sensitivity_*`, `outputs/snr_budget.*`, `outputs/*crosstalk*`


## 9. Useful design and simulation tools (public domain)

- **Meep (GPL-2.0):** EM/FDTD for waveguides, resonators (MZI/crossbar); imports GDSII via gdstk.
- **gdstk (BSL-1.0):** GDSII/OASIS toolkit for layout design.
- **Simphony:** photonics design alternative (sParameters).
