> English translation of `DISCLOSURE_G2_Membrane_EO_Fast.md`. The Spanish version is the filed record.

# Defensive disclosure / prior art — G2 strategy: Thin-film Membrane Stack (EO-tuned), Fast Core

- **Candidate:** G2 — Stacked F–P membranes/cavities with electro-optic tuning (P1 priority: speed/BW)
- **Version/status:** v0.8.0-research (conceptual/simulated), [DATE of preparation/update]: 2026-11-19 (v0.8 base: 2026-11-17)  | v0.8 base commit: cd58339/302cb2f/ba1cf7c; update: 5c4a1f8 (main) | Release v0.8: https://github.com/Eremosisima/multilambda-voxel-sim/releases/tag/v0.8.0-research | Zenodo: Concept DOI: 10.5281/zenodo.24323250; version DOI v0.3.0-hardware (published): 10.5281/zenodo.24374387; remaining per-version DOIs: pending confirmation/registration | ip.com ID: [PENDING AFTER SUBMISSION]
- **Authors/rights holders:** eremosisima; Contreras, Francisco Javier (confirm affiliation/ORCID and explicit consent to CC0 dedication by all rights holders). **Source:** https://github.com/Eremosisima/multilambda-voxel-sim (`candidates/G2-membrane-eo-fast/`, `hardware/`)
- **Dedication:** public domain (CC0 1.0, goal) + defensive disclosure/prior art. No warranty, no FTO.

## 1. Technical summary
Fast core based on **thin-film membrane/cavity stacks (Fabry–Pérot)** whose spectral response is tuned by **electro-optic (EO) index change**. Compute/channel selection uses **constructive/destructive interference set by optical thickness $n\cdot d$ and wavelength $\lambda$**, enabling ps–ns reconfiguration, high bandwidth, and high density.

## 2. Schematic and implementation (enabling)
```text
Optical input (λ/WDM) → coupler/waveguide → [F–P stack: dielectric layers of thickness d, index n(V)]
      n(V) modulated by EO field (driver) → resonance/transmission condition per channel (n·d, λ)
→ combined output → O/E (PD/TIA) / control feedback.
Control: EO drivers per channel/cell, thermal bias, phase/spectrum calibration.
```

## 3. Parameters/variants (indicative, simulated)
- Design by $n\cdot d$ and cavity Q; EO tuning (Δn by voltage/field) for fast switching/reconfiguration.
- Conceptual metrics (v0.8): throughput ~5.5 TOPS/tile, BW ~3.2 TB/s, reconfig ~10 ps, low inference latency, feasibility 2/5, overall top among candidates (simulated).
- Variants: number of layers/cavities, EO materials, WDM partitioning, 2D/3D integration, driver architecture (replaceable block for FTO/modularity).

## 4. Operating instructions
1. Define the stack (d_i,n_i) and channel↔λ map.
2. Calibrate the EO response (voltage↔Δn↔spectral shift) and thermal stability.
3. Operate with power/temperature control; decouple the EO module for replacement if there are restrictions.
4. Validate link budgets (S1) and E2E/queues (S3).

## 5. Defensive statement
Enabling disclosure as **prior art** with the intent of **public domain (CC0 1.0)** for universal free use/fabrication. Conceptual/simulated, no warranty or FTO.
