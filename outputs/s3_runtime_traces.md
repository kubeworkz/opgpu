# S3 — Functional runtime simulation on traces (partitioning/fallback, queues, copies)

> Conceptual (no real driver/RTL traces). Extends S3 with operator sequences, A–D route partitioning, and queue/batching/DMA scheduling.

## Summary (best configs per trace)

| Trace | Horizon | Best route | Queue | Offload coverage | Fallback (ms) | E2E (ms) |
|---|---|---|---|---:|---:|---:|
| CNN_inference_trace | near_term | D Precompiled blobs | batched | 0.6375 | 1.0445 | 2.3302 |
| CNN_inference_trace | target | A Native plugin (target: mature) | batched | 0.8075 | 0.4263 | 2.0863 |
| MLP_classifier_trace | near_term | D Precompiled blobs | batched | 0.6562 | 0.3713 | 0.8626 |
| MLP_classifier_trace | target | A Native plugin (target: mature) | batched | 0.8313 | 0.1144 | 0.7564 |
| Transformer_block_trace | near_term | D Precompiled blobs | batched | 0.5 | 2.4503 | 3.9446 |
| Transformer_block_trace | target | A Native plugin (target: mature) | batched | 0.6333 | 1.8647 | 3.7297 |

## Reading
- CNN/MLP achieve lower E2E and higher effective coverage in C/D (near term) and even better in A/B; Transformer keeps a larger fallback fraction (softmax/norm/attention) and benefits from batching/pipelining.
- Deep queues + batching + coalescing reduce relative wait; H2D/D2H and fallback cost dominate when partitioning is incomplete.
- Validate with real OpenVINO graphs and FPGA/driver traces for real latencies and contention.
