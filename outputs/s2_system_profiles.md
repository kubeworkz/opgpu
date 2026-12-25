# S2 — System profiles (edge / workstation / datacenter)

> S2 functional/conceptual model (not measurements). Extends `simulate_opgpu_system.py` with edge/ws/dc envelopes, OMCC queues, and M0–M3/OMCC+P1 parameters.

## Summary by profile

| Profile | Batch | Target lat (ms) | Target TOPS | Mean NPU TOPS | Mean TPU TOPS | Mean NPU lat (ms) | Mean TPU lat (ms) | NPU lat pass | NPU TOPS pass | TPU TOPS pass | Queue p95 (ms) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| edge | 1 | 10 | 8 | 23.535 | 23.546 | 0.0557 | 0.0557 | 1.0 | 1.0 | 1.0 | 30.2626 |
| ws | 4 | 20 | 20 | 51.022 | 68.824 | 0.0938 | 0.0872 | 1.0 | 1.0 | 1.0 | 30.2626 |
| dc | 8 | 50 | 80 | 117.256 | 163.26 | 0.079 | 0.0721 | 1.0 | 0.75 | 0.75 | 30.2626 |

## Interpretation
- **Edge:** limited by PCIe x8, tiles, and thermal constraints; suitable for inference with medium/high-intensity workloads if weights are amortized (M1/OMCC persistence).
- **Workstation:** latency/throughput balance with moderate batching; preferred route for a heterogeneous OpenCL/OpenVINO demo (C/D→B).
- **Datacenter:** higher effective TOPS ceiling with Gen5/tiles/WDM and batching, subject to partitioning and to transfer bottlenecks being overlappable.
- Gaps against targets must be closed with S3 (real queues/DMA, graph partitioning, quantization/calibration) and E3 validation.

## Artifacts
- `outputs/s2_system_profiles.json`, `outputs/s2_system_profiles.csv`, `figures/s2_system_profiles.png`
