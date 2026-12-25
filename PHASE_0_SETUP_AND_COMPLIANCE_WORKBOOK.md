# Phase 0 — Setup and Compliance Workbook

> **Status:** working draft v0.1 (2026-12-25). Fill every `[ ]` field. This is a planning worksheet, not legal, regulatory, or safety advice.
> **Basis:** `FABRICATION_AND_CERTIFICATION_PLAN.md` sections 1–5, `OPGPU_TC1_TEST_CHIP_SPEC.md`, and the TC1 E1/E2 test plan.
> **Rule:** mark each item as applies, does not apply, or confirm with lab. Get EHS, laser safety, and legal sign-off before the Phase 0 exit gate.

## 1. Exit-gate tracker

| Deliverable | Owner | Status | Evidence / link | Due (M0–M3) |
|---|---|---|---|---|
| Roles named | [ ] | [ ] | [ ] | [ ] |
| Target market and product class recorded | [ ] | [ ] | Section 3 | [ ] |
| Compliance matrix signed off | [ ] | [ ] | Section 4 | [ ] |
| Risk assessment approved | [ ] | [ ] | Section 6 | [ ] |
| Lab safety rules issued | [ ] | [ ] | Section 5 | [ ] |
| Partner list complete | [ ] | [ ] | Section 7 | [ ] |
| Budget and quotes approved | [ ] | [ ] | Section 8 | [ ] |
| Requirements baseline frozen | [ ] | [ ] | Section 9 | [ ] |
| Independent review held | [ ] | [ ] | Section 10 | [ ] |

## 2. Roles

| Role | Name | Org | Backup | Date |
|---|---|---|---|---|
| Project lead | [ ] | [ ] | [ ] | [ ] |
| Lab/EHS officer (laser safety) | [ ] | [ ] | [ ] | [ ] |
| Design lead | [ ] | [ ] | [ ] | [ ] |
| Process engineer | [ ] | [ ] | [ ] | [ ] |
| Test engineer | [ ] | [ ] | [ ] | [ ] |
| Quality/compliance owner | [ ] | [ ] | [ ] | [ ] |
| Independent reviewer | [ ] | [ ] | [ ] | [ ] |
| Legal advisor | [ ] | [ ] | [ ] | [ ] |

Add the FPGA/PCB/RF engineer and firmware/software engineer before Phase 1 RTL bring-up.

## 3. Target and product class (draft — confirm)

| Item | Draft baseline | Confirm / change |
|---|---|---|
| First target | Research demonstrator; not for sale | [ ] |
| Later product class | None yet; decide before any sale or distribution | [ ] |
| Target markets | EU and US | [ ] |
| Base path | H3 Open WDM-PCM, 2.5D | [ ] |
| First hardware | TC1 SiN test chip with post-foundry Sb₂S₃ | [ ] |
| Signal and sources | 1550 nm C-band; no UV and no free-beam laser in TC1 | [ ] |
| Status rule | Simulated values stay separate from measured values; no hardware claims before measurement | [ ] |

Note: "research demonstrator" does not remove lab safety, EHS, chemical, or transport duties. Confirm the exact duties with EHS and the lab.

## 4. Compliance matrix (draft for lab/legal sign-off)

Status key: **Applies**, **Does not apply**, **Confirm with lab/legal**.

| Area | Scheme | Draft status | Phase 0 action | Owner | Sign-off |
|---|---|---|---|---|---|
| Laser safety | IEC 60825-1; IEC 60825-2; US FDA/ANSI as needed | Applies | Name laser safety officer; set Class 1 enclosure, interlocks, labels; ask lab to confirm scope | [ ] | [ ] |
| Electrical safety | IEC 62368-1; EU LVD; US NRTL/UL | Confirm with lab | List mains-powered items; ask lab about PCIe card scope | [ ] | [ ] |
| EMC | EN 55032/CISPR 32; EN 55035/CISPR 35; FCC Part 15 | Confirm with lab | Not for sale yet; plan pre-scan in Phase 3 | [ ] | [ ] |
| Materials (chemical handling) | Lab EHS rules; supplier SDS | Applies | Collect SDS for Sb₂S₃, photoresists, solvents; set PPE, storage, waste rules | [ ] | [ ] |
| Materials (product) | RoHS 2011/65/EU; REACH; WEEE | Confirm with lab/legal | Needed only if a product is sold or distributed | [ ] | [ ] |
| Reliability / environment | Telcordia GR-468; JEDEC JESD47/JESD22; IEC 60068 | Does not apply in Phase 0 | Choose by product class in Phase 3–4 | [ ] | [ ] |
| PCIe interface | PCI-SIG compliance | Does not apply to TC1 | Use careful compatibility wording; confirm before any PCIe mark or claim | [ ] | [ ] |
| Quality management | ISO 9001; ISO 14001 | Does not apply now | Revisit before volume production | [ ] | [ ] |
| Security | NIST SP 800-193; FIPS 140-3; Common Criteria; ISO 27001 | Does not apply now | Add only if claimed or required | [ ] | [ ] |
| Open hardware | CERN-OHL-S v2; Apache-2.0; CC BY-SA 4.0; CC0 1.0; OSHWA | Applies to releases | Keep license notices; CC0 execution is pending from rights holders | [ ] | [ ] |

## 5. Lab safety rules checklist

Use `OPGPU_TC1_TEST_CHIP_SPEC.md` section 7 for TC1 limits.

- [ ] **Laser enclosure:** target Class 1 in normal use. Use interlocks, beam stops, service controls, and warning labels for 1550 nm.
- [ ] **UV (later phases only):** 365 nm work needs shielding, interlocks, UV-blocking windows, and skin/eye protection. Not used in TC1.
- [ ] **Thermal:** current-limited heater supply ≤ 12 V; setpoint ≤ 300 °C; hard test cap 320 °C; over-temperature cut-off and interlock; keep 300 °C PCM zones enclosed; fire-safe setup; never leave hot tests unattended.
- [ ] **Chemicals:** SDS on file; gloves, eye protection, ventilation; storage and waste rules; written cleanroom contamination approval before any Sb₂S₃ work; no Sb₂S₃ in a shared foundry line.
- [ ] **Electrical:** current-limited source-measure units; 4-wire heater and sensor connections; no mains work outside EHS rules.
- [ ] **Stop rule:** stop at once on smoke, delamination, open or short, uncontrolled heating, or a sensor reading over 320 °C.
- [ ] **Emergency:** post fire, spill, and first-aid contacts at the bench: [ ].
- [ ] **Training and access:** list trained operators and controlled-access rules: [ ].
- [ ] **Laser safety officer review and signature:** [ ].

## 6. Risk assessment worksheet

| Hazard / activity | Who or what is at risk | Controls | Residual risk | Owner | Approved? |
|---|---|---|---|---|---|
| 1550 nm laser and fiber handling (open connector, fiber break) | Eyes, skin | Class 1 enclosure, beam stops, labeled ports, fiber inspection, laser safety officer | [ ] | [ ] | [ ] |
| 300 °C heaters and PCM write (burn, fire, thermal runaway, damage to optics) | People, chip, bench | Power and duty limits, ≤ 320 °C cut-off, sensor checks, guards, fire-safe setup, no unattended run | [ ] | [ ] | [ ] |
| Sb₂S₃ deposition and patterning | Cleanroom staff, environment | Partner cleanroom, SDS, gloves, ventilation, waste rules, written contamination approval | [ ] | [ ] | [ ] |
| Solvents and photoresists | Lab staff | Fume hood, PPE, SDS, waste rules | [ ] | [ ] | [ ] |
| Bench electrical power and SMU | Lab staff | Current limits, grounding, EHS inspection | [ ] | [ ] | [ ] |
| Later 638 nm and 365 nm sources | Eyes, skin | Add controls and review before first use; keep out of TC1 | [ ] | [ ] | [ ] |
| Data and open release | Project | Keep measured and simulated data separate; licenses and notices current | [ ] | [ ] | [ ] |

Approved by (EHS / laser safety officer): [ ] Date: [ ] Review date: [ ]

## 7. Partner list

| Need | Contact / organization | Status | Quote / reference | Notes |
|---|---|---|---|---|
| SiN MPW or foundry run | [ ] | [ ] | [ ] | Passive SiN on SiO₂; no Sb₂S₃ in the shared line |
| Post-process cleanroom | [ ] | [ ] | [ ] | Sb₂S₃ deposition, patterning, 20 nm SiO₂ interface, ≤ 150 °C Al₂O₃/SiO₂ cap |
| Packaging and fiber arrays | [ ] | [ ] | [ ] | 127 µm pitch; 3 arrays; grating-coupler angle |
| Accredited safety/EMC test lab | [ ] | [ ] | [ ] | Confirm scope: laser, electrical, EMC |
| University/local EHS contact | [ ] | [ ] | [ ] | Risk assessment, chemical and laser rules |
| Legal/IP advisor | [ ] | [ ] | [ ] | Licenses, prior art, product duties |
| Metrology and material analysis | [ ] | [ ] | [ ] | Ellipsometry, SEM, overlay |
| Mechanical coupons | [ ] | [ ] | [ ] | Tank, comb, V-groove coupler |

## 8. Budget worksheet

Currency: [EUR / USD]. Get quotes before committing funds.

| Line | Scope | Quote or estimate | Status | Notes |
|---|---|---:|---|---|
| TC1 foundry / MPW run | SiN passive run | [ ] | [ ] | |
| Post-processing | Sb₂S₃ deposition, patterning, cap, contamination review | [ ] | [ ] | |
| Packaging | Dicing, fiber arrays, assembly | [ ] | [ ] | |
| Test equipment time | Laser, OSA, SMU, thermal chamber, IR camera | [ ] | [ ] | |
| Formal tests | Laser safety, EMC, electrical (Phase 4) | [ ] | [ ] | |
| PPE and lab consumables | Gloves, eyewear, filters, waste | [ ] | [ ] | |
| Legal review | Licenses, FTO, product duties | [ ] | [ ] | |
| Mechanical coupons | Tank, comb, coupler parts | [ ] | [ ] | |
| Contingency | [ ] % | [ ] | [ ] | |
| **Total** | | [ ] | [ ] | |

## 9. Requirements baseline (draft v0.1 — freeze at exit gate)

| ID | Requirement | Source | Status |
|---|---|---|---|
| R0.1 | First target is a research demonstrator, not for sale; base path is H3 with TC1 as the first chip. | Plan section 2 | Draft |
| R0.2 | TC1 platform is Si (100) with SiN on SiO₂; 1550 nm C-band (1530–1565 nm), TE nominal. | TC1 spec sections 2–3 | Draft |
| R0.3 | TC1 has 3 fiber arrays (16 + 16 + 8 = 40 ports) and 100 pads (12 heater + 12 sensor channels, 4-wire, 4 ground/guard). | TC1 spec sections 2, 4–5 | Draft |
| R0.4 | PCM baseline is Sb₂S₃, deposited and patterned post-foundry in windows; cap process ≤ 150 °C; no Sb₂S₃ in a shared foundry line. | TC1 spec sections 3, 8 | Draft |
| R0.5 | TC1 passes only when every pass limit in sections 6.1–6.3 holds, plus the section 6.4 exit gate. | TC1 spec section 6.4 | Draft |
| R0.6 | Safety limits: read power ≤ -5 dBm at the chip input; heaters ≤ 12 V and ≤ 300 °C setpoint with a 320 °C hard cap; no UV and no free-beam laser in TC1; no laser exposure outside the enclosure. | TC1 spec sections 2, 6–7 | Draft |
| R0.7 | Test plan is pre-registered with sample counts, uncertainty (k = 2), and data storage under `data/measurements/tc1/`. | Test-plan template, TC1 spec section 7 | Draft |
| R0.8 | Measured and simulated values stay separate; public releases keep the open licenses and notices; filed Spanish disclosure originals stay unchanged. | Plan rules; repo rules | Draft |

Open baseline items: foundry/PDK values (SiN thickness, waveguide width, bend radius, grating coupler, heater metal), final heater gap and trench rules from the thermal FEM, packaging contacts, and quotes.

## 10. Exit-gate sign-off

Sign-off authority: Gridworkz can sign all approval roles.

- [ ] All roles are named and accepted.
- [ ] Target market and product class are recorded.
- [ ] Compliance matrix is reviewed with the lab and legal advisor.
- [ ] Risk assessment is approved by EHS and the laser safety officer.
- [ ] Lab safety rules are issued and posted.
- [ ] Partner list is complete; required quotes are in.
- [ ] Budget is approved.
- [ ] Requirements baseline is frozen with a revision tag.
- [ ] Independent review is complete; open findings are closed or accepted.

| Role | Name | Date | Decision / notes |
|---|---|---|---|
| Project lead | | | |
| Lab/EHS officer | | | |
| Quality/compliance owner | | | |
| Legal advisor | | | |
| Independent reviewer | | | |
