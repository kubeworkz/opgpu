# Minimum manufacturable dimensions (OPGPU) and dimensions of current AI accelerators

> Conceptual reference and comparison document (v0.8).  
> **Part A:** estimated *manufacturable* dimensions for OPGPU proposals, considering photonic process constraints and **feasible thermal control**.  
> **Part B:** typical dimensions/capacities of current **GPU, TPU, and NPU** products for advanced AI work.  
> **Public domain (stated goal):** free use for everyone; published as **prior art/defensive disclosure** (see `../PUBLIC_DOMAIN_DEDICATION.md`; no absolute guarantee).  
> **Notice:** OPGPU estimates are conceptual (not validated designs or foundry DRC). Commercial product figures are approximate, depend on variant/source, and are cited for comparison only.

## Part A — Minimum manufacturable dimensions in OPGPU proposals

### A.1 From theoretical to manufacturable (what changes)

The theoretical dimensions (`outputs/min_dimensions.md`) start from confinement ($\lambda/2n$), $\lambda/4n$ layers, phase length, and ideal thermal limits (P1). In real manufacturing, the following dominate:

| Manufacturable / thermal factor | Typical effect | Assumption used (conceptual) |
|---|---|---|
| Lithography and PIC geometry (SiPh/SiN, 193 nm DUV) | Practical feature > optical limit; waveguides ~0.4–0.5 µm, gaps ~200 nm | Practical feature **150 nm**, waveguide 500 nm |
| Heaters/actuators (doped/PIN, thermo-optic) | Large footprint per active element and contacts | **50 µm** heater length, **6 µm** lateral keepout |
| Thermal isolation (PCM 300 °C, VO₂ < 68 °C) | Trenches/spacing, axial separation, spreading | PCM pitch **20 µm**, axial separation **12 µm**, trench **3 µm**, margin 10 µm |
| Multilayer and 3D registration/alignment | Increases area/volume and reduces yield | **0.5 µm** per layer + alignment margin |
| Electrical/optical routing and access (vias, pads) | Keepout per cell | **5 µm** per side (complex cells) |
| Bend radius (rings) | Sets minimum resonant footprint | **8 µm** (SiPh) / **15 µm** (SiN, conservative) |
| Module thermal management | Heatsink/spreader/TIM, cooling interface | Cooling volume overhead **×1.4**, spreading **×1.25** |
| Yield/packaging/IO | Redundancy, scribe, optics/drivers/enclosure | **×1.3** (yield/packaging) + module overhead |

### A.2 Minimum manufacturable dimensions per cell/element (with feasible thermal control)

Source: `outputs/manufacturable_dimensions.{csv,json,md}`, `model_manufacturable_dimensions.py`.

| Proposal | Composition | Lateral pitch (µm) | Active length (µm) | Layer thickness (nm) | Vertical pitch (µm) | **Cell area (µm²)** | **Cell volume (µm³)** | Feasible thermal control | Manufacturability note |
|---|---|---:|---:|---:|---:|---:|---:|---|---|
| **A1** | MZI + Sb₂S₃/VO₂ (ref) | 20 | 45.0 | 194 | 16.0 | **900** | **14,400** | Doped/PIN micro-heaters for Sb₂S₃, isolation trenches, heat spreader, local sensing; pulsed and scheduled writes (OMCC) | Thermal isolation and contacts dominate; local 300 °C is viable with trenches+spreading while keeping VO₂ < 68 °C |
| **B3** | WDM microring bank | 28 | 44.0 | 194 | 6.0 | **1,232** | **7,392** | Thermo-optic or EO tuning, stabilization (TEC/substrate), resonance locking | Bend radius and tuner/heater footprint dominate; requires thermal stability |
| **G1** | Passive WDM membranes (λ/4n) | 7.0 | 7.0 | 194 | 5.69 | **49** | **279** | No active heating of the stack; only package-level thermal stabilization | nm thickness feasible by deposition; lateral size by registration/coupling openings |
| **G2** | Membranes/F–P EO | 11.0 | 16.0 | 176 | 6.69 | **176** | **1,177** | Electrode/RF thermal load managed by spreading; package stabilization | Electrodes and registration dominate; fast tuning with added interfaces |
| **G3** | Hybrid PCM+EO membranes | 13.0 | 23.0 | 144 | 7.19 | **299** | **2,149** | Localized micro-heaters for PCM layers, trenches, spreading; EO thermal budget | PCM write heat requires isolation even in thin layers |
| **H3** | Open WDM-PCM (A1+G1+B3) | 22 | 79.0 | 194 | 19.69 | **1,738** | **34,218** | PCM heaters + ring tuning + package TEC/spreader; OMCC thermal scheduling | Most practical advanced hybrid: combines PCM thermal needs with passive stacking and resonant control |
| **H1** | Membrane-Brush NV 3D (A1+G3) | 22 | 22 | 144 | 110.75 | **484** | **53,604** | Segmented heaters per voxel, vertical/lateral isolation, integrated spreader/manifold; strict sequencing | 3D manufacturable only with advanced packaging/thermal (thermal vias/microfluidics); yield and heat extraction dominate |
| **H4** | Volumetric tensor (G2/G3+F2+A1) | 20 | 20 | 176 | 118.13 | **400** | **47,251** | Distributed heaters/drivers, high-capacity spreading/cooling, active stabilization | Highest integration/thermal load; requires 3D packaging and aggressive cooling |

**Reading:** feasible thermal control (localized heaters, trenches, spreading, TEC/substrate stabilization, and OMCC sequencing) is the main multiplier over the theoretical minimum in proposals with PCM/thermal actuation (A1, G3, H1, H3, H4). Passive membranes (G1) stay more compact at cell level; rings (B3) are limited by radius and tuning.

### A.3 Estimated OPGPU module size for "decent" AI (conceptual, manufacturable)

Illustrative goals (not specifications): **Edge 50 TOPS / 8 GB**, **Workstation 300 TOPS / 48 GB**, **Datacenter 800 TOPS / 96 GB** per accelerator. Includes conservative manufacturable density factors, yield/packaging (×1.3), and cooling (×1.4). "Equivalent 2D footprint" is the equivalent active area; volume includes thermal management/packaging.

| Proposal | Class | Goal | Est. active area (cm²) | Est. module volume (cm³) | Equivalent 2D footprint | Reference form |
|---|---|---:|---:|---:|---:|---|
| **A1** | Edge | 50 TOPS / 8 GB | 130 | 728 | ~11.4×11.4 cm | module/card |
| **A1** | Workstation | 300 TOPS / 48 GB | 780 | 4,368 | ~27.9×27.9 cm | card/module |
| **A1** | Datacenter | 800 TOPS / 96 GB | 2,080 | 8,736 | ~45.6×45.6 cm | OAM/SXM-class module |
| **B3** | Edge | 50 TOPS / 8 GB | 81 | 364 | ~9.0×9.0 cm | module/card |
| **B3** | Datacenter | 800 TOPS / 96 GB | 1,300 | 4,368 | ~36.1×36.1 cm | module |
| **G1** | Edge | 50 TOPS / 8 GB | 108 | 485 | ~10.4×10.4 cm | module/card |
| **G2** | Edge | 50 TOPS / 8 GB | 54 | 485 | ~7.4×7.4 cm | module/card |
| **G2** | Datacenter | 800 TOPS / 96 GB | 867 | 5,824 | ~29.4×29.4 cm | module |
| **G3** | Edge | 50 TOPS / 8 GB | 59 | 243 | ~7.7×7.7 cm | module/card |
| **G3** | Workstation | 300 TOPS / 48 GB | 355 | 1,456 | ~18.8×18.8 cm | card/module |
| **G3** | Datacenter | 800 TOPS / 96 GB | 946 | 2,912 | ~30.7×30.7 cm | module |
| **H3** | Edge | 50 TOPS / 8 GB | 72 | 291 | ~8.5×8.5 cm | module/card |
| **H3** | Workstation | 300 TOPS / 48 GB | 433 | 1,747 | ~20.8×20.8 cm | card/module |
| **H3** | Datacenter | 800 TOPS / 96 GB | 1,156 | 3,494 | ~34.0×34.0 cm | module |
| **H1** | Edge | 50 TOPS / 8 GB | 43 | 121 | ~6.6×6.6 cm | module/card |
| **H1** | Workstation | 300 TOPS / 48 GB | 260 | 728 | ~16.1×16.1 cm | card/module |
| **H1** | Datacenter | 800 TOPS / 96 GB | 693 | 1,456 | ~26.3×26.3 cm | module |
| **H4** | Edge | 50 TOPS / 8 GB | 36 | 104 | ~6.0×6.0 cm | module/card |
| **H4** | Workstation | 300 TOPS / 48 GB | 217 | 624 | ~14.7×14.7 cm | card/module |
| **H4** | Datacenter | 800 TOPS / 96 GB | 578 | 1,248 | ~24.0×24.0 cm | module |

> **Interpretation:** under conservative manufacturing/thermal assumptions, H1/H4 offer the smallest footprint/volume *if* 3D integration and heat extraction are solved; G3/H3 are more plausible compromises; A1/B3/G1 are more bulky for the same goal. These figures are conceptual extrapolations (not validated) and depend critically on effective density, losses, power, and optical-electrical packaging.

## Part B — Dimensions and scale of current NPU, TPU, and GPU (advanced AI)

Indicative values (variants/configurations change by generation and SKU). "Advanced AI" covers local LLMs/multimodal inference up to large-scale training/serving.

### B.1 GPU (datacenter, high performance)

| Example | Process / die | Memory | Compute (reference) | Power | Form factor / physical scale |
|---|---|---|---|---|---|
| NVIDIA H100 SXM | TSMC 4N, **~814 mm²** (reticle limit ~858 mm²) | 80 GB HBM3 (3.35 TB/s) | up to ~989 TFLOPS BF16 (tensor, sparsity) / 67 TF FP32 | ~700 W (SXM) | SXM module + baseboard; die ~814 mm²; liquid/air cooling in server |
| NVIDIA H100 PCIe / NVL | ~814 mm² | 80–94 GB HBM | similar tensor class | 350–400 W | FHFL PCIe card (long standard ~267 mm) or NVL |
| NVIDIA H200 | Hopper class, ~814 mm² | 141 GB HBM3e (4.8 TB/s) | similar/adjusted | up to ~700 W | SXM/module |
| NVIDIA B200/GB200 (Blackwell) | multi-die / advanced package | up to 192 GB HBM3e per GPU (B200) | higher than Hopper (next generation) | up to ~1000 W (module) | SXM modules/high-TDP boards |

*Indicative sources:* NVIDIA specifications, die analyses (TechInsights/media), platform documentation. For advanced large-scale training/inference, multi-GPU systems (NVLink/NVSwitch) in racks are used.

### B.2 TPU (Google ASIC, chip-to-pod scale)

| Example | Compute per chip (ref.) | HBM per chip | BW / ICI / power (ref.) | Physical scale |
|---|---|---|---|---|
| TPU v4 | 275 TFLOPS bf16/int8 | 32 GB HBM2 (1.2 TB/s) | ~170 W, 3D torus, 6 ICI links | Die <600 mm² (7 nm); 4 chips/host, 4096 chips/pod (racks, liquid cooling) |
| TPU v5p | 459 TFLOPS bf16 (918 int8 equiv. in tables) | 95 GB HBM (2.765 TB/s) | ICI 1.2 TB/s/chip, 3D torus | 4 chips/host (VM 208 vCPU/448 GB); slices up to 6144 chips, pod 8960; rack/supercomputer scale |
| TPU v5e / v6e (Trillium) | 197 / 918 TFLOPS bf16 per chip | 16 / 32 GB HBM | 2D torus, smaller pods (256 chips) | Modules 1T/4T/8T (4–8 chips/host) |
| TPU7x (Ironwood) | 2307 TFLOPS bf16 per chip | 192 GB HBM (7.38 TB/s) | 3D torus, 4 chips/host | Pod 9216 chips |

*Indicative sources:* Google Cloud TPU docs, TPU system architecture papers (ISCA), public summaries. Exact per-chip package dimensions are not always public; the "decent" operating unit for advanced AI is usually a **slice/pod** (multiple hosts/racks), while the chip is comparable in class to accelerators of ~hundreds of mm² and hundreds of W.

### B.3 NPU (edge, PC/mobile, and datacenter)

| Class / example | Compute (INT8, ref.) | Memory | Power | Dimensions / form |
|---|---:|---|---|---|
| **Integrated edge (IoT/premium SoC)** — Qualcomm QCS8550 | 48 TOPS (Hexagon) | external LPDDR5x (SoC) | SoC level (low-medium W) | SoC **15.6 × 14.0 mm** (218 mm², 4 nm), CPU+GPU+NPU+DSP integrated |
| **High-end edge/industrial** — Qualcomm QCS9075 / IQ9 | 100 dense TOPS (200 sparse) | up to 36 GB LPDDR5X | SoC level | SoC/embedded module; long-lifecycle platform |
| **PC/mobile (integrated)** — Apple ANE (M4) / PC NPUs (Intel/AMD/Qualcomm X-series) | ~38–50+ TOPS | unified/shared (up to 128 GB in M4 Max) | 15–54 W (package/platform) | NPU as a block inside the SoC/package (mm² within the die) |
| **Discrete edge accelerator** — Hailo-8 (module) | 26 TOPS | on-chip (no own external DRAM) | 2.5 W typical | M.2 / mini-PCIe module **~22 × 30 mm**; also PCIe |
| **Datacenter NPU (card)** — Qualcomm Cloud AI 100 Ultra | 870 TOPS | 128 GB LPDDR4x | ~150 W | PCIe card (server FHHL/FHFL form factor by SKU) |

*Indicative sources:* Qualcomm/Intel/AMD/Apple/Hailo documentation, product summaries, and public benchmarks. Integrated NPUs share area with the SoC; discrete ones range from modules of a few cm² (edge) to full PCIe cards (datacenter).

### B.4 "Decent dimensions" ranges for advanced AI (practical summary)

| Segment | Typical compute | Typical memory | Typical power | Typical physical size |
|---|---|---|---|---|
| **Advanced edge/embedded** | 10–50 TOPS INT8 (up to ~100) | 4–32 GB | 2–30 W | SoC 100–300 mm² or 20×30 mm module to small card |
| **Local PC/workstation (LLM/multimodal inference)** | 40–100+ TOPS NPU + integrated/discrete GPU; or GPU 100–300+ effective TOPS/TFLOPS | 16–128 GB (unified or VRAM) | 30–300 W | SoC/laptop package or discrete GPU/PCIe card |
| **Datacenter (large-scale training/serving)** | hundreds of TFLOPS–PFLOPS per chip; clusters/pods at the frontier | 32–192 GB HBM per accelerator; TB+ aggregate | 150–1000 W per accelerator; kW–MW per system | Die ~600–850+ mm², OAM/SXM package or PCIe card; racks/pods |

## Part C — Conclusions and next steps

- **Manufacturability and thermal:** in OPGPU, going from theoretical minimum to manufacturable is dominated by heaters/contacts, isolation (PCM 300 °C/VO₂ 68 °C), multilayer registration, and heat extraction. G1/G2 scale better at cell level; H1/H4 promise density/volume but demand advanced 3D packaging and cooling.
- **Module realism:** for "decent" performance (50–800 TOPS, 8–96 GB), the conceptual estimates place OPGPU modules from ~6–11 cm (equivalent footprint, edge, H1/H4/G2/G3/H3) up to tens of cm in the datacenter, subject to real density, losses, and power.
- **Comparison:** current datacenter GPUs/TPUs concentrate large compute/memory in dies of ~600–815 mm² and high-power packages; NPUs range from mm² in SoCs to PCIe cards. OPGPU targets potential advantages in interference/WDM/optical memory, but needs performance, energy, and thermal validation.
- **Next steps:** close process DRC (SiN/SiPh/BEOL PCM), 3D thermal models with a concrete cooling solution, loss/power budget (TOPS/W), and cell/module prototypes; keep the open-hardware and modular approach (see `CANDIDATE_REPOS_STRATEGY.md`).

*Sources consulted (indicative):* Google Cloud TPU docs and TPU v4/v5p architecture; public NVIDIA specifications (H100/H200/Blackwell); Qualcomm/Apple/Hailo/Intel/AMD documentation; IPSR-I Silicon Photonics (2024); literature on PCM/silicon photonics integration and thermal phase shifters (Nature/Optica/AIP, 2024). See `outputs/manufacturable_dimensions.json` and `outputs/min_dimensions.json` for OPGPU numeric assumptions.
