# Family combinations (strong candidates) and Open Hardware / freedom-to-use strategy

> Conceptual exploration document (v0.8). It proposes **combinations across families A–G** to maximize speed, capacity, and compactness, stating feasibility, reliability, dimensions, and relative price, together with guidelines so that designs are published and reused as **free/open hardware** while minimizing intellectual property infringement risks.  
> **Public domain (stated goal):** all strategies/combinations intended for free use by everyone and published as **prior art/defensive disclosure** to make registered ownership by third parties harder (see `../PUBLIC_DOMAIN_DEDICATION.md`; no absolute guarantee).  
> **Notice:** general technical and organizational information, **not legal advice**. It does not guarantee the absence of third-party patents (FTO); public disclosure aims to serve as prior art.

## 1. Criteria for selecting combinations

| Criterion | What we look for | Why |
|---|---|---|
| Speed | Reconfiguration ps–ns (EO/index) and inference by propagation/interference | Dynamic compute and low latency |
| Capacity | High weight/channel density (TOPS, MB, TB/s), 3D stacking/vertical WDM | Larger models/kernels in the same module |
| Dimensions | High capacity per mm²/mm³ (compact cores/bristles, stacked membranes) | More compute in a small space |
| Reliability | Adequate retention/endurance, phase/thermal stability, margins | Sustained and calibratable operation |
| Feasibility | Available platforms/processes, staged integration | Implementable by third parties with capital |
| Price/accessibility | Scalable BOM/process, paths without a single proprietary dependency | Aligned with the access/competition mission |
| Openness | Based on physical principles and publishable enabling descriptions, without copying proprietary material | Reusable open hardware |

## 2. Matrix of candidate combinations

### H1 — "Membrane-Brush NV" (A1 + G3 + 3D brush)
- **Composition:** non-volatile PCM interferometric base (**A1**, MVM/weights) + stacked thin-film membranes in a bristle with **PCM+EO tuning** (**G3**) + brush-type volumetric distribution (**F2/3D**).
- **Mechanism:** persistent compute/weights by MZI/PCM; spectral selection and weighting by thickness interference $n d$ (constructive/destructive) in vertical layers; fast correction by index tuning (EO).
- **Strengths:** very high **capacity** (NV memory + vertical WDM) and good volumetric density; high inference speed and fast partial reconfiguration (EO) with retention (PCM). Good fit with the M0–M3/OMCC hierarchy.
- **Trade-offs:** complex 3D integration and multilayer stacking; thickness/phase tolerances and thermal management (PCM zones). **Feasibility** medium-low in the short term, high in the medium term due to modularity.
- **Profile (conceptual):** medium-high speed, very high capacity, compact volumetric dimensions, medium reliability, medium-high price, medium feasibility.
- **Open path:** specify generic geometries/parameters (MZI meshes, F–P stacks, functional material stack) and OMCC protocols; avoid dependency on the IP of a single PIC/process vendor.

### H2 — "RT Membrane-WDM Core" (G2 + B3 + C1)
- **Composition:** **EO** index-tunable membranes/cavities (**G2**) + **WDM** resonant bank (**B3**) + fast EO routing/interconnect (**C1**) for dynamic cores.
- **Mechanism:** switching/weighting by thickness interference $n d$ and resonant interference, both shifted by EO; massive spectral parallelism in a small volume.
- **Strengths:** very high **speed** and **bandwidth**, high compute/channel capacity in a small space (dense "core" cores), good scalability for streaming/real-time GPU-NPU.
- **Trade-offs:** mostly volatile weights (requires reload/buffers), RF driver consumption, thermal sensitivity of resonators. **Reliability** dependent on thermal/phase control.
- **Profile (conceptual):** very high speed, high capacity (compute/BW) and limited NV memory, compact dimensions, medium-high reliability with control, high price, medium-low feasibility.
- **Open path:** build on F–P/ring/MZI principles and generic EO control; publish calibration and control maps; prefer platforms with documented processes.

### H3 — "Open WDM-PCM" (A1 + G1 + B3) — *most feasible open candidate*
- **Composition:** **A1** weights/compute (PCM-MZI, current reference) + fixed-thickness membranes/filters **G1** for vertical WDM/passive filtering + resonators/bank **B3** where they add density.
- **Mechanism:** passive thin-film elements (fixed thicknesses, no complex active tuning) provide selection by constructive/destructive interference; A1 provides NV weights; WDM increases parallelism.
- **Strengths:** relatively better **feasibility and price** (many passive layers use standard dielectric coatings), good **capacity** from WDM/passive stacking, NV retention, incremental path from the reference design.
- **Trade-offs:** slow reconfiguration (PCM) and lower agility than H2; performance limited by passive manufacturing tolerances.
- **Profile (conceptual):** medium speed (high inference, slow reprog.), medium-high capacity, good dimensions, medium reliability, low-medium price, **highest feasibility**.
- **Open path:** priority for "accessible open hardware": common dielectric materials (SiN/SiO₂/TiO₂, etc.), known deposition processes, full documentation of thicknesses/stacks, and design scripts.

### H4 — "Volumetric Tensor Membrane" (G2/G3 + F2 + A1)
- **Composition:** **G2/G3** stacked-membrane cores in 3D bristles + **diffractive/metasurface** stage (**F2**) for global mixing + **A1** blocks for NV weights where useful.
- **Mechanism:** local spectral/thickness compute in volume + massive spatial transformations/mixing by interference/diffraction.
- **Strengths:** potentially very high **capacity and throughput** (volumetric + spatial + WDM), suitable for large GEMMs/tensors.
- **Trade-offs:** demanding alignment/calibration, integration and verification complexity; high price and technical risk.
- **Profile (conceptual):** high speed, very high capacity, dimensions efficient in compute/volume but complex system, medium reliability, high price, low-medium feasibility.
- **Open path:** modularize (membrane core, diffractive plane, A1 plane) with published interfaces so that different implementers can address subsystems.

### H5 — "Dense Resonant Stack" (B1 + G3 + selective D1)
- **Composition:** high-density resonant cells **B1** (BIC/ring) + **G3** layers/membranes (PCM+EO) + optional **D1** (ENZ/plasmonic) only at nonlinear activation hotspots.
- **Mechanism:** resonant confinement + thickness selection $n d$ + localized nonlinearity where needed (NPU).
- **Strengths:** very good **dimensions/capacity per area** and potential energy efficiency; support for linear and nonlinear functions in a compact footprint.
- **Trade-offs:** losses (especially with plasmonics), manufacturing/thermal sensitivity, low maturity. **Reliability** to be validated.
- **Profile (conceptual):** medium-high speed, high capacity in a small footprint, initially medium-low reliability, medium-high price, low feasibility.
- **Open path:** isolate the plasmonic/ENZ part as an optional block with documented dielectric alternatives.

## 3. Summary comparison of combinations (conceptual)

| Combo | Speed | Capacity | Dimensions (density) | Reliability | Feasibility | Rel. price | Open/accessible potential |
|---|---|---|---|---|---|---|---:|---|
| **H1 A1+G3+3D** | medium-high | very high (NV+3D WDM) | very high (volume) | medium | medium | 2.3 | high (modular, generic principles) |
| **H2 G2+B3+C1** | very high | high (BW/compute), low NV | high | medium-high* | medium-low | 2.7 | medium (EO/RF platforms) |
| **H3 A1+G1+B3** | medium | medium-high | good | medium | **high** | **1.4** | **very high** (passive + A1 ref) |
| **H4 G2/G3+F2+A1** | high | very high | high (complex system) | medium | low-medium | 3.0 | medium (if modularized) |
| **H5 B1+G3(+D1)** | medium-high | high (area) | very high (area) | medium-low | low | 2.4 | medium-low (optional ENZ/plasmonic) |

\*With thermal/phase control and calibration (OMCC). Indicative values, not measured.

## 4. Strategy to make them Open Hardware and "free" without infringing

### 4.1 Licensing and openness (what we do control)
- **Hardware/designs:** publish schematics, masks/layouts (when they exist), parametric models, BOM, and manufacturing documentation under **CERN-OHL-S v2** (`LICENSE-HARDWARE`), on reciprocal terms.
- **Code/simulations/RTL/firmware:** **Apache-2.0** (or an equivalent permissive/compatible license chosen) with `NOTICE` files.
- **Documentation/data:** **CC BY-SA 4.0** (or the indicated license) for texts, figures, and datasets.
- **Practice:** include editable sources, reproducible scripts, parameters, and provenance notes; this maximizes reuse and competition (accessibility goal).

### 4.2 Avoiding copyright infringement (expression)
- Do not copy **text, figures, schematics, code, masks/layouts, photos, or datasheets** from third parties without a compatible license; facts/physical laws and technical data are not copyrightable, but their **expression** is.
- Write and draw original material; when referencing external information, **cite sources** and use only what is permitted (facts, ideas, compatible use).
- Verify the provenance of contributions from collaborators/tools and record authorship/licenses (`NOTICE`, `AI_AUTHORSHIP_NOTE.md`).

### 4.3 Reducing patent risk (invention/implementations) — *not guaranteeable without FTO*
> Open licensing **does not remove** existing third-party patents. To get closer to "restriction-free" implementations in practice:
- **Build on physical principles and prior art:** thin-film/F–P interference, MZI, resonators, WDM, index modulation, and dielectric stacking are widely known concepts; document **generic** configurations and parameters as defensive publication (prior art) with a verifiable date.
- **Avoid specific patented topologies/implementations when alternatives exist:** e.g. particular modulator geometries, proprietary control schemes, closed cells or flows; prefer public-domain or open-literature variants and record the alternatives.
- **Modularity and substitutability:** design interfaces so that a block (e.g. EO modulator, resonator type, membrane material) can be replaced by an implementation with a better FTO position.
- **FTO (freedom-to-operate) before manufacturing/commercializing:** patent search in target jurisdictions and review by an IP specialist; especially relevant in integrated EO (TFLN/BTO), resonators, and accelerator architectures.
- **Do not claim "patent-free":** state conceptual status, publish as an open reference, and recommend FTO to implementers.

### 4.4 Open portfolio recommendation
- **Short term (maximum openness/feasibility):** **H3 (A1+G1+B3)** — mostly known passive elements + A1 reference, highly documentable and low relative cost.
- **Medium term (performance/capacity):** **H1 (A1+G3+3D)** — modular, NV + volumetric capacity, evolvable.
- **High dynamic performance:** **H2 (G2+B3+C1)** — publish generic designs and calibration; subject to FTO in EO/RF.
- All candidates must be published with an enabling specification, simulation data, and open licenses to strengthen prior art and reuse.

## 5. Next work
- Add specific models per combo (multilayer TMM G, WDM resonator, EO link) and normalize comparisons by mm²/mm³ and by W.
- Document open interfaces between blocks (optical, electrical, thermal, OMCC control) for substitutability.
- Complete the defensive publication package per combo (enabling description, variants, dates/DOI) and an FTO checklist for implementers.
