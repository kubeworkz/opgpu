# Article E (draft): Open specification of a low-cost educational demonstrator for optical memory and phase-readout concepts

**Type:** conceptual specification / open educational resource (no certified prototype).  
**Own contribution:** documented modular architecture, low-cost and reproducibility criteria, and open licensing guidelines for educational and research purposes.

## Abstract
We propose a high-level open specification for an educational demonstrator intended to illustrate state-encoding concepts, phase readout, and signal processing in optical/mixed systems, prioritizing accessible components, clear documentation, and safety. The specification distinguishes between an educational profile (low complexity/cost) and a research profile (higher requirements), without claiming performance equivalent to industrial equipment or unverified experimental results. Recommendations for open licenses, teaching materials, and reproducibility practices are included.

## 1. Goals and scope
- Facilitate learning and replication of concepts (model, calibration, noise, readout) with an open approach.
- It does not replace certified designs and is not intended for critical safety applications.

## 2. Conceptual architecture (modular)
- **Optical module:** source(s), interferometric path/equivalent waveguide, conceptual modulation medium; emphasis on phase/intensity measurement according to the setup.
- **Detection and control module:** sensors/photodetectors, acquisition, low-cost control (microcontroller/educational FPGA as applicable).
- **Software module:** acquisition, calibration, decoding, and visualization scripts (reuse/adapt `../../model.py` and repository tools).
- **Documentation:** indicative bill of materials by cost ranges, assembly, risks, and calibration.

## 3. Low-cost and accessibility considerations
- Prefer widely available components and documentation in accessible languages (English and Spanish).
- Define a minimum viable version for the classroom/teaching laboratory and an optional scaling path.
- Include alternatives when a component is not available locally.

## 4. Safety, ethics, and compliance
- Laser/electrical safety per local standards; use only in suitable environments and with supervision where appropriate.
- Transparency: label it as an educational demonstrator; do not make industrial performance claims.
- Respect third-party software/hardware licenses and proper attribution.

## 5. Licensing and openness
- Software: Apache-2.0/MIT or another compatible open license.
- Documentation and teaching materials: CC BY 4.0 (recommended) or the chosen option.
- Hardware designs (if published): CERN-OHL v2 (variant per goals) with manufacturing documentation.

## 6. Educational evaluation (proposal)
- Learning rubrics: understanding of the model, calibration, error/SNR analysis, and experiment documentation.
- Encourage reporting of limitations and negative results.

## 7. Limitations
- Conceptual specification subject to practical validation, component availability, and safety review.

## Availability
- Base simulation resources: `../../` (see `../../README.md`, `../../ARCHIVING.md`). Adapt and version materials before publication.
