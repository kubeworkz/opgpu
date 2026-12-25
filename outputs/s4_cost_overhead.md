# S4 — Redundancy/remapping cost (area, energy, latency, effective capacity)

> Conceptual model (not measurements). Quantifies S4 optimization overhead (spares, ECC, calibration, OMCC remapping).

## Summary

| Candidate | Redundancy | ECC | Total area (cm²) | Base→effective TOPS | Base→effective mem (MB) | TOPS retention | Mem retention | Energy overhead | Latency overhead | Effective TOPS/cm² |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| H3 | 0.14 | 0.08 | 45.6 | 3.5→3.01 | 160→137.6 | 0.86 | 0.86 | 1.061 | 1.044 | 0.066 |
| G2 | 0.1 | 0.06 | 33.0 | 5.5→4.933 | 192→172.195 | 0.8968 | 0.8969 | 1.045 | 1.038 | 0.1495 |
| G3 | 0.11 | 0.07 | 35.52 | 5.0→4.45 | 256→227.84 | 0.89 | 0.89 | 1.0515 | 1.041 | 0.1253 |
| H1 | 0.22 | 0.12 | 122.0 | 9.0→7.02 | 640→499.2 | 0.78 | 0.78 | 1.093 | 1.056 | 0.0575 |
| H4 | 0.26 | 0.14 | 113.4 | 10.0→7.399 | 720→532.734 | 0.7399 | 0.7399 | 1.109 | 1.062 | 0.0652 |

## Detail per candidate

### H3 — Open WDM-PCM (A1+G1+B3)
- Optimization: Partitioned WDM tiles + closed-loop calibration + spare rings (process: Baseline process (current assumptions))
- Yield: raw 1.0, model effective 0.86, usable fraction (with remapping) 1.0, recovered defect 0.0
- Area: 40.0 → 45.6 cm² (+14.0% spares)
- Capacity: TOPS 3.5→3.01 (retention 0.86), Mem 160→137.6 MB (retention 0.86), BW 1.376 TB/s
- Overheads: energy ×1.061, latency ×1.044 (ECC/control) + calibration ×1.014
- Effective density: 0.066 TOPS/cm², 3.0175 MB/cm²

### G2 — Thin-film membrane stack (EO-tuned)
- Optimization: EO trim + resonator stabilization + spare channels/drivers (no PCM write) (process: Baseline process (current assumptions, EO))
- Yield: raw 0.995, model effective 0.8955, usable fraction (with remapping) 0.9965, recovered defect 0.0015
- Area: 30.0 → 33.0 cm² (+10.0% spares)
- Capacity: TOPS 5.5→4.933 (retention 0.8968), Mem 192→172.195 MB (retention 0.8969), BW 2.87 TB/s
- Overheads: energy ×1.045, latency ×1.038 (ECC/control) + calibration ×1.01
- Effective density: 0.1495 TOPS/cm², 5.218 MB/cm²

### G3 — Thin-film membrane stack (PCM+EO hybrid)
- Optimization: EO trim + PCM write scheduling + improved coupling (process: Baseline process (current assumptions))
- Yield: raw 1.0, model effective 0.89, usable fraction (with remapping) 1.0, recovered defect 0.0
- Area: 32.0 → 35.52 cm² (+11.0% spares)
- Capacity: TOPS 5.0→4.45 (retention 0.89), Mem 256→227.84 MB (retention 0.89), BW 2.492 TB/s
- Overheads: energy ×1.0515, latency ×1.041 (ECC/control) + calibration ×1.011
- Effective density: 0.1253 TOPS/cm², 6.4144 MB/cm²

### H1 — Membrane-Brush NV (A1+G3+3D)
- Optimization: Modular 3D partitioning + re-mapping spares + thermal vias/manifold (process: Improved process control (metrology/calibrated))
- Yield: raw 1.0, model effective 0.78, usable fraction (with remapping) 1.0, recovered defect 0.0
- Area: 100.0 → 122.0 cm² (+22.0% spares)
- Capacity: TOPS 9.0→7.02 (retention 0.78), Mem 640→499.2 MB (retention 0.78), BW 2.028 TB/s
- Overheads: energy ×1.093, latency ×1.056 (ECC/control) + calibration ×1.017
- Effective density: 0.0575 TOPS/cm², 4.0918 MB/cm²

### H4 — Volumetric Tensor Membrane (G2/G3+F2+A1)
- Optimization: Hierarchical partitioning + alignment/calibration loops + higher redundancy (process: Pilot-line stabilized (tight control + thermal management))
- Yield: raw 0.9997, model effective 0.7398, usable fraction (with remapping) 0.9999, recovered defect 0.0002
- Area: 90.0 → 113.4 cm² (+26.0% spares)
- Capacity: TOPS 10.0→7.399 (retention 0.7399), Mem 720→532.734 MB (retention 0.7399), BW 2.59 TB/s
- Overheads: energy ×1.109, latency ×1.062 (ECC/control) + calibration ×1.019
- Effective density: 0.0652 TOPS/cm², 4.6978 MB/cm²

## Conclusions
- H3/G3 achieve high retention with moderate overhead (10–14% area, energy ×1.05–1.06) with NV; G2 (EO, no PCM write) reaches high retention (~90%) and effective density with low overhead, at the cost of lower NV persistence.
- H1/H4 require higher redundancy (22–26%) to ensure raw yield in 3D; net retention ~74–78% TOPS/mem but with a drastic usability improvement vs the non-optimized baseline.
- OMCC remapping is key to turning spares into usable capacity; the real cost must be measured in prototypes (area/routing, ECC energy, control latency).
