# G2 — Thin-film Membrane Stack (EO-tuned), Fast Core

> **P1 priority candidate (overall leader / speed-BW)**. Independent repository for isolation against C&D or other blocking.  
> **Public domain (stated goal):** strategy, design, schematics, and instructions for **free use by everyone**, published as **prior art/defensive disclosure** to make registered ownership by third parties harder (see `../../PUBLIC_DOMAIN_DEDICATION.md`; no absolute guarantee). Current license transition per `IP_AND_OPEN_HW.md`.

## Summary
Stack of **thin-film membranes/cavities (Fabry–Pérot)** with tuning by **electro-optic (EO) index**. Compute and channel selection rely on **constructive/destructive interference by optical thickness $n d$ and $\lambda$**, enabling compact cores with high speed, high bandwidth, and good volumetric density.

## Objective metrics (conceptual, v0.8)
| Metric | Value |
|---|---:|
| Throughput | 5.5 TOPS/tile |
| Effective memory | 192 MB/module (low NV) |
| Bandwidth | 3.2 TB/s |
| Inference / reconfig latency | 3 ps / 1e-11 s |
| Cost (idx / unit, est.) | 1.85 / $6,200 |
| Feasibility / reliability | 2/5 / 0.738 |
| **Objective overall** | **0.712 (top)** |
| Balanced eff. TOPS | 5.42 (static 5.50 / dynamic 5.50 / mem-bound 5.25) |
| TOPS/cm³ / MB/cm³ | 0.183 / 6.40 |
| Sensitivity P(top5) | **0.985** (μ rank 2.11, very robust) |

## Strengths
- **Robust overall leader**: excellent balance of speed-capacity-density in static, dynamic, and memory-limited scenarios.
- **Ultra-fast reconfiguration** (EO) and high volumetric density via vertical stacking/WDM in the core.
- Ideal for compact dynamic/streaming compute cores.

## Risks and trade-offs
- **Limited NV memory**: requires an external persistent-weight strategy (pair with M1/A1/H3).
- Dependency on EO platforms (e.g. TFLN/BTO) and thermal/phase control → **relevant for FTO and isolation**.
- Medium-low feasibility; conceptual/not validated.

## Licenses and public domain
- **Goal:** dedication to the **public domain (CC0 1.0)** for universal free use and as **prior art/defensive disclosure** (see `../../PUBLIC_DOMAIN_DEDICATION.md`).
- **Current licenses (this version, until transition):** Apache-2.0 (code), CERN-OHL-S v2 (hardware), CC BY-SA 4.0 (docs). See `NOTICE`, `IP_AND_OPEN_HW.md`.

## Status
Conceptual / open research. See `DESIGN.md`, `metrics.json`. Independent repo for isolated withdrawal if needed.
