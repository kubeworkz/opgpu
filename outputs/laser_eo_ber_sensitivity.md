# Laser/E-O sensitivity coupled to BER/accuracy (proxy, conceptual)

> Sweep of laser power, ER, and bias with equivalent noise to estimate the operating window (BER/accuracy proxy).

## Best operating points (threshold BER<=1e-9 and acc>=0.9)

| Candidate | Min. OK laser (dBm) | ER (dB) | Bias | SNR proxy (dB) | Accuracy proxy |
|---|---:|---:|---:|---:|---:|
| H3 | 8 | 10 | 0.0 | 24.657 | 1.0 |
| G2 | 4 | 10 | 0.0 | 23.957 | 1.0 |
| G3 | 4 | 10 | 0.0 | 23.557 | 1.0 |
| H1 | 8 | 10 | 0.0 | 23.957 | 1.0 |
| H4 | None | 10 | 0.0 | 22.657 | 1.0 |

## Reading
- Higher IL (H1/H4) requires more laser power and better ER/bias to maintain SNR margin; H3/G3/G2 operate at lower relative power.
- Bias and effective ER calibration is critical for analog accuracy; integrate with closed-loop control and quantization (accuracy model).
- Validate with RIN measurements, PD responsivity/noise, E/O linearity, and real link BER.
