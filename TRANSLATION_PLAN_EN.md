# Plan: translate the repository to English

Status: complete, December 25, 2026. Phases 0–7 are done on branch `en-translation`.
Final checks: `python tools/check_spanish.py` (0 flagged, exit 0) and
`python tools/snapshot_baseline.py verify` (defaults rtol=1e-9, atol=1e-12;
0 failures, 58 figure byte warnings, 139 info).
Scope: translate the Spanish content of `multilambda-voxel-sim` to English.
Out of scope for this plan: GDSII generation and PhotonForge models (see section 9).

## 1. Goal

Make English the primary language of the repository so that all design notes,
simulation code, and outputs can be read and extended by an English-speaking team.
The translation must not change technical meaning, numbers, claims, or licenses.

## 2. Inventory (measured)

Total tracked files: 406.
About 149 text files contain Spanish (heuristic scan), about 19,000 lines and 1.3 MB.

| Area | Files | Lines (approx.) | Notes |
|---|---:|---:|---|
| Root docs (`README.md`, `OPGPU_*.md`, `*.wiki`, `CHANGELOG.md`, strategy docs) | 53 | 8,500 | Core descriptions, wiki pages, history |
| `outputs/` | 33 | 5,500 | Generated `.md`, `.json`, `.csv` with Spanish notes and labels |
| `hardware/` | 19 | 2,550 | Schematics, families, PCIe/OpenCL/OpenVINO, dimensions |
| `candidates/` | 21 | 465 | H3, G2, G3, H1, H4 design and README files |
| `DEFENSIVE_DISCLOSURES/` | 9 | 750 | Prior-art disclosures (legal wording) |
| `articles/` A–E | 5 | 200 | Spanish article drafts |
| `artifacts/` | 2 | 460 | Extracted text of manufacturing strategies |
| `rtl/`, `qemu/`, `sim/` | 6 | 520 | Spanish comments and labels in Verilog, C, Python |
| `docs/` | 1 | 26 | Wikipedia page draft |
| Other root files | 6 | 450 | Risk, legal, publication notes |

Three facts that drive the order of work:

1. **The code is mostly English, but its output strings are Spanish.**
   32 Python files contain about 500 Spanish string literals: Markdown templates,
   table headers, plot titles, axis labels, "sí/no". The files in `outputs/` are
   generated from these strings. Translate the generator, then regenerate; do not
   hand-edit generated files.
2. **Eight files have broken character encoding (mojibake).**
   `CHANGELOG.md`, six files in `DEFENSIVE_DISCLOSURES/` (consolidated, G2, G3, H1,
   H3, H4), and `TDCommons_Submission_Confirmation_OPGPU_2026-11-19.txt` (the
   Transceptor_GPIO confirmation TXT was already valid UTF-8).
   Text such as `fotÃ³nico` is UTF-8 read as Latin-1. Fix encoding before translating.
3. **About 20 file names are in Spanish.**
   Examples: `ESTADO_AVANCE_MAXIMO.md`, `ANALISIS_RIESGOS_POR_ESTRATEGIA.md`,
   `OPGPU_TRANSCEPTOR_PCIE5_ESTANDAR.md`, `docs/OPGPU_Wikipedia.wiki`,
   `OPGPU_WIKI_Pagina_Completa.wiki`, `articles/A_modelo_matematico_es/`,
   `Open_Photonic_GPU_Especificacion_Extendida.pdf`.
   Rename these in a separate phase, after the text, and update all links.

Already in English: about 141 text files, including most simulation code,
`hardware/opgpu_pci_drv.c`, `driver/`, `plugins/`, `LICENSE*`, `NOTICE`.

## 3. Decisions (rules for all phases)

1. **Work on a branch.** Use `en-translation`, with one commit per phase. The git
   history keeps the Spanish text. Do not rewrite tags or past releases.
2. **Translate in place, except legal prior-art files.** Docs are edited in place.
   Dated legal disclosures (`DEFENSIVE_DISCLOSURES/`, `PUBLIC_DOMAIN_DEDICATION.md`,
   `LEGAL_REVIEW_AND_DEFENSIVE_PUBLICATION.md`, `NOTICE*`, `LICENSE*`) are
   published prior art with legal weight. Do not overwrite them. Add English
   versions next to the Spanish original, for example `*_EN.md`, with a note that
   the Spanish version is the filed record. Confirm with the owners before
   publishing a translation of a filed disclosure.
3. **Keep machine keys, translate only human text.** JSON keys, CSV column names,
   candidate codes (H3, G2), and formula symbols do not change. Translate JSON
   string values, Markdown prose, table headers in generated `.md`, plot labels,
   and display names. This keeps data files comparable across languages.
4. **No numeric or semantic changes.** Translation edits text only. Numbers,
   units, ranges, caveats, and qualifiers ("conceptual", "not measurements") stay
   the same.
5. **Number format.** Spanish decimal comma (0,12) becomes English decimal point
   (0.12) in prose. Keep SI units, temperatures in °C, and equations as they are.
6. **Use one glossary.** Section 4 is the starter list. Add new terms there in the
   same commit that first uses them.
7. **Fix links in the same commit** that renames a file. Do not leave broken
   relative links.
8. **Do not translate archive binaries in place.** PDF, DOCX, PPTX, ZIP, and PNG
   files in the repo are published artifacts. Keep them. Make English text
   versions in a separate folder (section 8).

## 4. Starter glossary (Spanish → English)

| Spanish | English |
|---|---|
| vóxel | voxel |
| cepillo extruido | extruded brush |
| cerda | bristle |
| lámina plegada en acordeón | accordion-folded sheet |
| guía de onda | waveguide |
| cavidad Fabry–Pérot | Fabry–Pérot cavity |
| membrana | membrane |
| índice de refracción | refractive index |
| multiplexación por longitud de onda (WDM) | wavelength-division multiplexing (WDM) |
| diafonía | crosstalk |
| térmico / óptico | thermal / optical |
| no volátil | non-volatile |
| retención | retention |
| endurance | endurance (keep; or "write endurance") |
| ciclo de trabajo | duty cycle |
| presupuesto de enlace | link budget |
| margen | margin |
| barrido | sweep |
| peor caso | worst case |
| nominal | nominal |
| umbral | threshold |
| compensación | compensation |
| reconfiguración | reconfiguration |
| enrutamiento | routing |
| acoplamiento evanescente | evanescent coupling |
| láser de banda C | C-band laser |
| anillo resonante | ring resonator |
| interferómetro Mach–Zehnder (MZI) | Mach–Zehnder interferometer (MZI) |
| cuantización | quantization |
| cuantización ternaria | ternary quantization |
| inferencia | inference |
| rendimiento | performance (general) / throughput (data rate) — choose by context |
| latencia | latency |
| dominio público | public domain |
| arte previo / divulgación defensiva | prior art / defensive disclosure |
| hoja de ruta | roadmap |
| estado del arte | state of the art |
| resumen | summary |
| figura / tabla | figure / table |
| fuente | source |
| candidato | candidate |
| familia (A–G) | family (A–G) |

Add for the PhotonForge/GDS stage: capa (layer), apilamiento (stack),
celda (cell), máscara (mask), litografía (lithography), retícula (reticle/grid),
puerto óptico (optical port), PDK (keep), GDSII (keep).

## 5. Phases

Each phase ends with: a Spanish-residue scan, a link check, and a short commit.

### Phase 0 — Setup and baseline (about half a day)
1. Create branch `en-translation`.
2. Repair mojibake in the 8 files from section 2, item 2 (re-decode correctly, verify
   with a diff that only accented text and symbols changed). Commit alone.
3. Run the main simulation scripts and store a baseline snapshot (hashes and numeric
   fields of `outputs/*.json`, `outputs/*.csv`, `figures/*`) so later phases can
   prove that numbers did not change.
4. Add a small check script, `tools/check_spanish.py`: lists files with Spanish
   markers (same heuristic as the inventory). Use it as the gate for each phase.
5. Put the glossary (section 4) into `docs/GLOSSARY_EN.md` and link it from the plan.

### Phase 1 — Core top-level docs (about 2 to 3 days, ~4,000 lines)
Order: `README.md`, `CHANGELOG.md`, `MISSION_AND_ADOPTION.md`,
`ESTADO_AVANCE_MAXIMO.md`, `FEASIBILITY_SIMULATION_ROADMAP.md`,
`PROPOSAL_VALIDATION.md`, `ARTICLE1_SKELETON.md`, `ARQUITECTURA_DISAGGREGATED.md`,
`ANALISIS_RIESGOS_POR_ESTRATEGIA.md`, the remaining root strategy/risk/publication
docs, and the `*.wiki` pages.
`README.md` first: it is the entry point and sets the English terms other files follow.

### Phase 2 — `hardware/` (about 3 to 4 days, ~2,550 lines)
All 19 files. This is the technical core and the reference for the later GDS work.
Translate first the schema and dimension files (`open-photonic-gpu-v1.md`,
`open-photonic-gpu-v1-schematic-pcie.md`, `schematics-deep-dive.md`,
`current-strategies-schematics-and-instructions.md`, `families-and-variants.md`,
`family-combinations-openhw.md`), then memory/PCIe/OpenCL/OpenVINO and modeling data.

### Phase 3 — `candidates/` and defensive disclosures (about 2 days, ~1,200 lines)
1. Translate `candidates/` (README, DESIGN, IP_AND_OPEN_HW, NOTICE notes) in place.
2. Fix mojibake in `DEFENSIVE_DISCLOSURES/` (done in Phase 0).
3. Create English versions of the 6 disclosure files and the transceiver/GPIO
   disclosure as `*_EN.md`, keeping Spanish originals unchanged (rule 2).
   Do not change dates, commit hashes, DOI text, or legal claims.

### Phase 4 — Code, comments, and generated outputs (about 4 to 6 days)
1. Translate Spanish comments in `rtl/*.v`, `qemu/opgpu_pci.c`, `hardware/opgpu_test_harness.py`,
   and `sim/opgpu_validation_plots.py`. Rename Spanish identifiers in
   `opgpu_validation_plots.py` (`simular_opgpu` → `simulate_opgpu`, `tiempos` → `times`,
   and so on) and translate its plot titles/labels.
2. Translate the ~500 Spanish string literals in the 32 Python scripts.
   Order by dependency: base scripts (`run_simulations.py`, `simulate_opgpu_system.py`,
   `model_*.py`) first, then the S1–S4 models, then analysis scripts.
3. Regenerate all `outputs/` and `figures/` from the translated code. Regenerated
   `.md` files then become English automatically. Do not hand-edit them.
4. Compare the baseline snapshot from Phase 0 with the new outputs. Any difference
   in a numeric value is a defect and must be found before commit.
5. Rename Spanish plot labels in figures generated at this point (they come from
   code strings).

### Phase 5 — Articles, artifacts, wiki, and file names (about 2 days)
1. Translate `articles/A–E` and `docs/OPGPU_Wikipedia.wiki`.
2. Translate the two files in `artifacts/` or replace them with a pointer to the
   source PDF plus an English summary.
3. Rename Spanish file and folder names with `git mv`, one batch per commit, and
   update all links. Keep `_es` suffixes out of the final names.
   Do not rename archives that are cited by DOI or prior-art records.

### Phase 6 — Binary documents (separate task, not required for Phase 4 completion)
PDF, DOCX, PPTX, ZIP, and image files with Spanish text.
Options: (a) keep the published Spanish binaries as archived prior art and add English
summaries or re-rendered English PDFs under `docs/en/`; (b) regenerate from Markdown
sources. Prefer (a) for anything already published with a DOI. Text extraction from
these files is lossy; do not edit the binaries.

### Phase 7 — Final QA and freeze
1. Run `tools/check_spanish.py`: remaining hits must be only intentional (archived
   Spanish originals, citations, quoted Spanish titles).
2. Run the full simulation entry points and compare against the baseline snapshot.
3. Link check on Markdown and wiki files.
4. Second-reader review for the technical docs (`hardware/`, `README.md`,
   disclosures).
5. Update `README.md` and `CHANGELOG.md` with a note: "Repository translated to
   English; Spanish originals for filed disclosures are kept in place."
6. Merge the branch. Tag if desired.

## 6. Order and dependencies

```
Phase 0 (encoding fix, baseline, glossary)
  -> Phase 1 (README and top-level docs)
       -> Phase 2 (hardware/)
       -> Phase 3 (candidates/, disclosures)
  -> Phase 4 (code strings and outputs)  [can run in parallel with 2 and 3]
       -> Phase 5 (articles, wikis, renames)  [needs Phase 2 and 4 link targets]
            -> Phase 7 (QA)
Phase 6 (binaries) independent, last
```

Phase 4 and Phase 2 touch different files, so two people can work in parallel.
Never assign two people to the same file.

## 7. Verification rules

- Phase 0 baseline snapshot must match the Phase 4 outputs for every numeric cell.
- Diff review: a translation commit must not change Python logic, formulas, or
  constants. Review with `git diff --word-diff` on code files.
- Residue scan must decrease monotonically per phase.
- No broken links after renames.
- Figures: titles and labels checked by eye from the regenerated PNGs.

## 8. Effort estimate

About 19,000 lines total, of which about 5,500 are generated outputs and about
500 are code strings. The rest is prose. For one translator: roughly 12 to 18 working
days. Fixed terms in the glossary keep the bulk work consistent. Phases 1 and 2 are the
critical path for a reader who only wants to understand the design.

## 9. Bridge to GDS and PhotonForge (next project)

The repository currently has no GDSII layout files and no PhotonForge setup. The
translation does not create them. It prepares for them:

1. The hardware docs in Phase 2 define the layer stack, materials (Sb₂S₃, VO₂,
   azo, spiropyran, SU-8/PDMS/Parilene-C), grid candidates, and dimensions
   (µm-scale). Those are the inputs a GDS test layout needs.
2. Add a GDS glossary section to `docs/GLOSSARY_EN.md` during Phase 0, so that
   layout terms stay consistent when the PhotonForge work starts.
3. After Phase 2, start a separate design track: pick one small test cell
   (for example one waveguide + one PCM patch, or one MZI + weights), define the
   layer map and port names, and export a first GDSII file for PhotonForge import.
4. Keep code/script names in English and stable so the GDS generator scripts can
   import the translated dimension models (`model_manufacturable_dimensions.py`,
   `model_min_dimensions.py`).
