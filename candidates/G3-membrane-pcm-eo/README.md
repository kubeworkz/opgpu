# G3 — Thin-film Membrane Stack (PCM + EO hybrid)

> Prioritized candidate **P1 (NV + speed balance)**. Independent repository for isolation.  
> **Public domain (stated goal):** strategy, design, schematics, and instructions for **free use by everyone**, published as **prior art/defensive disclosure** to make registered ownership by third parties harder (see `../../PUBLIC_DOMAIN_DEDICATION.md`; no absolute guarantee). License transition in force per `IP_AND_OPEN_HW.md`.

## Summary
Stacked thin-film membranes/cavities where interference by optical thickness $n d$ defines channels/weights: **PCM** provides non-volatile retention (base state) and **EO** allows fast index tuning/reconfiguration. High volumetric density with a balance between NV capacity and speed.

## Objective metrics (conceptual, v0.8)
| Metric | Value |
|---|---:|
| Throughput | 5.0 TOPS/tile |
| Effective NV memory | 256 MB/module |
| Bandwidth | 2.8 TB/s |
| Inference / reconfiguration latency | 4 ps / 5e-10 s |
| Cost (idx / est. unit) | 1.75 / $5,800 |
| Feasibility / reliability | 2/5 / 0.487 |
| Overall objective | 0.676 |
| Balanced eff. TOPS | 5.25 (4.99 / 5.75 / 5.00) |
| TOPS/cm³ / MB/cm³ | 0.156 / 8.00 |
| P(top5) sensitivity | **0.915** (μ rank 3.06, robust) |

## Strengths
- **Balance of NV + speed** and high memory/volume density (8.0 MB/cm³).
- Robust under ±30% sensitivity; strong in the dynamic scenario.
- PCM layer and EO layer are separable (replaceable).

## Risks and trade-offs
- Medium reliability/endurance (PCM/cycles) and material integration complexity; EO dependency with FTO implications.
- Conceptual/not validated.

## Licenses and public domain
- **Goal:** dedication to **public domain (CC0 1.0)** for universal free use and as **prior art/defensive disclosure** (see `../../PUBLIC_DOMAIN_DEDICATION.md`).
- **Current licenses (this version, until transition):** Apache-2.0 (code), CERN-OHL-S v2 (hardware), CC BY-SA 4.0 (docs). See `IP_AND_OPEN_HW.md`.

## Status
Conceptual / open research. See `DESIGN.md`, `metrics.json`.
