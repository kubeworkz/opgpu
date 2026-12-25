# Minimum theoretical dimensions per proposal (with failure handicap)

> First-order conceptual estimates (not ready for manufacturing). They consider optical confinement, light-compound interaction, and failure/tolerance margins.  
> **Public domain (stated goal):** free use for everyone; published as **prior art/defensive disclosure** (see `../PUBLIC_DOMAIN_DEDICATION.md`; no absolute guarantee).

## Key assumptions
- Signal: λ=1550.0 nm (NIR). Controls: 365/450/520/650/800 nm.
- Indices: Sb2S3 2.70/3.30, VO2 2.50/2.00, azo 1.56/1.54, spiropyran 1.54/1.60, SiN 2.00, SiO2 1.45, TiO2 2.45, TFLN 2.20.
- Thermal (P1): Sb2S3 write ~300°C vs VO2 threshold 68°C → safe lateral pitch ~10.0 µm, axial separation ~8.0 µm.
- Failure handicap (multiplicative): {'yield_guardband': 1.2, 'alignment_margin': 1.15, 'redundancy_spares': 1.15, 'thermal_crosstalk_guard': 1.1, 'optical_crosstalk_guard': 1.1, 'ecc_overhead': 1.05}.

## Comparison table

| Proposal | Composition | Min feature (nm) | Min lateral pitch (µm) | Min active length (µm) | Min layer (nm) | Min vertical pitch (µm) | Cell area (µm²) | Cell volume (µm³) | Handicap | Effective area (µm²) | Effective volume (µm³) | Constraints |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| A1 | MZI + Sb2S3/VO2/azo/spiro (SiN) | 387.5 | 17.53 | 10.0 | 193.8 | 10.0 | 140.0 | 1400.0 | 1.753 | 245.46 | 2454.606 | Thermal crosstalk (300C Sb2S3 vs 68C VO2), MZI arm length for 2pi, waveguide coupling |
| B3 | SiPh/SiN microrings + tuning | 322.9 | 19.0 | 22.0 | 193.8 | 3.0 | 418.0 | 1254.0 | 1.594 | 666.25 | 1998.751 | Bend loss/radius, resonator-to-bus coupling gap, thermal sensitivity of resonance |
| G1 | Dielectric multilayer (SiN/SiO2/TiO2), fixed d | 316.3 | 2.0 | 2.0 | 193.8 | 3.688 | 4.0 | 14.7517 | 1.833 | 7.33 | 27.0397 | Layer thickness tolerance (nm-scale), interface loss/roughness, lateral coupling/alignment |
| G2 | Multilayer dielectric + EO (e.g. TFLN/BTO) | 352.3 | 3.0 | 3.0 | 176.1 | 4.688 | 9.0 | 42.1914 | 1.833 | 16.5 | 77.3362 | EO overlap and electrode spacing, nm thickness control, thermal drift of resonance, optical loss |
| G3 | Multilayer + Sb2S3 PCM + EO tuning | 287.0 | 3.0 | 3.0 | 143.5 | 4.188 | 9.0 | 37.6914 | 2.016 | 18.15 | 75.9965 | PCM crystallization volume/thermal isolation, EO electrode spacing, multilayer tolerance |
| H3 | MZI-PCM + passive membranes + microrings (modular) | 387.5 | 10.0 | 24.0 | 193.8 | 7.688 | 240.0 | 1845.103 | 2.016 | 483.91 | 3720.252 | PCM thermal isolation, ring bend/coupling, multilayer alignment, cumulative loss budget |
| H1 | MZI-PCM + PCM/EO membranes in 3D bristle | 387.5 | 10.0 | 60.0 | 143.5 | 65.503 | 100.0 | 6550.345 | 2.016 | 201.63 | 13207.352 | 3D alignment, vertical thermal isolation between 300C segments, interlayer coupling, yield compounding in 3D |
| H4 | Membrane cores 3D + diffractive/meta + PCM NV | 352.3 | 8.0 | 40.0 | 176.1 | 66.879 | 64.0 | 4280.276 | 2.117 | 135.49 | 9061.762 | Diffractive alignment and phase uniformity, multi-layer registration, compounded 3D yield, thermal management |

## Light-compound behavior (summary per proposal)

### A1 — Interferometric PCM (Ref)
- **Interaction:** Sb2S3 dn=0.6 (amorph/cryst) gives phase shift but needs thermal isolation; VO2 fast volatile switch low threshold; azo/spiro small dn for trim/config; SiN low loss NIR
- **Assumptions:** lambda_s=1550nm, Gamma=0.35, P1 thermal pitch>=10um (safe), axial sep 8um, passive margins for splitters
- **Effective handicap:** ×1.753 → area 245.46 µm², volume 2454.606 µm³ per minimum cell/element.

### B3 — Resonant WDM bank (microrings)
- **Interaction:** High-Q resonance concentrates field (strong lambda selectivity) but narrow linewidth increases sensitivity to dn, temperature and fabrication; WDM multiplies capacity per bus
- **Assumptions:** R_min~8um (conservative SiPh), coupling gaps ~200-300nm feasible but guarded, vertical stack modest
- **Effective handicap:** ×1.594 → area 666.25 µm², volume 1998.751 µm³ per minimum cell/element.

### G1 — Thin-film membrane stack (passive WDM)
- **Interaction:** Interference constructive/destructive set by n*d: quarter-wave layers give strong spectral selectivity; SiN/SiO2/TiO2 low loss in NIR, no thermal switching crosstalk
- **Assumptions:** ~16 alternating layers, t_qw(SiN)~194nm t_qw(SiO2)~267nm, lateral pixel >=2um
- **Effective handicap:** ×1.833 → area 7.33 µm², volume 27.0397 µm³ per minimum cell/element.

### G2 — Thin-film membrane/F-P stack (EO-tuned)
- **Interaction:** EO (Pockels) shifts n -> shifts resonance/phase condition fast without moving mass; dielectric stack provides high density WDM; heating from drivers managed by spacing
- **Assumptions:** Adds EO layer and field margins over G1; fast reconfig but more interfaces
- **Effective handicap:** ×1.833 → area 16.5 µm², volume 77.3362 µm³ per minimum cell/element.

### G3 — Thin-film membrane stack (PCM+EO hybrid)
- **Interaction:** Sb2S3 provides large dn NV state (n*d step) for persistent spectral weight; EO gives fast fine trim; thermal 300C write requires local confinement/guarding even in thin layers
- **Assumptions:** Hybrid NV+fast; PCM thermal guard increases effective spacing vs G1/G2
- **Effective handicap:** ×2.016 → area 18.15 µm², volume 75.9965 µm³ per minimum cell/element.

### H3 — Open WDM-PCM (A1+G1+B3)
- **Interaction:** Combines A1 large dn NV weights, G1 passive n*d spectral selectivity (no tuning loss), B3 resonant WDM; mostly standard dielectrics + established PIC elements
- **Assumptions:** Modular tile; lateral set by thermal-safe PCM pitch and ring routing; vertical by passive stack + PIC layers
- **Effective handicap:** ×2.016 → area 483.91 µm², volume 3720.252 µm³ per minimum cell/element.

### H1 — Membrane-Brush NV (A1+G3+3D)
- **Interaction:** 3D stacking multiplies capacity/volume: PCM NV states per voxel + membrane n*d spectral channels; light guided/reflected (45°) along bristle; thermal isolation critical axially/laterally
- **Assumptions:** Footprint per bristle set by thermal pitch; height by voxel count*segment separation; 3D yield/alignment handicap applied
- **Effective handicap:** ×2.016 → area 201.63 µm², volume 13207.352 µm³ per minimum cell/element.

### H4 — Volumetric Tensor Membrane (G2/G3+F2+A1)
- **Interaction:** EO-tuned and PCM-assisted n*d membranes for local tensor ops + diffractive/global interference mixing; highest functional density but tight phase/alignment tolerances
- **Assumptions:** Aggressive stacking and diffractive sections; highest handicap due to compounded tolerances/yield in complex 3D
- **Effective handicap:** ×2.117 → area 135.49 µm², volume 9061.762 µm³ per minimum cell/element.

## Notes
- *Theoretical minimum* ≠ manufacturable minimum: lithography, roughness, losses, uniformity, and yield set larger limits depending on the process.
- Where thermal effects dominate (PCM 300°C near VO₂ 68°C), pitch does not go below ~6–10 µm without advanced isolation (consistent with P1).
- In G1/G2/G3 membranes, thickness per layer can be sub-µm (λ/4n), but effective volume grows from stacking, alignment, and redundancy.
- 3D proposals (H1/H4) reduce footprint per function by stacking, but the handicap grows from yield/alignment compounding.
