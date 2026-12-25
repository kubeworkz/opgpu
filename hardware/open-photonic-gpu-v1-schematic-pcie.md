# Open Photonic GPU v0.8 — Conceptual schematic, PCIe coupling, and "extruded brush" architecture (current strategies)

> **Status:** Conceptual draft (v0.8). Not an electrical/mechanical/photonic design ready for fabrication or PCIe certification. Requires simulation (optical, thermal, SI/PI at the electrical interface), material validation, and prototyping.  
> **Public domain (stated goal):** schematic for free use by everyone, published as **prior art/defensive disclosure** to make registered ownership by third parties harder (see `../PUBLIC_DOMAIN_DEDICATION.md`; no absolute guarantee).  
> **Licenses (current / transition):** CERN-OHL-S v2 (hardware/designs), CC BY-SA 4.0 (documentation), Apache-2.0 (software/firmware) in this version; see the transition plan to the public domain (CC0 1.0).  
> **v0.8 update:** integrates current strategies (families **A–G**, combinations **H1–H5**, prioritization **H3,G2,G3,H1,H4**), manufacturable thermal control, **M0–M3/OMCC** hierarchy, and C&D modularity/isolation. See [`current-strategies-schematics-and-instructions.md`](current-strategies-schematics-and-instructions.md).

## 1. Copyright and provenance (IP) review

| Element | Origin | IP status | Action |
|---|---|---|---|
| Specification, text, and diagrams of this repository | Original writing for this project (v0.1–v0.3) | Suitable for open publication under the chosen license, unless otherwise stated | Keep authorship and license in each file header |
| Material properties (Sb₂S₃, VO₂, azobenzene, spiropyran: wavelengths, transitions, indices) | Data provided by the requester and physical facts published in scientific literature | Facts/data are not subject to copyright; the expression here is original | Cite primary sources when incorporating them in future revisions |
| Beer-Lambert law and general optical principles | Public-domain scientific knowledge | No restrictions | N/A |
| Trademarks/names ("PCIe", "PCI Express", "CXL", commercial names of GPUs/manufacturers) | Property of their respective owners | Nominative/referential use only | Avoid use as a project trademark; comply with specifications through compatible implementations |
| Third-party logos, images, text, or schematics | Not included | N/A | Do not incorporate without a compatible license and attribution |

**Review conclusion (v0.3):** no copied third-party content has been identified in these documents. Before any publication/upload, you must: (a) confirm that all contributors assign/license their contributions, (b) attach `LICENSE` and `NOTICE` files, (c) not upload proprietary datasheet/material/figures without permission, and (d) run a separate patent review (FTO) if fabrication/commercialization is sought (outside the scope of this copyright review).

## 2. v0.3 design objective

- **Mostly optical:** compute, routing, and memory in the photonic domain (see v0.2).
- **Host coupling by PCIe:** adapter card with a PCIe interface and electro-optical/optical-electrical transduction at the edge.
- **3D "extruded brush" topology:** array of extruded optical bristles/channels, each with its own isolated channel, where light is reflected at 45° to interact with optical voxels.
- **Scalability:** architecture able to reach a number of voxels comparable to the most advanced cards on the market through high areal/volumetric density, layer stacking, and multiplexing (spatial, spectral, and polarization).

## 3. High-level schematic (system)

```text
                                 +-------------------------------+
                                 |            HOST (PC/Server)   |
                                 |  CPU  |  Memory  |  SW/Driver |
                                 +---------------+---------------+
                                                 | PCIe Gen5/6 x16 (electrical)
+--------------------------------------------------------------------------------------+
|  ADAPTER CARD (minimal electronic edge)                                              |
|                                                                                      |
|  [PCIe edge connector] -> [PCIe PHY/Controller/FPGA] -> [DMA + Control memory]       |
|                                   |                         ^                        |
|                                   v                         |                        |
|                         [E/O and O/E Bridge] <-------> [Telemetry/power/thermal]     |
|                          | TX lasers | RX PD/TIA |                                   |
+--------------------------+------------+-----------+----------------------------------+
                           | fibers/    | waveguides
                           | optical couplers (multichannel, MTP/MPO or optical interface)
                           v
+--------------------------------------------------------------------------------------+
|  "EXTRUDED BRUSH" PHOTONIC MODULE (mainly optical)                                   |
|                                                                                      |
|  [Optical backplane / interposer]                                                    |
|      | distributes $\lambda_s$ (data) and $\lambda_c$ (control: 365/450/520/650/800)|
|      v                                                                               |
|  [PIC base plane: encoding, distribution network, optical control]                   |
|      |                                                                               |
|      v                                                                               |
|  [Extruded bristle matrix (vertical/3D channels)]  <--- see Section 5              |
|      |  each bristle: isolated waveguide + 45° reflector + voxel column              |
|      v                                                                               |
|  [Optical return / accumulation] -> [O/E output at edge] -> host                     |
+--------------------------------------------------------------------------------------+
```

## 4. PCIe interface and transduction

### 4.1 Electrical chain (edge)
- **Form factor:** add-in card (e.g. FHFL) or CEM module, subject to PCIe mechanical/thermal constraints.
- **Connector:** PCIe x16 edge. Link negotiation, signal integrity, power (12V/3.3V, auxiliary connectors if applicable), and compliance (SI/PI, EMI) must follow the corresponding PCIe specification (nominative use).
- **Controller:** FPGA/ASIC bridge with PCIe endpoint, DMA, and register maps for: (1) tensor/command transfer, (2) sequencing of optical control pulse trains, (3) readout of converted results, (4) calibration and monitoring.
- **Edge electronic memory (minimal):** queue/command buffers and DMA staging; it does not store weights or persistent compute state (these reside in optical memory).

### 4.2 Transduction (laser / photodetection)
- **Host→module data channel (E/O):** laser arrays (VCSEL/DFB depending on the $\lambda_s$ band) modulated in intensity/phase + drivers. Alternative/coexistence: external modulators on CW sources for greater stability.
- **Module→host data channel (O/E):** photodetectors (PDs) integrated at the edge + TIA + ADC.
- **Optical control channels:** sources dedicated to $\lambda_c = \{365, 450, 520, 650, 800\ \text{nm}\}$ (lasers or LED/lasers combined according to required power and spectral width) to address and switch Sb₂S₃, VO₂, azobenzene, and spiropyran.
- **Coupling:** multichannel optical interface (fiber ribbon, grating/edge couplers, or optical interposer) between the edge and the photonic plane. The choice of specific transducer is an implementation parameter; the architecture fixes the requirement to spectrally separate data and control.

## 5. "Extruded brush" architecture (3D channel matrix)

### 5.1 Mechanical-photonic concept
- **"Extruded brush":** base body (backplane/interposer) from which a dense array of **bristles** (columnar pillars/waveguides) is extruded or vertically assembled, like the fibers of a brush.
- **Bristle = independent optical channel:** each bristle is a confined channel (3D waveguide or core with a low-index coating/reflector) that prevents unwanted coupling between adjacent bristles (spatial isolation).
- **45° reflection:** in each bristle, 45° micro-mirrors/facets (or equivalent integrated coupling gratings) deflect light between the horizontal base plane and the vertical bristle axis, and/or between sublevels, allowing beams to be addressed to specific positions.
- **Voxel:** addressable region inside a bristle where the beam interacts with a functional material, performing storage (index/phase state) or compute (weighting/switching).

```text
Schematic view (cross-section):

   $\lambda_s,\lambda_c$  ==>>  [PIC base plane / distribution]
                                      |  \  \  \
                                 45° /    \  \  \   (micro-mirrors/facets)
                                    v      v  v  v
                                  [c1]   [c2][c3][c4]   ...  extruded bristles (channels)
                                   |      |  |  |
                                 [v]     [v][v][v]        voxels stacked in z
                                 [v]     [v][v][v]
                                 [v]     [v][v][v]
                                   |      |  |  |
                                 optical return / readout (per bristle or common bus)
```

### 5.2 Material-to-voxel mapping (per bristle)

| Bristle layer/segment | Material | Function | Stimulus |
|---|---|---|---|
| Compute/weight segment | **Sb₂S₃** | Weight/MVM voxel and non-volatile memory cell (multilevel) | 650 nm / 300 °C |
| Switching/buffer segment | **VO₂** | Gate voxel, volatile latch, and intra-bristle routing | 800 nm / 68 °C |
| Mask/configuration segment | **Spiropyran** | Selection/mask voxel and configuration register | 365 / 520 nm |
| Trim segment | **Azobenzene** | Phase/delay trim voxel and calibration | 365 / 450 nm |

Each bristle can be homogeneous (one type of voxel along z) or segmented (functional stack) to co-locate compute and memory. Addressing a voxel $(x,y,z)$ is done by selecting the bristle $(x,y)$ and level $z$ through wavelength, time-of-flight/delay, or selective 45° mirror switching.

### 5.3 Isolation and connectivity
- **Isolation:** low-index coating, absorbing/reflecting barriers, or sufficient separation (pitch) between bristles; thermal partitioning to contain the 300 °C Sb₂S₃ writing away from VO₂ (68 °C).
- **Maximum connectivity:** the base plane acts as a high-density distribution/collection network (optical/WDM crossbar) that connects all bristles; 45° facets maximize plane↔bristle coupling. Lateral connections between adjacent bristles can be selectively enabled (coupling windows) when the algorithm requires them.

## 6. Scalability and voxel budget

Advanced cards on the market (2024–2026) integrate on the order of ~80×10⁹ to >200×10⁹ transistors and, in HBM configurations, on the order of ~10¹¹–10¹² bits/memory cells. For a 3D photonic design, the target addressable voxel count ($N_v$) is estimated as:

$$N_v = N_x \cdot N_y \cdot N_z \cdot N_\lambda \cdot N_m$$

- $N_x, N_y$: bristles in the plane (set by bristle pitch).
- $N_z$: voxels stacked per bristle.
- $N_\lambda$: channels by wavelength-division multiplexing (WDM).
- $N_m$: levels per voxel (e.g. multilevel in Sb₂S₃; $N_m=1$ for binary).

**Illustrative scaling example (order-of-magnitude target):**

| Parameter | Conservative value | Aggressive value | Note |
|---|---:|---:|---|
| Bristle pitch | 10 µm | 2 µm | limited by isolation and 3D fabrication |
| Active area | 30×30 mm | 50×50 mm | photonic module |
| $N_x \times N_y$ (bristles) | $3.0\times10^3 \times 3.0\times10^3 = 9\times10^6$ | $2.5\times10^4 \times 2.5\times10^4 = 6.25\times10^8$ | 2D array |
| $N_z$ (voxels/bristle) | 64 | 512 | vertical stacking / segments |
| $N_\lambda$ (WDM channels) | 8 | 32 | available spectral separation |
| $N_m$ (levels/voxel) | 4 (2 bits) | 8 (3 bits) | multilevel PCM (Sb₂S₃) |
| **$N_v$ (equivalent voxels)** | **~1.8×10¹⁰** | **~8.2×10¹³** | $N_x N_y N_z N_\lambda$ sites; effective capacity × $N_m$ |

> These values are architecture targets, not demonstrated figures. Viability depends on optical loss, crosstalk, 3D fabrication yield, energy consumption, and thermal stability. The recommended initial design point is the conservative scenario, scalable by module tiling.

## 7. Preliminary subsystem list (conceptual BOM)

- **PCIe edge:** PCB, edge connector, retimer/PHY, controller FPGA, staging DDR (queue), clock, power management (PMIC), auxiliary connectors, thermal sensors.
- **Transduction:** laser arrays (data + control 365/450/520/650/800 nm), drivers, isolators, WDM combiners/splitters, fiber/interposer couplers, PDs + TIAs + ADCs.
- **Photonic plane:** SiN/SiPh wafer, waveguides, MZIs/crossbar, localized microheaters (where applicable), filters.
- **Brush module:** extruded/assembled 3D structure, 45° micro-mirrors, isolation coatings, integration of Sb₂S₃, VO₂, azobenzene, and spiropyran by segments.
- **Thermal/mechanical:** heatsink/cold plate, thermal interface, frame, intra-module thermal barriers.

## 8. Open Hardware publication (upload preparation)

> **Note:** the actual upload requires an account and acceptance of terms on the chosen platform. The publication package and steps are detailed below.

### 8.1 Recommended file package
- `LICENSE` (CERN-OHL-S v2) and `LICENSE-docs` (CC BY-SA 4.0) if separated.
- `README.md`: summary, status, safety/laser warnings.
- `docs/`: `open-photonic-gpu-v1.md` (architecture) and this schematic.
- `schematics/`: logical/block schematics (open source formats, e.g. KiCad for the electrical edge; descriptions/netlists for the photonic plane).
- `mechanical/`: 3D model of the extruded brush and card (open formats, e.g. STEP/FreeCAD).
- `simulation/`: simulation scripts and parameters.
- `BOM.csv`: bill of materials with references.
- `NOTICE` and `CHANGELOG.md`.

### 8.2 Typical metadata (OSHWA / open hardware platform)
- **Name:** Open Photonic GPU (OPGPU) — Brush-Voxel Photonic Accelerator
- **Version:** 0.3
- **Type:** Electronics/Photonics (conceptual expansion card)
- **License:** CERN-OHL-S v2
- **Documentation:** public repository URL
- **Summary:** Mostly optical accelerator with integrated optical memory, PCIe coupling by laser transduction, and a 3D array of extruded-brush-type channels with 45° reflection.

### 8.3 Upload steps
1. Create a public repository (e.g. GitHub/GitLab) with the package above and version tags.
2. Register the project at oshwa.org (open-source hardware certification) or on the target community platform (e.g. OpenHardware.io / Hackaday.io as applicable), linking the repository and license.
3. Attach schematics/fabrication files in open source formats and the IP review (`NOTICE`).
4. Clearly mark the status as **conceptual/prototype** and add warnings (laser class according to sources, high temperature in Sb₂S₃ regions).

## 9. Immediate pending work

- Model a unit bristle (waveguide + 45° reflector + 1 voxel per material) and simulate coupling, loss, and crosstalk.
- Define the addressing protocol $(x,y,z,\lambda)$ and the optical link budget (power, SNR) up to the PCIe edge.
- Design the electrical schematic of the PCIe edge (KiCad) and the register map of the E/O bridge.
- Select a 3D fabrication process for the brush (e.g. two-photon lithography, fiber assembly, deep etching) and validate pitch tolerances.

---
*Version 0.3 — Conceptual draft. Requires experimental validation and laser/thermal safety review.*
