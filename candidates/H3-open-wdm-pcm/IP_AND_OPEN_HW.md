# IP, public domain, and Open Hardware — H3 Open WDM-PCM

## Licensing and public domain
- **Goal:** dedicate this strategy/design/documentation to the **public domain (CC0 1.0)** for **universal free use** and publish it as **prior art/defensive disclosure** to make registered ownership by third parties harder (no absolute guarantee). See `../../PUBLIC_DOMAIN_DEDICATION.md`.
- **Current licenses (this version, until transition by rights holders):** Hardware/designs CERN-OHL-S v2 (`LICENSE-HARDWARE`), Code Apache-2.0 (`LICENSE`), Documentation CC BY-SA 4.0 (`LICENSE-docs`). See `NOTICE`.

## Openness goal
H3 is prioritized because it relies on **known physical principles** (thin-film/F–P interference, MZI, WDM) and **dielectric passive elements** from standard processes, which makes open implementation and competition easier.

## Copyright (expression)
- Do not copy third-party text, figures, masks/layouts, code, or datasheets without a compatible license. Cite external sources; keep provenance in commits and notes.

## Patents / FTO (not covered by licenses)
- Open licensing **does not grant freedom to operate** against active patents. FTO per jurisdiction and review by an IP specialist are recommended before fabrication/commercialization.
- H3 largely avoids active EO/RF tuning (sensitive in FTO) by using passive G1, but **A1/B3** and specific processes may be subject to patents: design with generic geometries/materials, document alternatives and replaceability.
- Defensive publication: enabling specifications, parameters, and variants with a verifiable date (commits/releases/DOI).

## Modularity against C&D
If a block (e.g. a specific resonator or process implementation) is challenged, replace it with a documented alternative or withdraw only the affected material in this repo, keeping the rest of the ecosystem/candidates active. Do not make "patent-free" claims.
