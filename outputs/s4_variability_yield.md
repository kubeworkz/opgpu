# S4 — Process variability and yield (calibrated Monte Carlo + optimizations)

> 3000 samples per case. Conceptual (not measurements). Process profiles and optimizations for H3/G3/H1/H4.

### Baseline (current process, baseline vs optimized)

| Candidate | Dim | Variant | Process | Raw yield | Effective yield | Mean SNR (dB) | SNR p5 | Phase err p95 | IL p95 (dB) | >=70% | >=85% |
|---|---|---|---|---:|---:|---:|---:|---:|---:|:---:|:---:|
| H3 | 2.5D | baseline | Baseline process (current assumptions) | 1.0 | 0.9 | 13.2342 | 12.5989 | 0.0789 | 13.1023 | yes | yes |
| H3 | 2.5D | optimized | Baseline process (current assumptions) | 1.0 | 0.86 | 13.6954 | 13.0756 | 0.0709 | 12.7109 | yes | yes |
| G3 | 2.5D | baseline | Baseline process (current assumptions) | 1.0 | 0.92 | 14.7759 | 14.1323 | 0.0679 | 10.608 | yes | yes |
| G3 | 2.5D | optimized | Baseline process (current assumptions) | 1.0 | 0.89 | 15.2378 | 14.621 | 0.0607 | 10.1615 | yes | yes |
| H1 | 3D | baseline | Baseline process (current assumptions) | 0.9367 | 0.7962 | 11.3244 | 10.5178 | 0.1234 | 15.7389 | yes | yes |
| H1 | 3D | optimized | Baseline process (current assumptions) | 0.9973 | 0.7779 | 12.3313 | 11.5876 | 0.1014 | 14.8107 | yes | yes |
| H4 | 3D | baseline | Baseline process (current assumptions) | 0.7217 | 0.5918 | 10.4743 | 9.593 | 0.1439 | 17.1151 | yes | no |
| H4 | 3D | optimized | Baseline process (current assumptions) | 0.967 | 0.7156 | 11.7221 | 10.953 | 0.1167 | 16.0015 | yes | yes |

### Improved process + optimized design

| Candidate | Dim | Variant | Process | Raw yield | Effective yield | Mean SNR (dB) | SNR p5 | Phase err p95 | IL p95 (dB) | >=70% | >=85% |
|---|---|---|---|---:|---:|---:|---:|---:|---:|:---:|:---:|
| H3 | 2.5D | optimized | Improved process control (metrology/calibrated) | 1.0 | 0.86 | 13.8986 | 13.4396 | 0.066 | 12.3764 | yes | yes |
| G3 | 2.5D | optimized | Improved process control (metrology/calibrated) | 1.0 | 0.89 | 15.4114 | 14.9792 | 0.0552 | 9.8508 | yes | yes |
| H1 | 3D | optimized | Improved process control (metrology/calibrated) | 1.0 | 0.78 | 12.6099 | 12.091 | 0.0882 | 14.4316 | yes | yes |
| H4 | 3D | optimized | Improved process control (metrology/calibrated) | 0.9963 | 0.7373 | 12.0268 | 11.4467 | 0.1018 | 15.6782 | yes | yes |

## Best optimized path per candidate

| Candidate | Process | Raw yield | Effective yield | SNR p5 | Phase err p95 | IL p95 | Optimization |
|---|---|---:|---:|---:|---:|---:|---|
| H3 | Baseline process (current assumptions) | 1.0 | 0.86 | 13.0756 | 0.0709 | 12.7109 | Partitioned WDM tiles + closed-loop calibration + spare rings |
| G3 | Baseline process (current assumptions) | 1.0 | 0.89 | 14.621 | 0.0607 | 10.1615 | EO trim + PCM write scheduling + improved coupling |
| H1 | Improved process control (metrology/calibrated) | 1.0 | 0.78 | 12.091 | 0.0882 | 14.4316 | Modular 3D partitioning + re-mapping spares + thermal vias/manifold |
| H4 | Pilot-line stabilized (tight control + thermal management) | 0.9997 | 0.7398 | 11.8377 | 0.0913 | 15.4123 | Hierarchical partitioning + alignment/calibration loops + higher redundancy |

## Reading and optimizations
- **H3/G3 (2.5D):** already meet targets with the baseline process; optimization (partitioning, closed-loop calibration, spares) improves margin and reduces thermal sensitivity.
- **H1/H4 (3D):** effective baseline insufficient for 85% (H4 critical); hierarchical/modular partitioning, spare remapping, calibration/alignment, and thermal control raise raw and effective yield under improved profiles.
- **Pending real calibration:** replace σ(n, d, coupling, IL, thermal) with metrology; validate RAS/remapping in OMCC and redundancy cost in area/energy.
