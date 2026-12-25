# Mission and open adoption strategy (Open Hardware)

## 1. Project goal

This repository is **not** planned as a closed product to be developed and sold by its authors. It is an **open set of proposals, models, data, and reproducible experiments** so that **third parties with technical capacity and capital** can implement, fabricate, and scale the technology (OPGPU: voxelized photonic memory/compute, PCIe/OpenCL interface, GPU/NPU/TPU modes, OMCC coprocessor).

The goal is to **maximize accessibility and adoption** of the technology through radical openness of knowledge and design.

## 2. Why open: access and downward price pressure

- **Reciprocal hardware licensing (CERN-OHL-S v2):** hardware designs and their derivatives, when distributed, must stay open under reciprocal terms. This lets any implementer study, modify, fabricate, and sell products based on the design, and makes those improvements available again.
- **Competition and no lock-in:** with no single proprietary design, many actors can fabricate and offer compatible solutions. Competition, second sourcing, and transparent costs/design tend to **reduce margins and prices** compared with closed alternatives.
- **Reproducibility and risk reduction:** simulations, parameters, assumptions, and data (P1–P3, system) are published to lower the entry barrier for R&D and to allow independent validation.
- **Important clarification:** open licenses **do not set or impose a sale price** by themselves, and do not guarantee a low price in every market. Their effect is to enable replication and competition; final conditions depend on manufacturing costs, supply chain, regulation, certification, and market. The project explicitly promotes implementations aimed at **accessible cost** and broad availability.

## 3. What this repository offers an implementer

| Area | Content | Use for the implementer |
|---|---|---|
| **Architecture and schematics** | OPGPU concept (extruded brush, M0–M3 hierarchy, PCIe/E-O-O-E, OpenCL, NPU/TPU, OMCC) | Reference base for product design and system/photonic partitioning |
| **Modeling and data** | P1 (multilevel PCM, thermal/crosstalk), P2 (noise/endurance/retention), P3 (variability, 4b/5b modes, M2 refresh), system simulation with OMCC | Initial parameters, margins, trade-offs, and backing for sizing |
| **Reproducible simulations** | Python scripts, CSV/JSON/figures/reports outputs | Verification, scenario exploration, and starting point for higher-fidelity models |
| **Publication/ownership context** | Authorship notes, disclosure strategy, provenance review, licenses | Defensive disclosure/prior art and open-use framework |

## 4. Suggested path for implementers (with capital/capacity)

1. **High-fidelity validation:** optical FDTD/FEM simulation and transient 3D thermal FEM, material characterization (Sb₂S₃, VO₂, azobenzene, spiropyran), and process characterization.
2. **Staged prototyping:** cell/voxel → bristle/channel → tile (MVM/memory) → brush module → integration with PCIe edge and laser/PD transducers.
3. **Control and software:** OMCC/CP firmware, driver/runtime compatible with the described OpenCL model, closed-loop calibration, and RAS.
4. **Industrialization and access:** BOM/process optimization for cost, safety compliance (laser/thermal), interoperability (PCIe), and manufacturing/licensing strategies that favor availability and accessible price.
5. **Contribution back:** publish improvements, characterization data, and derivatives under the licenses to strengthen the open ecosystem.

## 5. Principles

- **Openness:** designs, data, and methods publicly accessible.
- **Reproducibility:** traceable assumptions, parameters, and scripts.
- **Enablement, not exclusivity:** meant for others to build and compete.
- **Accessibility:** explicit aim to lower barriers and encourage achievable prices and conditions through openness.
- **Responsibility:** implementations must address safety, regulatory compliance, and intellectual property review (FTO/patents) as applicable.

## 6. Licensing (summary)

- Hardware/designs (`hardware/`): **CERN-OHL-S v2** (`LICENSE-HARDWARE`).
- Code: **Apache-2.0** (`LICENSE`).
- Documentation: **CC BY-SA 4.0** and/or licenses indicated per component (`LICENSE-docs`, `README`).

See `README.md`, `LICENSE*`, `NOTICE`, and `AI_AUTHORSHIP_NOTE.md` for details. This document states the project intent and is not legal advice or a contractual price commitment.
