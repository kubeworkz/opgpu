# OpenCL compatibility — OPGPU v0.8 (concept)

> Goal: let the optical cores/cells and the PCIe/transducer port be exposed to a host as an accelerator device compatible with the **OpenCL** execution and memory model (nominative use; conformance requires passing the CTS and meeting the specification). This document defines the architectural mapping and the hardware/software contract.  
> **Public domain (stated goal):** free use for everyone; published as **prior art/defensive disclosure** (see `../PUBLIC_DOMAIN_DEDICATION.md`; no absolute guarantee).  
> **v0.8 update:** see [`pcie-bridge-opencl-openvino.md`](pcie-bridge-opencl-openvino.md) for the edge electronics design (PCIe EP/DMA/BAR/CSRs, E/O-O/E chain, power/SI-PI/thermal), software stack (KMD/ICD/compiler), and **OpenVINO compatibility path** (native plugin, via OpenCL backend, heterogeneous/fallback). See [`current-strategies-schematics-and-instructions.md`](current-strategies-schematics-and-instructions.md) for interchangeable modules/candidates.

## 1. OpenCL platform model mapped to hardware

| OpenCL concept | Mapping in OPGPU |
|---|---|
| **Platform / Device** | PCIe card with E/O bridge and photonic plane. Exposed as a single accelerator-type device (with optical compute and memory capabilities). |
| **Compute Unit (CU)** | Optical compute block (tile): MVM/crossbar submesh + local optical memory banks + associated routing network. A device integrates $N_{CU}$ addressable tiles. |
| **Processing Element (PE)** | Active optical cell/voxel inside a tile (Sb₂S₃ weight element, VO₂ gate/latch, or compute cell in the mesh). A work-item runs on one or a group of PEs depending on the kernel. |
| **Work-item / Work-group** | A work-item corresponds to an elementary operation (e.g. a MAC or an activation) assigned to PEs; a work-group is assigned to one or more CUs with shared access to local optical memory (M2/M3). |
| **Command Queue** | Command queue in host/edge memory, consumed by the edge Command Processor (CP) via DMA/doorbell; commands are translated into optical pulse/configuration sequences. |
| **Kernel** | Program compiled to an **optical microprogram**: (a) path/mask configuration (M0, spiropyran), (b) weight map (M1, Sb₂S₃), (c) temporal sequence of injection, switching, and readout. |
| **Event** | Completion signaling: MSI-X interrupt from the edge when the photodetector/ADC validates the result or when the CP marks a command complete. |

## 2. OpenCL memory model ↔ optical hierarchy

| OpenCL memory | Physical mapping | Material/mechanism | Characteristics |
|---|---|---|---|
| **Global** | Addressable non-volatile optical memory bank + staging buffers at the edge (transit only) | M1: Sb₂S₃ (weights/constants/persistent tensors), addressed by optical network | Large capacity, relatively high latency, accessible by all CUs; persistent between kernels |
| **Constant** | M1 region programmed as read-only during execution | Sb₂S₃ (fixed state) | Cacheable in per-CU optical configuration registers |
| **Local** | Working memory shared by a work-group within a CU/tile | M2: VO₂ (volatile latches/buffers) + M3 (delay/trim lines, azobenzene) | Low latency, synchronization by optical barriers/timing |
| **Private** | Optical registers/latches per PE or per execution lane | VO₂ (bistables) and local phase/intensity state in the cell | Work-item scope, not externally visible |
| **Host** | Host system memory | Host DDR, accessed by DMA over PCIe | Explicit transfers (buffers) or SVM mapping depending on implementation |

**Coherence:** the base model is **explicit memory** (host↔global copies, local/global barriers). Consistency between optical state and electronic reads is guaranteed by commit points: a result is visible to the host only after O/E conversion and completed-event signaling.

## 3. PCIe interface and communication protocol

### 3.1 Edge components (minimum electronics)
- **PCIe Endpoint/PHY:** Gen4/5 x16 link (target) with DMA, BARs, and MSI/MSI-X support.
- **Command Processor (CP):** microcontroller/RTL that parses OpenCL queues (AQL/compatible own descriptor ring) and issues micro-orders.
- **DMA engine:** reads/writes buffers, descriptors, and completion records in host memory.
- **Transduction bridge (E/O and O/E):** converts data descriptors into optical streams and optical results into DMA words/events.
- **Optical micro-sequencer:** translates micro-orders into pulse trains per channel ($\lambda_s$, 650/800/365/450/520 nm), timing, and path selection.

### 3.2 Exposed spaces (BAR/MMIO)
| Region | Function |
|---|---|
| **BAR0 (Control/Status)** | Registers: queue doorbells, head/tail pointers, device status, identification, capabilities, interrupts, clock/power/thermal control. |
| **BAR1 (Window memory / apertures)** | Access window to addressable optical memory (M0/M1/M2) through read/write operations translated into optical transactions (for debugging and configuration). |
| **BAR2 (optional, fast doorbells)** | Low-latency submit registers for small kernels. |

### 3.3 Execution flow (Command → Optical → Completion)
1. **Enqueue:** the runtime/driver writes a command descriptor (transfer, M1 weight programming, kernel launch, barrier) into the queue in host memory and updates the doorbell (MMIO).
2. **Capture:** the CP fetches the descriptor by DMA and validates it.
3. **Configuration:** M0 (masks/paths, spiropyran) and, if applicable, M1 (weights/kernels, Sb₂S₃) are programmed by control pulses.
4. **Execution:** input data is injected as modulated $\lambda_s$; the optical mesh performs the compute; partial results are retained in M2/M3 per the microprogram.
5. **Readout:** photodetectors + TIA + ADC convert the output; the CP writes the result to the host buffer by DMA.
6. **Signaling:** a completion record and an MSI-X interrupt/OpenCL event are generated.

```text
Host (OpenCL Runtime/Driver)
  | 1) writes buffer + descriptor to RAM       4) reads result / event
  v                                                ^
[PCIe fabric] <---- DMA R/W ----> [BAR/MMIO doorbell/CSRs]
                                        |
                                        v
                              [Command Processor + DMA]
                                        |
                                        v
                         [Micro-sequencer / E-O bridge]
                           |      |       |       |
                        λs(data) 650nm  800nm  365/450/520
                           |      |       |       |
                           v      v       v       v
                    [Photonic plane: M0/M1/M2/M3 + MVM cores + VO2 routing]
                                        |
                                    O/E readout
                                        v
                              [Completion + MSI-X]
```

## 4. Kernel compilation and mapping

- **Frontend:** Clang/LLVM for OpenCL C/SPIR-V (use of the standard ecosystem; conformance is not claimed).
- **OPGPU backend (conceptual):**
  1. **Analysis:** extracts linear operations (GEMM/GEMV, convolutions expressible as im2col+GEMM), reductions, and pointwise operations.
  2. **Partitioning:** assigns tiles (CUs) and partitions tensors into blocks that fit in M1/M2.
  3. **Placement and routing:** maps weights to Sb₂S₃ cells and paths to VO₂ switches/spiropyran masks.
  4. **Pulse plan:** generates the temporal sequence (programming, compute, readout) respecting thermal/spectral constraints.
  5. **Packaging:** produces a device binary with metadata (M1/M2 usage, work-group size, estimated latency).
- **Model constraints:** arbitrary nonlinear operations are implemented as (a) optical threshold/VO₂ approximations where viable, (b) LUTs in M1, or (c) fallback at the edge/host; the compiler must declare the host/device partition.

## 5. Device extensions and capabilities

- Types: preferred support for `float16`/`bfloat16` and quantized integer formats (INT8/INT4) matching the effective analog precision of the cell.
- Atomics/barriers: work-group barriers implemented by temporal synchronization and M2 latches; global atomics through serialization in the CP or reserved regions.
- Profile: exposed metrics (tile utilization, pulse energy, temperature, readout errors) via device queries.
- **Limitations:** analog precision depends on noise/drift; no cycle-by-cycle determinism identical to digital; "OpenCL compatibility" here refers to the programming/interface model and requires a specific runtime/driver layer.
