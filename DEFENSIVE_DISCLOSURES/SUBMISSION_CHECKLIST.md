# Submission checklist (ip.com, TDCommons, and Zenodo) — ready to execute

Preparation date: 2026-11-17 · Update: 2026-11-19 (commit `e930249`, main) · Base disclosure version: v1.0-transceptor-gpio

## Status
- [x] Schematics and instructions complete and linked (`hardware/current-strategies-schematics-and-instructions.md`, `hardware/schematics-deep-dive.md`, `hardware/pcie-bridge-opencl-openvino.md`, candidates).
- [x] All strategies A–G and H1–H5 documented; prioritized H3, G2, G3, H1, H4 with individual disclosures.
- [x] Enabling drafts ready (authors/reference IDs pre-filled, final review pending): `DISCLOSURE_CONSOLIDADA_v0.8.md`, `DISCLOSURE_H3_Open_WDM-PCM.md`, `DISCLOSURE_G2_Membrane_EO_Fast.md`, `DISCLOSURE_G3_Membrane_PCM_EO.md`, `DISCLOSURE_H1_Membrane_Brush_NV.md`, `DISCLOSURE_H4_Volumetric_Tensor_Membrane.md`.
- [x] **NEW (v1.0):** Configurable PCIe 5.0 transceiver specifications, optical RAM mode, optical GPIO module, utility/safety analysis, disaggregated architecture.
- [x] Third-party conflicts cleared in packages (PhotochemCAD excluded; external references).
- [x] All versions tagged and releases published: https://github.com/Eremosisima/multilambda-voxel-sim/releases
- [x] **NEW:** Legal files added: `LICENSE-CC0`, `NOTICE_THIRD_PARTY.md`.
- [~] TDCommons: Initial submission completed 2026-11-19 (Initial Submission, consolidated transceiver v0.8). **Pending:** submit v1.0 disclosure (configurable transceiver + GPIO).
- [~] Zenodo: Concept DOI `10.5281/zenodo.24323250`; published version DOI: `10.5281/zenodo.24374387` (v0.3.0-hardware, 2026-11-19, with disclaimer). **Pending:** confirm ingestion/DOIs of the other versions (v0.1→v0.8) and record them in `PUBLISHING_ALL_VERSIONS_PLAN.md`/`ARCHIVING.md`.
- [~] Authors/rights holders pre-filled in disclosures: `eremosisima; Contreras, Francisco Javier`. **Pending:** confirm affiliation/ORCID and **explicit consent to CC0/public-domain dedication** by all rights holders.
- [ ] Submit to ip.com and record IDs/dates/receipts.
- [ ] Archive URLs/DOIs on Wayback.

## TDCommons (Technical Disclosure Commons)
- [x] Initial submission completed 2026-11-19 (Initial Submission, consolidated transceiver v0.8).
- [ ] **NEW:** Submit v1.0 disclosure (configurable transceiver + optical GPIO): `DISCLOSURE_TRANSCEPTOR_PCIE5_Y_GPIO.md`.
- [ ] Record TDCommons publication URL/ID/date.

## ip.com (defensive disclosure, per strategy + consolidated)
For each submission: paste the disclosure file content, attach/reference schematics and instructions from the repo/release, declare **public domain (CC0, intent) + prior art**, and confirm it does not include unauthorized third-party material.
1. **Consolidated v0.8:** `DISCLOSURE_CONSOLIDADA_v0.8.md` (all strategies and schematics).
2. **H3:** `DISCLOSURE_H3_Open_WDM-PCM.md`
3. **G2:** `DISCLOSURE_G2_Membrane_EO_Fast.md`
4. **G3:** `DISCLOSURE_G3_Membrane_PCM_EO.md`
5. **H1:** `DISCLOSURE_H1_Membrane_Brush_NV.md`
6. **H4:** `DISCLOSURE_H4_Volumetric_Tensor_Membrane.md`
7. **NEW v1.0 — Configurable PCIe 5.0 transceiver + optical GPIO:** `DISCLOSURE_TRANSCEPTOR_PCIE5_Y_GPIO.md`

Record here (complete after submission):

| Package | ip.com ID | Date | Evidence/URL |
|---|---|---|---|
| Consolidated v0.8 | [ ] | [ ] | [ ] |
| H3 (Open WDM-PCM) | [ ] | [ ] | [ ] |
| G2 (Membrane EO Fast) | [ ] | [ ] | [ ] |
| G3 (Membrane PCM+EO) | [ ] | [ ] | [ ] |
| H1 (Membrane Brush NV) | [ ] | [ ] | [ ] |
| H4 (Volumetric Tensor Membrane) | [ ] | [ ] | [ ] |
| **PCIe 5.0 transceiver + optical GPIO (v1.0)** | [ ] | [ ] | [ ] |

## Zenodo
- Releases created (v0.1→v0.8): verify automatic ingestion. If any is missing, upload a snapshot of the tag.
- Known: Concept DOI `10.5281/zenodo.24323250`; version DOI `10.5281/zenodo.24374387` (v0.3.0-hardware, 2026-11-19, includes `DISCLAIMER_PUBLIC_DOMAIN_ZENODO.md`, authors eremosisima and Francisco Javier Contreras).
- Metadata: `CITATION.cff`, `.zenodo.json`. License: current status; change to `cc0-1.0` after effective dedication by rights holders.
- Record the Concept DOI and per-version DOIs in `PUBLISHING_ALL_VERSIONS_PLAN.md` and `ARCHIVING.md`.

## Public domain (legal execution, not deferrable)
- Obtain consent from rights holders and apply the `PUBLIC_DOMAIN_DEDICATION.md` checklist (CC0 text, update LICENSE*/NOTICE/metadata/repo). Publish a dedication release.
