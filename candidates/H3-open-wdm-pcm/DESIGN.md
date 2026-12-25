# H3 Open WDM-PCM — Focused design (conceptual)

## Composition
- **A1 (Interferometric PCM, ref):** MZI/crossbar meshes with Sb₂S₃ PCM weights (inorganic phase-change, NV; thermal/electrical or optical programming near 270–300 °C, calibration), VO₂/spiropyran control; MAC by coherent interference and balanced detection.
- **G1 (Passive fixed-thickness membranes):** dielectric stacks (SiN/SiO₂/TiO₂ baseline; polymer alternatives such as Zeonex/Topas or PMMA/PS as future variants); selective ports by thickness interference n·d.
- **B3 (Resonant WDM bank):** rings/microresonators for spectral parallelism where they add density.

## Operating principle
1. Persistent weights and linear MVM in A1 ($y = W x$ by interference in MZI).
2. G1 multiplexes/selects $\lambda$ channels by optical thickness $n d$ (passive layers), increasing capacity and parallelism in a small volume without fast tuning electronics.
3. B3 complements with resonant WDM summation/selection; OMCC manages addressing, DMA/prefetch, and RAS over M0–M3.

## Memory hierarchy (mapping)
- L3/RAM NV: M1 Sb₂S₃ PCM (weights/tensors). L2/L1: M2 VO₂ + buffers/rings; L1 M3 delays. See `../optical-memory-hierarchy-l1l2l3.md` in the monorepo.

## Reference parameters (conceptual target)
- 3.5 TOPS/tile, 160 MB/module, 1.6 TB/s, 18 ps inference, PCM reconfig 2e-5 s, 4 bits/cell, cost idx 1.4, feas 3/5.

## Interfaces and replaceable alternatives
- **A1 mesh:** replaceable by A2/A3 variants according to FTO/performance.
- **A1 PCM material:** baseline Sb₂S₃, aligned with the hardware docs, `E1_MEASUREMENT_MATRIX.md`, and `OPGPU_TC1_TEST_CHIP_SPEC.md`. Polymer PCM (diarylethene/spiropyran) remains a documented alternative for a future polymer-platform variant, not the baseline.
- **G1 passive:** dielectric materials (SiN/SiO₂/TiO₂/HfO₂, etc.) and standard deposition processes; replaceable by availability.
- **B3:** rings or alternative filters; it may be possible to operate with G1+A1 if simplified.
- Control: documented OMCC/pulse protocol; PCIe/OpenCL interface (conceptual).

## Suggested validation plan
1. TMM of G1 stacks (R/T vs $n,d,\lambda$, tolerances). 2. MZI-PCM model (P1–P3). 3. WDM bank integration and loss budget. 4. Passive cell + PCM cell prototype. 5. FTO per block before fabrication.
