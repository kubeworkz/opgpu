# Open Photonic GPU (OPGPU) / multilambda-voxel-sim

Open repository of **strategies, schematics, instructions, designs, code, and simulation data** for a **voxelized photonic memory/compute** architecture (mostly optical accelerator, PCIe interface, GPU/NPU/TPU modes). It is intended so that anyone can **study, reproduce, fabricate, and improve** the technology, and to serve as a dated, enabling **defensive disclosure / prior art**.

> **Goal (public domain and public utility):** dedicate the original works to the **public domain (CC0 1.0, as far as the law permits)** for **universal free use** and to make it harder for third parties to register ownership of the disclosed material. The legal transition is **pending from the rights holders** (see `PUBLIC_DOMAIN_DEDICATION.md`); current licenses: Apache-2.0 (code), CERN-OHL-S v2 (hardware), CC BY-SA 4.0 (documentation, where indicated).  
> **Status:** conceptual/simulated. These are **not** measurements and not a design ready for fabrication/certification. No warranty, no guaranteed freedom to operate (FTO), no legal advice. PCIe/OpenCL/OpenVINO are nominative compatibility paths.
>
> **Language:** the repository text, code, and generated outputs are in English. Spanish originals of filed legal and prior-art disclosures are kept in place. English copies are at `*_EN.md` (in `DEFENSIVE_DISCLOSURES/`, plus `PUBLIC_DOMAIN_DEDICATION_EN.md` and `LEGAL_REVIEW_AND_DEFENSIVE_PUBLICATION_EN.md`). English renderings of archived Spanish binaries are in `docs/en/`.

## Repository index and order

| Area | Path | Content |
|---|---|---|
| **Strategies and schematics (current)** | `hardware/current-strategies-schematics-and-instructions.md` | Integrator schematics and instructions: A–G, H1–H5, M0–M3/OMCC, modularity/C&D |
| **Detailed schematics** | `hardware/schematics-deep-dive.md`, `hardware/open-photonic-gpu-v1-schematic-pcie.md`, `hardware/open-photonic-gpu-v1.md` | System views, PCIe/E-O-O/E edge, tiles, bristle/voxel, pipeline |
| **PCIe, OpenCL, OpenVINO** | `hardware/pcie-bridge-opencl-openvino.md`, `hardware/opencl-compatibility.md` | Edge electronics, DMA/BAR/CSRs, software stack, OpenVINO paths |
| **Families and combinations** | `hardware/families-and-variants.md`, `hardware/family-combinations-openhw.md` | Families A–G, combinations H1–H5, multi-axis profiles, open hardware |
| **Prioritized candidates (independent)** | `candidates/` (H3, G2, G3, H1, H4) | Design, metrics, IP/PD intent, licenses, and NOTICE per strategy |
| **Memory, dimensions, reliability** | `hardware/optical-memory-hierarchy-l1l2l3.md`, `hardware/min-dimensions-analysis.md`, `hardware/manufacturable-dimensions-and-ai-accelerators.md`, `hardware/p1-modeling-data.md`, `hardware/p2-modeling-data.md`, `hardware/p3-modeling-data.md` | M0–M3, scaling, P1–P3 |
| **Feasibility (simulation→experiment)** | `FEASIBILITY_SIMULATION_ROADMAP.md`, `outputs/s1_*`, `outputs/s3_*`, `outputs/s4_*`, `outputs/feasibility_roadmap.*` | Roadmap S1–S4/E1–E4 and results |
| **Fabrication and TC1 test chip (planning)** | `FABRICATION_AND_CERTIFICATION_PLAN.md`, `OPGPU_TC1_TEST_CHIP_SPEC.md`, `OPGPU_TC1_E1_E2_TEST_PLAN_TEMPLATE.md`, `PHASE_0_SETUP_AND_COMPLIANCE_WORKBOOK.md`, `PHASE_1_DESIGN_CLOSURE_WORKBOOK.md`, `OPGPU_TC1_INTERFACE_CONTROL_DOCUMENT.md`, `OPGPU_TC1_TEST_FIXTURE_SPEC.md`, `OPGPU_TC1_CONTROLLER_REGISTER_MAP.md`, `OPGPU_TC1_E1_E2_TEST_PLAN_RUN_DRAFT.md` | Certification phases, TC1 starter spec (layer stack, ports, limits), E1/E2 test-plan template, run-specific test-plan draft, Phase 0 setup/compliance workbook, Phase 1 design-closure workbook, TC1 interface control document, TC1 test-fixture specification, and TC1 controller register map |
| **Defensive disclosure (ready to publish)** | `DEFENSIVE_DISCLOSURES/` | Enabling drafts: consolidated v0.8 and per strategy (H3, G2, G3, H1, H4) |
| **Publishing all versions** | `PUBLISHING_ALL_VERSIONS_PLAN.md`, `ARCHIVING.md` | Zenodo+ip.com plan, version/tag inventory, DOI/ID register |
| **Public domain and framework** | `PUBLIC_DOMAIN_DEDICATION.md`, `LEGAL_REVIEW_AND_DEFENSIVE_PUBLICATION.md`, `RISK_AND_COMPLIANCE_NOTES.md` | CC0 dedication, prior art, limitations (not legal advice) |
| **Simulations and data** | `run_simulations.py`, `simulate_opgpu_system.py`, `model_*.py`, `objective_combo_analysis.py`, `outputs/`, `figures/` | Reproducible (conceptual) |

## Strategies, schematics, and instructions (all included)

- **Base families A–G:** interference compute/memory (MZI/PCM, resonators/WDM, photochromics, VO₂/plasmonic, coherent meshes, diffractive/metasurface, F–P membranes by $n\cdot d$ in passive/EO/PCM+EO variants).
- **Combinations H1–H5:** H1 Membrane-Brush NV (A1+G3+3D), H2 RT Membrane-WDM, H3 Open WDM-PCM (A1+G1+B3), H4 Volumetric Tensor Membrane (G2/G3+F2+A1), H5 Dense Resonant Stack.
- **Prioritized (P1):** **H3** (open/feasible), **G2** (speed/BW), **G3** (NV+speed), **H1** (NV 3D scaling), **H4** (capacity ceiling, high risk, isolate). Details and schematics per strategy: `hardware/current-strategies-schematics-and-instructions.md` and `DEFENSIVE_DISCLOSURES/`.

## Independent candidates (C&D isolation)

Each candidate in `candidates/` (H3, G2, G3, H1, H4) keeps its own design, metrics, licenses/NOTICE, and public-domain/defensive-disclosure intent statement; it can be published or withdrawn without affecting the others. See `candidates/README.md` and `CANDIDATE_REPOS_STRATEGY.md`.

## Versions and publication (all)

Tags/milestones: `v0.1.0-preprint`, `v0.3.0-hardware`, `v0.4.0-hardware`, `v0.5.0-hardware`, `v0.5.1-research`–`v0.5.4-research`, `v0.6.0-mission`, `v0.7.0-research`, `v0.7.1-research`, `v0.8.0-research`. Publication plan and register on Zenodo/ip.com: `PUBLISHING_ALL_VERSIONS_PLAN.md` and `ARCHIVING.md`. Non-redistributable third-party material is excluded from packages (for example PhotochemCAD data: see `data/spectra/photochemcad/README.md`).

## Reproducibility (conceptual simulations)

- Requirements: Python 3.10+, `numpy`, `matplotlib`.
- Base run: `python run_simulations.py` · `python simulate_opgpu_system.py` · `python model_feasibility_roadmap.py` · `python model_s1_link_thermal.py` · `python model_s3_pcie_openvino.py` · `python model_s4_variability_yield.py` · `python objective_combo_analysis.py` (and the other `model_*.py`).
- Outputs: `outputs/*` and `figures/*` (not measurements).
- RTL testbenches: `python tools/run_rtl_tests.py` compiles and runs all five self-checking RTL testbenches in a temporary folder (needs `iverilog` and `vvp`). No VCD or compiled files stay in the repo.

## Mission, licenses, and notices

- **Mission/adoption:** `MISSION_AND_ADOPTION.md`.
- **Public domain (proposal):** `PUBLIC_DOMAIN_DEDICATION.md`; defensive disclosure: `LEGAL_REVIEW_AND_DEFENSIVE_PUBLICATION.md`, `DEFENSIVE_DISCLOSURES/`.
- **Current licenses:** code `LICENSE` (Apache-2.0), hardware `LICENSE-HARDWARE` (CERN-OHL-S v2), docs `LICENSE-docs` (CC BY-SA 4.0) as applicable; transition to CC0 1.0 pending from rights holders. Attribution/provenance: `NOTICE`, `AI_AUTHORSHIP_NOTE.md`, `CITATION.cff`.

**Notices:** this concept involves laser sources and thermal gradients (requires safety/compliance validation). Results and designs are conceptual/simulated; they are not promises of performance, FTO, or legal advice.
