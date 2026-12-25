> English translation of `DISCLOSURE_H4_Volumetric_Tensor_Membrane.md`. The Spanish version is the filed record.

# Defensive disclosure / prior art — H4 strategy: Volumetric Tensor Membrane (G2/G3 + F2 + A1)

- **Candidate:** H4 — Volumetric Tensor Membrane (P1 priority: capacity/throughput ceiling; high risk, isolate)
- **Version/status:** v0.8.0-research (conceptual/simulated), [DATE of preparation/update]: 2026-11-19 (v0.8 base: 2026-11-17)  | v0.8 base commit: cd58339/302cb2f/ba1cf7c; update: 5c4a1f8 (main) | Release v0.8: https://github.com/Eremosisima/multilambda-voxel-sim/releases/tag/v0.8.0-research | Zenodo: Concept DOI: 10.5281/zenodo.24323250; version DOI v0.3.0-hardware (published): 10.5281/zenodo.24374387; remaining per-version DOIs: pending confirmation/registration | ip.com ID: [PENDING AFTER SUBMISSION]
- **Authors/rights holders:** eremosisima; Contreras, Francisco Javier (confirm affiliation/ORCID and explicit consent to CC0 dedication by all rights holders). **Source:** https://github.com/Eremosisima/multilambda-voxel-sim (`candidates/H4-volumetric-tensor-membrane/`, `hardware/`)
- **Dedication:** public domain (CC0 1.0, goal) + defensive disclosure/prior art. No warranty, no FTO.

## 1. Technical summary
A combination of **3D stacked membrane cores (G2/G3, interference by $n\cdot d$)** + **diffractive/metasurface stage (F2) for global spatial mixing/transformation** + **non-volatile PCM cells (A1)** where suitable. It targets maximum capacity/throughput (volumetric + spatial + WDM) with higher complexity and integration.

## 2. Schematic and implementation (enabling)
```text
Input (λ/WDM, distribution) 
  → 3D stack of membranes/cavities (G2 fast EO and/or G3 PCM+EO, by planes/channels)
  → F2 diffractive/metasurface stage (spatial mixing/tensorization, programmed or fixed weights/patterns per variant)
  → A1 PCM cells (NV state/local weighting where applicable)
  → O/E (PD/TIA) → buffers/host.
Control: EO drivers, PCM writing, 3D alignment, OMCC (M0–M3, RAS).
```

## 3. Parameters/variants (indicative, simulated)
- Conceptual metrics (v0.8): throughput ~10.0 TOPS/tile (ceiling), NV ~720 MB/module, BW ~3.5 TB/s, feasibility 1/5 (high risk), high relative cost.
- Variants: G2/G3 ratio, F2 function (fixed vs reconfigurable), PCM allocation, number of planes, interconnection topology, and 3D packaging.

## 4. Operating instructions and risks
1. **Isolate** as an independent candidate (do not block others if there is C&D/a block).
2. Strict control of 3D alignment, losses, crosstalk, and thermal behavior; validate yield (S4).
3. Calibration per stage (membranes, F2, PCM) and GPU/NPU/TPU mode partitioning per block.
4. Treat estimates as a conceptual ceiling subject to S1–S4 validation and E1–E4 experiments.

## 5. Defensive statement
Enabling disclosure as **prior art** with the intent of **public domain (CC0 1.0)** for universal free use/fabrication. Conceptual/simulated, high risk, no warranty or FTO.
