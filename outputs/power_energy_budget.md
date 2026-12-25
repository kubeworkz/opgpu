# Power/energy budget per profile and mode (proxy, conceptual)

> Approximate estimate (not measurements). Dynamic ~ TOPS·pJ/MAC·utilization + fixed (PCIe/control, E/O-O/E, laser, cooling, OMCC) with S4 overheads.

## Summary (TPU, target utilization)

| Candidate | Profile | Modules | Total power (W) | Effective TOPS | TOPS/W | Eff. pJ/MAC |
|---|---|---:|---:|---:|---:|---:|
| H3 | edge | 3 | 35.596 | 6.772 | 0.1903 | 0.6048 |
| H3 | ws | 7 | 83.057 | 15.803 | 0.1903 | 0.6048 |
| H3 | dc | 27 | 320.362 | 60.953 | 0.1903 | 0.6048 |
| G3 | edge | 2 | 24.509 | 6.675 | 0.2723 | 0.5258 |
| G3 | ws | 5 | 61.273 | 16.688 | 0.2723 | 0.5258 |
| G3 | dc | 18 | 220.584 | 60.075 | 0.2723 | 0.5258 |
| G2 | edge | 2 | 23.706 | 7.399 | 0.3121 | 0.3657 |
| G2 | ws | 5 | 59.266 | 18.499 | 0.3121 | 0.3657 |
| G2 | dc | 17 | 201.504 | 62.896 | 0.3121 | 0.3657 |
| H1 | edge | 2 | 27.33 | 10.53 | 0.3853 | 0.6012 |
| H1 | ws | 3 | 40.995 | 15.795 | 0.3853 | 0.6012 |
| H1 | dc | 12 | 163.981 | 63.18 | 0.3853 | 0.6012 |
| H4 | edge | 2 | 27.4 | 11.098 | 0.4051 | 0.5767 |
| H4 | ws | 3 | 41.1 | 16.648 | 0.4051 | 0.5767 |
| H4 | dc | 11 | 150.702 | 61.042 | 0.4051 | 0.5767 |

## Reading
- G2/G3 show better proxy TOPS/W due to lower base pJ/MAC; H3 keeps a good balance with more openness/NV; H1/H4 pay scale/redundancy overheads.
- The fixed terms (E/O-O/E, laser, control, cooling) dominate in small (edge) configurations and must be measured; the dynamic term scales with utilization/modes.
- Use to compare relative trends, not for product specification.
