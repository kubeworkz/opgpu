# Publication strategy across multiple articles and journals (open access, several in Spanish)

Goal: break the work into **independent contributions** (different methods, data, and narrative) publishable in different open-access journals/platforms — including options in Spanish — to broaden dissemination, prior art, and resilience against external conflicts of interest. Each piece must be scientifically autonomous and comply with editorial policies.

> **Note:** Journals and conditions (APC, scope, language, indexing) change. Always check DOAJ, SciELO, Redalyc, Latindex, and each journal's official website before submitting.

## Proposed article packages (independent)

### Article A (ES) — Mathematical model and matrix-inversion decoding
- **Focus:** formulation `y = A c + e`, conditioning of `A`, multilevel quantization, capacity (bits/voxel) as a function of levels/channels, numerical sensitivity, and calibration requirements. Does not depend on a fabricated device or a proprietary compound set.
- **Evidence:** derivations, parametric numerical simulations (sensitivity), condition/margin/error figures.
- **Possible destinations (verify):** Spanish OA journals in applied mathematics/engineering/theoretical physics or higher education in SciELO/Redalyc/DOAJ (e.g. modeling, signal processing, engineering categories). Alternative: Spanish preprint + repository with DOI.
- **Language:** Spanish (with English abstract).

### Article B (ES/EN) — Interferometric simulation and phase-readout budget
- **Focus:** relation `Δφ = (2π/λ) Γ Δn L`, parametric MZI/channel design, quantization margins, noise budget (shot/thermal drift, etc.), and robustness against crosstalk/calibration. Parameterized (not tied to a specific brand/chemistry).
- **Evidence:** `outputs/mzi_*`, `outputs/sensitivity_*`, `outputs/snr_budget.*`, figures.
- **Possible destinations (verify):** OA journals in optics/photonics/instrumentation or electrical/electronic engineering (SciELO/DOAJ; some accept Spanish/English/Portuguese). Technical preprint in English for international visibility.
- **Language:** Spanish or English depending on the journal.

### Article C (ES) — Spectral orthogonality and stability criteria for photoactive switches (selection framework)
- **Focus:** methodology and criteria to select switch sets (write/erase/read λ windows, Δn, half-life, fatigue, matrix compatibility) and a decision matrix; can be presented as a methodological study/bounded systematic review with **properly cited** literature data.
- **Evidence:** comparative table based on published sources, orthogonality/spectral crosstalk criteria, uncertainty discussion. (Avoid presenting uncited values as facts.)
- **Possible destinations (verify):** Spanish OA journals in chemistry/photochemistry/materials science/materials engineering (SciELO/Redalyc).
- **Language:** Spanish.

### Article D (ES) — Energy-efficiency and footprint scenarios for non-volatile memory inference (scenario analysis)
- **Focus:** kWh/CO₂ calculation model, sensitivity to TOPS/W, PUE, electricity mix, and utilization; discussion of non-volatility (retention without power) as an assumption to validate at system level. **Do not** attribute measured savings without a prototype.
- **Evidence:** `outputs/sustainability_scenarios.*`, explicit assumptions, ranges.
- **Possible destinations (verify):** Spanish OA journals in energy, sustainability, technology and society, environmental/industrial engineering (SciELO/Redalyc/DOAJ).
- **Language:** Spanish.

### Article E (ES/EN) — Open and educational specification of a low-cost demonstrator (reproducible conceptual design)
- **Focus:** open architecture, low-cost component list (ranges), pro/educational modularity, documentation and open licenses, safety considerations, and reproducibility. Without disclosing or requiring proprietary fabrication.
- **Evidence:** conceptual schematics, indicative BOM, replication guide, and open-source/hardware governance.
- **Possible destinations (verify):** open hardware/engineering education journals (DOAJ) and/or Ibero-American journals on educational innovation/open technology.
- **Language:** Spanish and English (versions or supplements as the policy allows).

## Cross-cutting platforms (dated preprints/repositories with DOI)
- **Preprints:** arXiv (EN) and/or regional/institutional repositories in Spanish when available; also OSF Preprints.
- **Archiving with DOI:** Zenodo (code, data, figures, manuscript versions) to fix prior art with a persistent identifier.
- **Indexes for finding OA journals:** DOAJ, SciELO, Redalyc, Latindex Catálogo 2.0; filter by Spanish language, APC = 0 if "fee-free" is sought, and subject area.

## Suggested sequencing (minimizes overlap)
1. Publish code/data + technical note in a repository with DOI (reproducible common base).
2. Submit Art. A and B (model/simulation core) as separate preprints with different emphasis.
3. Submit Art. D (sustainability) to a Spanish energy/sustainability journal (different audience).
4. Prepare Art. C with real literature citations (bibliographic work) and submit it to a Spanish materials/chemistry journal.
5. Art. E as an open/educational specification in an open hardware/education venue.

## Rules to avoid editorial problems
- Do not recycle substantial text/figures between manuscripts; each one has its own contribution and result set.
- Declare the relation between works only if the journal requires it (e.g. "complementary work") and be transparent with editors.
- Do not artificially split minimum results: each article must answer a clear and valuable question by itself.
- Keep traceability: same versioned base parameters, but different analyses and objectives per article.
