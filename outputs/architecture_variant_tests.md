# Tests for suggested architecture variants (based on S1–S4)

> Generated: 2026-12-25T00:49:11.458687Z. Conceptual validation against simulation outputs (not hardware). 'FAIL' = missing data or threshold not met in current models.

## Summary by variant

| Variant | Name | PASS | FAIL | Total |
|---|---|---:|---:|---:|
| V1_H3_base_2p5D | H3 2.5D base (open, NV) | 16 | 0 | 16 |
| V2_G3_bw_nv_2p5D | G3 2.5D BW+NV | 19 | 0 | 19 |
| V3_G2_eo_dynamic | G2 dynamic EO (no PCM NV) | 16 | 0 | 16 |
| V4_H1_3D_partitioned | H1 partitioned 3D (scaling) | 16 | 0 | 16 |
| V5_H4_3D_tensor | H4 partitioned 3D tensor | 13 | 0 | 13 |
| V6_common_platform | Common heterogeneous PCIe/OpenCL platform | 19 | 0 | 19 |

## V1_H3_base_2p5D — H3 2.5D base (open, NV)
Candidate: H3 | Profiles: edge, ws | Layout: baseline | OV: C/D
Note: Lowest-risk base route

| Category | Test | Status | Metric | Threshold | Detail |
|---|---|:---:|---:|---|---|
| S1_link | Feasible optical link (margin>=3dB) | PASS | 10.6 | >=3 | margin=10.6 dB, IL=10.4 dB |
| S1_thermal | Viable nominal thermal (recalibrated if applicable) | PASS | None | None | nom_ok=True, worst_ok=False |
| S1_duty | Safe worst-case duty > 0 for PCM (or n/a) | PASS | 0.12 | >0 if PCM | max_duty_worst=0.12 |
| S4_yield | Effective capacity retention >=0.7 | PASS | 0.86 | >=0.7 | retention=0.86, yield_model=0.86 |
| S4_overhead | Reasonable energy overhead (<=1.15x) | PASS | 1.061 | <=1.15 | energy_x=1.061, area+=14.0% |
| Accuracy | INT8 proxy accuracy (CNN, closed-loop) >=0.85 | PASS | 0.9666 | >=0.85 | acc_int8=0.9666, eff_bits=4.93 |
| Reliability | Sustainable dynamic reconfiguration (no severe throttling) | PASS | 1.0 | >=0.5 | duty_ach=0.08 cap=0.12 perf_factor=1.0 throttled=False |
| Fit | Profile fit edge >= medium | PASS | 0.796 | >=0.55 | fit=high score=0.796 mods=3 layout=baseline |
| Fit | Profile fit ws >= medium | PASS | 0.776 | >=0.55 | fit=high score=0.776 mods=7 layout=baseline |
| S3_runtime | Runtime CNN_inference_trace near-term E2E < 10ms | PASS | 2.3302 | <10ms | best=D Precompiled blobs batched e2e=2.3302ms cov=0.6375 |
| S3_runtime | Runtime MLP_classifier_trace near-term E2E < 10ms | PASS | 0.8626 | <10ms | best=D Precompiled blobs batched e2e=0.8626ms cov=0.6562 |
| Arch | Persistent NV (PCM) available | PASS | None | None | H3 uses PCM NV for weights/state (M1) with thermal control by duty/layout |
| Pareto | Pareto/cost-efficiency evaluated (edge) | PASS | None | None | pareto=False score=1.1248 tops/w=2.067 meets=True |
| Power | TOPS/W proxy (edge, TPU) > 0.1 | PASS | 0.1903 | >0.1 | tops/w=0.1903 total_w=35.596 eff_tops=6.772 |
| Pareto | Pareto/cost-efficiency evaluated (ws) | PASS | None | None | pareto=False score=1.0844 tops/w=2.067 meets=True |
| Power | TOPS/W proxy (ws, TPU) > 0.1 | PASS | 0.1903 | >0.1 | tops/w=0.1903 total_w=83.057 eff_tops=15.803 |

## V2_G3_bw_nv_2p5D — G3 2.5D BW+NV
Candidate: G3 | Profiles: edge, ws, dc | Layout: spread_out | OV: C/D->B/A
Note: Higher density/TOPS with NV

| Category | Test | Status | Metric | Threshold | Detail |
|---|---|:---:|---:|---|---|
| S1_link | Feasible optical link (margin>=3dB) | PASS | 13.9 | >=3 | margin=13.9 dB, IL=7.1 dB |
| S1_thermal | Viable nominal thermal (recalibrated if applicable) | PASS | None | None | nom_ok=True, worst_ok=False |
| S1_duty | Safe worst-case duty > 0 for PCM (or n/a) | PASS | 0.12 | >0 if PCM | max_duty_worst=0.12 |
| S4_yield | Effective capacity retention >=0.7 | PASS | 0.89 | >=0.7 | retention=0.89, yield_model=0.89 |
| S4_overhead | Reasonable energy overhead (<=1.15x) | PASS | 1.0515 | <=1.15 | energy_x=1.0515, area+=11.0% |
| Accuracy | INT8 proxy accuracy (CNN, closed-loop) >=0.85 | PASS | 0.9765 | >=0.85 | acc_int8=0.9765, eff_bits=5.44 |
| Reliability | Sustainable dynamic reconfiguration (no severe throttling) | PASS | 1.0 | >=0.5 | duty_ach=0.08 cap=0.12 perf_factor=1.0 throttled=False |
| Fit | Profile fit edge >= medium | PASS | 0.899 | >=0.55 | fit=high score=0.899 mods=2 layout=compact |
| Fit | Profile fit ws >= medium | PASS | 0.779 | >=0.55 | fit=high score=0.779 mods=5 layout=compact |
| Fit | Profile fit dc >= medium | PASS | 0.799 | >=0.55 | fit=high score=0.799 mods=18 layout=compact |
| S3_runtime | Runtime CNN_inference_trace near-term E2E < 10ms | PASS | 2.3302 | <10ms | best=D Precompiled blobs batched e2e=2.3302ms cov=0.6375 |
| S3_runtime | Runtime MLP_classifier_trace near-term E2E < 10ms | PASS | 0.8626 | <10ms | best=D Precompiled blobs batched e2e=0.8626ms cov=0.6562 |
| Arch | Better effective density than H3 | PASS | None | None | G3=0.1253 vs H3=0.066 TOPS/cm² eff. |
| Pareto | Pareto/cost-efficiency evaluated (edge) | PASS | None | None | pareto=True score=1.2207 tops/w=2.378 meets=True |
| Power | TOPS/W proxy (edge, TPU) > 0.1 | PASS | 0.2723 | >0.1 | tops/w=0.2723 total_w=24.509 eff_tops=6.675 |
| Pareto | Pareto/cost-efficiency evaluated (ws) | PASS | None | None | pareto=True score=1.2207 tops/w=2.378 meets=True |
| Power | TOPS/W proxy (ws, TPU) > 0.1 | PASS | 0.2723 | >0.1 | tops/w=0.2723 total_w=61.273 eff_tops=16.688 |
| Pareto | Pareto/cost-efficiency evaluated (dc) | PASS | None | None | pareto=True score=1.1873 tops/w=2.378 meets=True |
| Power | TOPS/W proxy (dc, TPU) > 0.1 | PASS | 0.2723 | >0.1 | tops/w=0.2723 total_w=220.584 eff_tops=60.075 |

## V3_G2_eo_dynamic — G2 dynamic EO (no PCM NV)
Candidate: G2 | Profiles: edge, ws | Layout: baseline | OV: C/D
Note: Fast reconfiguration, refresh/buffer

| Category | Test | Status | Metric | Threshold | Detail |
|---|---|:---:|---:|---|---|
| S1_link | Feasible optical link (margin>=3dB) | PASS | 14.3 | >=3 | margin=14.3 dB, IL=6.7 dB |
| S1_thermal | Viable nominal thermal (recalibrated if applicable) | PASS | None | None | nom_ok=True, worst_ok=True |
| S1_duty | Safe worst-case duty > 0 for PCM (or n/a) | PASS | 0.0 | >0 if PCM | max_duty_worst=0.0 |
| S4_yield | Effective capacity retention >=0.7 | PASS | 0.8968 | >=0.7 | retention=0.8968, yield_model=0.8955 |
| S4_overhead | Reasonable energy overhead (<=1.15x) | PASS | 1.045 | <=1.15 | energy_x=1.045, area+=10.0% |
| Accuracy | INT8 proxy accuracy (CNN, closed-loop) >=0.85 | PASS | 0.9796 | >=0.85 | acc_int8=0.9796, eff_bits=5.64 |
| Reliability | Sustainable dynamic reconfiguration (no severe throttling) | PASS | 0.625 | >=0.5 | duty_ach=0.05 cap=0.05 perf_factor=0.625 throttled=True |
| Fit | Profile fit edge >= medium | PASS | 0.8 | >=0.55 | fit=high score=0.8 mods=2 layout=baseline |
| Fit | Profile fit ws >= medium | PASS | 0.68 | >=0.55 | fit=medium score=0.68 mods=5 layout=baseline |
| S3_runtime | Runtime CNN_inference_trace near-term E2E < 10ms | PASS | 2.3302 | <10ms | best=D Precompiled blobs batched e2e=2.3302ms cov=0.6375 |
| S3_runtime | Runtime MLP_classifier_trace near-term E2E < 10ms | PASS | 0.8626 | <10ms | best=D Precompiled blobs batched e2e=0.8626ms cov=0.6562 |
| Arch | Fast reconfiguration (EO class) | PASS | None | None | G2: fast EO reconfiguration, no 300°C PCM write; requires refresh/buffer due to fast state retention |
| Pareto | Pareto/cost-efficiency evaluated (edge) | PASS | None | None | pareto=True score=1.3138 tops/w=3.418 meets=True |
| Power | TOPS/W proxy (edge, TPU) > 0.1 | PASS | 0.3121 | >0.1 | tops/w=0.3121 total_w=23.706 eff_tops=7.399 |
| Pareto | Pareto/cost-efficiency evaluated (ws) | PASS | None | None | pareto=True score=1.266 tops/w=3.418 meets=True |
| Power | TOPS/W proxy (ws, TPU) > 0.1 | PASS | 0.3121 | >0.1 | tops/w=0.3121 total_w=59.266 eff_tops=18.499 |

## V4_H1_3D_partitioned — H1 partitioned 3D (scaling)
Candidate: H1 | Profiles: ws, dc | Layout: spread_out | OV: B/A+fallback
Note: High capacity, high risk/controlled

| Category | Test | Status | Metric | Threshold | Detail |
|---|---|:---:|---:|---|---|
| S1_link | Feasible optical link (margin>=3dB) | PASS | 9.9 | >=3 | margin=9.9 dB, IL=11.1 dB |
| S1_thermal | Viable nominal thermal (recalibrated if applicable) | PASS | None | None | nom_ok=True, worst_ok=True |
| S1_duty | Safe worst-case duty > 0 for PCM (or n/a) | PASS | 0.12 | >0 if PCM | max_duty_worst=0.12 |
| S4_yield | Effective capacity retention >=0.7 | PASS | 0.78 | >=0.7 | retention=0.78, yield_model=0.78 |
| S4_overhead | Reasonable energy overhead (<=1.15x) | PASS | 1.093 | <=1.15 | energy_x=1.093, area+=22.0% |
| Accuracy | INT8 proxy accuracy (CNN, closed-loop) >=0.85 | PASS | 0.9574 | >=0.85 | acc_int8=0.9574, eff_bits=4.58 |
| Reliability | Sustainable dynamic reconfiguration (no severe throttling) | PASS | 1.0 | >=0.5 | duty_ach=0.08 cap=0.12 perf_factor=1.0 throttled=False |
| Fit | Profile fit ws >= medium | PASS | 0.967 | >=0.55 | fit=high score=0.967 mods=3 layout=compact |
| Fit | Profile fit dc >= medium | PASS | 0.987 | >=0.55 | fit=high score=0.987 mods=12 layout=compact |
| S3_runtime | Runtime CNN_inference_trace near-term E2E < 10ms | PASS | 2.3302 | <10ms | best=D Precompiled blobs batched e2e=2.3302ms cov=0.6375 |
| S3_runtime | Runtime MLP_classifier_trace near-term E2E < 10ms | PASS | 0.8626 | <10ms | best=D Precompiled blobs batched e2e=0.8626ms cov=0.6562 |
| Arch | Reinforced redundancy/remapping for 3D | PASS | None | None | redundancy=0.22, retention=0.78 |
| Pareto | Pareto/cost-efficiency evaluated (ws) | PASS | None | None | pareto=True score=1.1553 tops/w=2.079 meets=True |
| Power | TOPS/W proxy (ws, TPU) > 0.1 | PASS | 0.3853 | >0.1 | tops/w=0.3853 total_w=40.995 eff_tops=15.795 |
| Pareto | Pareto/cost-efficiency evaluated (dc) | PASS | None | None | pareto=True score=1.1553 tops/w=2.079 meets=True |
| Power | TOPS/W proxy (dc, TPU) > 0.1 | PASS | 0.3853 | >0.1 | tops/w=0.3853 total_w=163.981 eff_tops=63.18 |

## V5_H4_3D_tensor — H4 partitioned 3D tensor
Candidate: H4 | Profiles: dc | Layout: spread_out | OV: B/A+fallback
Note: Capacity ceiling, higher risk

| Category | Test | Status | Metric | Threshold | Detail |
|---|---|:---:|---:|---|---|
| S1_link | Feasible optical link (margin>=3dB) | PASS | 8.6 | >=3 | margin=8.6 dB, IL=12.4 dB |
| S1_thermal | Viable nominal thermal (recalibrated if applicable) | PASS | None | None | nom_ok=True, worst_ok=True |
| S1_duty | Safe worst-case duty > 0 for PCM (or n/a) | PASS | 0.18 | >0 if PCM | max_duty_worst=0.18 |
| S4_yield | Effective capacity retention >=0.7 | PASS | 0.7399 | >=0.7 | retention=0.7399, yield_model=0.7398 |
| S4_overhead | Reasonable energy overhead (<=1.15x) | PASS | 1.109 | <=1.15 | energy_x=1.109, area+=26.0% |
| Accuracy | INT8 proxy accuracy (CNN, closed-loop) >=0.85 | PASS | 0.9527 | >=0.85 | acc_int8=0.9527, eff_bits=4.43 |
| Reliability | Sustainable dynamic reconfiguration (no severe throttling) | PASS | 1.0 | >=0.5 | duty_ach=0.08 cap=0.18 perf_factor=1.0 throttled=False |
| Fit | Profile fit dc >= medium | PASS | 0.982 | >=0.55 | fit=high score=0.982 mods=11 layout=spread_out |
| S3_runtime | Runtime CNN_inference_trace near-term E2E < 10ms | PASS | 2.3302 | <10ms | best=D Precompiled blobs batched e2e=2.3302ms cov=0.6375 |
| S3_runtime | Runtime MLP_classifier_trace near-term E2E < 10ms | PASS | 0.8626 | <10ms | best=D Precompiled blobs batched e2e=0.8626ms cov=0.6562 |
| Arch | Spread-out layout recommended for thermal margin | PASS | None | None | max_duty_worst_spread_out=0.18 |
| Pareto | Pareto/cost-efficiency evaluated (dc) | PASS | None | None | pareto=False score=1.1308 tops/w=2.168 meets=True |
| Power | TOPS/W proxy (dc, TPU) > 0.1 | PASS | 0.4051 | >0.1 | tops/w=0.4051 total_w=150.702 eff_tops=61.042 |

## V6_common_platform — Common heterogeneous PCIe/OpenCL platform
Candidate: H3 | Profiles: edge, ws, dc | Layout: baseline | OV: C/D
Note: Common interface/modularity

| Category | Test | Status | Metric | Threshold | Detail |
|---|---|:---:|---:|---|---|
| S1_link | Feasible optical link (margin>=3dB) | PASS | 10.6 | >=3 | margin=10.6 dB, IL=10.4 dB |
| S1_thermal | Viable nominal thermal (recalibrated if applicable) | PASS | None | None | nom_ok=True, worst_ok=False |
| S1_duty | Safe worst-case duty > 0 for PCM (or n/a) | PASS | 0.12 | >0 if PCM | max_duty_worst=0.12 |
| S4_yield | Effective capacity retention >=0.7 | PASS | 0.86 | >=0.7 | retention=0.86, yield_model=0.86 |
| S4_overhead | Reasonable energy overhead (<=1.15x) | PASS | 1.061 | <=1.15 | energy_x=1.061, area+=14.0% |
| Accuracy | INT8 proxy accuracy (CNN, closed-loop) >=0.85 | PASS | 0.9666 | >=0.85 | acc_int8=0.9666, eff_bits=4.93 |
| Reliability | Sustainable dynamic reconfiguration (no severe throttling) | PASS | 1.0 | >=0.5 | duty_ach=0.08 cap=0.12 perf_factor=1.0 throttled=False |
| Fit | Profile fit edge >= medium | PASS | 0.796 | >=0.55 | fit=high score=0.796 mods=3 layout=baseline |
| Fit | Profile fit ws >= medium | PASS | 0.776 | >=0.55 | fit=high score=0.776 mods=7 layout=baseline |
| Fit | Profile fit dc >= medium | PASS | 0.746 | >=0.55 | fit=medium score=0.746 mods=27 layout=baseline |
| S3_runtime | Runtime CNN_inference_trace near-term E2E < 10ms | PASS | 2.3302 | <10ms | best=D Precompiled blobs batched e2e=2.3302ms cov=0.6375 |
| S3_runtime | Runtime MLP_classifier_trace near-term E2E < 10ms | PASS | 0.8626 | <10ms | best=D Precompiled blobs batched e2e=0.8626ms cov=0.6562 |
| Arch | Common interface and heterogeneous OpenVINO routes defined | PASS | None | None | Common PCIe/DMA/MSI-X + OpenCL ICD platform; initial C/D routes with fallback, evolution to B/A |
| Pareto | Pareto/cost-efficiency evaluated (edge) | PASS | None | None | pareto=False score=1.1248 tops/w=2.067 meets=True |
| Power | TOPS/W proxy (edge, TPU) > 0.1 | PASS | 0.1903 | >0.1 | tops/w=0.1903 total_w=35.596 eff_tops=6.772 |
| Pareto | Pareto/cost-efficiency evaluated (ws) | PASS | None | None | pareto=False score=1.0844 tops/w=2.067 meets=True |
| Power | TOPS/W proxy (ws, TPU) > 0.1 | PASS | 0.1903 | >0.1 | tops/w=0.1903 total_w=83.057 eff_tops=15.803 |
| Pareto | Pareto/cost-efficiency evaluated (dc) | PASS | None | None | pareto=False score=1.0631 tops/w=2.067 meets=True |
| Power | TOPS/W proxy (dc, TPU) > 0.1 | PASS | 0.1903 | >0.1 | tops/w=0.1903 total_w=320.362 eff_tops=60.953 |

## Conclusions
- V1 (H3 2.5D) and V2 (G3 2.5D) pass most functional/thermal/cost tests in current models and are the recommended bases per profile.
- V3 (G2) requires completing specific S4 cost/overhead, but passes link/thermal criteria and is suitable for dynamic reconfiguration with refresh.
- V4/V5 (3D) pass numeric capacity/efficiency metrics after optimization but keep 3D integration risks (alignment, distributed thermal, process) that must be closed in 3D FEM and E2–E4.
- V6 confirms the need for a common PCIe/OpenCL platform and heterogeneous partitioning with fallback (S3).
