# Informative legal review and defensive publication strategy (not legal advice)

> English translation of `LEGAL_REVIEW_AND_DEFENSIVE_PUBLICATION.md`. The Spanish version is the filed record.

> **Important notice:** This document is a general informative guide to support project discussion. **It is not legal, intellectual property, or patent advice.** Laws, patentability criteria, deadlines, and effects vary by country and jurisdiction. Before making decisions (publishing, licensing, disclosing enabling details, signing agreements, or waiving rights), consult a qualified **intellectual property lawyer** in the relevant jurisdictions.

## 1. Stated goal
- Maximize **open access**, reproducibility, and public/sustainable benefit.
- Reduce the risk that a third party restricts use through patents on ideas already disclosed, through **defensive publication** (enabling disclosure that becomes prior art).
- Separate contributions into independent publications so that knowledge is documented in multiple contexts (languages, journals, communities), making blocking by a single entity's strategies harder.

## 2. Defensive publication (practical principles)
- **Enabling and dated disclosure:** publish a sufficiently clear description (problem, model, equations, parameters, assumptions, variants, results, and limitations) in a medium with a **verifiable date**.
- **Channels with timestamp and preservation:** preprints (e.g. arXiv or other open repositories), repositories with DOI (Zenodo, OSF, institutional repositories), and open-access journals. Keep hashes/commits and authorship evidence.
- **Broad variant coverage:** within ethical and responsible limits, describe reasonable alternatives (candidate materials, geometries, parameter ranges, readout/calibration methods) to strengthen the prior-art value.
- **Consistency:** do not mix experimental claims you did not make with simulated results; label assumptions and scenarios.

## 3. Open licensing (usual recommendations, to validate)
- **Text, figures, and manuscripts:** CC BY 4.0 (or the license required by the journal, checking compatibility with your goals).
- **Simulation software:** Apache-2.0 or MIT (permissive) or GPL as preferred; include the license and copyright notice.
- **Hardware/designs (future stages):** CERN-OHL-S v2 (strongly reciprocal) or other CERN-OHL variants by strategy; clearly document which files it covers.
- **Data:** CC BY 4.0 or CC0 where appropriate.
- Check compatibility between licenses and the policies of each journal/repository.

## 4. Decomposition into "unrelated" articles (decoupling strategy)
To reduce the risk that a single package is challenged/blocked by external conflicts of interest and to broaden prior art, separate into contributions with **different subject, method, and evidence**:
- **A. Mathematical model and decoding:** linear algebra of the response matrix, conditioning, inversion, level/bit capacity, numerical sensitivity (without claims of a fabricated device).
- **B. Photonic/interferometric simulation:** Δφ, phase margins, SNR budgets, sensitivity to L/Γ/Δn (independent of the specific compound table if parameterized).
- **C. Spectral/material selection criteria (review/criteria):** λ orthogonality, stability, Δn, compatibility, evaluation methodology (compilation and criteria, not invention of a specific compound).
- **D. Sustainability and energy-environmental scenarios:** kWh/CO₂ scenario model, system assumptions, evaluation frameworks for efficient inference (independent of the detailed physical implementation).
- **E. Open/educational framework and accessibility:** low-cost design specification, reproducibility, open documentation, community governance.

**Good practices:** each article must have **its own novelty, data/figures, and wording**; cite each other only where appropriate (or treat them as independent works if decided editorially) and avoid substantial reuse of text/figures (self-plagiarism). Always state that they are simulation/scenario studies where applicable.

## 5. Risk and compliance considerations
- **No performance promises:** avoid unsupported claims (e.g. measured TOPS/W, guaranteed savings) without system/prototype evidence.
- **Safety and dual use:** this work is presented as optical memory/readout and efficiency; avoid disclosing instructions for harmful uses. (It is not the main risk here, but it is good general practice.)
- **Collaborations and agreements:** if you work with labs, universities, or companies, review rights assignment, confidentiality, and publications before disclosing.
- **Existing patents:** a defensive publication can help against future patents on what is disclosed, but **does not eliminate** the risk of patents already granted/applied for by third parties; consider a state-of-the-art search (FTO/patent landscape) with professional support if you plan implementation/commercialization.

## 6. Checklist before publishing
- [ ] Assumptions, parameters, and limitations clearly labeled.
- [ ] Code and data with a license and reproduction README.
- [ ] Date/DOI/preprint and archive of the submitted version.
- [ ] Text review to avoid unsupported claims.
- [ ] Review of coauthorships, affiliations, and acknowledgments.
- [ ] Validation of journal policies (open access, licenses, APC, language).
- [ ] **Consult an IP lawyer** for a specific strategy (especially if there is interest in patenting something different or operating in regulated markets).

## 7. Note on "shielding" against companies
No strategy guarantees that blocking attempts will not exist (litigation, prior patents, commercial pressure). The combination of **early, open, verifiable, distributed disclosure** + open licenses + enabling documentation is one of the strongest ways to favor public access and prior art, but it must be complemented by professional legal advice as appropriate.
