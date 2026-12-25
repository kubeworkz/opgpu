# Optical coprocessor, shared optical RAM, and design improvements (v0.8, research)

> Conceptual extension document for OPGPU. It integrates a **coprocessor with direct access to optical RAM** and synthesizes improvements based on recent research in integrated photonics, phase-change memories (PCM), VO₂ switching, and optical acceleration architectures. Status: research/conceptual design (not experimentally validated).  
> **Public domain (stated goal):** free use for everyone; published as **prior art/defensive disclosure** (see `../PUBLIC_DOMAIN_DEDICATION.md`; no absolute guarantee).

## 1. Motivation

Versions v0.1–v0.4 define mostly optical compute, memory, and routing with a PCIe/OpenCL interface and GPU/NPU/TPU modes. However, performance and viability depend on: (a) latency and contention in optical memory access, (b) PCM programming cost, (c) data orchestration (DMA, format, tiling), (d) calibration/reliability, and (e) scalability (losses, crosstalk, thermal, endurance). A **dedicated coprocessor** with access to the optical RAM reduces the host/Command Processor load and enables management and acceleration functions close to the data.

## 2. OMCC coprocessor (Optical Memory & Control Coprocessor)

### 2.1 Role and functions
The OMCC is a subsystem (RTL/firmware on a light FPGA/ASIC at the edge, with photonic control interfaces) that operates as the **memory and control agent** of the photonic plane:

| Function | Description | Benefit |
|---|---|---|
| **Optical memory management** | Allocation/freeing of regions in M0–M3, translation of logical addresses (OpenCL buffers) to physical cell/bristle/tile addresses, protection, and partitioning | Isolates the host from the physical map; allows multitasking/subdevices |
| **DMA and data movement** | Orchestration of host↔edge↔optical transfers, gather/scatter, WDM packing, *double buffering*, and *prefetch* to M2 | Hides PCIe/E-O-O-E latency (bottleneck identified in v0.4 simulation) |
| **Formatting and pre/post-processing** | `im2col`/`col2im`, transpose, reordering, quantization/dequantization, block scaling, vector packing for $\lambda_s$ | Improves NPU/TPU tile utilization and reduces traffic |
| **Pulse and thermal scheduling** | Schedules Sb₂S₃ writes (650 nm / 300 °C) and VO₂ switching (800 nm / 68 °C) avoiding thermal overlap; applies power and *duty cycle* limits | Mitigates thermal crosstalk and drift |
| **Calibration and adaptive control** | Trim sweeps (azobenzene), per-tile gain adjustment, drift compensation, post-write verification readout | Improves effective analog precision |
| **Reliability and RAS** | ECC/detection codes in O/E frames, verification reads, state *scrubbing*, cycle (*wear*) counting, reassignment of degraded cells | Increases useful endurance and detects failures |
| **Synchronization** | Barriers, fences, event/completion signals, arbitration between queues | Satisfies OpenCL queue/event semantics |

### 2.2 Architecture and optical RAM access

```text
                         ┌──────────────────────────────────────────┐
                         │               HOST / PCIe                │
                         └──────────────────┬───────────────────────┘
                                            │ TLP/DMA + MMIO
┌───────────────────────────────────────────▼──────────────────────────────────┐
│  EDGE (control SoC)                                                          │
│  ┌──────────────┐   ┌──────────────┐   ┌──────────────┐   ┌───────────────┐ │
│  │ PCIe EP/DMA  │◄─►│ Command Proc │◄─►│    OMCC      │◄─►│ E/O-O/E + μSeq│ │
│  └──────────────┘   └──────────────┘   │ (coprocessor │   └───────┬───────┘ │
│                                        │  mem/ctrl)   │           │         │
│                                        └──────┬───────┘           │         │
│                         ┌─────────────────────┼───────────────────┘         │
│                         │ page/optical-region  │ μ-orders + addresses       │
│                         │ table                │                            │
└─────────────────────────┼─────────────────────┼────────────────────────────┘
                          │                     │  optical control/data buses
                          ▼                     ▼
┌──────────────────────────────────────────────────────────────────────────────┐
│  PHOTONIC PLANE (shared optical RAM + compute)                               │
│                                                                              │
│  [M0 Spiropyran: config/maps]     <── control R/W access (OMCC/CP)           │
│  [M1 Sb2S3: NV RAM / weights]     <── R/W access (programming) + R (data)    │
│  [M2 VO2: volatile RAM/buffers]   <── high-frequency R/W access (tiles)      │
│  [M3 delays/Azobenzene: sync]     <── adjustment access (OMCC)               │
│         ^              ^                    ^                                │
│         └──────────────┴────────┬───────────┘                                │
│                                 │ switched optical interconnect network      │
│                                 ▼                                            │
│                    [GPU/NPU/TPU tiles: MVM/MAC cores]                        │
└──────────────────────────────────────────────────────────────────────────────┘
```

**Shared access model:**
- **Unified optical address space:** the OMCC keeps a mapping table `{buffer_id, offset} → {bank, bristle(x,y), z level, λ channel, tile}`. Tiles access M1/M2 through paths established in M0; the OMCC arbitrates and serializes writers in shared regions.
- **Ports:** (1) *programming* port (low frequency, high energy, at 650/365/450/520/800 nm) controlled by the OMCC; (2) *read/data* port ($\lambda_s$, high frequency) used by tiles; (3) *verification read* port O/E to the OMCC for calibration/RAS.
- **Coherence:** explicit model (no hardware-coherent cache for optical): the OMCC does *flush/commit* of buffers (ensures end of writes in M1/M2) before exposing results/events to the host or dependent tiles.

### 2.3 OMCC microarchitecture (conceptual)
- **Cores/engines:** DMA engine, command engine, address translation unit (OATU), pulse scheduler, thermal/optical monitor, interrupt/event controller.
- **OMCC local memory (electronics, small edge SRAM):** descriptors, mapping tables, queues, wear counters, per-tile calibration profiles.
- **Programming interface:** internal API (registers + queues) exposed to the OpenCL driver; extensions for prefetch, weight persistence in M1, and health/RAS queries.

### 2.4 Expected impact
- Reduction of transfer/control *stalls* (decouples the host); better compute↔communication overlap.
- Longer effective M1 lifetime through *wear-aware allocation* and verification.
- Basis for concurrent execution of multiple kernels/subdevices with isolation.

## 3. In-depth research: proposed improvements

The following improvements come from results reported in integrated photonics and optical memories (PCM/VO₂) and map to the OPGPU design. The cited figures are values reported in the literature; their applicability to this system requires specific validation.

### 3.1 PCM memory (M1, Sb₂S₃, and alternatives)

| Improvement | Evidence / technical basis | Application in OPGPU | Impact |
|---|---|---|---|
| **High-density multilevel (≥5–7+ bits/cell)** | Sb₂S₃ with dynamic pulse control has demonstrated 5-bit (32-level) electrical operation; geometric optimization in photonic PCM has shown >7.6 bits (209 states) under specific conditions | Use programming by trains of identical/tailored pulses and closed calibration (OMCC) for Sb₂S₃ cells in M1; store scale per block | ↑ effective density and quantized-weight capacity without increasing $N_{x,y,z}$ |
| **Nanostructuring/segmentation and tapering** | Segmentation and tapered ends in waveguide PCM reduce losses and have shown very high endurance (≥10⁸ cycles in reports with Sb₂Se₃) and lower IL | Segment Sb₂S₃ patches in cells/bristles and apply adiabatic transitions (tapers) at waveguide↔PCM interfaces | ↓ losses, ↑ cyclability, better cascadability |
| **Thickness/geometry optimization and microstructures** | Thickness tuning to maximize contrast and structures (e.g. micro-cylindrical arrays) have improved contrast and endurance (up to ~2×10⁶ cycles reported) with low programming energy | Geometric co-design of M1 cells by simulation (FDTD/FEM) and standard cell libraries | ↑ signal/contrast ratio, ↓ energy per write |
| **Wide-bandgap / low-loss materials** | Sb₂S₃/Sb₂Se₃ show low loss in telecom compared with GST; selecting PCM by $\lambda_s$ band reduces read absorption | Keep Sb₂S₃ as the base (specified) and evaluate Sb₂Se₃/GSST in variants for NIR $\lambda_s$ with lower IL (document as a compatible option) | ↓ insertion losses, ↑ read SNR |
| **Hybrid programming (optical and localized thermal)** | Optical waveguide writing and integrated heaters; short pulses reduce energy and affected zone | Prioritize guided optical writing (650 nm); use microheaters only where needed, with thermal confinement | ↓ thermal crosstalk and average energy |

### 3.2 Switching and volatile memory (M2, VO₂)

| Improvement | Evidence / technical basis | Application in OPGPU | Impact |
|---|---|---|---|
| **Ultra-high endurance in volatile switching** | VO₂/Si photonic memories have demonstrated very high cycling (≥10⁷ cycles) with compact footprint and fast operation | Use VO₂ for M2 (latches/buffers) and high-frequency route switches, reserving Sb₂S₃ for infrequent writes | ↑ reliability in runtime operations |
| **Threshold and retention engineering** | Control of thermal hysteresis and optical/thermal bias for temporarily stable states | Define *hold* maintenance windows and refresh for M2 managed by the OMCC | Predictable volatile latches |
| **Selective thermal isolation** | Threshold difference (68 °C VO₂ vs 300 °C Sb₂S₃) requires barriers and confined pulses | Trench/insulators, spatial separation, and *time-multiplexing* of thermal events | ↓ disturb between M1 and M2 |

### 3.3 Interconnect, compute, and scaling

| Improvement | Evidence / technical basis | Application in OPGPU | Impact |
|---|---|---|---|
| **WDM and strict spectral partitioning** | Separation of data/control channels reduces spurious writing; WDM scales bandwidth per waveguide | $\lambda$ plan per function (data, 365/450/520/650/800) with filters and spectral guards | ↑ throughput and ↓ crosstalk |
| **Specialized tiles and deep pipelining** | TPUs/NPUs benefit from stationary data and pipelines; *photonic tensor cores* exploit wavelength parallelism | Keep GPU/NPU/TPU modes with configurable tiles, M2 *double buffering*, and DMA↔compute overlap (OMCC) | ↑ sustained utilization |
| **Reduction of host↔device bottlenecks** | v0.4 simulation showed transfers as the limiting factor at low intensity/reuse | Prefetch, weight persistence in M1, batching, and execution of composite operators on device | ↓ effective latency, ↑ runtime TOPS |
| **Closed-loop calibration** | Thermo-optic drift and analog variability require correction | Sensors (thermal/optical) + fine tuning with azobenzene and correction tables in the OMCC | ↑ accuracy and stability |
| **Photochemical material variants (M0/M3)** | Azobenzene/spiropyran offer non-volatile/bistable reconfiguration but with lower Δn and photochemical fatigue; useful in control and trim | Limit to low-frequency roles (config/trim) and evaluate encapsulation/spectral isolation to extend life | Balance between reconfigurability and durability |

### 3.4 Reliability, manufacturing, and system

| Area | Improvement | Detail |
|---|---|---|
| **Endurance and wear management** | *Wear leveling* and write limiting | The OMCC counts cycles per M1 region; prioritizes reuse of stationary weights (NPU/TPU) and relocates hot regions |
| **Data integrity** | ECC/CRC and verification | CRC in DMA/O-E frames and verification reads after programming critical cells |
| **Losses and link budget** | Photonic link design | Power budget (sources, coupling, IL per element, PD sensitivity) and margins per WDM |
| **Packaging and thermal** | Co-integration | Optical interposer, dissipation for 68–300 °C zones, and distributed sensors |
| **Software** | Optics-aware runtime/driver | Exposure of M1 persistence, reprogramming costs, precision profiles, and telemetry (OpenCL extensions/vendor queries) |

## 4. Improvement roadmap (prioritized)

1. **P0 (architecture):** specify the OMCC (ISA/internal queues, optical address map, M1/M2 arbitration) and its integration with the Command Processor/PCIe.
2. **P0 (simulation):** extend `simulate_opgpu_system.py` with OMCC parameters (prefetch, DMA overlap, arbitration latency) and programming/verification cost models.
3. **P1 (memory):** prototype segmented/tapered Sb₂S₃ cells with controlled multilevel operation and characterize IL, energy, retention, and cycles.
4. **P1 (thermal/crosstalk):** transient thermal simulation of 300 °C writes vs 68 °C VO₂ operation in the brush array.
5. **P2 (system):** closed-loop calibration, RAS (*wear leveling*, verification), and NPU/TPU profiles with persistent weights.
6. **P2 (exploration):** PCM variants (e.g. Sb₂Se₃/GSST) and WDM link optimizations based on experimental results.

## 5. Research references (basis consulted)

- **Photonic PCM and Sb₂S₃/Sb₂Se₃:** multilevel operation and electrical/optical programming in Sb₂S₃ (e.g. Nature Communications 2023, DOI: 10.1038/s41467-023-39180-3); photonic memories optimized in structure with high density/contrast (Photonics/MDPI 2025, DOI: 10.3390/photonics12111130); nanostructuring/tapering for low loss and high endurance in PCM devices (arXiv 2026, 2604.08637).
- **VO₂ in silicon photonics:** high-endurance volatile photonic memory (npj Nanophotonics 2024, DOI: 10.1038/s44310-024-00038-1).
- **CAM/optical architectures and acceleration:** optical CAM and similarity search with PCM (APL Photonics/DOI: 10.1063/5.0288417; Photonics/MDPI 2026, DOI: 10.3390/photonics13030249); *photonic tensor cores* and optical tensor acceleration (computational photonics literature, e.g. works on PTC/photonic TPU).
- **Systems/TPU:** memory organization, interconnects, and system-scale optical switching (TPU documentation/architectures and OCS as system integration reference, nominative use).

> Note: the references above support improvement directions; the final numerical parameters must be derived from characterization of OPGPU-specific processes and materials.
