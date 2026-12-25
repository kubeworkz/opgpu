# OPGPU — Risk analysis, state of the art, and mitigations by strategy

> **Date:** 2026-11-19
> **Scope:** conceptual/simulated work (S1–S4). These are not measurements, a BOM, FTO, or a guarantee of performance/fabrication. Numerical estimates come from the models in the `open-photonic-gpu` repository (commit `499b613`, branch `main`).
> **Authors/rights holders referenced:** eremosisima; Contreras, Francisco Javier (subject to confirmation of consent/CC0).

---

## 0. Comparative risk summary

**2026-11-19 update (v0.9-disaggregated):** architecture revised to "PCIe transceiver + remote photonic module over fiber with liquid cooling". This resolves the thermal risk as the main limit and relaxes the form factor.

| Candidate | Dimension | Current viability (S4) | Effective yield (best route) | Estimated overall risk | E2E success probability (conceptual, 0–1) | Recommended priority |
|---|---|---:|---:|:---:|:---:|---:|
| **H3** Open WDM-PCM | 2.5D | 0.676 | 0.86 | **Moderate-low** | **0.70–0.85** ↑ | **P1 (base)** |
| **G3** PCM+EO Membrane | 2.5D | 0.630 | 0.89 | **Moderate** | **0.60–0.75** ↑ | P1 (balance) |
| **G2** EO Membrane | 2.5D | 0.656 | 0.90 | **Moderate** | **0.55–0.70** ↑ | P1 (speed) |
| **H1** Brush NV 3D | 3D | 0.531 | 0.78 | **High** | **0.35–0.55** ↑ | P1 after validating 2.5D |
| **H4** 3D volumetric tensor | 3D | 0.484 | 0.74 | **Very high** | **0.25–0.45** ↑ | P1 after H1 |

*Orientational (conceptual) probabilities: they combine modeled yield, integration viability, platform maturity, thermal risk, 3D alignment, FTO, and process dependency. Probabilities increased by ~10–15% with the disaggregated architecture (thermal resolved, form factor relaxed). They are not statistical predictions.*

---

## 1. H3 — Open WDM-PCM (A1+G1+B3, 2.5D)

**Profile:** lowest-risk base route. Dielectric passives + A1 reference, NV, lower dependence on sensitive EO/RF, open access.

**Change with the disaggregated architecture:** the H3 photonic module now resides in a remote module with liquid cooling (cold plate or immersion). This resolves the thermal risk as the main limit: feasible PCM duty cycle rises from ~0.12 to **0.5–1.0** (continuous writing without violating the VO2 margin). Yield improves (larger chip or multiple small optically interconnected chips). Fiber-chip coupling with lenses/GRIN allows ±5 µm margin (IL 0.5–1.5 dB vs 2–5 dB on a PCIe card).

### Main risks
| # | Risk | Category | Impact | Prob. | Mitigation | State of the art |
|---|---|---|---:|---:|---|---|
| 1 | **Thermal: PCM writes (~300 °C) affect neighboring rings/VO2** | Thermal | **Low** (resolved) | Low | **Liquid cooling in the remote module** (cold plate/Fluorinert), duty cycle 0.5–1.0 feasible, optional OMCC sequencing. | Thermal was the main limit on an integrated card. With liquid cooling, the VO2 margin holds even with continuous PCM writing. |
| 2 | **Thermal drift of resonators (rings/WDM)** | Optical/phase | Medium | Medium | Closed-loop calibration (A/B); design robust to dn/dT (~80 pm/K). | Thermal tuning of rings is well known; active stabilization is used in commercial PICs, but it consumes power. |
| 3 | **PCM endurance (cycles until degradation)** | Reliability | Medium | Low-Medium | Weight-stationary (low rewrite fraction); OMCC wear-leveling/re-mapping. | Photonic PCM is reported at ~10⁶ cycles (model used); sufficient for inference, limited for continuous training. |
| 4 | **Accumulated IL and link loss** | Optical | Medium | Low | MZIs + WDM banks; modeled IL ~10.4 dB with link margin ≥10.6 dB (S1). | PICs with IL ≤10 dB are feasible; the margin shrinks with crossings and length. |
| 5 | **Process variability (n, d, couplings)** | Fabrication | Medium | Medium | Monte Carlo + ECC + spares (S4: effective yield 0.86 with optimization). | 2.5D with standard SiPh processes (open foundry) is mature; PCM variability is the dominant factor. |
| 6 | **FTO / third-party patents (photonic PCM, WDM banks)** | Legal/IP | Medium | Medium | Defensive disclosure (TDCommons, Zenodo, GitHub), open architecture, use of public references (A1, B3). | Active IP exists in photonic PCM and resonators; openness + prior art reduces risk but does not eliminate it. |
| 7 | **Scaling to WS/DC (more modules)** | System | Low | Low | Common PCIe/DMA platform + OMCC queues (S3). | Multi-chip scaling with PCIe/Gen4 is well known; modeled E2E latency 0.16–12 ms per workload. |

**Signal attenuation (optical risk):**
- Total path IL: **~10.4 dB** (S1 model). Main source: crossings, couplings, propagation.
- Target ER: **≥10 dB** for BER ≤1e-9 with laser ≥8 dBm (S1 sensitivity).
- Modeled average SNR: **~13.2 dB** (p5: 12.6 dB); closed-loop calibration recovers margin.
- Dominant loss in the worst case: cross-thermal coupling between PCM cells and neighboring rings.

---

## 2. G3 — Hybrid PCM+EO membrane (2.5D)

**Profile:** balance of NV + fast tuning. PCM (NV) co-integration + EO (fast trim/reconfiguration).

### Main risks
| # | Risk | Category | Impact | Prob. | Mitigation | State of the art |
|---|---|---|---:|---:|---|---|
| 1 | **PCM/EO thermal co-integration (local isolation)** | Thermal/fabrication | High | Medium-High | Local trenches, duty-cycled writes, OMCC sequencing; isolation between PCM and EO zones. | Hybrid PCM+EO membranes are emerging; monolithic co-integration is reported in prototypes, but PCM thermal behavior remains a limit. |
| 2 | **Cross degradation PCM→EO (thermal stress on EO materials)** | Reliability | High | Medium | Strict sequencing, thermal buffers, post-write drift characterization. | EO materials (e.g. thin-film LiNbO3, polymers) are sensitive to 300 °C; compatibility depends on the stack. |
| 3 | **Higher IL than H3 (more complex hybrid routes)** | Optical | Medium | Medium | Optimized coupler design; modeled IL ~7.1 dB (better than H3 on the direct route). | Thin membranes reduce effective length; fiber-chip couplings remain a challenge in PICs. |
| 4 | **PCM multilevel repeatability** | Reliability | Medium | Medium | Closed-loop calibration, quantized levels, ECC. | Photonic multilevel PCM is reported experimentally (4–5 bits/cell in demonstrators); long-term repeatability is still under study. |
| 5 | **Process yield (hybrid variability)** | Fabrication | Medium | Medium | Optimization (EO trim + PCM scheduling + improved coupling): effective yield 0.89 (S4). | Hybrid processes (SiPh + PCM + EO) need more steps and metrology; typical yield is lower than pure SiPh. |
| 6 | **FTO / IP in EO thin-film (LiNbO3, BaTiO3, polymers)** | Legal/IP | Medium | Medium | Use of open platforms (A1/G1) + defensive disclosure. | Thin-film LiNbO3 has active IP; EO polymers and BaTiO3 have fewer restrictions but variable maturity. |
| 7 | **Dependence on EO/RF drivers** | System | Low-Medium | Medium | Common platform; discrete or integrated drivers depending on volume. | High-speed EO drivers are commercial but expensive; monolithic integration is active research. |

**Signal attenuation:**
- Total path IL: **~7.1 dB** (better than H3).
- Target ER: **≥10 dB**, laser ≥4 dBm (S1).
- Modeled average SNR: **~14.8 dB** (p5: 14.1 dB); better margin than H3.
- Main loss: hybrid coupling and PCM↔EO crossings.

---

## 3. G2 — Tuned EO membrane (2.5D)

**Profile:** maximum reconfiguration speed (EO, ps–ns). No 300 °C PCM writing. Limited NV capacity.

### Main risks
| # | Risk | Category | Impact | Prob. | Mitigation | State of the art |
|---|---|---|---:|---:|---|---|
| 1 | **Limited NV persistence (EO volatility)** | Memory | High | High | M2 refresh (VO2), external buffer, weight-stationary with periodic reload. | EO is intrinsically volatile; persistence depends on the refresh architecture. |
| 2 | **Dependence on EO platform/driver** | System/Fabrication | High | Medium | Common platform; commercial or discrete drivers; modular isolation. | Thin-film LiNbO3, EO polymers, BaTiO3: variable maturity and cost. |
| 3 | **EO/RF driver power at high speed** | Energy | Medium | Medium | Low-power design, duty cycle, batching. | High-speed EO drivers consume significant power; active optimization in PICs. |
| 4 | **Resonator stability under EO tuning** | Optical | Medium | Medium | EO trim + resonator stabilization + spare channels (S4); effective yield 0.90. | EO tuning of resonators is well studied; aging/temperature drift requires calibration. |
| 5 | **IL and coupling in EO membranes** | Optical | Medium | Low-Medium | Coupler design; modeled IL ~6.7 dB (best among candidates). | Thin EO membranes have efficient coupling in demonstrators; industrial scaling is in progress. |
| 6 | **FTO / IP in thin-film LiNbO3 and EO drivers** | Legal/IP | Medium | Medium | Alternative platforms (EO polymers) + defensive disclosure. | Active IP in thin-film LiNbO3 (patented processes); EO polymers have fewer restrictions. |
| 7 | **Sensitivity to phase noise/jitter at high speed** | Optical/system | Medium | Medium | Margin design, calibration, ECC. | Phase noise in high-speed EO modulators is well known; mitigation through design and calibration. |

**Signal attenuation:**
- Total path IL: **~6.7 dB** (best among 2.5D candidates).
- Target ER: **≥10 dB**, laser ≥4 dBm (S1).
- Modeled average SNR: **~13.5–14 dB** (depends on EO configuration).
- Main advantage: no PCM thermal loss; main weakness: volatility.

---

## 4. H1 — Membrane-Brush NV 3D (A1+G3+3D)

**Profile:** high volumetric NV capacity. Higher risk due to 3D integration, alignment, thermal behavior, and yield.

### Main risks
| # | Risk | Category | Impact | Prob. | Mitigation | State of the art |
|---|---|---|---:|---:|---|---|
| 1 | **3D integration (inter-plane alignment, yield per plane)** | Fabrication | Very high | High | Modular 3D partitioning + re-mapping spares + thermal vias/manifold; improved (metrology/calibrated) process. | 3D photonic integration is active research; limited demonstrators, yield and alignment are the main challenges. |
| 2 | **3D heat extraction (manifold, strict sequencing)** | Thermal | Very high | High | Strict OMCC sequencing + vertical/lateral isolation + manifold cooling; duty ≤0.12 in the worst case (S1). | 3D dissipation is a known limit in electronics and photonics; manifold cooling is an emerging solution. |
| 3 | **Accumulated IL across planes (crossings, vias, length)** | Optical | High | High | Short route design, efficient couplers; modeled IL ~11.1 dB. | IL in 3D grows with the number of planes; demonstrators report 10–15 dB in simple stacks. |
| 4 | **Low effective yield in baseline (0.796)** | Fabrication | High | High | Improved process + optimization: effective yield 0.78 (S4, still low vs 2.5D). | Yield in 3D photonics is typically lower than 2.5D; it requires strict process control. |
| 5 | **Thermal/optical crosstalk between planes** | Thermal/optical | High | Medium-High | Vertical/lateral isolation, sequencing, spread-out layout. | 3D crosstalk is reported in the literature; mitigation through design and spacing. |
| 6 | **FTO / IP in 3D photonic integration** | Legal/IP | Medium | Medium | Defensive disclosure, use of open references. | 3D integration has active IP in packaging and processes; less in specific architectures. |
| 7 | **Packaging and thermomechanics (CTE, stress)** | Fabrication | Medium | Medium | CTE matching design, buffers, characterization. | 3D photonic packaging is an industrial challenge; solutions are in progress. |

**Signal attenuation:**
- Total path IL: **~11.1 dB** (higher than 2.5D).
- Target ER: **≥10 dB**, laser ≥8 dBm (S1).
- Modeled average SNR: **~11.3 dB** (p5: 10.5 dB); lower margin than 2.5D.
- Main loss: inter-plane crossings and accumulated length.

---

## 5. H4 — Volumetric Tensor Membrane (G2/G3+F2+A1, 3D)

**Profile:** capacity/throughput ceiling. Highest risk and process sensitivity. Very demanding integration.

### Main risks
| # | Risk | Category | Impact | Prob. | Mitigation | State of the art |
|---|---|---|---:|---:|---|---|
| 1 | **Complex 3D integration (hybrid: G2/G3+F2+A1)** | Fabrication | Very high | Very high | Hierarchical partitioning + alignment/calibration loops + higher redundancy; pilot-line stabilized. | Hybrid 3D integration (EO+PCM+diffractive) has no mature demonstrators; it is exploratory. |
| 2 | **Distributed and active thermal load (multiple sources)** | Thermal | Very high | Very high | Aggressive sequencing + high-capacity spreading/manifold + active stabilization; duty ≤0.18 spread-out (S1). | Dissipation in hybrid stacks is a critical limit; active stabilization consumes power. |
| 3 | **Very high IL (complex routes, diffractive)** | Optical | Very high | High | Optimized design; modeled IL ~12.4 dB (highest among candidates). | IL in 3D diffractive systems is high; efficiency of diffractive functions depends on fabrication. |
| 4 | **Very low effective yield in baseline (0.592)** | Fabrication | Very high | Very high | Pilot-line stabilized + optimization: effective yield 0.74 (S4, still low). | Yield in hybrid 3D is typically very low; it requires state-of-the-art process control. |
| 5 | **Multi-axis alignment/calibration** | Fabrication/system | High | High | Calibration loops + metrology; redundancy (26% area). | Sub-micrometer alignment in 3D is a challenge; advanced metrology is needed. |
| 6 | **Sensitivity to process variability** | Fabrication | High | High | Pilot-line stabilized process; redundancy, ECC, re-mapping. | Variability in hybrid 3D processes is high; statistical control is needed. |
| 7 | **FTO / IP in 3D diffractive and metasurfaces** | Legal/IP | Medium-High | Medium | Defensive disclosure, use of open references. | Metasurfaces/diffractives have active IP; specific architectures may have restrictions. |
| 8 | **H4 does not reach the BER threshold in the laser/ER sweep (model)** | Optical/system | High | Medium | Requires higher ER, a more powerful laser, fine calibration; validation with measurements. | The S1 model indicates H4 does not reach BER ≤1e-9 in the nominal sweep; it requires optimization. |

**Signal attenuation:**
- Total path IL: **~12.4 dB** (highest among candidates).
- Target ER: **≥10 dB**, but **H4 does not reach the BER ≤1e-9 threshold** in the nominal sweep (S1 sensitivity); it requires higher ER, laser ≥10 dBm, or advanced calibration.
- Modeled average SNR: **~10.5 dB** (p5: 9.6 dB); lower margin.
- Main loss: complex routes, diffractive elements, 3D crossings.

---

## 6. Cross-cutting risks (all strategies)

| # | Cross-cutting risk | Category | Impact | Prob. | Global mitigation |
|---|---|---|---:|---:|---|
| T1 | **No experimental validation (S1–S4 are simulations)** | Methodological | High | 1.0 | E1–E4 transition with metrology; model recalibration. |
| T2 | **Undefined process/foundry dependency** | Fabrication | High | High | Define the target process (open SiPh, commercial foundry); E1 characterization. |
| T3 | **FTO not guaranteed (third-party patents)** | Legal/IP | High | Medium | Defensive disclosure (TDCommons, Zenodo, GitHub), prior art, specific FTO search before fabrication. |
| T4 | **No real BOM/cost (conceptual estimates)** | Economic | Medium | High | Define BOM, volume, supply chain; quotes from foundries/manufacturers. |
| T5 | **No certification/compliance (laser safety, EMC, etc.)** | Regulatory | Medium | Medium | Risk assessment, PPE, regulatory compliance in laboratory/fabrication. |
| T6 | **CC0 not yet effective (pending rights-holder consent)** | Legal/IP | Medium | Medium | Confirm consent, execute `PUBLIC_DOMAIN_DEDICATION.md`. |
| T7 | **No transient 3D FEM / FDTD / real RTL** | Technical | Medium | High | External tools; validation with commercial/academic simulators. |
| T8 | **System scaling (queues, batching, OpenVINO partitioning)** | System | Medium | Medium | S3 modeled; validation with real kernel traces (GEMM/conv/attention). |

---

## 7. Prioritization recommendations

1. **H3 (base):** lowest overall risk, highest viability, open access. Start E1 with H3 to close S1–S4 with measured data.
2. **G3/G2 (balance/speed):** mature in parallel with H3; modular isolation of EO/RF dependencies.
3. **H1/H4 (3D capacity):** only after validating 2.5D (H3/G3) and maturing 3D thermal behavior, yield, and packaging.
4. **Defensive disclosure:** keep TDCommons/Zenodo/GitHub updated to strengthen prior art.
5. **Specific FTO search:** before any investment in fabrication, perform a patent search by candidate/region.

---

## 8. Methodological notes

- **Success probabilities:** conceptual estimates based on modeled yield, integration viability, platform maturity, and thermal/optical risk. They are not statistical predictions; they serve as a prioritization guide.
- **Signal attenuation:** IL, SNR, and ER values come from S1 (link/thermal) and S4 (variability/yield) models. They require recalibration with E1 measurements.
- **State of the art:** general references (Wuttig et al., 2017; Feldmann et al., 2019; SiPh/PCM/EO literature). It is not a systematic review.
- **FTO:** defensive disclosure creates prior art but does not guarantee freedom to operate. A specific patent search is necessary before fabrication/commercialization.

---

*Conceptual document; it is not legal advice, a design ready for fabrication, or a guarantee of performance/FTO.*
