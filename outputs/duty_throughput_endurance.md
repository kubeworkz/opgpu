# Duty ↔ throughput ↔ endurance co-optimization per profile (conceptual, weight-stationary)

> Integrates thermal duty limits (S1), targets (S2), and endurance with the fraction of cells rewritten per event (weight-stationary mapping). Simplified model.

## Recommended points per candidate/profile

| Candidate | Profile | Recommended pattern | Achievable duty | Rewritten fraction | Perf. factor | Endurance 5y OK | Score | Recommendation |
|---|---|---|---:|---:|---:|:---:|---:|---|
| H3 | edge | weight_stationary_inference | 0.0001 | 0.0005 | 1.0 | yes | 1.0 | ok |
| H3 | ws | weight_stationary_inference | 0.0001 | 0.0005 | 1.0 | yes | 1.0 | ok |
| H3 | dc | weight_stationary_inference | 0.0001 | 0.0005 | 1.0 | yes | 1.0 | ok |
| G3 | edge | weight_stationary_inference | 0.0001 | 0.0005 | 1.0 | yes | 1.0 | ok |
| G3 | ws | weight_stationary_inference | 0.0001 | 0.0005 | 1.0 | yes | 1.0 | ok |
| G3 | dc | weight_stationary_inference | 0.0001 | 0.0005 | 1.0 | yes | 1.0 | ok |
| G2 | edge | weight_stationary_inference | 0.0001 | 0.0005 | 1.0 | yes | 1.0 | ok |
| G2 | ws | weight_stationary_inference | 0.0001 | 0.0005 | 1.0 | yes | 1.0 | ok |
| G2 | dc | weight_stationary_inference | 0.0001 | 0.0005 | 1.0 | yes | 1.0 | ok |
| H1 | edge | weight_stationary_inference | 0.0001 | 0.0005 | 1.0 | yes | 1.0 | ok |
| H1 | ws | weight_stationary_inference | 0.0001 | 0.0005 | 1.0 | yes | 1.0 | ok |
| H1 | dc | weight_stationary_inference | 0.0001 | 0.0005 | 1.0 | yes | 1.0 | ok |
| H4 | edge | weight_stationary_inference | 0.0001 | 0.0005 | 1.0 | yes | 1.0 | ok |
| H4 | ws | weight_stationary_inference | 0.0001 | 0.0005 | 1.0 | yes | 1.0 | ok |
| H4 | dc | weight_stationary_inference | 0.0001 | 0.0005 | 1.0 | yes | 1.0 | ok |

## Summary by pattern (examples)

| Candidate | Profile | Pattern | Duty | 5y rewrites | Life margin | Endurance OK |
|---|---|---|---:|---:|---:|:---:|
| H3 | ws | weight_stationary_inference | 0.0001 | 78.84 | 634195.8397 | yes |
| H3 | ws | periodic_update | 0.02 | 31540000.0 | 1.5855 | yes |
| H3 | ws | continuous_learning | 0.12 | 23650000000.0 | 0.0021 | no |
| G3 | ws | weight_stationary_inference | 0.0001 | 78.84 | 634195.8397 | yes |
| G3 | ws | periodic_update | 0.02 | 31540000.0 | 1.5855 | yes |
| G3 | ws | continuous_learning | 0.12 | 23650000000.0 | 0.0021 | no |
| G2 | ws | weight_stationary_inference | 0.0001 | 78.84 | 6341958396752.916 | yes |
| G2 | ws | periodic_update | 0.02 | 31540000.0 | 15854895.9919 | yes |
| G2 | ws | continuous_learning | 0.2 | 39420000000.0 | 12683.9168 | yes |
| H1 | ws | weight_stationary_inference | 0.0001 | 78.84 | 317097.9198 | yes |
| H1 | ws | periodic_update | 0.02 | 31540000.0 | 0.7927 | no |
| H1 | ws | continuous_learning | 0.12 | 23650000000.0 | 0.0011 | no |
| H4 | ws | weight_stationary_inference | 0.0001 | 78.84 | 317097.9198 | yes |
| H4 | ws | periodic_update | 0.02 | 31540000.0 | 0.7927 | no |
| H4 | ws | continuous_learning | 0.18 | 35480000000.0 | 0.0007 | no |

## Reading
- With **weight-stationary** mapping (low rewrite fraction), inference and periodic updates are compatible with PCM endurance in this model; aggressive continuous-learning/adaptive loads require wear-leveling, thermal partitioning, and/or fewer rewrites.
- G2 favors frequent reconfiguration (high EO endurance) but needs refresh/buffering for retention; PCM candidates must minimize writes in hot cells (OMCC).
- Validate with real cycling/retention statistics and per-application weight update patterns.
