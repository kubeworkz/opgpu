# Public domain dedication (proposal) and needed adjustments

> English translation of `PUBLIC_DOMAIN_DEDICATION.md`. The Spanish version is the filed record. This is not legal advice.

> **Goal:** make the original content of this repository — **including schematics, designs, instructions, documentation, data, and code** — available to **everyone** in the **public domain** (to the maximum extent permitted by law), so that **anyone can use it freely**, and publish it so that it acts as **prior art/defensive disclosure** to make it harder for third parties to register or patent it as their own.  
> **Status:** analysis document and adjustment plan (v0.8). **Not legal advice.** Effective dedication requires a decision and action by the rights holders of the original works.  
> **Scope:** monorepo `multilambda-voxel-sim` / OPGPU and, if decided, the staging repos in `candidates/` (each independent).

## 0. Principle: universal use + prevention of registered ownership

| Goal | Mechanism | Limit |
|---|---|---|
| **Everyone can use it** | Dedication of copyright to the public domain (CC0 1.0) without attribution/reciprocity conditions, to the extent permitted by law | Must cover only own original work; trademarks and third-party works excluded |
| **No one else should be able to register it as their own** | **Defensive publication/disclosure** (prior art): enabling, public, dated, and accessible/archived description of schematics, instructions, and designs to destroy novelty/inventiveness of later registrations/patents on what is already disclosed | **Not an absolute guarantee:** does not prevent registration attempts; validity and scope depend on jurisdiction, date, sufficiency of the disclosure, and what exactly is claimed. Does not replace FTO or specialist advice |
| **Evidence and traceability** | Dated Git commits, releases/DOI (optional), Wayback/public archive, and texts with authorship/provenance | Must stay verifiable over time |

**Practical note:** the combination "public domain (free use) + defensive publication (prior art)" maximizes access and reduces the risk of registered ownership of what is already disclosed, but **cannot guarantee** that no third party attempts or succeeds in a registration in some jurisdiction. Against ownership attempts, dated, enabling public disclosure is the main basis for opposition/defense.

## 1. Current licensing situation (to adjust)

| Area (current) | Declared license | Nature | Adjustment for public domain |
|---|---|---|---|
| Code (simulations, scripts, models, software) | **Apache License 2.0** (`LICENSE`) | Permissive with conditions (notice, NOTICE, patent grant) | Replace/waive in favor of public-domain dedication (e.g. **CC0 1.0**) or keep dual licensing if desired; remove conditions incompatible with "no restrictions" |
| Hardware design/documentation (`hardware/`, designs, schematics, parameters) | **CERN-OHL-S v2** (`LICENSE-HARDWARE`) | Strong/reciprocal copyleft + conditional patent grant | **Substantial change:** requires replacement by **CC0 1.0** (or equivalent) to waive reciprocity and, where possible, copyright restrictions; review patent implications |
| Documentation (texts, figures, data/documents; by directory) | **CC BY-SA 4.0** (`LICENSE-docs`, indicated parts) / references to CC BY 4.0 in `README` | Attribution (BY) and, in BY-SA, share-alike (SA) | Replace with **CC0 1.0** to remove attribution/SA requirements as a license condition (voluntary attribution as credit can be kept) |
| Notices/provenance | `NOTICE`, `AI_AUTHORSHIP_NOTE.md`, headers/README/CHANGELOG | Attribution, provenance, disclaimers | Keep as **informative** (provenance/credit/safety), but not as license conditions for the public domain |
| Candidates (`candidates/*`) | Copies of Apache/CERN-OHL-S/CC BY-SA + `NOTICE` per repo | Independent, same mixed scheme | Apply the same adjustments in each repo/candidate if published as public domain |

**Documents/references to update for consistency:** `README.md`, `CHANGELOG.md`, `MISSION_AND_ADOPTION.md`, `NOTICE`, `CANDIDATE_REPOS_STRATEGY.md`, `candidates/README.md`, and the "Proposed license/licenses" sections in `hardware/*.md` (e.g. `current-strategies-schematics-and-instructions.md`, `open-photonic-gpu-v1-schematic-pcie.md`, `schematics-deep-dive.md`, `pcie-bridge-opencl-openvino.md`, `IP_AND_OPEN_HW.md` in candidates), `CITATION.cff` if applicable.

## 2. What "public domain" means and the recommended tool

- **Dedication to the public domain (copyright):** rights holders waive, to the maximum extent permitted by law, copyright in the work, allowing copying, modification, distribution, and use (including commercial) **without asking permission or meeting conditions** (attribution, share-alike, notices) as a license requirement.
- **Recommended tool:** **Creative Commons CC0 1.0 Universal** (dedication/waiver + fallback license where the waiver is not fully effective). It is the standard, widely recognized instrument for code, data, documentation, and designs.
  - Legal text: https://creativecommons.org/publicdomain/zero/1.0/legalcode
  - Summary: https://creativecommons.org/publicdomain/zero/1.0/
- **Important limitations (not removed by CC0):**
  - **Patents:** CC0 (per its text) does not grant an affirmative patent license on the same terms as Apache-2.0/CERN-OHL-S; in practice, the copyright waiver is not equivalent to a guarantee of freedom to operate (FTO). Third-party patent risks **persist**.
  - **Trademarks:** names/marks (e.g. PCIe, OpenCL, OpenVINO) remain subject to trademark rights; nominative use must stay correct.
  - **Warranties/liability:** the work is offered "as is", without warranties (this is compatible with public domain/CC0).
  - **Moral rights and local laws:** in some jurisdictions moral rights cannot be fully waived; CC0 includes a waiver to the extent possible.
  - **Third-party works:** only own original work (or work over which sufficient rights are held) can be dedicated. Third-party materials, if any, are excluded.
  - **Copies already distributed:** those who received copies under earlier licenses (Apache-2.0, CERN-OHL-S v2, CC BY/SA) keep the rights granted by those licenses for those copies; the new dedication applies going forward and to copies distributed under the new terms by the rights holders who adopt it.

## 3. Needed adjustments (transition checklist)

### 3.1 Decision and ownership (precondition)
- [ ] Confirm that **all rights holders** of the original contributions (authors/contributors) consent to the public-domain/CC0 dedication. Without consensus, only their own part can be dedicated.
- [ ] Identify and **exclude or relicense** any incorporated third-party content (text, figures, code, data, schematics, masks) that cannot be dedicated; keep a provenance record.
- [ ] Confirm that there are no incompatible contractual/confidentiality obligations.

### 3.2 License files and notices (monorepo)
- [ ] **Add** a dedication file, e.g. `LICENSE` or `LICENSE-CC0` / `COPYING`, with the **full legal text of CC0 1.0** and a dedication note that identifies the work and the rights holders (and date).
- [ ] **Remove or replace** `LICENSE` (Apache-2.0, code), `LICENSE-HARDWARE` (CERN-OHL-S v2), and `LICENSE-docs` (CC BY-SA 4.0) if the intent is uniform public domain. (Alternative: declare CC0 as the main license and keep the previous ones only as historical reference in `CHANGELOG`/history, making clear they no longer apply to new versions — decision of the rights holders.)
- [ ] **Update `NOTICE`:** change from "licenses X/Y/Z" to a **public-domain/CC0** statement, keeping provenance, credits (optional but recommended), safety disclaimers (laser/thermal), absence of warranty, and the note on no FTO/patents/trademarks.
- [ ] **Update `README.md` and `CHANGELOG.md`:** describe the new regime (public domain via CC0), scope, exclusions, and date; record the license-change entry.
- [ ] **Update `MISSION_AND_ADOPTION.md` and `CANDIDATE_REPOS_STRATEGY.md`:** align the goal ("accessibility/competition") with the fact that the public domain removes license conditions (different from reciprocal copyleft); keep FTO/C&D warnings.
- [ ] **Update `CITATION.cff`** (if present) to reflect the CC0 license and current metadata.

### 3.3 Documentation and headers in the content (schematics and instructions included)
- [ ] Review headers and "Proposed license / Licenses" sections in `hardware/*.md`, `articles/*`, and root documents: replace references to CERN-OHL-S/Apache/CC BY-SA with **CC0 1.0 / public domain**, keeping technical and safety notices.
- [ ] In **all schematics and instructions** (`hardware/current-strategies-schematics-and-instructions.md`, `hardware/pcie-bridge-opencl-openvino.md`, `hardware/open-photonic-gpu-v1-schematic-pcie.md`, `hardware/schematics-deep-dive.md`, roadmaps, and related guides), state: "**Public domain (CC0 1.0)** — free use for everyone; published as **prior art/defensive disclosure** to make registered ownership by third parties harder. No warranty; patents/FTO not guaranteed in absolute terms".
- [ ] (Optional) Add a uniform short header in code/source files: reference to CC0 and the license file.

### 3.4 Candidates (`candidates/`) and modularity
- [ ] Decide whether the staging candidates are also published as public domain: replicate the new `LICENSE`/CC0 and `NOTICE` in each `candidates/<name>/` and update `README.md`, `DESIGN.md`, `IP_AND_OPEN_HW.md`.
- [ ] If a candidate must stay under another license by strategy, document it explicitly (the monorepo can be CC0 and a candidate different, as long as the content is separable and rights allow it).

### 3.5 Publication, defensive disclosure, and communication (for universal use and against registered ownership)
- [ ] Commit with an explicit message (e.g. "Dedicate original work to public domain (CC0 1.0) as defensive publication") and **push** to GitHub.
- [ ] Update the repository description/license on the forge (license selector → CC0 or "public domain", if available) so it is externally visible.
- [ ] **Defensive disclosure (prior art):** make sure schematics, instructions, and designs are **enabling** (sufficient to understand and reproduce the concept), public, and dated.
- [ ] Archive the relevant pages in the Wayback Machine after each relevant publication (README, licenses, `hardware/`, schematics, and instructions) and keep evidence of dates.
- [ ] (Optional, recommended) Publish a release/DOI stating the dedication and the prior-art purpose for provenance/date traceability.
- [ ] Add a note in key documents: "Public domain (CC0 1.0) — free use for everyone; published as prior art/defensive disclosure to make registered ownership by third parties harder (no absolute guarantee)".

## 4. Suggested dedication wording (to adapt by the rights holders)

> *The rights holders of the original works contained in this repository, to the extent they hold such rights, dedicate those works to the worldwide public domain through CC0 1.0 Universal, waiving all their copyright and related rights to the maximum extent permitted by applicable law. The work is provided "as is", without warranty of any kind. This dedication is not a patent license and does not guarantee freedom to operate; it does not affect trademark rights or rights in third-party works. Keeping the provenance credit is recommended, but not mandatory.*

Place the full legal text of CC0 1.0 in the license file and reference it from `README.md` and `NOTICE`.

## 5. Impact summary

| Aspect | Before (mixed) | After (public domain/CC0) |
|---|---|---|
| Use/copy/modify/redistribute | Allowed with conditions (attribution, SA/reciprocity, notices per license) | Allowed **without copyright conditions** (to the extent possible) |
| Attribution | Required (Apache NOTICE/CC BY/SA) | **Not required** by license (recommended as credit) |
| Reciprocity (hardware/docs) | Required (CERN-OHL-S, CC BY-SA) | **Not required** |
| Patents | Conditional grant (Apache, CERN-OHL-S) | **No equivalent explicit grant**; FTO not guaranteed |
| Accessibility for third parties | High, with obligations | Maximum in copyright terms |

## 6. Internal and external references
- Internal: `LICENSE`, `LICENSE-HARDWARE`, `LICENSE-docs`, `NOTICE`, `README.md`, `CHANGELOG.md`, `MISSION_AND_ADOPTION.md`, `CANDIDATE_REPOS_STRATEGY.md`, `hardware/*`.
- External: CC0 1.0 https://creativecommons.org/publicdomain/zero/1.0/ ; open hardware licensing guide https://ohwr.org/project/cernohl/wikis/home ; public-domain policies for data/code (by jurisdiction).  

*Document prepared for review by the project rights holders. Not legal advice.*
