# S3 — PCIe/E2E, queues/DMA, and OpenVINO compatibility/partition (conceptual)

> Functional model for S3 planning. Not measurements; validate with FPGA bring-up, driver traces, and real graphs.

## Estimated E2E latency (µs)

| PCIe | Workload | H2D (µs) | Compute (µs) | D2H (µs) | Fixed (µs) | Overlap (µs) | Total (µs) | Total (ms) |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Gen3 x8 | GEMM_small | 81.92 | 100.0 | 20.48 | 6.0 | 0.0 | 208.4 | 0.2084 |
| Gen3 x8 | GEMM_large | 5242.88 | 10000.0 | 1310.72 | 6.0 | 1966.08 | 14593.52 | 14.5935 |
| Gen3 x8 | Conv_tile | 655.36 | 2500.0 | 327.68 | 6.0 | 0.0 | 3489.04 | 3.489 |
| Gen3 x8 | Attention_block_proxy | 2621.44 | 6000.0 | 655.36 | 6.0 | 983.04 | 8299.76 | 8.2998 |
| Gen3 x8 | Batched_inference_8 | 1310.72 | 4000.0 | 163.84 | 6.0 | 442.368 | 5038.192 | 5.0382 |
| Gen4 x8 | GEMM_small | 39.961 | 100.0 | 9.99 | 6.0 | 0.0 | 155.951 | 0.156 |
| Gen4 x8 | GEMM_large | 2557.502 | 10000.0 | 639.376 | 6.0 | 959.063 | 12243.815 | 12.2438 |
| Gen4 x8 | Conv_tile | 319.688 | 2500.0 | 159.844 | 6.0 | 0.0 | 2985.532 | 2.9855 |
| Gen4 x8 | Attention_block_proxy | 1278.751 | 6000.0 | 319.688 | 6.0 | 479.532 | 7124.907 | 7.1249 |
| Gen4 x8 | Batched_inference_8 | 639.376 | 4000.0 | 79.922 | 6.0 | 215.789 | 4509.508 | 4.5095 |
| Gen4 x16 | GEMM_small | 19.74 | 100.0 | 4.935 | 6.0 | 0.0 | 130.675 | 0.1307 |
| Gen4 x16 | GEMM_large | 1263.345 | 10000.0 | 315.836 | 6.0 | 473.754 | 11111.427 | 11.1114 |
| Gen4 x16 | Conv_tile | 157.918 | 2500.0 | 78.959 | 6.0 | 0.0 | 2742.877 | 2.7429 |
| Gen4 x16 | Attention_block_proxy | 631.672 | 6000.0 | 157.918 | 6.0 | 236.877 | 6558.713 | 6.5587 |
| Gen4 x16 | Batched_inference_8 | 315.836 | 4000.0 | 39.48 | 6.0 | 106.595 | 4254.721 | 4.2547 |
| Gen5 x16 | GEMM_small | 9.752 | 100.0 | 2.438 | 6.0 | 0.0 | 118.19 | 0.1182 |
| Gen5 x16 | GEMM_large | 624.152 | 10000.0 | 156.038 | 6.0 | 234.057 | 10552.133 | 10.5521 |
| Gen5 x16 | Conv_tile | 78.019 | 2500.0 | 39.01 | 6.0 | 0.0 | 2623.029 | 2.623 |
| Gen5 x16 | Attention_block_proxy | 312.076 | 6000.0 | 78.019 | 6.0 | 117.029 | 6279.067 | 6.2791 |
| Gen5 x16 | Batched_inference_8 | 156.038 | 4000.0 | 19.505 | 6.0 | 52.663 | 4128.88 | 4.1289 |

## Queue/DMA contention (Gen4 x8, conceptual)

| Scenario | Workload | Queue depth | Concurrency | DMA | MSI-X | Util. | Eff. service (ms) | Queue wait (ms) | E2E est. (ms) | Rel. throughput |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| single_stream | GEMM_small | 1 | 1 | 1 | 1 | 0.45 | 0.156 | 0.0638 | 0.2198 | 0.7097 |
| single_stream | GEMM_large | 1 | 1 | 1 | 1 | 0.47 | 12.244 | 5.4289 | 17.6729 | 0.6928 |
| single_stream | Conv_tile | 1 | 1 | 1 | 1 | 0.45 | 2.986 | 1.2215 | 4.2075 | 0.7097 |
| single_stream | Attention_block_proxy | 1 | 1 | 1 | 1 | 0.47 | 7.125 | 3.1592 | 10.2842 | 0.6928 |
| single_stream | Batched_inference_8 | 1 | 1 | 1 | 1 | 0.45 | 4.51 | 1.845 | 6.355 | 0.7097 |
| pipelined_stream | GEMM_small | 8 | 2 | 2 | 2 | 0.53 | 0.162 | 0.1096 | 0.2584 | 0.6036 |
| pipelined_stream | GEMM_large | 8 | 2 | 2 | 2 | 0.55 | 12.7142 | 9.3237 | 20.919 | 0.5853 |
| pipelined_stream | Conv_tile | 8 | 2 | 2 | 2 | 0.53 | 3.1007 | 2.0979 | 4.9468 | 0.6036 |
| pipelined_stream | Attention_block_proxy | 8 | 2 | 2 | 2 | 0.55 | 7.3986 | 5.4256 | 12.1732 | 0.5853 |
| pipelined_stream | Batched_inference_8 | 8 | 2 | 2 | 2 | 0.53 | 4.6832 | 3.1686 | 7.4716 | 0.6036 |
| batched_inference | GEMM_small | 16 | 4 | 2 | 4 | 0.69 | 0.2072 | 0.3689 | 0.5318 | 0.2933 |
| batched_inference | GEMM_large | 16 | 4 | 2 | 4 | 0.71 | 16.26 | 31.8472 | 44.2856 | 0.2765 |
| batched_inference | Conv_tile | 16 | 4 | 2 | 4 | 0.69 | 3.9654 | 7.061 | 10.1791 | 0.2933 |
| batched_inference | Attention_block_proxy | 16 | 4 | 2 | 4 | 0.71 | 9.462 | 18.5325 | 25.7706 | 0.2765 |
| batched_inference | Batched_inference_8 | 16 | 4 | 2 | 4 | 0.69 | 5.9893 | 10.6648 | 15.3743 | 0.2933 |
| multi_tenant | GEMM_small | 32 | 8 | 4 | 4 | 0.98 | 0.2489 | 14.638 | 13.1303 | 0.0119 |
| multi_tenant | GEMM_large | 32 | 8 | 4 | 4 | 0.98 | 19.539 | 1148.8917 | 1030.5637 | 0.0119 |
| multi_tenant | Conv_tile | 32 | 8 | 4 | 4 | 0.98 | 4.7651 | 280.1855 | 251.3283 | 0.0119 |
| multi_tenant | Attention_block_proxy | 32 | 8 | 4 | 4 | 0.98 | 11.3701 | 668.5604 | 599.7032 | 0.0119 |
| multi_tenant | Batched_inference_8 | 32 | 8 | 4 | 4 | 0.98 | 7.1971 | 423.187 | 379.6016 | 0.0119 |

## OpenVINO partition/coverage (representative graphs)

| Graph | Route | Offload coverage | Fallback | Relative perf. (proxy) | Accuracy risk | Recommended (S3) |
|---|---|---:|---:|---:|---|:---:|
| CNN_inference | A Native plugin (target: mature) | 0.8384 | 0.1616 | 0.9789 | low-medium | yes |
| CNN_inference | B OpenCL/ICD backend | 0.706 | 0.294 | 0.951 | medium | yes |
| CNN_inference | C Heterogeneous OPGPU+fallback | 0.6178 | 0.3822 | 0.9009 | medium | yes |
| CNN_inference | D Precompiled blobs | 0.6619 | 0.3381 | 0.9693 | medium | yes |
| Transformer_encoder_block | A Native plugin (target: mature) | 0.7363 | 0.2637 | 0.9656 | medium | yes |
| Transformer_encoder_block | B OpenCL/ICD backend | 0.62 | 0.38 | 0.9367 | medium | no |
| Transformer_encoder_block | C Heterogeneous OPGPU+fallback | 0.5425 | 0.4575 | 0.8814 | medium | yes |
| Transformer_encoder_block | D Precompiled blobs | 0.5813 | 0.4187 | 0.9619 | medium | yes |
| MLP_classifier | A Native plugin (target: mature) | 0.8645 | 0.1355 | 0.9823 | low-medium | yes |
| MLP_classifier | B OpenCL/ICD backend | 0.728 | 0.272 | 0.9547 | medium | yes |
| MLP_classifier | C Heterogeneous OPGPU+fallback | 0.637 | 0.363 | 0.9059 | medium | yes |
| MLP_classifier | D Precompiled blobs | 0.6825 | 0.3175 | 0.9711 | medium | yes |

## OpenVINO compatibility routes

| Route | Maturity | Target coverage | Precision | Dependency | Performance | Phase |
|---|---|---|---|---|---|---|
| A Native OpenVINO plugin | medium term | high (MatMul/Conv/FC subgraphs and target fusions) | calibrated INT8/FP16 + analog accuracy verification | stable runtime/driver and microprogram compiler | best (direct control, tiling/fusion) | S3→E3 evolution |
| B Via OpenVINO OpenCL backend (OPGPU ICD) | conditional | medium (what the OpenCL plugin generates and the OPGPU compiler supports) | formats supported by ICD + calibration | sufficiently compatible OpenCL Level 2 ICD | medium | after S3 Level 1→2 |
| C Heterogeneous (OPGPU + CPU/GPU fallback) | short term | partial on OPGPU, rest fallback | mixed; validate partition and accumulation | runtime and graph partitioning | partition-dependent | S3 initial demonstration |
| D Precompiled blobs/networks | short term | supported fixed topologies | per-model calibration | offline compilation toolchain | good in fixed cases | S3/E3 demos |

## Initial operator coverage (target)

| Operator | Priority | Status | Routes |
|---|---|---|---|
| MatMul/GEMM | P0 | direct target (optical core) | A/B/C/D |
| Convolution | P0 | via im2col+GEMM/tiling | A/B/C/D |
| FullyConnected | P0 | GEMM | A/B/C/D |
| Add/Mul (eltwise) | P1 | possible in optical/mixed domain | A/B/C |
| Activation (ReLU/GELU approx) | P1 | optical approx./LUT or edge/host | A/C |
| Softmax/LayerNorm | P1 | prefer fallback or mixed block | C (A future) |
| Attention (compound) | P2 | decomposition (MatMul+softmax+eltwise) | C/A |
| Quantize/Dequantize | P1 | at E/O-O/E boundary and runtime | A/B/C/D |

## S3 recommendations
- **Short term:** routes C/D for a functional demo (GEMM/Conv/MLP, CNN with fallback) with quantization/calibration and accuracy reporting.
- **Evolution:** route B (mature OpenCL ICD) and then A (native plugin) for higher coverage/fusion and less fallback in transformer/attention.
- **Queues/DMA:** use deep queues + batching + MSI-X coalescing and multiple DMA channels to sustain throughput; validate real contention on FPGA/driver.
- Define graph partitioning and accuracy metrics vs reference per operator/subgraph.
