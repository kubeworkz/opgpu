# Analog precision and quantization (proxy, conceptual)

> Combines S1 margins (link/IL) and S4 statistics (SNR, phase error, IL) with quantization noise to estimate relative accuracy and effective bits. These are not real inference results.

## Recommended points (closed-loop calibration, CNN)

| Candidate | INT8 proxy acc. | INT6 proxy acc. | Effective bits (INT8) |
|---|---:|---:|---:|
| H3 | 0.9666 | 0.9643 | 4.93 |
| G3 | 0.9765 | 0.9733 | 5.44 |
| H1 | 0.9574 | 0.9556 | 4.58 |
| H4 | 0.9527 | 0.951 | 4.43 |
| G2 | 0.9796 | 0.976 | 5.64 |

## Reading
- INT8 with closed-loop calibration gives the best trade-off for H3/G3; INT6 is viable with higher sensitivity on mixed/Transformer workloads.
- H1/H4 require better phase/IL control and calibration to sustain high effective bits due to higher variance (S4).
- Calibrate with E/O-O/E measurements, photodetection/ADC/DAC noise, and per-model inference accuracy.
