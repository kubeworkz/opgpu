# Reliability/endurance under thermal duty constraint (conceptual)

> Projects sustainable writes/reconfigurations using S1 duty limits (worst case) and endurance/retention parameters. These are not measurements.

## Summary

| Candidate | Workload | Desired duty | Thermal limit (worst) | Achievable duty | Throttling | Perf. factor | Endurance OK (5y, margin) | Refresh needed |
|---|---|---:|---:|---:|:---:|---:|:---:|:---:|
| H3 | inference_static | 0.001 | 0.12 | 0.001 | no | 1.0 | no | no |
| H3 | periodic_reconfig | 0.02 | 0.12 | 0.02 | no | 1.0 | no | no |
| H3 | dynamic_adaptation | 0.08 | 0.12 | 0.08 | no | 1.0 | no | no |
| H3 | aggressive_reconfig | 0.2 | 0.12 | 0.12 | yes | 0.6 | no | no |
| G3 | inference_static | 0.001 | 0.12 | 0.001 | no | 1.0 | no | no |
| G3 | periodic_reconfig | 0.02 | 0.12 | 0.02 | no | 1.0 | no | no |
| G3 | dynamic_adaptation | 0.08 | 0.12 | 0.08 | no | 1.0 | no | no |
| G3 | aggressive_reconfig | 0.2 | 0.12 | 0.12 | yes | 0.6 | no | no |
| G2 | inference_static | 0.001 | 0.05 | 0.001 | no | 1.0 | yes | yes |
| G2 | periodic_reconfig | 0.02 | 0.05 | 0.02 | no | 1.0 | yes | yes |
| G2 | dynamic_adaptation | 0.08 | 0.05 | 0.05 | yes | 0.625 | yes | yes |
| G2 | aggressive_reconfig | 0.2 | 0.05 | 0.05 | yes | 0.25 | yes | yes |
| H1 | inference_static | 0.001 | 0.12 | 0.001 | no | 1.0 | no | no |
| H1 | periodic_reconfig | 0.02 | 0.12 | 0.02 | no | 1.0 | no | no |
| H1 | dynamic_adaptation | 0.08 | 0.12 | 0.08 | no | 1.0 | no | no |
| H1 | aggressive_reconfig | 0.2 | 0.12 | 0.12 | yes | 0.6 | no | no |
| H4 | inference_static | 0.001 | 0.18 | 0.001 | no | 1.0 | no | no |
| H4 | periodic_reconfig | 0.02 | 0.18 | 0.02 | no | 1.0 | no | no |
| H4 | dynamic_adaptation | 0.08 | 0.18 | 0.08 | no | 1.0 | no | no |
| H4 | aggressive_reconfig | 0.2 | 0.18 | 0.18 | yes | 0.9 | no | no |

## Reading
- Static/periodic loads are compatible with PCM thermal limits (H3/G3/H1/H4) and preserve endurance; aggressive dynamic adaptation may require throttling or thermal partitioning/alternation.
- G2 (EO) is not limited by PCM thermal writes but requires refresh/buffering due to low effective fast-state retention; suitable for frequent reconfiguration.
- Integrate with OMCC (thermal scheduling, wear-leveling, remapping) and validate with cycle/retention characterization.
