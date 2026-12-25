# NPU and TPU extensions — OPGPU v0.8 (concept)

> This document extends the OPGPU architecture to operate as an **NPU** (inference/neural networks) and **TPU-like** (tensor/systolic acceleration in the optical domain), reusing the same photonic plane, optical memory hierarchy, and PCIe/OpenCL interface.  
> **Public domain (stated goal):** free use for everyone; published as **prior art/defensive disclosure** (see `../PUBLIC_DOMAIN_DEDICATION.md`; no absolute guarantee).

## 1. Common view: configuration modes

| Mode | Main goal | Dominant mapping | Key materials |
|---|---|---|---|
| **GPU (general)** | General linear algebra, parallel kernels | MVM/crossbar reconfigurable per work-group | Sb₂S₃ (weights), VO₂ (control), spiropyran (paths) |
| **NPU (inference)** | NN layers: conv/dense, activations, normalization, pooling, attention (blocks) | Specialized tiles with stationary weights and activation pipelines | Sb₂S₃ (persistent weights), VO₂ (threshold/activation, gating), azobenzene (calibration) |
| **TPU-like (tensor)** | High-performance GEMM/matmul, block accumulation | Optical systolic/weight-stationary array or block MVM with accumulation in M2 | Sb₂S₃ (matrices), VO₂ (partial buffers/latches), M3 (time alignment) |

Mode selection is a **microprogram configuration** (M0) and tensor partitioning, not a physical change of the chip.

## 2. NPU: neural network inference acceleration

### 2.1 Functional blocks
- **Dense/conv layer tiles:** MVM cores with weights in M1 (Sb₂S₃). Convolutions map as GEMM (optical/digital im2col at the edge) or by optical shift/delay (M3) for spatial reuse.
- **Nonlinear activation unit:** 
  - *Optical:* intensity-dependent transmission response and threshold switching via **VO₂** (insulator↔metal transition) configured in near-saturated operating regions; approximates ReLU/step and sigmoid functions piecewise.
  - *Edge hybrid:* for high-precision or unsupported activations, O/E conversion → LUT/ALU at the edge → E/O (fallback path declared by the compiler).
- **Quantization and formats:** weights/activations in INT8/INT4/FP16 (or analog scales discretized by Sb₂S₃ multilevel stages, $N_m$). Scale/zero-point parameters stored in M1 or edge registers.
- **Pooling and normalization:** pooling by switching/selection (VO₂/spiropyran) and optical reduction; normalization typically at the edge because it needs global statistics, with accumulator support in M2.
- **Operator fusion:** the compiler fuses sequences (e.g. GEMM + bias + activation) into a single microprogram to minimize O/E conversions and accesses.

### 2.2 Inference flow
1. Single (or infrequent) weight load to M1 (non-volatile).
2. Streaming of input activations via $\lambda_s$ (possible WDM for batches/channels).
3. Layer-by-layer execution pipelined through tiles, with partials in M2/M3.
4. Final O/E output to the host or to the next-stage buffer.

### 2.3 Target metrics (conceptual)
- High energy efficiency (pJ/MAC) by keeping weights stationary in Sb₂S₃ and minimizing electronic traffic.
- Deterministic latency per optical pipeline; throughput scalable by tile replication and WDM.

## 3. TPU-like: optical systolic tensor acceleration

### 3.1 Organization
- **Optical systolic array:** matrix of MAC cells where data flows time-synchronized (M3/delays + azobenzene for alignment) between adjacent cells, analogous to a systolic array but with optical wave propagation.
- **Weight-stationary:** a matrix (or block) of weights stays fixed in M1 (Sb₂S₃) while activation streams pass through the array; suitable for recurring GEMM with constant weights.
- **Output-stationary (alternative):** partial accumulators remain in M2 (VO₂) while weights/activations are injected sequentially.
- **Tiling:** large matrices are split into blocks; the CP orchestrates optical/electronic double buffering at the edge to overlap loading and compute.

### 3.2 Supported operations
- **GEMM / batched matmul:** primary core ($C = A\times B$).
- **Convolutions:** as GEMM or by direct spatial mapping in tiles.
- **Attention (blocks):** $QK^T$ and $AV$ as matmul sequences with softmax handling at the edge (or approximation), subject to precision.
- **Accumulation:** optical sum by coupling/interference and temporal accumulation in M2; final O/E reduction.

### 3.3 Precision and accumulation control
- Per-tile calibration (azobenzene) to equalize gains.
- Optional digital partial accumulation at the edge to mitigate noise in long sums (mixed mode).
- Block representation with rescaling (analogous to block quantization techniques).

## 4. Integration with OpenCL and the host

- **Unified device:** GPU/NPU/TPU are exposed as the same OpenCL device with **profiles/capabilities** (tensor kernels, supported formats, tile size, effective precision).
- **Queues:** independent compute (kernel) and transfer (DMA) queues, synchronized by events/barriers.
- **Sub-devices:** partitioning into tiles for concurrent execution of multiple inferences or kernels.
- **Runtime:** selects the mode (NPU/TPU) from the operator graph; reports partitions that need fallback to host/edge.

## 5. Logic schematic of an NPU/TPU tile

```text
                  (M0 control: paths/masks, spiropyran)
                                   |
        λs (activations/inputs) v
  [Injection + WDM] -> [M3/azobenzene buffers (alignment)] -> [MAC mesh/array]
                                                                |  ^  |
                                                     M1 weights |  | M2 partials
                                                     (Sb2S3)    |  (VO2)
                                                                |  |
                                                     [VO2 nonlinear unit]
                                                                |
                                                         [Output / O-E]
```

## 6. Design considerations
- **Weight reuse:** critical in NPU/TPU; favors non-volatile Sb₂S₃ to minimize reprogramming (high energy/time cost at 300 °C or 650 nm pulses).
- **Thermal management:** sustained VO₂ operation (68 °C) and occasional Sb₂S₃ writes require isolation and pulse planning.
- **Verification:** compare outputs against a digital reference (tolerances for quantization/analog noise) in the simulator and in bring-up tests.
