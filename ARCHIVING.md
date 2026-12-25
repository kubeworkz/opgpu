# Archiving and defensive publication (all versions, Zenodo + ip.com)

Steps to publish and archive the project in an **open, dated, and verifiable** way (defensive disclosure / prior art) in the public domain (CC0 1.0 goal) and without rights conflicts. **This is not legal advice.**

Main reference: `PUBLISHING_ALL_VERSIONS_PLAN.md` (inventory, packages, checklist, and DOI/ID log).

## 1. Preparation (conflict-free)
- [ ] Confirm **rights holders/authors** and consent for CC0 dedication/publication; complete `CITATION.cff` and `.zenodo.json` per version.
- [ ] Exclude unauthorized third-party material (e.g. PhotochemCAD data already excluded; check `data/`, figures, attachments).
- [ ] Execute the CC0 transition when applicable (`PUBLIC_DOMAIN_DEDICATION.md`) or declare the correct current license of the snapshot.
- [ ] Verify reproducibility (`run_simulations.py`, `simulate_opgpu_system.py`, etc.) and consistency of schematics/instructions (`hardware/`, `candidates/`, `DEFENSIVE_DISCLOSURES/`).

## 2. GitHub: tags and releases (all versions)

Repository: https://github.com/Eremosisima/multilambda-voxel-sim (branch `main`).

| Version | Tag | Commit | Release |
|---|---|---|---|
| v0.1.0-preprint | v0.1.0-preprint | e84016d | create/publish |
| v0.3.0-hardware | v0.3.0-hardware | ec464aa | create/publish |
| v0.4.0-hardware | v0.4.0-hardware | d4040fb | create/publish |
| v0.5.0-hardware | v0.5.0-hardware | 4f06017 | create/publish |
| v0.5.1-research | v0.5.1-research | ea3f930 | create/publish |
| v0.5.2-research | v0.5.2-research | 0b724aa | create/publish |
| v0.5.3-research | v0.5.3-research | b8c3cbb | create/publish |
| v0.5.4-research | v0.5.4-research | 800a1ee | create/publish |
| v0.6.0-mission | v0.6.0-mission | 1675866 | create/publish |
| v0.7.0-research | v0.7.0-research | b9753cf | create/publish |
| v0.7.1-research | v0.7.1-research | 6666153 | create/publish |
| v0.8.0-research | v0.8.0-research | ed4b8fe | create/publish |

For each release: notes with scope, status (conceptual/simulated), license/PD intent, and links to schematics/disclosures.

## 3. Zenodo (DOI per version + Concept DOI)
- Connect Zenodo with GitHub and enable the repository.
- Publish a **Release for each tag** to archive all versions (or upload snapshots manually).
- Verify metadata (`.zenodo.json`/CITATION), snapshot license, and exclusion of third-party material.
- (Optional) separate records per strategy H3/G2/G3/H1/H4 using `DEFENSIVE_DISCLOSURES/`.
- Save the **Concept DOI** and the **DOI of each version** in the log table.

## 4. ip.com (defensive disclosure / prior art)
- Prepare conflict-free enabling disclosures (see `DEFENSIVE_DISCLOSURES/`): consolidated v0.8 and per strategy (H3,G2,G3,H1,H4), and per milestone if desired.
- Include: schematics, parameters/ranges, variants, instructions, results/limitations, and a public-domain/prior-art statement.
- Publish with an account/vouchers depending on the service and record the **ID, date, and receipt** for each disclosure.

## 5. Wayback and additional preservation
- Archive (Save Page Now): repo, README, `main` tree, each release, and DOI/disclosure pages.
  - https://web.archive.org/save/https://github.com/Eremosisima/multilambda-voxel-sim
- Repeat after each relevant publication. Complement with **Software Heritage** (SWHID) if applicable.

## 6. Evidence log (to be filled in)

See the full table in `PUBLISHING_ALL_VERSIONS_PLAN.md` §6. Summary:
- GitHub URL: https://github.com/Eremosisima/multilambda-voxel-sim
- Zenodo Concept DOI: [ ]
- DOIs per version (v0.1→v0.8): [ ]
- ip.com IDs/dates (consolidated, H3,G2,G3,H1,H4): [ ]
- Wayback captures (web.archive.org/web/...): [ ]
- SWHID: [ ]
- Initial public date of this round: [ ]
