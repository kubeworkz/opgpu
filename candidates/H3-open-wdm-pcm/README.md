# H3 — Open WDM-PCM (A1 + G1 + B3)

> **P1 (open/feasible, short-term)** priority candidate of the Open Photonic GPU program. Independent repository for isolation: if this project needs to be withdrawn (e.g. C&D), the other candidates continue.  
> **Public domain (stated goal):** strategy, design, schematics, and instructions for **free use by everyone**, published as **prior art/defensive disclosure** to make registered ownership by third parties harder (see `../../PUBLIC_DOMAIN_DEDICATION.md`; no absolute guarantee). Current license transition per `IP_AND_OPEN_HW.md`.

## Summary
Combination of **PCM-MZI weights/compute (A1, reference)** + **fixed-thickness thin-film membranes/filters (G1, passive)** + **resonant bank/WDM (B3)**. It uses constructive/destructive interference by optical thickness $n d$ in passive elements and coherent interferometric compute to achieve **good NV capacity with the highest feasibility and lowest relative cost** among the hybrids.

## Objective metrics (conceptual, `objective_combo_analysis`, v0.8)
| Metric | Value |
|---|---:|
| Throughput | 3.5 TOPS/tile |
| Effective NV memory | 160 MB/module |
| Bandwidth | 1.6 TB/s |
| Inference / reconfig latency | 18 ps / 2e-5 s (PCM, slow) |
| Cost (idx / unit, est.) | 1.40 / $3,600 |
| Feasibility / reliability | 3/5 / 0.425 |
| Objective overall | 0.574 |
| **Open access (feasibility+price)** | **0.906** (leader among hybrids) |
| TOPS/cm³ / MB/cm³ | 0.088 / 4.00 |
| Eff. static / dynamic / mem-bound / balanced | 3.48 / 3.94 / 2.98 / 3.47 TOPS |
| Sensitivity P(top5) | 0.21 (μ rank 7.01) — penalizes speed, but stands out in feasibility/price |

## Strengths
- **Maximum feasibility and open/accessible profile:** mostly standard dielectric passive elements (SiN/SiO₂/TiO₂, etc.) + A1 reference design.
- **Non-volatile memory and incremental path** from the base architecture; good capacity via WDM/passive stacking.
- **Smaller dependency surface** on proprietary EO/RF blocks compared with high-speed alternatives.

## Risks and trade-offs
- Slow reconfiguration (PCM) and lower dynamic agility; performance subject to passive fabrication tolerances.
- **Conceptual/simulated** results, not measured and not ready for fabrication.

## Composition and replaceable blocks
- A1: MZI mesh + Sb₂S₃ weights (NV). B3: WDM resonators/rings. G1: fixed-thickness membranes/filters (interference by $n d$).
- Modular interfaces (optical/thermal/OMCC control) allow replacing resonators or layer materials.

## Licenses and public domain
- **Goal:** dedication to the **public domain (CC0 1.0)** for universal free use and as **prior art/defensive disclosure** (see `../../PUBLIC_DOMAIN_DEDICATION.md`).
- **Current licenses (this version, until transition):** Code Apache-2.0 (`LICENSE`), Hardware/designs CERN-OHL-S v2 (`LICENSE-HARDWARE`), Documentation CC BY-SA 4.0 (`LICENSE-docs`).
- See `NOTICE`, `AI_AUTHORSHIP_NOTE.md`, `IP_AND_OPEN_HW.md`.

## Status
**Conceptual / open research.** It is not a product or a validated design. See `DESIGN.md` and `metrics.json`.
