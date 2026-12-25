# Optical memory hierarchy (RAM / L3 / L2 / L1) and "optical capacitors" (v0.8, conceptual)

> Conceptual analysis that maps the OPGPU memory hierarchy to **RAM–L3–L2–L1–registers** levels, incorporating photonic mechanisms for temporary light storage/retention (resonant cavities, rings, thin film/F–P, slow light) and clarifying the term "optical capacitor". Status: open reference simulation/design (not experimentally validated).  
> **Public domain (stated goal):** free use for everyone; published as **prior art/defensive disclosure** to make registered ownership by third parties harder (see `../PUBLIC_DOMAIN_DEDICATION.md`; no absolute guarantee).

## 1. Clarification: "optical capacitor" and related phenomena

| Concept | What it really is | Does it store "data/light" as memory? | Relevance to OPGPU |
|---|---|---|---|
| **Optoelectronic "optical capacitor"** (light-induced charge) | Dielectric device that separates charge and generates voltage when illuminated (photoelectric/displacement effect) | Transiently stores **electrical energy/charge**, not optical bits addressable by signal content | Potential in sensing, self-powering of nodes, or thresholds, but **not** as a RAM/L1 cell; different from storing photons |
| **Optical condenser (classical optics)** | Lens/lens system that concentrates and collimates light (microscope/projector) | Does not store; it conditions the beam | Useful for coupling/illumination, not for a memory hierarchy |
| **Resonant cavity / Fabry–Pérot (etalon)** | Two reflectors (or thin film/membrane) trap light by bounces and **constructive interference** at resonances; energy remains for a photonic lifetime $\tau \approx Q/\omega$ | **Temporary retention of photons/optical energy** (very fast volatile buffer, capacity limited by modes/energy) | Excellent as L0/L1 buffer, resonant delay line, or selection cell by $n d$ (families B/G) |
| **Ring resonator (micro-ring)** | Closed waveguide; light circulates by total internal reflection/resonant coupling | Temporary retention (typically ns depending on $Q$), tunable | Short buffers/queues, switching, and dense WDM storage (family B), useful in local L1/L2 |
| **Slow light / EIT (coherent storage)** | Reduces group velocity in atomic/controlled media to "stop" pulses | Retains pulse information briefly (ms under specific conditions) with high complexity | Long-term interest for buffers; today low feasibility in an on-chip general compute accelerator (cryogenics/atoms/coherence) |
| **Non-volatile material memory (PCM, photochemical)** | Changes material state ($n$, phase, isomer) that modulates future signals | Stores persistent **state/weights/bits** (not photons in flight) | Base of M1/M0 (NV optical RAM / configuration) |

**Practical conclusion:** for a RAM/cache-type hierarchy in OPGPU, the useful equivalents for *temporary light storage* are **cavities/rings/F–P/membranes** (ultrafast volatile buffers) and, for *data storage*, the material memories (**Sb₂S₃ PCM, VO₂, photochromics**) already defined.

## 2. Proposed hierarchy (mapping to RAM / L3 / L2 / L1)

The hierarchy combines **material state** (addressable weights/data) and **photons in transit/retention** (latency, buffering), managed by the **OMCC** (arbitration, DMA/prefetch, explicit coherence, RAS).

| Level (analogue) | Role in OPGPU | Physical mechanism (families) | Volatility / retention | Typical capacity (conceptual) | Latency / access | Observations |
|---|---|---|---|---|---:|---|
| **Registers / PE-private** | Immediate operands, local accumulators, cell/MAC state | **VO₂** latches/bistables (M2), phase/intensity state in MZI/cell, integrated microcavities | Volatile (ns–µs, hold/refresh) | very small (bits–KB per tile) | ps–ns | Closest to compute (A/B/C/G) |
| **L1 (per tile/core/bristle)** | Working buffers, short queues, immediate reuse, fine alignment | **Micro-rings** (B), **F–P/stacked membranes** cavities (G), delay lines + **azobenzene** (M3), local VO₂ | Volatile, retention by photonic $\tau$ or maintained state | KB–MB per tile | ns (propagation/cavity lifetime) | Constructive/destructive interference at resonance/thickness $n d$ to retain/select; high speed in a small space |
| **L2 (shared in module/tile-cluster)** | Shared work-group buffer, staging, *double buffering* | **VO₂** banks (M2), ring/cavity matrices, WDM buffers | Volatile | MB–tens of MB | ns–tens of ns | Managed by the OMCC (prefetch, DMA↔compute overlap) |
| **L3 / on-chip optical RAM (NV or quasi-static)** | Weights, persistent tensors, tables, device global memory | **Sb₂S₃ PCM** (M1) in cells/membranes/bristles; optional PCM in G3 membranes; **spiropyran** configuration (M0) | **Non-volatile** (M1/M0), reprog. µs–ms (PCM) | tens of MB–GB+ (by scale/3D, e.g. H1/H4/A1-3D) | fast read (optical) / slow-expensive write | Main "optical RAM" for persistent weights/data; wear leveling and verification by OMCC |
| **Host RAM (system)** | Host buffers, large datasets, OS/runtime | Host DDR/HBM via **PCIe + DMA** and E/O-O/E transduction | Volatile (host) | GB–TB (host) | µs+ (PCIe and conversions) | Bottleneck if reuse is low; mitigate with M1 persistence and batching |

> Note: the ranges are indicative and depend on $Q$, losses, scale, technology, and design; they are not guaranteed specifications.

## 3. Role of each photonic mechanism in the hierarchy

### 3.1 Fabry–Pérot cavities and stacked membranes (family G)
- **As a buffer (L1):** the confinement time $\tau$ acts as a delay/temporary storage of optical energy (analogous to a photon "capacitor"). Stacked in bristles/cores they give multiple retention "cells" per wavelength in a **very small volume**.
- **As state memory (L3/M1 when PCM is present):** the same stack with PCM layers sets states by $n d$ (constructive/destructive per $\lambda$), storing weights/channels in a **non-volatile** way with high density.
- **Advantage:** combines temporary storage (resonance) and state storage (thickness/index) in the same compact geometry.

### 3.2 Resonant micro-rings (family B)
- **L1/L2:** buffers and dense WDM switching; temporary retention by resonance and tuning (EO/thermo/PCM) to direct or hold signals.
- **Integration:** ring banks per bristle/tile for local queues and data *reuse*.

### 3.3 Sb₂S₃ PCM (M1) and VO₂ (M2)
- **M1/L3-NV RAM:** high density (multilevel) and retention for weights/constants; expensive write → use for stationary data (NPU/TPU) and persistence.
- **M2/L1-L2 volatile:** fast switching and latches for intermediate results; requires *hold*/thermal management.

### 3.4 Delay and tuning lines (M3, azobenzene)
- **L1/synchronization:** time alignment (optical FIFO), skew compensation, and phase trim; small capacity, critical for interferometric compute coherence.

### 3.5 Slow light / EIT
- **Perspective:** greater controllable retention, but medium/coherence requirements limit its current feasibility as L1/L2 in an integrated accelerator; it is considered **exploratory** compared with cavities/rings/membranes.

## 4. Implications by axis (price, feasibility, speed, reliability, dimensions, capacity)

| Hierarchy choice | Speed | Capacity | Dimensions | Reliability | Feasibility | Price |
|---|---|---|---|---|---|---|
| L1 based on **EO rings/F–P/membranes** (B/G2) | very high | medium (buffer) | very compact | medium (thermal/phase) | medium-low | medium-high |
| L1/L2 in **VO₂ + delays** (M2/M3) | high | medium | compact | medium (endurance/hold) | medium | medium |
| L3/NV RAM in **Sb₂S₃ PCM** (M1, A1/G3/H1) | high read / slow write | **high–very high** (3D/multilevel) | volume-efficient | medium (cycles/retention) | medium | medium |
| **H3 (passives G1 + A1 + B3)** | medium | medium-high | good | medium | **high** | **low-medium** |
| **H1/H4 (3D membrane+PCM)** | medium-high | **maximum** | very high vol. density | medium | low-medium | high |

## 5. Design recommendations (open)
- **Explicit hierarchy managed by the OMCC:** expose L1/L2/L3 as regions with *placement/prefetch/evict/persist* policies (analogous to scratchpad + managed cache), avoiding opaque hardware coherence assumptions.
- **Maximize reuse in photonic L1/L2:** tiling and fused kernels to reduce traffic to M1/host (main latency/energy saving).
- **Combine photon retention and material state:** cavities/rings/membranes for fast buffering (L1) and PCM/PCM membranes for NV capacity (L3) in the same bristle (H1/G3).
- **Incremental path:** L3/M1 PCM + L1/L2 VO₂/rings (base A1/B3/H3) → add stacked F–P membranes (G) for density/speed → EO tuning (G2/H2) as maturity allows.
- **Open documentation:** models of $\tau$, $Q$, IL, write energy, and capacity per level so that implementers can size their hierarchy (see `simulate_opgpu_system.py`, `model_families_development.py`, and outputs in `outputs/`).

## 6. Relation to project documents
- Base architecture and M0–M3 levels: `open-photonic-gpu-v1.md`, `opencl-compatibility.md`.
- Optical memory management/arbitration: `coprocessor-and-improvements.md` (OMCC).
- Families/variants and combinations (incl. G membranes, B rings, H1–H5): `families-and-variants.md`, `family-combinations-openhw.md`.
- Modeling: `model_reliability_p2.py`, `model_variability_p3.py`, `simulate_opgpu_system.py`, `model_families_development.py`.
