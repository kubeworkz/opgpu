# OPGPU PCIe 5.0 Transceiver — Optical RAM Mode (Memory Extension)

> **Version:** 1.0-draft (2026-11-19)
> **Status:** conceptual specification, complementary to the `OPGPU_TRANSCEPTOR_PCIE5_ESTANDAR.md` document.
> **Goal:** extend the OPGPU transceiver so that it also acts as **optical extended memory** (optical RAM) in addition to a compute accelerator, letting the host use the photonic module memory (M1 PCM, M2 VO2) as expanded memory with direct access.

---

## 1. Motivation

### 1.1 Problem
Current systems have memory limits:
- **Host DRAM:** limited to 512 GB-2 TB (high-end servers), expensive, draws ~5-10 W per module.
- **HBM (High Bandwidth Memory):** ~32-128 GB per GPU, very expensive (~$1000-3000 per stack), draws ~15-30 W.
- **Memory bandwidth:** limited by electrical buses (DDR5: ~100 GB/s per channel, HBM3: ~800 GB/s per stack).

### 1.2 OPGPU Optical RAM solution
Use the photonic memory of the remote module (M1 non-volatile PCM, M2 volatile VO2) as **extended memory** for the host:
- **Capacity:** 160-720 MB per module (scales with more modules).
- **Bandwidth:** ~1-3 TB/s per module (parallel WDM, optical access).
- **Latency:** ~100-500 ns (PCIe + fiber + optical access), comparable to remote memory (CXL/NUMA).
- **Persistence:** M1 PCM is non-volatile (keeps data without power).
- **Energy efficiency:** ~10-50× lower than DRAM per GB (photons vs electrons, no refresh in PCM).

### 1.3 Use cases
1. **Expanded memory for AI:** large models (LLMs >100B params) that do not fit in GPU RAM.
2. **In-memory databases:** large datasets that exceed the server DRAM.
3. **Fast checkpointing:** save application state in PCM (non-volatile, high speed).
4. **Distributed shared memory:** multiple hosts share memory in photonic modules.
5. **Persistent memory:** fast storage with persistence (alternative to NVMe SSD).

---

## 2. Memory architecture

### 2.1 Memory hierarchy with OPGPU Optical RAM

```
┌─────────────────────────────────────────────────────────────────────────────┐
│ HOST (CPU/GPU)                                                              │
│                                                                             │
│   Registers (ns)                                                            │
│        ↓                                                                    │
│   L1/L2/L3 Cache (ns)                                                       │
│        ↓                                                                    │
│   Local DRAM (DDR5, ~100 GB/s, 50-100 ns)                                   │
│        ↓                                                                    │
│   ┌────┴────────────────────────────────────────────────────────────────┐  │
│   │ CXL/PCIe 5.0 (electrical, <0.5 m)                                   │  │
│   └────┬────────────────────────────────────────────────────────────────┘  │
│        ↓                                                                   │
└─────────────────────────────────────────────────────────────────────────────┘
         │
┌─────────────────────────────────────────────────────────────────────────────┐
│ OPGPU TRANSCEIVER (optical RAM mode)                                        │
│                                                                             │
│   [PCIe 5.0 Controller/EP: DMA, MSI-X, BARs]                               │
│        └── [Optical Memory Controller]                                      │
│               ├── Load/Store Unit (LSU): direct accesses to remote memory   │
│               ├── Cache coherency (optional): snoop, directory-based       │
│               ├── Prefetcher: access prediction                             │
│               └── Memory Scheduler: request queue, reordering               │
│                                                                             │
│   [TX E/O: tunable WDM lasers]                                              │
│        └── Single-mode fiber (0.5-5 m)                                      │
│             └──┐                                                             │
└─────────────────┼──────────────────────────────────────────────────────────┘
                  │
┌─────────────────┼──────────────────────────────────────────────────────────┐
│ OPGPU PHOTONIC MODULE (extended memory)                                     │
│                                                                             │
│   [Optical backplane: WDM MUX/DEMUX]                                        │
│        └── [Photonic memory chips]                                          │
│               ├── M1: PCM (Sb2S3, non-volatile, 160-720 MB, ~100 ns access)│
│               └── M2: VO2 (volatile, 64-384 MB, ~10 ns access)              │
│                                                                             │
│   [Local memory controller: FPGA/MCU]                                       │
│        ├── Access arbitration (read/write)                                  │
│        ├── Wear-leveling (PCM)                                              │
│        ├── ECC/RAS (error correction)                                       │
│        └── Telemetry (wear, temperature, BER)                              │
│                                                                             │
│   [Cooling: cold plate/Fluorinert]                                          │
└─────────────────────────────────────────────────────────────────────────────┘
```

### 2.2 Operating modes

The OPGPU transceiver supports **two operating modes** (configurable by software):

| Mode | Function | Latency | Bandwidth | Use |
|---|---|---|---|---|
| **Accelerator (OpenCL)** | Runs photonic kernels (MVM, conv, etc.) | 1-100 µs (depends on kernel) | 1-3 TB/s (internal) | Offloaded compute |
| **Optical RAM (Memory Extension)** | Host extended memory (load/store) | 100-500 ns | 100-500 GB/s (host↔module) | Data storage |

**Dual mode (future):** accelerator + RAM at the same time (dynamic resource partitioning).

---

## 3. Optical RAM mode specification

### 3.1 Memory interface for the host

The transceiver exposes the remote module memory to the host as:

1. **Memory mapped into address space (memory-mapped):**
   - The host sees the module memory as physical memory regions (similar to PCIe BARs).
   - Accessible via load/store from the CPU (x86 `MOV` instructions) or GPU (CUDA/ROCm pointers).
   - Requires operating system support (memory driver, page tables).

2. **Memory device (CXL-like):**
   - The transceiver appears as a memory device (similar to CXL Type 3).
   - The host uses extended memory APIs (Linux `mmap`, Windows `VirtualAlloc`).
   - Cache coherency support (optional, depends on the platform).

3. **OpenCL API (explicit memory):**
   - `clCreateBuffer()` with flag `CL_MEM_USE_HOST_PTR` or `CL_MEM_ALLOC_HOST_PTR`.
   - Explicit transfers `clEnqueueReadBuffer()`/`clEnqueueWriteBuffer()`.
   - Lower overhead than memory-mapped, but requires explicit copies.

### 3.2 Performance specifications

| Parameter | M1 PCM (non-volatile) | M2 VO2 (volatile) | DRAM (reference) |
|---|---|---|---|
| **Capacity per module** | 160-720 MB | 64-384 MB | 8-128 GB per module |
| **Read latency** | ~100-200 ns | ~10-50 ns | ~50-100 ns |
| **Write latency** | ~200-500 ns (PCM programming) | ~10-50 ns | ~50-100 ns |
| **Read bandwidth** | 100-500 GB/s (per module) | 200-1000 GB/s (per module) | 50-100 GB/s per channel |
| **Write bandwidth** | 50-250 GB/s | 200-1000 GB/s | 50-100 GB/s per channel |
| **Persistence** | Yes (non-volatile) | No (volatile) | No (volatile) |
| **Endurance** | ~10⁶ cycles (PCM) | Unlimited (VO2) | Unlimited |
| **Energy consumption** | ~0.1-1 pJ/bit (read) | ~0.01-0.1 pJ/bit | ~10-50 pJ/bit |

**Total latency (host → remote module → host):**
- PCIe 5.0 round-trip: ~100-200 ns
- Optical fiber (1-5 m): ~10-50 ns
- Photonic memory access: ~10-200 ns (depends on M1/M2)
- **Total:** ~120-450 ns (comparable to NUMA/CXL remote memory)

### 3.3 Memory operations

#### 3.3.1 Direct Load/Store (memory-mapped)

```c
// Example: access OPGPU memory from the CPU (Linux mmap)
int fd = open("/dev/opgpu_ram0", O_RDWR);
void* opgpu_ptr = mmap(NULL, size, PROT_READ|PROT_WRITE, MAP_SHARED, fd, 0);

// Read/write directly (load/store)
float* data = (float*)opgpu_ptr;
float value = data[0];  // Load from M1/M2 (latency ~100-500 ns)
data[0] = 42.0f;        // Store to M1/M2

// Advantage: no API overhead, direct access from the CPU
// Disadvantage: requires cache coherency (snoop/invalidation)
```

#### 3.3.2 Explicit transfers (OpenCL)

```c
// Example: OpenCL memory transfer
cl_mem buffer = clCreateBuffer(context, CL_MEM_READ_WRITE, size, NULL, &err);

// Write from host to remote module (DMA)
clEnqueueWriteBuffer(queue, buffer, CL_TRUE, 0, size, host_data, 0, NULL, &event);

// Read from remote module to host (DMA)
clEnqueueReadBuffer(queue, buffer, CL_TRUE, 0, size, host_data, 0, NULL, &event);

// Advantage: explicit control, no cache coherency
// Disadvantage: API overhead, explicit copies
```

#### 3.3.3 Atomic operations and synchronization

```c
// Atomics in OPGPU memory (OpenCL)
atomic_add(&opgpu_ptr[0], 1);  // Atomic increment
atomic_cmpxchg(&opgpu_ptr[0], old_val, new_val);  // Compare-and-swap

// Synchronization (barriers)
clEnqueueBarrierWithWaitList(queue, 1, &event, NULL);
```

### 3.4 Memory coherency

**Problem:** if the host caches data from OPGPU memory, inconsistencies can occur when the remote module modifies the data (or vice versa).

**Solutions (configurable):**

1. **No coherency (uncached):**
   - The host does not cache OPGPU data (page tables marked as uncacheable).
   - Every load/store goes directly to the remote module.
   - **Advantage:** simplicity, guaranteed consistency.
   - **Disadvantage:** high latency for repeated accesses.

2. **Software coherency (explicit flush):**
   - The host caches data, but must flush/invalidate manually.
   - APIs: `clFlush()`, `clFinish()`, or CPU instructions (`_mm_clflush`).
   - **Advantage:** fine control, performance for predictable patterns.
   - **Disadvantage:** complexity for the programmer.

3. **Hardware coherency (snoop/directory, future):**
   - The transceiver monitors host cache accesses (snoop).
   - Automatic invalidation when the remote module modifies data.
   - **Advantage:** transparency for the programmer.
   - **Disadvantage:** hardware overhead, complexity.

**v1.0 recommendation:** no coherency (uncached) for simplicity. Software coherency for performance. Hardware coherency as a future evolution (v2.0).

---

## 4. OpenCL extensions for optical RAM

### 4.1 `cl_opgpu_ram` extension

```c
// Create a buffer in OPGPU memory (M1 PCM or M2 VO2)
cl_mem clCreateBufferOPGPU(
    cl_context context,
    cl_opgpu_mem_type mem_type,  // CL_OPGPU_MEM_M1_PCM or CL_OPGPU_MEM_M2_VO2
    cl_mem_flags flags,          // CL_MEM_READ_WRITE, CL_MEM_READ_ONLY, etc.
    size_t size,
    void* host_ptr,              // NULL to allocate in OPGPU, or pointer to copy
    cl_int* errcode_ret
);

// Example: create a buffer in M1 PCM (non-volatile)
cl_mem pcm_buffer = clCreateBufferOPGPU(
    context,
    CL_OPGPU_MEM_M1_PCM,
    CL_MEM_READ_WRITE | CL_MEM_PERSISTENT,  // Persistent (not erased on power off)
    160 * 1024 * 1024,  // 160 MB
    NULL,
    &err
);

// Example: create a buffer in M2 VO2 (volatile, low latency)
cl_mem vo2_buffer = clCreateBufferOPGPU(
    context,
    CL_OPGPU_MEM_M2_VO2,
    CL_MEM_READ_WRITE,
    64 * 1024 * 1024,  // 64 MB
    NULL,
    &err
);
```

### 4.2 OPGPU memory properties

```c
// Query OPGPU memory properties
clGetDeviceInfo(device, CL_OPGPU_MEM_M1_CAPACITY, sizeof(cl_ulong), &m1_cap, NULL);
clGetDeviceInfo(device, CL_OPGPU_MEM_M2_CAPACITY, sizeof(cl_ulong), &m2_cap, NULL);
clGetDeviceInfo(device, CL_OPGPU_MEM_M1_BANDWIDTH, sizeof(cl_ulong), &m1_bw, NULL);
clGetDeviceInfo(device, CL_OPGPU_MEM_M2_BANDWIDTH, sizeof(cl_ulong), &m2_bw, NULL);
clGetDeviceInfo(device, CL_OPGPU_MEM_M1_LATENCY, sizeof(cl_ulong), &m1_lat, NULL);
clGetDeviceInfo(device, CL_OPGPU_MEM_M2_LATENCY, sizeof(cl_ulong), &m2_lat, NULL);
clGetDeviceInfo(device, CL_OPGPU_MEM_PCM_WEAR, sizeof(cl_float), &pcm_wear, NULL);  // 0-100%
```

### 4.3 Memory-specific operations

```c
// Buffer flush (force write to PCM)
clEnqueueFlushBufferOPGPU(queue, buffer, 0, size, 0, NULL, &event);

// Page lock (prevent movement between M1/M2)
clEnqueueLockBufferOPGPU(queue, buffer, offset, size, 0, NULL, &event);

// Page unlock
clEnqueueUnlockBufferOPGPU(queue, buffer, offset, size, 0, NULL, &event);

// Migration between M1 and M2 (volatile → non-volatile or vice versa)
clEnqueueMigrateBufferOPGPU(queue, buffer, CL_OPGPU_MEM_M1_PCM, 0, NULL, &event);
```

### 4.4 Persistent memory (M1 PCM)

M1 PCM memory is **non-volatile**: it keeps data without power. This allows:

```c
// Create a persistent buffer (survives restarts)
cl_mem persistent_buffer = clCreateBufferOPGPU(
    context,
    CL_OPGPU_MEM_M1_PCM,
    CL_MEM_READ_WRITE | CL_MEM_PERSISTENT | CL_MEM_USE_PERSISTENT_PTR,
    size,
    NULL,
    &err
);

// When the system powers off, the data remains in M1
// On restart, the host can re-map the same buffer and access the data

// Example: fast checkpointing
void save_checkpoint(cl_mem model_state, size_t size) {
    // Save the model state in PCM (persistent)
    clEnqueueWriteBuffer(queue, model_state, CL_TRUE, 0, size, data, 0, NULL, NULL);
    clFinish(queue);
    // On power off, the data remains in M1
}

void load_checkpoint(cl_mem model_state, size_t size) {
    // Load the model state from PCM (persistent)
    clEnqueueReadBuffer(queue, model_state, CL_TRUE, 0, size, data, 0, NULL, NULL);
    clFinish(queue);
}
```

---

## 5. Optical Memory Controller (in the transceiver)

### 5.1 Memory Controller functions

The transceiver includes an **optical Memory Controller** that manages accesses to remote memory:

| Function | Description |
|---|---|
| **Load/Store Unit (LSU)** | Converts host memory requests (read/write) to optical commands. |
| **Memory Scheduler** | Request queue, reordering to maximize throughput, batching. |
| **Prefetcher** | Prediction of sequential/patterned accesses, proactive prefetch. |
| **Cache coherency** | Snoop/invalidation (optional, future). |
| **ECC/RAS** | Error correction (BCH/LDPC for PCM, parity for VO2). |
| **Wear-leveling** | Distribution of PCM writes to maximize endurance. |
| **Telemetry** | Monitoring of PCM wear, temperature, BER, latency. |

### 5.2 Memory access pipeline

```
Host CPU/GPU
    │
    ├─ Load/Store instruction (memory-mapped)
    │   └── Page fault / TLB miss
    │        └── OPGPU driver intercepts
    │             └── Memory Controller in the transceiver
    │                  ├── Lookup in the mapping table (which module/address)
    │                  ├── Prefetch (if sequential pattern)
    │                  ├── Request batch (if multiple accesses)
    │                  ├── Convert to optical command (λ, timing, address)
    │                  └── TX E/O → fiber → remote module
    │                       └── Remote module runs the access (M1/M2)
    │                            └── RX O/E → data back → host
    │                                 └── Completion interrupt (MSI-X)
    │
    └─ OpenCL API (clEnqueueReadBuffer/clEnqueueWriteBuffer)
        └── OPGPU OpenCL runtime
             └── DMA transfer (staging DDR → remote module)
                  └── TX E/O → fiber → remote module
                       └── Remote module runs the access (M1/M2)
                            └── RX O/E → DMA → staging DDR → host
                                 └── Completion event
```

**Latency breakdown (example):**
- Host → Memory Controller (PCIe): ~50-100 ns
- Memory Controller → TX E/O: ~10-20 ns
- Fiber (1 m round trip): ~10 ns
- Remote module M1 access: ~100-200 ns
- Remote module → RX O/E: ~10-20 ns
- RX O/E → Host (PCIe): ~50-100 ns
- **Total: ~230-450 ns** (depends on M1 vs M2, fiber length)

### 5.3 Performance optimizations

1. **Batching:** group multiple small requests into a single optical command.
2. **Reordering:** reorder requests to maximize throughput (similar to DRAM controllers).
3. **Prefetching:** preload data when a sequential pattern is detected.
4. **Local caching (staging DDR):** cache frequent data in the transceiver DDR5 (reduces remote accesses).
5. **Wear-leveling:** distribute PCM writes to avoid premature wear.

---

## 6. Optical RAM use cases

### 6.1 In-memory databases (large datasets)

```c
// Example: in-memory database in OPGPU memory
size_t dataset_size = 10 * 1024 * 1024 * 1024;  // 10 GB
cl_mem dataset = clCreateBufferOPGPU(context, CL_OPGPU_MEM_M1_PCM,
    CL_MEM_READ_ONLY | CL_MEM_PERSISTENT, dataset_size, NULL, &err);

// Load dataset from disk to OPGPU (once)
clEnqueueWriteBuffer(queue, dataset, CL_TRUE, 0, dataset_size, disk_data, 0, NULL, NULL);

// Fast queries (read from OPGPU, low latency)
void run_query(cl_mem dataset, size_t offset, size_t size) {
    float* result = malloc(size);
    clEnqueueReadBuffer(queue, dataset, CL_TRUE, offset, size, result, 0, NULL, NULL);
    // Process result...
    free(result);
}
```

### 6.2 Large AI models (LLMs >100B params)

```c
// Example: LLM model in OPGPU memory
size_t model_size = 200 * 1024 * 1024 * 1024;  // 200 GB (large LLM)
cl_mem model_weights = clCreateBufferOPGPU(context, CL_OPGPU_MEM_M1_PCM,
    CL_MEM_READ_ONLY | CL_MEM_PERSISTENT, model_size, NULL, &err);

// Load the model once (persistent in PCM)
clEnqueueWriteBuffer(queue, model_weights, CL_TRUE, 0, model_size, weights_file, 0, NULL, NULL);

// Inference: read weights from OPGPU, run on GPU/NPU
void inference(cl_mem model_weights, cl_mem input, cl_mem output) {
    // Transfer weights to GPU (via PCIe, faster than from disk)
    clEnqueueCopyBuffer(queue, model_weights, gpu_weights, 0, 0, layer_size, 0, NULL, NULL);
    // Run layer on GPU...
}
```

### 6.3 Fast checkpointing (persistent memory)

```c
// Example: save application state in PCM (persistent)
void save_state(cl_mem app_state, size_t size) {
    cl_mem checkpoint = clCreateBufferOPGPU(context, CL_OPGPU_MEM_M1_PCM,
        CL_MEM_WRITE_ONLY | CL_MEM_PERSISTENT, size, NULL, NULL);
    clEnqueueWriteBuffer(queue, checkpoint, CL_TRUE, 0, size, app_state, 0, NULL, NULL);
    clFinish(queue);
    // On power off, the checkpoint persists in PCM
}

void load_state(cl_mem app_state, size_t size) {
    cl_mem checkpoint = clCreateBufferOPGPU(context, CL_OPGPU_MEM_M1_PCM,
        CL_MEM_READ_ONLY | CL_MEM_PERSISTENT, size, NULL, NULL);
    clEnqueueReadBuffer(queue, checkpoint, CL_TRUE, 0, size, app_state, 0, NULL, NULL);
    clFinish(queue);
}
```

### 6.4 Distributed shared memory (multiple hosts)

```c
// Host 1: create a shared buffer
cl_mem shared_buffer = clCreateBufferOPGPU(context, CL_OPGPU_MEM_M2_VO2,
    CL_MEM_READ_WRITE | CL_MEM_SHAREABLE, size, NULL, &err);

// Host 2: access the same buffer (via network or PCIe switch)
// Requires shared memory support (future, CXL-like)
```

---

## 7. Comparison with existing technologies

| Technology | Capacity | Latency | BW | Persistence | Consumption | Cost |
|---|---|---|---|---|---|---|
| **DRAM (DDR5)** | 8-128 GB/module | 50-100 ns | 50-100 GB/s | No | ~10-50 pJ/bit | ~$5-10/GB |
| **HBM3** | 16-128 GB/stack | 10-50 ns | 800 GB/s | No | ~15-30 pJ/bit | ~$50-100/GB |
| **Optane (3D XPoint)** | 128 GB-1.5 TB | 100-300 ns | 10-50 GB/s | Yes | ~10-20 pJ/bit | ~$50-100/GB |
| **NVMe SSD** | 1-30 TB | 10-100 µs | 3-7 GB/s | Yes | ~1-5 pJ/bit | ~$0.10-0.50/GB |
| **OPGPU M1 PCM** | 160-720 MB/module | 100-200 ns | 100-500 GB/s | Yes | ~0.1-1 pJ/bit | TBD |
| **OPGPU M2 VO2** | 64-384 MB/module | 10-50 ns | 200-1000 GB/s | No | ~0.01-0.1 pJ/bit | TBD |

**OPGPU optical RAM advantages:**
- Higher bandwidth than Optane/NVMe (100-1000 GB/s vs 10-50 GB/s).
- Lower energy consumption than DRAM/HBM (~10-50× lower pJ/bit).
- Persistence (M1 PCM) with no refresh cost.
- Scalability: multiple modules in parallel (aggregate TB/s).

**Disadvantages:**
- Capacity limited per module (160-720 MB vs 8-128 GB DRAM).
- Higher latency than DRAM/HBM (~100-500 ns vs 10-100 ns).
- Immature technology (requires experimental validation).
- TBD cost (depends on fabrication at scale).

---

## 8. Implementation plan (complementary)

### Phase 1: Memory Controller prototype (6-12 months, parallel to the transceiver)
1. **Memory Controller on FPGA:** LSU, scheduler, prefetcher, ECC.
2. **Linux memory driver:** `mmap`, page tables, uncacheable regions.
3. **Benchmarks:** latency, bandwidth, IOPS vs DRAM/Optane.

### Phase 2: Integration with the photonic module (12-24 months)
1. **M1/M2 accesses:** validate read/write in PCM/VO2 over fiber.
2. **Wear-leveling:** implement and validate PCM endurance.
3. **Persistent memory:** test checkpointing/recovery.

### Phase 3: Software ecosystem (18-30 months)
1. **OpenCL extensions:** `cl_opgpu_ram`, persistent memory APIs.
2. **Application libraries:** in-memory databases, LLM serving, checkpointing.
3. **Framework integration:** PyTorch, TensorFlow, Redis, etc.

### Phase 4: Optimization and scaling (24-36 months)
1. **Cache coherency:** snoop/directory-based (optional).
2. **Multi-module:** distributed shared memory, aggregated memory (TB scale).
3. **CXL interop:** compatibility with the CXL ecosystem (Intel, AMD, ARM).

---

## 9. Risks and mitigations

| Risk | Impact | Prob. | Mitigation |
|---|---|---|---|
| **Higher latency than DRAM** | High | Medium | Accept for latency-tolerant workloads (databases, checkpointing). Use M2 VO2 for low latency. |
| **Limited PCM endurance (~10⁶ cycles)** | Medium | Medium | Wear-leveling, write cache in M2 VO2, limit frequent writes. |
| **Capacity limited per module** | Medium | High | Scale with multiple modules in parallel, use as cache/tiering vs DRAM. |
| **Complex cache coherency** | High | Medium | Start without coherency (uncached), evolve to software/hardware coherency. |
| **Photonic memory fabrication** | High | Medium | Validate with a SiPh foundry (AIM Photonics, TowerSemi), prototype first. |

---

## 10. References

### 10.1 Related technologies
- **CXL (Compute Express Link):** extended memory standard (Intel, AMD, ARM). CXL Type 3: memory expanders.
- **Optane (3D XPoint):** Intel/Micron persistent memory (discontinued in 2022, but a reference).
- **HBM (High Bandwidth Memory):** stacked memory for GPUs (SK Hynix, Samsung, Micron).

### 10.2 Standards
- **OpenCL 3.0:** Khronos Group, custom memory extensions.
- **CXL 3.0:** CXL Consortium, memory expander specifications.
- **JEDEC DDR5/LPDDR5:** DRAM memory standards.

### 10.3 OPGPU documentation
- Transceiver specification: `OPGPU_TRANSCEPTOR_PCIE5_ESTANDAR.md`
- Disaggregated architecture: `ARQUITECTURA_DISAGGREGATED.md`
- Risk analysis: `ANALISIS_RIESGOS_POR_ESTRATEGIA.md`

---

*Complementary conceptual specification; it is not legal advice, nor a fabrication-ready design, nor a performance/FTO guarantee. Published with public-domain intent (CC0 1.0) as a defensive disclosure.*
