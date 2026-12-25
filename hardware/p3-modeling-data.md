# P3 — Spatial variability, 4/5-bit mode selection, and M2 refresh

> Conceptual modeling based on P1/P2 data. **They are not measurements**; it defines robust operating policies (bit mode, calibration, VO₂ refresh) and their impact at the system level.  
> **Public domain (stated goal):** free use for everyone; published as **prior art/defensive disclosure** (see `../PUBLIC_DOMAIN_DEDICATION.md`; no absolute guarantee).

## 1. Spatial variability and mode selection (4b vs 5b)

**Script:** `model_variability_p3.py`  
**Outputs:** `outputs/p3_summary.json`, `outputs/p3_mode_comparison.json`, `outputs/p3_variability_sweep.csv`, `outputs/p3_report.md`, `figures/p3_variability_ser.png`

### 1.1 Configuration
- Phase range (P1): 8.513 rad
- Read noise: $\sigma_{read}=0.06$ rad (P2)
- Spatial variability (cell to cell): $\sigma_{spatial}=0.03$ rad
- Drift/calibration residual: $\sigma_{drift}=0.01$ rad
- $\sigma_{total}=\sqrt{\sigma_{read}^2+\sigma_{spatial}^2+\sigma_{drift}^2}\approx 0.0678$ rad
- SER targets: ≤1% (5b), ≤0.1% (4b)

### 1.2 Mode comparison (nominal)
| Mode | Step (rad) | SNR_step (dB) | SER | Effective bits (proxy) |
|---:|---:|---:|---:|---:|
| 5 bits (32 levels) | 0.2746 | 1.36 | 0.03828 | ~4.49 |
| 4 bits (16 levels) | 0.5675 | 7.67 | 0.00000 | 4.00 |

**Nominal recommendation:** **4b** (meets the robustness target under the assumed variability/noise; 5b exceeds the SER target without additional calibration/ECC).

### 1.3 Spatial variability sweep (`outputs/p3_variability_sweep.csv`)
| $\sigma_{spatial}$ (rad) | SER 5b | SER 4b | Eff. bits 5b | Eff. bits 4b |
|---:|---:|---:|---:|---:|
| 0.00 | 0.0166 | 0.00000 | 4.786 | 4.000 |
| 0.02 | 0.0226 | 0.00000 | 4.625 | 4.000 |
| 0.03 | 0.0383 | 0.00000 | 4.488 | 4.000 |
| 0.04 | 0.0686 | 0.00000 | 4.243 | 4.000 |
| 0.06 | 0.1379 | 0.00070 | 3.709 | 3.991 |

**Implication:** with higher variability, 4b keeps a wide margin; 5b requires reducing $\sigma$ (optical/ADC/thermal) and/or per-cell calibration + ECC.

## 2. M2 refresh (volatile VO₂)

From P2, the characteristic retention/hold of M2 is ~0.01 s (conceptual). Modeled policy (OMCC):

| Parameter | Value (example) |
|---|---:|
| Refresh rate | 100 Hz |
| Refreshes per 1 ms window | 0.1 |
| Estimated time overhead | ~0.20% |
| Estimated energy per window (1 ms, 10⁶ active cells) | ~0.05 µJ |
| Policy | Background, batched, OMCC-scheduled refresh, prioritizing compute windows |

## 3. System integration (P3)

**Simulation:** `simulate_opgpu_system.py` (config `OPGPU-TPU128-OMCC-P3-4b`)  
**Results:** `outputs/opgpu_system_sim_report.md`

P3 profile (robust 4b + M2 refresh + moderate RAS, persistent weights in M1):

| Workload | Latency (ms) | Effective TOPS | Energy (µJ) | Bottleneck |
|---|---:|---:|---:|---|
| GEMM_1024 | 0.0401 | 53.55 | 558.41 | input_transfer |
| Conv_infer_batch1 | 0.0075 | 160.01 | 293.68 | output_transfer |
| Attention_block | 0.0128 | 41.81 | 143.92 | input_transfer |
| GEMV_4k (no persistence) | 0.5215 | 0.064 | 276.73 | weight_transfer |

**Reading:** 4b mode reduces effective density but improves robustness against variability; the M2 refresh cost is small with OMCC scheduling. Throughput stays in the same order as P2-RAS for high-reuse workloads, with a better integrity margin.

## 4. Assumptions and next steps
- Variability modeled as a Gaussian per-cell offset + noise/drift; the effective-bits proxy is conservative (not channel capacity).
- VO₂ refresh rates/energy are conceptual and depend on the device and thermal/optical bias.
- **Next steps:** per-cell/tile calibration (offset maps), ECC/multilevel coding, real characterization of VO₂ retention/refresh, and dynamic selection of 4b/5b mode per SNR profile.
