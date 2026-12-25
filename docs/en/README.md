# English renderings of binary documents

The repository keeps its published binary documents unchanged, because many are
dated prior-art records or archived release packages. This folder holds English
Markdown renderings or summaries of the Spanish-language binaries, and an index
of all binaries.

Policy:

- The original binary files stay unchanged in their original locations.
- If a Spanish binary was already published (for example, a filed disclosure PDF),
  the Spanish file remains the filed record.
- English renderings in this folder are convenience translations. They do not
  replace the filed records.
- Text extraction from binary files is lossy. Formatting can differ from the
  original document.
- Archived Spanish binaries that contain source comments (the `.scad` files in
  `OPGPU_Diseno_3D_Parametrico.zip`) keep those comments in Spanish, because the
  binaries are not edited.
- License files (`LICENSE`, `LICENSE-CC0`, `LICENSE-HARDWARE`, `LICENSE-docs`) are
  not binaries. They were already in English and are unchanged.

## Spanish binaries with an English rendering

| Original binary (kept unchanged) | English rendering | Notes |
|---|---|---|
| `Open_Photonic_GPU_Especificacion_Extendida.pdf` | `docs/en/Open_Photonic_GPU_Extended_Specification_EN.md` | 9-page extended specification, v2.0 |
| `Cursos_gratuitos_OPGPU_MIT_NPTEL.docx` | `docs/en/Free_Courses_OPGPU_MIT_NPTEL_EN.md` | List of free courses and resources |
| `OPGPU_Diseno_3D_Parametrico.zip` | `docs/en/Parametric_3D_Design_Package_EN.md` | README_CAD rendering and file list; OpenSCAD sources in the ZIP (comments in Spanish, archived) |
| `DEFENSIVE_DISCLOSURES/tdc_ready/DISCLOSURE_CONSOLIDADA_v0.8.pdf` | `DEFENSIVE_DISCLOSURES/DISCLOSURE_CONSOLIDADA_v0.8_EN.md` | Filed disclosure PDF; English Markdown copy |
| `DEFENSIVE_DISCLOSURES/tdc_ready/DISCLOSURE_G2_Membrane_EO_Fast.pdf` | `DEFENSIVE_DISCLOSURES/DISCLOSURE_G2_Membrane_EO_Fast_EN.md` | Filed disclosure PDF; English Markdown copy |
| `DEFENSIVE_DISCLOSURES/tdc_ready/DISCLOSURE_G3_Membrane_PCM_EO.pdf` | `DEFENSIVE_DISCLOSURES/DISCLOSURE_G3_Membrane_PCM_EO_EN.md` | Filed disclosure PDF; English Markdown copy |
| `DEFENSIVE_DISCLOSURES/tdc_ready/DISCLOSURE_H1_Membrane_Brush_NV.pdf` | `DEFENSIVE_DISCLOSURES/DISCLOSURE_H1_Membrane_Brush_NV_EN.md` | Filed disclosure PDF; English Markdown copy |
| `DEFENSIVE_DISCLOSURES/tdc_ready/DISCLOSURE_H3_Open_WDM-PCM.pdf` | `DEFENSIVE_DISCLOSURES/DISCLOSURE_H3_Open_WDM-PCM_EN.md` | Filed disclosure PDF; English Markdown copy |
| `DEFENSIVE_DISCLOSURES/tdc_ready/DISCLOSURE_H4_Volumetric_Tensor_Membrane.pdf` | `DEFENSIVE_DISCLOSURES/DISCLOSURE_H4_Volumetric_Tensor_Membrane_EN.md` | Filed disclosure PDF; English Markdown copy |

Related: the extracted text of the fabrication-strategy source material is kept
in English as `artifacts/OPGPU_Fabrication_Strategies_text.txt` and
`artifacts/OPGPU_Fabrication_Strategies_extracted.txt` (the source text was
originally Spanish).

## Archived records kept as-is (no English copy)

| File | Reason |
|---|---|
| `DEFENSIVE_DISCLOSURES/TDCommons_Confirmation_v1_Transceptor_GPIO.html`, `.png`, `.txt` | Archived TDCommons submission confirmation record; original filename and content kept as evidence |
| `TDCommons_Submission_Confirmation_OPGPU_2026-11-19.html`, `.png`, `.txt` | Archived TDCommons submission confirmation record (filename and content already English) |
| `OPGPU_Codigo_y_Wiki_v1.zip` | Archived release package from the Spanish era; current English code is in the repository |

## Binaries already in English (no translation needed)

| File | Type | Content |
|---|---|---|
| `OPGPU_BUILD_GUIDE.docx` | DOCX | Build guide for Instructables, v1.0 (2026-11-19) |
| `OPGPU_BUILD_GUIDE_v0.docx` | DOCX | Earlier build guide version |
| `OPGPU_Presentation.pptx` | PPTX | 12-slide project presentation |
| `OPGPU_Interfacial_EDA_Manufacturing_v2.pdf` | PDF | Interfacial EDA manufacturing protocol v2.0 |
| `OPGPU_Interfacial_Optics_Nanoelectronics_v3.pdf` | PDF | Interfacial optics and nanoelectronics v3.0 |
| `OPGPU_Interfacial_Synthesis_Memory_v5.pdf` | PDF | Interfacial synthesis and memory v5.0 |
| `OPGPU_Stoichiometric_Thermal_Manufacturing_v6.pdf` | PDF | Stoichiometric thermal manufacturing protocol v6.0 |
| `OPGPU_Interfacial_OECT_BioLithography_v7.pdf` | PDF | Interfacial OECT biolithography v7.0 |
| `OPGPU_Polymeric_Addendum_v1.pdf` | PDF | Polymeric fabrication and calibration addendum v1 |
| `figures/diagram_01_system_architecture.svg` | SVG | System architecture diagram |
| `figures/diagram_02_transceiver_internal.svg` | SVG | Transceiver internal architecture diagram |
| `figures/diagram_03_gpio_module.svg` | SVG | Optical GPIO module diagram |
| `figures/diagram_04_security_profiles.svg` | SVG | Security profile diagram |
| `figures/diagram_05_performance_comparison.svg` | SVG | Performance comparison diagram |
| `figures/diagram_06_memory_hierarchy.svg` | SVG | Optical memory hierarchy diagram |

Generated simulation figures in `figures/` are produced from the English code
and were regenerated in Phase 4.
