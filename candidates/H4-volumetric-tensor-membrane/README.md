# H4 — Volumetric Tensor Membrane (G2/G3 + F2 + A1)

> Prioritized candidate **P1 (capacity ceiling, high risk → isolate)**. Independent repository: it can be withdrawn without affecting other candidates.  
> **Public domain (stated goal):** strategy, design, schematics, and instructions for **free use by everyone**, published as **prior art/defensive disclosure** to make registered ownership by third parties harder (see `../../PUBLIC_DOMAIN_DEDICATION.md`; no absolute guarantee). License transition as per `IP_AND_OPEN_HW.md`.

## Summary
Combines **stacked membrane cores (G2/G3)** in 3D + a **diffractive/metasurface stage (F2)** for global mixing + **A1 (NV PCM)** where suitable. Aims for the **maximum capacity and throughput** (volumetric + spatial + WDM) with higher complexity.

## Objective metrics (conceptual, v0.8)
| Metric | Value |
|---|---:|
| Throughput | 10.0 TOPS/tile |
| Effective NV memory | 720 MB/module |
| Bandwidth | 3.5 TB/s |
| Inference / reconfiguration latency | 8 ps / 5e-10 s |
| Cost (idx / std. unit) | 3.00 / $12,000 |
| Feasibility / reliability | 1/5 / 0.487 |
| Objective overall | 0.674 |
| **Balanced eff. TOPS** | **9.49** (9.98 / 11.50 / 7.00) |
| TOPS/cm³ / MB/cm³ | 0.111 / 8.00 |
| Pareto | price-performance vs capacity; feasibility vs speed; open-access vs capacity |
| Sensitivity P(top5) | **0.905** (μ rank 3.12, robust in ranking) |

## Strengths
- **Capacity/throughput ceiling** and best balanced performance across scenarios; leader in gross capacity and memory density.

## Risks and trade-offs
- **Low feasibility**, high cost, and complexity (alignment, diffractive+3D integration, thermal/phase control).
- Multiple blocks with potential FTO sensitivity (EO/diffractive) → isolation recommended.

## Licenses and public domain
- **Goal:** dedication to the **public domain (CC0 1.0)** for universal free use and as **prior art/defensive disclosure** (see `../../PUBLIC_DOMAIN_DEDICATION.md`).
- **Current licenses (this version, until transition):** Apache-2.0, CERN-OHL-S v2, CC BY-SA 4.0. See `IP_AND_OPEN_HW.md`.

## Status
Conceptual / high-performance exploratory. See `DESIGN.md`, `metrics.json`. Independent repo for risk containment.
