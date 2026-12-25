> English translation of `DISCLOSURE_G3_Membrane_PCM_EO.md`. The Spanish version is the filed record.

# Defensive disclosure / prior art — G3 strategy: Thin-film Membrane Stack (PCM + EO hybrid)

- **Candidate:** G3 — Stacked F–P membranes with a base PCM state + EO tuning (P1 priority: NV + speed balance)
- **Version/status:** v0.8.0-research (conceptual/simulated), [DATE of preparation/update]: 2026-11-19 (v0.8 base: 2026-11-17)  | v0.8 base commit: cd58339/302cb2f/ba1cf7c; update: 5c4a1f8 (main) | Release v0.8: https://github.com/Eremosisima/multilambda-voxel-sim/releases/tag/v0.8.0-research | Zenodo: Concept DOI: 10.5281/zenodo.24323250; version DOI v0.3.0-hardware (published): 10.5281/zenodo.24374387; remaining per-version DOIs: pending confirmation/registration | ip.com ID: [PENDING AFTER SUBMISSION]
- **Authors/rights holders:** eremosisima; Contreras, Francisco Javier (confirm affiliation/ORCID and explicit consent to CC0 dedication by all rights holders). **Source:** https://github.com/Eremosisima/multilambda-voxel-sim (`candidates/G3-membrane-pcm-eo/`, `hardware/`)
- **Dedication:** public domain (CC0 1.0, goal) + defensive disclosure/prior art. No warranty, no FTO.

## 1. Technical summary
A **thin-film membrane/cavity stack** where interference by $n\cdot d$ defines the optical function: **PCM** provides non-volatile retention (base state/weight) and **EO** provides fast index tuning/reconfiguration. It offers high volumetric density with a balance between NV capacity and speed.

## 2. Schematic and implementation (enabling)
```text
Input (λ/WDM) → multilayer F–P stack
  - PCM layer/volume (n_pcm switched by thermal/optical pulses, NV)
  - EO layer/element (fast Δn by field)
→ spectral/phase response programmable by (n·d, λ) → output → O/E.
Sequencing: program PCM base (infrequent) + modulate EO (frequent).
```

## 3. Parameters/variants (indicative, simulated)
- Conceptual metrics (v0.8): throughput ~5.0 TOPS/tile, NV ~256 MB/module, BW ~2.8 TB/s, reconfig ~0.5 ns (via EO), feasibility 2/5.
- Variants: PCM vs EO fraction, number of cavities, WDM, PCM pulse profiles, thermal isolation, and redundancy.

## 4. Operating instructions
1. Partition persistent state (PCM) and dynamic tuning (EO).
2. Calibrate PCM levels and EO response; apply refresh/calibration according to drift.
3. Sequence PCM writes to minimize thermal crosstalk with adjacent planes.
4. Validate with S1/S2/S4 (margins, performance, variability/yield).

## 5. Defensive statement
Enabling disclosure as **prior art** with the intent of **public domain (CC0 1.0)** for universal free use/fabrication. Conceptual/simulated, no warranty or FTO.
