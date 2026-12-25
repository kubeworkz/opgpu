# Open Photonic GPU v0.2 (Open Hardware Concept, mostly optical)

> **Status:** Conceptual proposal / research prototype (v0.2, historical base).  
> **Public domain (stated goal):** free use for everyone; published as **prior art/defensive disclosure** to make registered ownership by third parties harder (see `../PUBLIC_DOMAIN_DEDICATION.md`; no absolute guarantee).  
> **Notice:** This document describes a mostly photonic compute and memory architecture. It is not a design ready for fabrication. It requires electromagnetic/thermal simulation validation and integrated photonics prototyping.

## 1. Objective

Define a first version of a **mostly optical** parallel processing unit (compute, routing, and memory) that uses switchable materials to execute GPU-like operations, prioritizing:

- **Optical compute:** matrix-vector multiplication (MVM), accumulation, and signal routing in the photonic domain.
- **Integrated optical memory:** storage of weights, instructions/configuration, and intermediate states in photonic elements (non-volatile and volatile), minimizing electronic buffers.
- **Optical control:** writing, erasing, and route selection through optical stimuli at dedicated wavelengths.
- **Open platform:** specification, models, and simulation flows publishable under open licenses.

Electronics is restricted to edge functions: power, global thermal management, laser source generation/modulation, and electro-optical/optical-electrical conversion only at the host interface.

## 2. Functional materials and role in the architecture

| Compound | Switching stimulus | Transition type | Refractive index (states) | Proposed optical role |
|---|---|---|---|---|
| **Polymer PCM** (diarylethene, spiropyran, DASA) | Optical: 650 nm (photochromic); Thermal: ≤300 °C (design) | Photochemical amorphous ↔ crystalline phase change | Large Δn (0.3–0.6) in polymer waveguides | **Non-volatile optical memory** (weights/tensors) and programmable phase elements; open materials (Irie 2014; Klajn 2014; Princeton 2024). |
| **VO₂** (vanadium dioxide) | Optical: 800 nm; Thermal: 68 °C | Insulator ↔ metal transition (MIT) | Insulator: 2.50; Metal: 2.00 | **Fast volatile optical switching and memory** (optical latches/buffers), routing gates, and threshold elements for signal flow control. |
| **Azobenzene** | 365 nm (trans→cis); 450 nm (cis→trans) | E/Z isomerization | Trans: 1.56; Cis: 1.54 | **Optical fine adjustment** (trim) of phase/coupling and tunable delay elements for synchronization and calibration of the photonic plane. |
| **Spiropyran** | 365 nm (closed→open); 520 nm (open→closed) | Isomerization with C–O bond breakage | Closed: 1.54; Open: 1.60 | **Reconfigurable optical memory** (configuration registers, routing maps, bit-masks) and access gates to memory/compute banks. |

> **Note:** The listed wavelengths are switching stimuli. The data signal wavelength(s) ($\lambda_s$) must be chosen in bands where the materials are stable (no accidental writing) and with acceptable loss, spectrally separated from the control channels (650, 800, 365, 450, 520 nm). For polymer PCMs: optical writing (650 nm) and distinct levels with thermal annealing (≤300 °C); response calibration vs T (Arrhenius) is recommended. For polymer PCMs: optical writing (650 nm) and distinct levels with thermal annealing (≤300 °C); response calibration vs T (Arrhenius) is recommended.

## 3. High-level architecture (mostly optical)

```text
+----------------------------------------------------------------------------------+
|                          Host (minimal electro-optical interface)               |
|                Optical serializer/deserializer  |  Power/thermal management      |
+----------------------------------+-------------------------------+---------------+
                                   | $\lambda_{IO}$                |
                                   v                               v (global control)
+----------------------------------------------------------------------------------+
|                         INTEGRATED PHOTONIC PLANE (PIC)                          |
|                                                                                  |
|  [Laser sources + optical buses] --$\lambda_s$--> [Optical input encoding]        |
|                                                      (light/VO2 modulation)        |
|                                                              |                    |
|                                                              v                    |
|   +----------------------- HIERARCHICAL OPTICAL MEMORY -----------------------+  |
|   | [Optical registers/config.: Spiropyran]  (maps, masks, microcode)         |  |
|   | [Non-volatile memory: Sb2S3]             (weights, kernels, constants)    |  |
|   | [Volatile buffers/latches: VO2]          (operands, partial results)      |  |
|   | [Delay lines + trim: Azobenzene]         (synchronization/alignment)      |  |
|   +---------------------------+-------------------------------+-----------------+  |
|                               | weights/operands              | control           |
|                               v                               v                   |
|                    [OPTICAL COMPUTE CORE MVM / CROSSBAR]                         |
|                    (waveguides + Sb2S3 cells + VO2 switching)                    |
|                               |                                                   |
|                               v                                                   |
|                [Optical routing network and gates]                               |
|                    (VO2 switching + Spiropyran selection)                        |
|                               |                                                   |
|                               v                                                   |
|              [Optical accumulation/feedback] -> [Optical output]                 |
|                  (VO2 buffers, feedback)         to host $\lambda_{IO}$          |
+----------------------------------------------------------------------------------+
```

## 4. Optical subsystems

### 4.1 Optical compute core (Tensor/Matrix Core)
- **Topology:** Mach–Zehnder interferometer (MZI) mesh or waveguide crossbar with directional couplers.
- **Weights:** each weighting cell integrates an **Sb₂S₃** patch evanescently coupled to the waveguide. The amorphous/crystalline state (programmed by 650 nm pulses or localized thermal pulses at 300 °C) modifies the effective index and therefore the transmission/phase, encoding the weight.
- **Operation:** an optical input vector $x$ (intensities/phases at $\lambda_s$) propagates through the network, where it is weighted and optically combined to produce $y = W \cdot x$ (MVM) in the photonic domain.
- **Nonlinearity/threshold:** **VO₂**-based stages (insulator↔metal transition, 800 nm / 68 °C) provide intensity/state-dependent switching for threshold functions, optical logic gates, and saturation control.

### 4.2 Optical memory hierarchy (on chip)

| Level | Function | Material / mechanism | Persistence | Typical access |
|---|---|---|---|---|
| **M0 – Configuration** | Route maps, masks, bank selection, core microconfiguration | **Spiropyran** (closed/open, 365/520 nm, Δn=0.06) in switching/coupling cells | Non-volatile (photostable between writes) | Sporadic reconfiguration |
| **M1 – Main non-volatile memory** | Weights, kernels, matrices, constants, optical lookup tables | **Polymer PCM** (diarylethene, spiropyran, DASA) | Optical: 650 nm (photochromic); Thermal: ≤300 °C (design) | Photochemical amorphous ↔ crystalline phase change | Large Δn (0.3–0.6) in polymer waveguides | **Non-volatile optical memory** (weights/tensors) and programmable phase elements; open materials (Irie 2014; Klajn 2014; Princeton 2024). |
| **M2 – Volatile working memory** | Temporary operands, partial results, pipeline buffers, latches | **VO₂** (insulator/metal, 800 nm / 68 °C, Δn=0.50) in optical bistable cells or switches with controlled thermal retention | Volatile (requires state retention) | Read/write at runtime |
| **M3 – Synchronization/delay** | Time alignment, optical FIFO buffers, skew compensation | Waveguide delay lines + fine tuning with **Azobenzene** (365/450 nm, Δn=0.02) | Slow reconfigurable | Phase/time adjustment |

- **Optical addressing:** cell/bank selection is done by an optical decoding and switching network (**VO₂** switch trees and **Spiropyran** masks) controlled by optical address signals at control wavelengths.
- **Readout:** non-destructive at $\lambda_s$ (low-power transmission/phase probing within the linear/stable range of the material).

### 4.3 Interconnection network and optical control
- **Routing:** **VO₂**-based crossbars and switches to set paths between memory, compute core, and output.
- **Selection and protection:** **Spiropyran** elements act as gates that isolate banks during writing (avoiding disturbance by adjacent data or programming signals).
- **Calibration:** **Azobenzene** in coupling regions for static or low-frequency correction of phase errors due to fabrication and thermal drift.

## 5. Execution model (optical pipeline)

1. **Configuration load (optical):** route maps and bank selection are programmed in M0 (Spiropyran, 365/520 nm).
2. **Weight/kernel load:** matrices are written to M1 (Sb₂S₃, 650 nm / 300 °C) in a non-volatile way.
3. **Data input:** the host sends vectors/activations over the optical link; they are temporarily stored in M2 (VO₂) if alignment is required.
4. **Compute:** data flows through the MVM core; partial products are combined optically.
5. **Accumulation/buffering:** intermediate results are fed back or retained in M2/M3 for chained operations (e.g. successive layers or block reduction).
6. **Output:** the final result is delivered to the host over the optical output bus (with O/E conversion only at the edge if the host is electronic).

## 6. Physical design and spectral/thermal management

- **Base platform:** polymer optical waveguides (PMMA, polystyrene, Zeonex/Topas, fluorocarbons) — open, low-cost materials, acceptable loss (0.1–1 dB/cm in C-band), and n control; SiN/SiPh alternatives if UV is required.
- **Spectral plan (assignment example, to refine by simulation):**
  - $\lambda_s$ (data): stable operating band (e.g. NIR) outside writing resonances.
  - 650 nm: **Sb₂S₃** writing/programming.
  - 800 nm: **VO₂** control/switching.
  - 365 nm: trans→cis switching (**Azobenzene**) and closed→open (**Spiropyran**).
  - 450 nm: cis→trans (**Azobenzene**); 520 nm: open→closed (**Spiropyran**).
- **Isolation:** integrated spectral filters, wavelength-division multiplexers (WDM), and spatial separation to avoid cross-writing and crosstalk.
- **Thermal management:** thermal barriers and isolated microzones; the 300 °C events (Sb₂S₃) must be confined so they do not trigger VO₂ (68 °C). Optical writing of Sb₂S₃ is preferred where possible to reduce thermal load. Pulse timing synchronization to avoid thermal overlaps.
- **Material integration:** non-volatile polymer memory (diarylethene/spiropyran) on/coupled to polymer waveguides with packaging; azobenzene/spiropyran in functionalized polymer coatings in evanescent-field regions.
- **Minimal edge electronics:** laser drivers, global thermal controllers, and E/O–O/E transceivers at the host interface; no on-chip SRAM/DRAM for compute data or weight storage.

## 7. Host interface and open software

- **Interface:** optical link (fiber/coupler) with a framing protocol for vectors, matrices, and configuration commands; conversion to PCIe/CXL on the host side through an adapter card.
- **Exposed memory model:** addressable spaces for M0 (config), M1 (non-volatile weights), and M2 (volatile buffers), accessible through optical commands.
- **Software stack (proposal):**
  - Compiler/mapper: graphs of linear operators → mesh configuration, memory bank allocation, and control pulse plan.
  - Runtime/driver: optical transfer management, write/erase sequences, and verification.
  - Open simulation: models of PCM/photochemical/VO₂ cells and of the photonic network (e.g. tools based on gdstk/Meep/Simphony or open equivalents).

## 8. v0.2 roadmap

1. **Cell modeling:** optically characterize (effective Δn, loss, retention, cycles, energy per bit) Sb₂S₃ memory cells, Spiropyran, and VO₂ latches.
2. **Integrated optical memory:** demonstrate an M1 (non-volatile) and M2 (volatile) bank addressable by an optical switching network.
3. **MVM core:** small mesh prototype (e.g. 4×4) with Sb₂S₃ weights and VO₂ routing.
4. **System integration:** complete optical pipeline (load → compute → feedback → output) without intermediate electronic buffers.
5. **Evaluation:** optical memory capacity (bits/cells), effective precision, latency, optical throughput, energy efficiency (pJ/op), and endurance.

## 9. Risks and future work

- **Density and scalability:** photonic cells are larger than electronic ones; explore multilevel (Sb₂S₃) and WDM to increase capacity.
- **Loss and cascadability:** loss accumulation in deep networks; requires low-loss design and, if needed, optical regeneration.
- **Thermal/optical crosstalk:** interference between thresholds (68 °C, 300 °C) and between control/data channels.
- **Endurance and stability:** Sb₂S₃/VO₂ cycles and fatigue/retention of azobenzene and spiropyran under continuous operation.
- **Analog precision:** noise, drift, and effective resolution; possible correction schemes and hybrid-precision computing.

## 10. License and openness (suggestion)

- **Documentation and hardware designs:** CERN-OHL-S v2.
- **Models, photonic netlists, and simulation scripts:** CERN-OHL-S v2 or CC BY-SA 4.0.
- **Interface software/firmware:** Apache-2.0 or GPL-3.0.
- Publish characterization results, calibration procedures, and design files (GDS layout, process parameters) in an open repository.

---
*Version 0.2 — Conceptual draft aimed at mostly optical compute and memory. Contributions welcome.*

## Interpretation note: primary polymer platform (with a silicon-base alternative)

The primary design is **polymer**:
- OEM Brush module (H1) with polymer membranes (SU-8, PDMS, PVDF/ITO) in micro-cavities, accordion-folded sheet, polymer fins.
- Polymer optical waveguides (PMMA, polystyrene, Zeonex/Topas, fluorocarbons) — acceptable loss 0.1–1 dB/cm in C-band.
- Polymer memories: M1 = organic PCMs (diarylethene, spiropyran, DASA — standard, non-proprietary materials).

The **silicon base** corresponds to the transducer (silicon FPGA + serdes) and the membrane-stack strategies (G2, G3, H3): SiN/SiPh platforms (known dielectric platforms: SiN/SiO2/TiO2) as an open alternative.
