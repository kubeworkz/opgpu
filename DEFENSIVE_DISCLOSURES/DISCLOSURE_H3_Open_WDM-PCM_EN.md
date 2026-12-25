> English translation of `DISCLOSURE_H3_Open_WDM-PCM.md`. The Spanish version is the filed record.

# Defensive disclosure / prior art — H3 strategy: Open WDM-PCM (A1 + G1 + B3)

- **Candidate:** H3 — Open WDM-PCM (P1 priority: open/feasible)
- **Version/status:** v0.8.0-research (conceptual/simulated), [DATE of preparation/update]: 2026-11-19 (v0.8 base: 2026-11-17)  | v0.8 base commit: cd58339/302cb2f/ba1cf7c; update: 5c4a1f8 (main) | Release v0.8: https://github.com/Eremosisima/multilambda-voxel-sim/releases/tag/v0.8.0-research | Zenodo: Concept DOI: 10.5281/zenodo.24323250; version DOI v0.3.0-hardware (published): 10.5281/zenodo.24374387; remaining per-version DOIs: pending confirmation/registration | ip.com ID: [PENDING AFTER SUBMISSION]
- **Authors/rights holders:** eremosisima; Contreras, Francisco Javier (confirm affiliation/ORCID and explicit consent to CC0 dedication by all rights holders). **Source:** https://github.com/Eremosisima/multilambda-voxel-sim (`candidates/H3-open-wdm-pcm/`, `hardware/`)
- **Dedication:** public domain (CC0 1.0, goal) + defensive disclosure/prior art. No warranty, no FTO.

## 1. Technical summary
A combination of **non-volatile PCM-MZI weights/compute (A1, Sb₂S₃)** + **fixed-thickness passive thin-film membranes/filters (G1, interference by $n\cdot d$)** + **resonant/WDM bank (B3)**. It targets high non-volatile capacity with maximum feasibility and lower relative cost, using passive dielectric elements and well-known principles (F–P/thin film, MZI, WDM).

## 2. Schematic and implementation (enabling)
```text
λ1..λn ─ MUX/WDM ─┬─ microring/resonant filter bank (B3) ────────┐
                  └─ MZI cells with Sb₂S₃ PCM phase/weight (A1, NV) ────┤─ combiner ─ O/E (PD/TIA)
G1 elements: passive sheets/filters of fixed thickness d, index n (selection by n·d, λ)
Control: optical/thermal PCM write pulses (multilevel set/reset), bias/calibration, interferometric readout.
Memory: M3 NV in PCM; M1/M0 by propagation/resonance; OMCC management.
```

## 3. Parameters/variants (indicative, simulated)
- Multilevel Sb₂S₃ PCM (segmented/tapered cells), writing by controlled pulses; 4b/5b modes depending on noise/variability.
- WDM channels λ1..λn; G1 filters by optical thickness $n\cdot d$; B3 resonators for density/spectrum.
- Conceptual metrics (v0.8): throughput ~3.5 TOPS/tile, NV ~160 MB/module, BW ~1.6 TB/s, relatively high feasibility (3/5), low relative cost, open profile.
- Variants: number of channels, MZI geometry, G1 stacking, thermal partition, redundancy/spares.

## 4. Operating instructions
1. Calibrate the phase↔PCM level (multilevel) map and compensate drift.
2. Load stationary weights (NV inference) and use WDM for parallelism.
3. Sequence PCM writing to limit thermal crosstalk; monitor with OMCC/RAS.
4. Verify link/thermal margins (S1) and system performance (S2) before scaling.

## 5. Defensive statement
Enabling disclosure published as **prior art** to prevent registration/patenting of what is described by third parties, and with the intent of **public domain (CC0 1.0)** for universal free use/fabrication. Conceptual/simulated, no warranty or FTO.
