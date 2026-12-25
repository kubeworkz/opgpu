> English translation of `DISCLOSURE_H1_Membrane_Brush_NV.md`. The Spanish version is the filed record.

# Defensive disclosure / prior art — H1 strategy: Membrane-Brush NV (A1 + G3 + 3D brush)

- **Candidate:** H1 — Membrane-Brush NV (P1 priority: volumetric scaling/NV capacity)
- **Version/status:** v0.8.0-research (conceptual/simulated), [DATE of preparation/update]: 2026-11-19 (v0.8 base: 2026-11-17)  | v0.8 base commit: cd58339/302cb2f/ba1cf7c; update: 5c4a1f8 (main) | Release v0.8: https://github.com/Eremosisima/multilambda-voxel-sim/releases/tag/v0.8.0-research | Zenodo: Concept DOI: 10.5281/zenodo.24323250; version DOI v0.3.0-hardware (published): 10.5281/zenodo.24374387; remaining per-version DOIs: pending confirmation/registration | ip.com ID: [PENDING AFTER SUBMISSION]
- **Authors/rights holders:** eremosisima; Contreras, Francisco Javier (confirm affiliation/ORCID and explicit consent to CC0 dedication by all rights holders). **Source:** https://github.com/Eremosisima/multilambda-voxel-sim (`candidates/H1-membrane-brush-nv/`, `hardware/`)
- **Dedication:** public domain (CC0 1.0, goal) + defensive disclosure/prior art. No warranty, no FTO.

## 1. Technical summary
A **3D brush-type architecture** that stacks layers/channels, combining **non-volatile MZI-PCM (A1)** with **PCM+EO membranes (G3, interference by $n\cdot d$)**. Aimed at high NV capacity and throughput through volumetric integration and block modularity.

## 2. Schematic and implementation (enabling)
```text
             ("brush" 3D section/stack)
       ┌─ G3 membrane plane (F–P channels, n·d, PCM+EO) ─┐
λ/WDM ─┼─ A1 MZI-PCM plane (NV weights, phase)           ├─ ... N planes ─ vertical vias/waveguides ─ combiner ─ O/E
       └─ additional plane(s) + control/thermal distribution ┘
OMCC: addressing per plane/voxel, M0–M3 arbitration, calibration, and RAS.
```

## 3. Parameters/variants (indicative, simulated)
- Conceptual metrics (v0.8): throughput ~9.0 TOPS/tile, NV ~640 MB/module, BW ~2.6 TB/s, feasibility 2/5, high volumetric density.
- Variants: number of planes, pitch, A1/G3 ratio, optical distribution scheme (broadcast/waveguides), thermal partition between planes, redundancy spares.

## 4. Operating instructions
1. Design thermal partitioning and crosstalk guards between planes (critical for PCM).
2. Calibrate per plane/cell (phase, PCM levels, EO response) and keep maps in OMCC.
3. Sequence NV writes and distribute load to meet thermal windows (S1).
4. Evaluate 3D yield/alignment (S4) before scaling the stack.

## 5. Defensive statement
Enabling disclosure as **prior art** with the intent of **public domain (CC0 1.0)** for universal free use/fabrication. Conceptual/simulated, no warranty or FTO.
