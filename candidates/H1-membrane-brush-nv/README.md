# H1 — Membrane-Brush NV (A1 + G3 + 3D brush)

> Prioritized candidate **P1 (volumetric NV scaling)**. Independent repository for isolation.  
> **Public domain (stated goal):** strategy, design, schematics, and instructions for **free use by everyone**, published as **prior art/defensive disclosure** to make registered ownership by third parties harder (see `../../PUBLIC_DOMAIN_DEDICATION.md`; no absolute guarantee). License transition in force per `IP_AND_OPEN_HW.md`.

## Summary
Combines **A1 (MZI PCM NV)** + **G3 (PCM+EO membranes, interference by $n d$)** in a **3D brush-type** architecture. Aimed at **high NV capacity and volumetric density** with block modularity.

## Objective metrics (conceptual, v0.8)
| Metric | Value |
|---|---:|
| Throughput | 9.0 TOPS/tile |
| Effective NV memory | 640 MB/module |
| Bandwidth | 2.6 TB/s |
| Inference / reconfiguration latency | 12 ps / 1e-09 s |
| Cost (idx / est. unit) | 2.30 / $9,800 |
| Feasibility / reliability | 2/5 / 0.487 |
| Overall objective | 0.679 |
| Balanced eff. TOPS | 8.17 (8.97 / 10.35 / 5.20) |
| TOPS/cm³ / MB/cm³ | 0.090 / 6.40 |
| Pareto | price-performance vs capacity; feasibility vs speed; open-access vs capacity |
| P(top5) sensitivity | **0.93** (μ rank 2.98, robust) |

## Strengths
- High NV capacity and effective throughput in static/dynamic scenarios; strong in the capacity Pareto front.
- Modular (A1/G3/3D as blocks), a good scaling candidate if integration is solved.

## Risks and trade-offs
- Complex 3D integration/packaging, thermal/phase tolerances, high tile cost and area.
- Conceptual/not validated.

## Licenses and public domain
- **Goal:** dedication to **public domain (CC0 1.0)** for universal free use and as **prior art/defensive disclosure** (see `../../PUBLIC_DOMAIN_DEDICATION.md`).
- **Current licenses (this version, until transition):** Apache-2.0, CERN-OHL-S v2, CC BY-SA 4.0. See `IP_AND_OPEN_HW.md`.

## Status
Conceptual / open research. See `DESIGN.md`, `metrics.json`.
