# Per-candidate repository strategy (modularization and risk isolation)

> Purpose: give **priority attention** to the best-positioned candidates and, when convenient, keep **one independent repository per candidate**. Thus, if a project faces a cease-and-desist (C&D) request or another blocker, **only that repository/candidate is withdrawn or paused** and the others remain active.  
> **Notice:** general technical/strategic organization, **not legal advice**. Consult an IP specialist for actions regarding C&D, FTO, and applicable jurisdictions.

## 1. Prioritized candidates (special attention)

Selection based on the objective reanalysis (`outputs/objective_combo_analysis.md`, 19 variants, scenarios + ±30% sensitivity):

| Priority | Candidate | Local directory (independent repo) | Objective justification (summary) | Risk/isolation profile |
|---|---|---|---|---|
| **P1 – Open/feasible (short term)** | **H3 Open WDM-PCM (A1+G1+B3)** | `candidates/H3-open-wdm-pcm/` | Best open access/price feasibility (obj_open_access 0.906, feas 0.6, $3.6k, NV, balanced 3.47). Dielectric passives + A1 material: less dependence on sensitive EO/RF blocks. | **Most convenient to separate/advance first**: typically smaller FTO surface (known principles/passives) and high continuity value. |
| **P1 – Overall/speed-capacity leader** | **G2 Thin-film membrane stack (EO-tuned)** | `candidates/G2-membrane-eo-fast/` | Top overall (0.712), robust P(top5)=0.985, high speed/BW and density (balanced 5.42, 0.183 TOPS/cm³, 6.4 MB/cm³). | Depends on EO tuning/platforms (e.g. TFLN/BTO) → **isolate** for possible FTO sensitivity in EO. |
| **P1 – NV/speed balance** | **G3 Thin-film membrane stack (PCM+EO hybrid)** | `candidates/G3-membrane-pcm-eo/` | Overall 0.676, P(top5)=0.915, good NV capacity and density (8.0 MB/cm³, balanced 5.25). | Combines PCM+EO; modularity allows replacing the EO/PCM block → separate. |
| **P1 – 3D NV volumetric scaling** | **H1 Membrane-Brush NV (A1+G3+3D)** | `candidates/H1-membrane-brush-nv/` | Overall 0.679, P(top5)=0.93, high 3D NV volumetric capacity (640 MB, balanced 8.17, capacity/price-performance Pareto). | 3D complexity and integration → separate for technical and implementation risk. |
| **P1 – Capacity ceiling** | **H4 Volumetric Tensor Membrane** | `candidates/H4-volumetric-tensor-membrane/` | Maximum capacity/throughput (10 TOPS, 720 MB, balanced 9.49, capacity Pareto) but low cost/feasibility. | High technical/FTO risk from blocks (EO/diffractive) → **isolate**; independent continuity from the rest. |

> References: G2/G3/H1/H4 are robust (P(top5)≥0.905) under ±30% sensitivity; H3 leads open access/feasibility. H2 (RT Membrane-WDM) remains a high-performance candidate dependent on thermal/phase control and external NV (it can be separated in a later phase if it is decided to examine it further).

## 2. Separation principles (so a C&D does not affect the others)

- **Repository and history independence:** each candidate in its own Git repo (independent name, README, issues, releases, and publication/DOI trail).
- **Self-contained documentation and design:** each repo includes only the specification, parameters, scripts, and data relevant to that candidate (avoid unnecessary coupling).
- **Complete licenses per repo:** include `LICENSE` (Apache-2.0, code), `LICENSE-HARDWARE` (CERN-OHL-S v2), `LICENSE-docs` (CC BY-SA 4.0), `NOTICE`, and an authorship/provenance note.
- **Modularity of sensitive blocks:** state interfaces and replaceable alternatives (e.g. EO modulator, resonator, ENZ/diffractive layer, membrane material) so a block can be withdrawn/replaced without bringing down the rest of the ecosystem.
- **Defensive publication and provenance:** keep enabling descriptions, assumptions, and own dates/commits; do not copy third-party material.
- **No admissions or absolute claims:** do not declare "patent-free"; document conceptual status and recommend FTO before manufacturing/commercializing.
- **Procedure for a possible C&D:** pause/withdraw/adjust **only** the affected repo (or the identified block), preserving provenance evidence and notifying the separation; the other repos remain published according to their own status.

## 3. Minimum content of each candidate repo

- `README.md` (scope, objective metrics, strengths/risks, conceptual status, how to contribute/use).
- `DESIGN.md` (focused design, family/block composition, interfaces and replaceable alternatives).
- `IP_AND_OPEN_HW.md` (licenses, copyright vs patents/FTO, open path, and modularity notes for block withdrawal).
- Licenses/`NOTICE`/authorship, `data/` or metric extracts, and (when applicable) candidate-specific scripts/models.
- Own Git history and independent versioning.

## 4. Publication (suggested steps per candidate)

For each folder in `candidates/<name>/`:
1. Review/adjust content and confirm provenance.
2. Create an empty repository on the chosen forge (e.g. GitHub) with a candidate-specific name.
3. `git init` (if it does not exist), `git add -A`, initial commit, add remote, and `git push`.
4. (Optional) archive an independent release/DOI for defensive publication.

> This `candidates/` directory in the monorepo serves as local *staging*; each subdirectory is intended to be published as a standalone repository.

## 5. Status

- Local structure created for: **H3, G2, G3, H1, H4** (priority attention). See `candidates/README.md`.
- The main monorepo remains the integrated and comparative reference (`outputs/`, `hardware/`, simulations). Separation does not remove content from the monorepo; it enables independent continuity per candidate.
