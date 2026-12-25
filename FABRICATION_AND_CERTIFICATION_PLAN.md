# Fabrication and Certification Plan

> **Status:** draft plan (2026-12-25). Conceptual; not legal, regulatory, or safety advice.
> **Starting point:** no fabricated hardware, no measurements, no GDSII layout, and no PhotonForge setup yet. The repository holds design documents, simulation models, RTL that passes simulation, and defensive disclosures.
> **Goal:** move from simulation to a measured laboratory prototype, then to compliant, certifiable open hardware.
> **Base path:** H3 (Open WDM-PCM, 2.5D) as the lowest-risk candidate, as recommended in `FEASIBILITY_SIMULATION_ROADMAP.md` and `MAX_ADVANCE_STATUS.md`. Keep G2 and G3 as parallel learning paths. Start 3D candidates (H1/H4) only after 2.5D is validated.

## 1. Rules for all work

1. **Safety first.** Do no laser, UV, chemical, or high-temperature work without a written risk assessment, trained staff, and a laser safety officer. PCM writing is near 300 °C. The design uses 1550 nm, 638 nm, and 365 nm light sources.
2. **Test cells before modules.** Fabricate small test structures first. Do not build a full module until the cell-level measurements pass their gates.
3. **Measure before claims.** Separate simulated values from measured values in all documents. Every measured result needs conditions, uncertainty, sample count, and raw data.
4. **Feed measurements back to models.** Recalibrate S1–S4 and update `outputs/` from measured data. A failed gate can stop the project or change the design.
5. **Design for compliance from day one.** Add safety interlocks, labels, and documentation during design. Do not wait until the end. Confirm standard scope with an accredited test lab.
6. **Do not ship or sell hardware before required compliance.** A research prototype and a product have different legal duties. Get professional legal and safety review before distribution.
7. **Open documentation.** Publish measured data, failures, and revisions. Keep the open licenses and notices. Defensive disclosures lower some risks but do not guarantee freedom to operate (FTO).

## 2. Phase plan

Times are relative to project start (M0) and assume funding, a lab partner, and a small team. They are estimates, not promises.

| Phase | Time | Main work | Exit gate |
|---|---|---|---|
| **0 — Setup and compliance baseline** | M0–M3 | Team roles, target market and product class, safety rules, compliance matrix, budget, lab partner | Risk assessment approved; compliance matrix signed off; requirements baseline frozen |
| **1 — Design closure and test-chip design** | M2–M9 | Simulation gaps closed, TC1 test-chip GDS, process route, mechanical coupons, FPGA bring-up of RTL | Design review passed; DRC/LVS clean; test plan with pass/fail limits approved |
| **2 — Test cells and measurements** | M8–M16 | Fabricate TC1, assemble, measure E1/E2, validate thermal control, start E3 electronics | Measured parameters within model ranges, or models updated with positive margins |
| **3 — Integrated prototype** | M14–M26 | H3 2.5D prototype module, common PCIe/OpenCL/OpenVINO edge, enclosure, pre-compliance tests | Working prototype with measured performance; pre-compliance gaps closed |
| **4 — Certification and release** | M24–M38 | Formal safety/EMC tests, reliability qualification, technical file, open release | Test reports and certificates; release checklist complete |

### Phase 0 — Setup and compliance baseline (M0–M3)

> **Working workbook:** [`PHASE_0_SETUP_AND_COMPLIANCE_WORKBOOK.md`](PHASE_0_SETUP_AND_COMPLIANCE_WORKBOOK.md).

- Name roles: project lead, lab/EHS officer (laser safety), design lead, process engineer, test engineer, quality/compliance owner, independent reviewer, and legal advisor.
- Define the first target: **research demonstrator** (not for sale). Define a later product class only if needed. Target markets (EU, US) set which rules apply.
- Build a compliance matrix (section 3). Mark each item as: applies, does not apply, or confirm with lab.
- Write lab safety rules:
  - Laser enclosure: target Class 1 in normal use for 1550 nm and 638 nm. Use interlocks, beam stops, key or remote interlock for service, and warning labels.
  - 365 nm UV: shielding, interlocks, UV-blocking windows, and skin/eye protection. Confirm with the laser safety officer.
  - Thermal: limit heater power and duty cycle. Add hardware over-temperature cut-off and thermal fuses if needed. Keep 300 °C PCM zones enclosed.
  - Chemicals: read safety data sheets (SDS) for Sb₂S₃, VO₂, photoresists, solvents, and polymers. Use ventilation, PPE, storage, and waste rules. Check cleanroom contamination rules for each material.
- Choose partners: cleanroom or foundry, packaging/fiber-array house, accredited test lab, and university EHS contact.
- Prepare a budget with lines for test-chip runs, post-processing, packaging, test equipment time, formal tests, PPE, and legal review. Get quotes before committing.
- Exit gate: approved risk assessment, compliance matrix, requirements baseline, budget, and partner list.

### Phase 1 — Design closure and test-chip design (M2–M9)

> **Working workbook:** [`PHASE_1_DESIGN_CLOSURE_WORKBOOK.md`](PHASE_1_DESIGN_CLOSURE_WORKBOOK.md). **TC1 ICD draft:** [`OPGPU_TC1_INTERFACE_CONTROL_DOCUMENT.md`](OPGPU_TC1_INTERFACE_CONTROL_DOCUMENT.md).

Close the simulation gaps listed in `FEASIBILITY_SIMULATION_ROADMAP.md` and `MAX_ADVANCE_STATUS.md`:

- 3D transient thermal FEM for the H3 layout with realistic duty cycles (OMCC sequencing). Check the model limit of about 0.12 worst-case duty for H3/G3/H1.
- FDTD/EM models for waveguides, membranes, MZI, rings, and couplers. Check insertion loss (IL) against the H3 model value of about 10.4 dB per path.
- Link model with measured or datasheet values for lasers, detectors, noise, and quantization. Replace illustrative data using `DATA_ACQUISITION_PLAN.md`.
- Bring up the RTL blocks (`opgpu_odd_controller_v2`, `opgpu_thermal_comp`) on an FPGA board. Check synthesis, timing, pinout, and register map. Add tests for the thermal saturation limits already covered in simulation.
- Define the interface control document: optical ports, fiber-array pitch, electrical connectors, PCIe edge, control registers, telemetry, and thermals. Keep the PCIe work at a modest rate first; follow `OPGPU_TRANSCEIVER_PCIE5_STANDARD.md` and `hardware/pcie-bridge-opencl-openvino.md` as references.
- Define the test-chip **OPGPU-TC1**:
  - Passive test structures: waveguides, grating couplers, fiber-array ports, MZI, rings, calibration marks, and off-chip G1 witness coupons.
  - Active cells: Sb₂S₃ PCM patches with local heaters and resistance thermometers; Al₂O₃ + low-temperature SiO₂ cap; isolated test pads; optional EO test cells for G2/G3 later.
  - Thermal test structures: heater arrays, temperature sensors, and crosstalk test cells at the 20 µm H3 pitch (trench and no-trench pairs).
  - Process route: choose foundry multi-project wafer (MPW) passive photonics plus cleanroom post-processing, or a partner cleanroom process. Check contamination rules before sending non-CMOS materials (Sb₂S₃, VO₂, polymers) into any line. Never put them in a shared CMOS line without approval.
  - Layout: layer map, port names, DRC/LVS checks, and revision tag. Use the PhotonForge/GDS steps in section 9 of `TRANSLATION_PLAN_EN.md`. Keep generation scripts in the repository.
- Refine mechanical parts: test coupons for the OpenSCAD tank, comb, and V-groove coupler. Measure dimensional accuracy, watertightness, and material compatibility. Use machined or suitable plastic parts for real testing; use 3D prints for mockups only if they meet tolerances.
- Prepare the test plan with **pre-registered** limits and procedures based on `E1_MEASUREMENT_MATRIX.md`, using [`OPGPU_TC1_E1_E2_TEST_PLAN_TEMPLATE.md`](OPGPU_TC1_E1_E2_TEST_PLAN_TEMPLATE.md). Include calibration, sample counts, and uncertainty.
- Exit gate: independent design review; simulation margins positive; DRC/LVS clean; safety review; approved quotes; accepted test plan.

### Phase 2 — Test cells and measurements (M8–M16)

> **Working workbook:** [`PHASE_2_TEST_CELLS_AND_MEASUREMENTS_WORKBOOK.md`](PHASE_2_TEST_CELLS_AND_MEASUREMENTS_WORKBOOK.md). **Data structure:** [`data/measurements/tc1/README.md`](data/measurements/tc1/README.md).

- Fabricate and assemble TC1: foundry run, post-processing, dicing, fiber-array attach, heater driver PCB, thermistor/readout board, and safe enclosure.
- Run E1 measurements from `E1_MEASUREMENT_MATRIX.md`:
  - IL, extinction ratio, phase shift and Δn_eff per PCM level, switching time, write energy, retention, endurance, and neighbor crosstalk.
  - Thermal maps and transients at different duty cycles; compare with the FEM and S1 models.
  - Ring/MZI drift and calibration; detector SNR; polarization effects; cell-to-cell variation.
- Run E2 thermal-control checks: verify OMCC sequencing, safe duty limits, closed-loop stabilization, and fail-safe cut-off on over-temperature or fiber disconnect.
- Start E3 electronics work in parallel with an FPGA/PCIe test card: driver loopback, register tests, telemetry, and a simple kernel demo. Update the RTL/harness tests and the hardware/software interface.
- Store all data with units, conditions, uncertainty, instrument settings, and scripts. Add a `data/measurements/` structure with one folder per run or chip. Mark the data as measured in the docs.
- Update S1–S4 models with measured values. Recompute margins and the scorecard. Record any mismatch.
- Exit gate: measured values within the ranges used in S1–S4, or updated models that still show positive margins; dominant limiter identified; safe thermal operation shown; go/no-go review.

### Phase 3 — Integrated prototype (M14–M26)

- Build a small H3 2.5D prototype module, for example one tile with a WDM ring bank, a PCM/MZI matrix, detectors, and control. Do not target the full estimated capacity (160 MB) at first. Show a repeatable building block first.
- Build the common edge platform: PCIe card with FPGA bridge, drivers, OpenCL runtime path, OpenVINO plugin/demo, telemetry, and closed-loop calibration. Use the existing interface docs and simulated traces as the starting point.
- Mechanical and thermal design: enclosure, TEC or liquid cooling (if used), leak detection, coolant compatibility, service access, and labels. Use `OPGPU_Diseno_3D_Parametrico.zip` CAD parts as starting points; validate with real prototypes. The Spanish ZIP stays archived; an English rendering is in `docs/en/Parametric_3D_Design_Package_EN.md`.
- Reliability testing on samples: temperature cycling, damp heat, vibration/shock, retention at temperature, write cycling, and calibration drift. Use the relevant JEDEC/IEC methods agreed with the test lab.
- Run pre-compliance tests before formal tests:
  - Laser safety: accessible emission, enclosure/interlocks, labels, and UV leakage checks.
  - EMC: pre-scan for emissions and immunity with the card and module in the planned enclosure.
  - Electrical safety: review creepage, grounding, insulation, and power limits with a safety engineer.
  - Materials: supplier RoHS/REACH declarations and bill of materials review.
- Benchmark the prototype with real measurements: latency, bandwidth, kernel accuracy on agreed workloads, board-level power and energy per operation. Keep the test conditions and workload versions.
- Exit gate: prototype works safely and repeatably; benchmarks are measured and traceable; pre-compliance issues are closed; the design is ready for formal testing.

### Phase 4 — Certification and release (M24–M38)

- Formal tests at accredited laboratories:
  - Laser safety to IEC 60825-1 (and IEC 60825-2 for fiber communication systems). Add FDA 21 CFR 1040.10/1040.11 and ANSI Z136.1 for the US as required. Target Class 1 in normal operation; define service-mode controls.
  - Electrical safety to IEC 62368-1 under the EU Low Voltage Directive (and UL/NRTL for North America as needed). Confirm whether a PCIe card is inside scope with the lab.
  - EMC to EN 55032/CISPR 32, EN 55035/CISPR 35, and FCC Part 15 (for the US).
  - Materials: RoHS 2011/65/EU and (EU) 2015/863, REACH SVHC, and WEEE 2012/19/EU as applicable. Keep supplier declarations in the technical file.
  - PCI-SIG compliance if the project claims PCIe compatibility or uses PCIe marks. Otherwise use careful compatibility wording and confirm with PCI-SIG.
  - Reliability qualification per product class: Telcordia GR-468 for optoelectronic components, JEDEC JESD47/JESD22 for ICs/assemblies, and IEC 60068 environmental tests as agreed with the lab.
  - Quality and management systems only when scaling: ISO 9001, ISO 14001 if useful.
  - Security features only if required by the target market: NIST SP 800-193, secure boot, SBOM; FIPS 140-3, Common Criteria, ISO 27001 later.
- Prepare the technical file and user documents: declaration of conformity, test reports, safety labels, user manual, SDS and material declarations, BOM, revision history, known limits, and calibration procedure.
- Open-hardware release: confirm licenses (CERN-OHL-S v2 for hardware, Apache-2.0 for code, CC BY-SA 4.0 for docs, CC0 1.0 when executed by the rights holders), notices, and DOI archiving per `PUBLISHING_ALL_VERSIONS_PLAN.md`. OSHWA certification is optional.
- Release only after all required tests pass. Publish measured results, limitations, and negative results. Keep the prior-art and open publication material current.
- Exit gate: all required reports/certificates received; release checklist complete; open release package published.

## 3. Certification and compliance matrix

Confirm all items and their exact scope with an accredited laboratory and legal advisor before testing.

| Area | Standard or scheme | Applies to | When | Notes |
|---|---|---|---|---|
| Laser safety | IEC 60825-1; IEC 60825-2; FDA 21 CFR 1040.10/1040.11; ANSI Z136.1 | All laser and UV modules | Design review; formal before release | Class 1 normal use; 1550 nm, 638 nm, 365 nm sources; interlocks and labels |
| Electrical safety | IEC 62368-1; EU LVD 2014/35/EU; US NRTL/UL | Card, module, enclosure, power supply | Pre-scan in Phase 3; formal in Phase 4 | Confirm scope for a PCIe card inside a host |
| EMC | EN 55032/CISPR 32; EN 55035/CISPR 35; FCC Part 15 | Active card and module assembly | Pre-scan in Phase 3; formal in Phase 4 | High-speed PCIe and EO drivers are likely emitters |
| Materials | RoHS 2011/65/EU (+2015/863); REACH; WEEE | Product and supply chain | Supplier data from Phase 0; audit in Phase 4 | Sb₂S₃, VO₂, photoresists, solvents, polymers |
| Reliability / environment | Telcordia GR-468; JEDEC JESD47/JESD22; IEC 60068 | Components, module, assembly | Phase 3–4 | Choose tests by product class and use |
| PCIe interface | PCI-SIG compliance (electrical, CEM, mechanical) | PCIe card | Phase 3–4 | Needed only for PCIe marks or compliance claims |
| Quality management | ISO 9001; ISO 14001 | Manufacturing and operations | Before volume production | Not required for a lab prototype |
| Security | NIST SP 800-193; FIPS 140-3; Common Criteria; ISO 27001 | Product features and operations | Only if claimed or required by customers | Not required for the first prototype |
| Open hardware | CERN-OHL-S v2; Apache-2.0; CC BY-SA 4.0; CC0 1.0; OSHWA | Repository and hardware release | At each public release | Keep license notices; CC0 execution is pending |

## 4. Minimum team, lab, and equipment

- **Team:** laser safety/EHS officer; photonics designer; cleanroom process engineer; photonics test engineer; FPGA/PCB/RF engineer; firmware/software engineer; quality/compliance lead; legal advisor; independent reviewer.
- **Space:** cleanroom or partner lab for post-processing and packaging; laser lab with controlled access; chemical storage and waste handling.
- **Equipment (own, rented, or partner):** mask aligner or e-beam/MPW access; deposition/etch tools; wire bonder or flip-chip; fiber-array alignment stage; tunable C/L-band laser; visible and UV sources; optical spectrum analyzer; power meters; fast photodetector and oscilloscope; VNA/ESA; source-measure units; temperature chamber; IR camera and thermal sensors; EMI pre-compliance set; calibrated multimeters and reference standards.
- **External services:** MPW/foundry run, mask shop, packaging/fiber-array house, accredited safety/EMC lab, material analysis lab, legal/IP counsel.

## 5. Main risks and stop conditions

| Risk | Mitigation | Stop or review condition |
|---|---|---|
| Non-CMOS materials contaminate a foundry line | Separate test cell; partner cleanroom; written contamination review | No approved process route |
| 300 °C PCM heat harms nearby optics/polymers or the user | Isolation, low duty cycle, temperature cut-off, FEM and measured maps | Measured hot-spot exceeds safe limit or thermal margin is negative |
| Optical loss or alignment exceeds budget | Tolerant test cells; fiber-array packaging; measured IL feedback | Measured IL breaks the link budget after model update |
| Retention, endurance, or drift fail | Multi-level testing, closed-loop calibration, duty limits | Reliability fails the agreed sample and test gate |
| Laser, UV, or chemical safety issue | Class 1 enclosure, interlocks, PPE, SDS, training | Any uncontrolled exposure or open interlock |
| Certification or FTO problem | Early lab review, patent search, legal counsel, careful claims | Required test fails or legal advice blocks release |
| Funding or team gap | Phase gates with small budgets; publish negative results | Funding missing before the next phase |

## 6. First 90 days

1. Approve this plan and assign owners, including a laser safety officer and an independent reviewer.
2. Write the requirements baseline and compliance matrix. Contact an accredited lab and the local EHS office. Get quotes for test-chip fabrication, post-processing, and packaging.
3. Pick the TC1 test-chip layout and process route. Run the missing 3D thermal FEM and FDTD/EM checks. Replace illustrative material data with cited values.
4. Produce the TC1 GDS, DRC/LVS report, and the E1/E2 test plan with pass/fail limits, using [`OPGPU_TC1_E1_E2_TEST_PLAN_TEMPLATE.md`](OPGPU_TC1_E1_E2_TEST_PLAN_TEMPLATE.md). Fabricate mechanical test coupons.
5. Bring up the ODD controller and thermal compensation RTL on an FPGA board. Define the optical/electrical test fixture.
6. Set up the measurement data folder structure and provenance rules before the first measurement.
