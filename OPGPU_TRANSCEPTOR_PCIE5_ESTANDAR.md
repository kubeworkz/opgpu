# OPGPU PCIe 5.0 Transceiver — Open Standard for Photonic Accelerators

> **Version:** 1.0-draft (2026-11-19)
> **Status:** conceptual specification. Not a fabrication-ready design.
> **Goal:** define an open standard for PCIe 5.0 transceivers that enable communication between hosts (CPU/GPU/NPU) and reconfigurable OPGPU photonic modules over optical fiber.
> **Standards base:** OpenCL 3.0 (Khronos) for multi-vendor compatibility and heterogeneous accelerators.
> **Public domain (CC0 1.0 intent):** open specification to make adoption easier and make third-party registration harder.

---

## 1. Vision and scope

### 1.1 Purpose
Define a standard interface for **PCIe 5.0 transceivers** that act as a bridge between electronic hosts (conventional CPU/GPU/NPU) and **reconfigurable OPGPU photonic modules**. The standard enables:

- **Interoperability:** any host with an OpenCL driver can communicate with any compatible OPGPU photonic module.
- **Reconfiguration:** change the photonic module (H3, G3, G2, H1, H4) without changing the host or the driver.
- **Scalability:** support from small modules (edge) to large modules (datacenter) with the same interface.
- **Evolution:** future versions can add capabilities (PCIe 6.0, more WDM channels, new photonic materials) while keeping backward compatibility.

### 1.2 Use cases
1. **AI inference acceleration:** the host runs pre/post-processing, the photonic module runs MVM/convolution.
2. **Scientific computing:** numerical simulations (linear algebra, PDEs) offloaded to the photonic module.
3. **Signal processing:** FFT, filtering, and correlation in the optical domain.
4. **Rapid prototyping:** researchers change photonic modules to evaluate different strategies (H3, G3, etc.) with the same host.

### 1.3 Non-goals
- Does not define the internal implementation of the photonic module (each OPGPU strategy defines that).
- Does not define application software (the OpenCL/OpenVINO ecosystem defines that).
- Does not define photonic chip fabrication (each foundry defines that).

---

## 2. System architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│ HOST (electronic CPU/GPU/NPU)                                               │
│   └── OpenCL Application                                                   │
│        └── OpenCL Runtime (ICD Loader)                                      │
│             └── OPGPU Driver (KMD + UMD)                                    │
│                  └── PCIe 5.0 x8/x16 (electrical, <0.5 m)                   │
│                       └──┐                                                   │
└──────────────────────────┼──────────────────────────────────────────────────┘
                           │
┌──────────────────────────┼──────────────────────────────────────────────────┐
│ OPGPU TRANSCEIVER (open standard)                                           │
│                                                                             │
│   [PCIe 5.0 edge connector]                                                 │
│        └── [PCIe 5.0 PHY/SerDes (32 GT/s per lane)]                        │
│             └── [PCIe Controller/EP: DMA, MSI-X, BARs]                      │
│                  └── [Reconfigurable FPGA/SoC]                              │
│                         ├── Command Processor (CP)                          │
│                         ├── Scheduler/queues                                │
│                         ├── Staging memory (DDR5 8-32 GB)                   │
│                         ├── TX E/O: tunable WDM lasers                      │
│                         └── RX O/E: PDs + TIA + ADC                         │
│                                                                             │
│   [Standard optical interface: LC/APC or MPO connectors]                    │
│        └── Single-mode fiber (0.5-5 m)                                      │
│             └──┐                                                             │
└─────────────────┼──────────────────────────────────────────────────────────┘
                  │
┌─────────────────┼──────────────────────────────────────────────────────────┐
│ OPGPU PHOTONIC MODULE (reconfigurable, H3/G3/G2/H1/H4 strategy)            │
│                                                                             │
│   [Standard optical interface: LC/APC or MPO connectors]                    │
│        └── [Optical backplane: WDM MUX/DEMUX, couplers]                     │
│             └── [Photonic chips: MZI, PCM, EO, resonators]                 │
│                  └── [Local control: FPGA/MCU, OMCC, calibration]          │
│                       └── [Cooling: cold plate/Fluorinert]                  │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 3. PCIe 5.0 specification

### 3.1 Electrical interface

| Parameter | Specification | Notes |
|---|---|---|
| **PCIe version** | 5.0 (backward compatible with 4.0/3.0) | 32 GT/s per lane (64 GB/s x16) |
| **Link width** | x8 (bring-up), x16 (production) | Automatic LTSSM negotiation |
| **Connector** | PCIe edge (CEM 4.0/5.0) | Low-profile or full-height depending on form factor |
| **Power** | 12V/3.3V from slot, optional 6-pin aux | 25-75W transceiver, remote module has an external supply |
| **Signaling** | NRZ (128b/130b encoding) | PAM4 optional for future PCIe 6.0 |
| **PHY latency** | <10 ns | Includes SerDes, PHY, controller |

### 3.2 Address space (BARs) and registers

| BAR | Size | Content |
|---|---|---|
| **BAR0 (MMIO, 64-bit)** | 1 MB | ID/capabilities, FW version, link status, doorbells, queue pointers, MSI-X table, thermal/power control, telemetry, remote module register window |
| **BAR1 (aperture, 64-bit)** | Configurable (up to 4 GB) | Window into DDR5 staging memory (for direct DMA transfers) |
| **BAR2 (fast doorbells, optional)** | 64 KB | Low-latency submit registers for micro-batches |

**Minimum CSR registers (BAR0):**

| Register | Offset (example) | Description |
|---|---|---|
| `DEV_ID` | 0x000 | Device ID, hardware version |
| `FW_VER` | 0x004 | Transceiver firmware version |
| `CAP0` | 0x008 | Capabilities: number of queues, number of CUs/tiles, BW, GPU/NPU/TPU modes, M0-M3 sizes, supported precision |
| `STATUS` | 0x010 | PCIe link status, errors, module connected (yes/no), module type (H3/G3/etc.) |
| `ERR_*` | 0x020-0x030 | PCIe, DMA, and optical error counters |
| `TEMP_*` | 0x040-0x050 | Transceiver and remote module temperature |
| `POWER_*` | 0x060-0x070 | Transceiver and remote module power |
| `Q_BASE_LO/HI` | 0x100+q*0x20 | Base of queue q (physical address in staging DDR) |
| `Q_SIZE` | 0x108+q*0x20 | Size of queue q (number of descriptors) |
| `Q_HEAD` | 0x110+q*0x20 | Head pointer of queue q (write-only from host) |
| `Q_TAIL` | 0x118+q*0x20 | Tail pointer of queue q (read-only for host) |
| `Q_DOORBELL` | 0x120+q*0x20 | Doorbell to notify new descriptors |
| `Q_CTRL` | 0x128+q*0x20 | Control of queue q (enable, interrupt mode, priority) |
| `OMCC_CMD/STS` | 0x200-0x210 | Command/status for remote module control (calibration, wear-leveling) |
| `CALIB_*` | 0x220-0x240 | Remote module calibration parameters |
| `RAS_*` | 0x250-0x270 | PCM wear counters, ECC, verification status |

### 3.3 DMA and queues

- **DMA scatter-gather:** descriptor lists in DDR5 staging memory.
- **Queue model:** ring buffers with descriptors for:
  - DMA transfer (H2D/D2H): input/output tensors.
  - Weight load/update (M1): write to PCM in the remote module.
  - Route/mask configuration (M0/M3): program MZIs/filters.
  - Kernel launch: run an optical microprogram.
  - Barrier/event: synchronization.
  - Calibration: adjust remote module actuators.

**Command flow:**
1. Host writes a descriptor to the queue (staging DDR) → MMIO doorbell.
2. Command Processor (CP) on the FPGA fetches the descriptor → translates it to optical micro-sequences.
3. Micro-sequences → TX E/O → fiber → remote module.
4. Remote module runs photonic compute → RX O/E → DMA → staging DDR.
5. CP writes completion to the queue → MSI-X/event → host.

### 3.4 Interrupts (MSI-X)

- **MSI-X vectors:** 8-32 vectors (configurable).
  - Vector 0: queues (command completions).
  - Vector 1: PCIe/DMA errors.
  - Vector 2: telemetry (temperature, power, BER).
  - Vector 3: remote module events (calibration complete, PCM wear).
  - Vectors 4-31: reserved for expansion/future use.

---

## 4. Standard optical interface

### 4.1 Connectors and fiber

| Parameter | Specification | Notes |
|---|---|---|
| **Transceiver connector** | LC/APC (1-16 channels) or MPO (12/24 fibers) | APC for low reflectance (<-60 dB) |
| **Remote module connector** | LC/APC or MPO (matching the transceiver) | Same type at both ends |
| **Fiber** | Single-mode (SMF-28 or equivalent) | Low loss (<0.2 dB/km @1550 nm) |
| **Length** | 0.5-5 m (standard), up to 100 m (extended) | Latency ~10 ns/m (round trip) |
| **Link loss** | <0.5 dB (fiber) + 0.2-0.5 dB/connector | Typical total: 1-3 dB for 5 m |
| **Coupling** | Lenses/GRIN in transceiver and module | Alignment margin ±5 µm |

### 4.2 Wavelengths (WDM)

| Band | λs (nm) | Use | Channels |
|---|---|---|---|
| **C-band (data)** | 1530-1565 | High-speed data (host ↔ module) | 8-16 channels (100/200 GHz spacing) |
| **650 nm** | 650 ±10 | PCM (Sb2S3) write/read | 1-4 channels |
| **800 nm** | 800 ±10 | VO2 switching | 1-2 channels |
| **365/450/520 nm** | 365/450/520 ±5 | Trim/calibration (azobenzene/spiropyran) | 1 channel each |

**Note:** the transceiver must have tunable lasers or multiple fixed lasers to support different OPGPU strategies (H3 uses PCM+WDM, G2 uses EO, etc.).

### 4.3 Optical link budget

| Component | IL (dB) | Notes |
|---|---|---|
| Transceiver → fiber coupler | 0.5-1.5 | Lenses/GRIN, ±5 µm |
| Fiber (1-5 m) | <0.01-0.05 | Single-mode, low loss |
| Connectors (2-4) | 0.4-2.0 | APC/UPC |
| MUX/DEMUX in module | 1.0-3.0 | AWG or filters |
| Optical path in module (H3) | 8.0-10.0 | MZIs + PCM + crossings |
| **Total IL (H3)** | **10.0-16.5** | Depends on strategy and length |
| **Link margin (H3)** | **8.6-14.6 dB** | vs RX sensitivity -20 to -10 dBm |

**TX optical power:** 0-10 dBm per λ (adjustable according to the remote module IL).

---

## 5. Photonic module reconfiguration

### 5.1 Automatic module detection

When a photonic module is connected, the transceiver must:

1. **Detect the connection:** optical/electrical sensor at the fiber interface.
2. **Read the module identity:** the remote module has an EEPROM/register that exposes:
   - Strategy type (H3, G3, G2, H1, H4).
   - Capabilities: number of MZI tiles, PCM capacity (MB), supported WDM channels, precision (INT8/FP16).
   - Calibration parameters: typical IL, recommended optical power, maximum PCM duty cycle.
3. **Load the configuration profile:** the OpenCL driver loads the matching profile (number of queues, buffer sizes, supported microprograms).
4. **Notify the host:** the driver exposes the OpenCL device with updated capabilities.

### 5.2 Module profiles (example)

| Strategy | Type | M0 (compute) | M1 (NV weights) | M2 (buffer) | M3 (trim) | Data λs | Control λs | Max PCM duty | 
|---|---|---|---|---|---|---|---|---|
| **H3** | Open WDM-PCM | MZI + WDM | Sb2S3 (160 MB) | VO2 (64 MB) | Azobenzene | C-band 8-16 λs | 650/800/365/450/520 nm | 0.5-1.0 |
| **G3** | PCM+EO hybrid | MZI + EO | Sb2S3 (256 MB) | VO2 (128 MB) | Azobenzene | C-band 8-16 λs | 650/800/365/450/520 nm + EO drivers | 0.5-1.0 |
| **G2** | Pure EO | MZI + EO | N/A (volatile) | VO2 (192 MB) | Azobenzene | C-band 8-16 λs | 800/365/450/520 nm + EO drivers | N/A (no PCM) |
| **H1** | 3D NV | MZI 3D + PCM | Sb2S3 (640 MB) | VO2 (256 MB) | Azobenzene | C-band 8-16 λs | 650/800/365/450/520 nm | 0.3-0.8 |
| **H4** | 3D tensor | MZI 3D + diffractive | Sb2S3 (720 MB) | VO2 (384 MB) | Azobenzene | C-band 8-16 λs | 650/800/365/450/520 nm | 0.3-0.8 |

### 5.3 Hot-swap (optional)

- **Hot-swap support:** power off the remote module, disconnect the fiber, connect the new module, power on.
- **Requirements:** disconnect detection, graceful shutdown (flush queues, save state), calibration restart.
- **Reconfiguration time:** <10 s (detection + profile load + initial calibration).

---

## 6. Software standard: OpenCL 3.0

### 6.1 Why OpenCL (vs OpenVINO)

**OpenCL 3.0 (Khronos) is more suitable as the base of the standard because:**

1. **Maturity and adoption:** standard since 2008, multi-vendor support (AMD, Intel, ARM, NVIDIA via CUDA interop, Qualcomm, Imagination).
2. **Explicit memory model:** suitable for a disaggregated architecture (host and remote module have separate memories).
3. **Flexibility:** supports general-purpose compute (not only AI inference), useful for scientific computing, signal processing, etc.
4. **Tool ecosystem:** compilers (LLVM/SPIR-V), profilers (CodeXL, VTune), debuggers.
5. **Extensibility:** vendor-specific extensions for OPGPU features (telemetry, calibration, analog precision).

**OpenVINO is complementary but not the base of the standard because:**
- It is specific to AI inference (not general-purpose compute).
- It is tied to Intel hardware (although it supports third-party plugins).
- It assumes bit-exact semantics (difficult with analog/photonic hardware).

### 6.2 OPGPU OpenCL device model

```c
// OPGPU platform
cl_platform_id platform; // "OPGPU OpenCL Platform"
cl_device_id device;     // "OPGPU Photonic Accelerator (H3/G3/etc.)"

// Device properties (clGetDeviceInfo)
CL_DEVICE_NAME: "OPGPU H3 Open WDM-PCM"
CL_DEVICE_VENDOR: "OPGPU Project"
CL_DEVICE_VERSION: "OpenCL 3.0 OPGPU v1.0"
CL_DRIVER_VERSION: "1.0.0"
CL_DEVICE_MAX_COMPUTE_UNITS: 64  // number of MZI tiles
CL_DEVICE_GLOBAL_MEM_SIZE: 160*1024*1024  // M1 PCM (bytes)
CL_DEVICE_LOCAL_MEM_SIZE: 64*1024*1024    // M2 VO2 (bytes)
CL_DEVICE_MAX_CLOCK_FREQUENCY: 2000  // MHz (optical clock)
CL_DEVICE_EXTENSIONS: "cl_opgpu_telemetry cl_opgpu_calibration"

// Command queues
cl_command_queue queue = clCreateCommandQueue(context, device, CL_QUEUE_OUT_OF_ORDER_EXEC_MODE_ENABLE, &err);
```

### 6.3 Proposed OPGPU extensions

**Extension `cl_opgpu_telemetry`:**
```c
// Query remote module telemetry
clGetDeviceInfo(device, CL_OPGPU_TEMPERATURE, sizeof(float), &temp, NULL);
clGetDeviceInfo(device, CL_OPGPU_POWER, sizeof(float), &power, NULL);
clGetDeviceInfo(device, CL_OPGPU_PCM_WEAR, sizeof(float), &wear, NULL);  // 0-100%
clGetDeviceInfo(device, CL_OPGPU_BER_PROXY, sizeof(float), &ber, NULL);
```

**Extension `cl_opgpu_calibration`:**
```c
// Run calibration in the remote module
clEnqueueOPGPUCalibration(queue, CL_OPGPU_CALIBRATE_THERMAL, 0, NULL, &event);
clEnqueueOPGPUCalibration(queue, CL_OPGPU_CALIBRATE_PHASE, 0, NULL, &event);
clWaitForEvents(1, &event);
```

**Extension `cl_opgpu_module_info`:**
```c
// Information about the connected module
clGetDeviceInfo(device, CL_OPGPU_MODULE_TYPE, sizeof(cl_int), &module_type, NULL);  // H3/G3/etc.
clGetDeviceInfo(device, CL_OPGPU_MODULE_WDM_CHANNELS, sizeof(cl_int), &wdm_ch, NULL);
clGetDeviceInfo(device, CL_OPGPU_MODULE_PCM_CAPACITY, sizeof(cl_ulong), &pcm_cap, NULL);
```

### 6.4 OpenCL execution flow

```c
// 1. Create context and queue
cl_context context = clCreateContext(NULL, 1, &device, NULL, NULL, &err);
cl_command_queue queue = clCreateCommandQueue(context, device, 0, &err);

// 2. Create buffers (explicit memory: host ↔ remote module)
cl_mem buffer_input = clCreateBuffer(context, CL_MEM_READ_ONLY, size, NULL, &err);
cl_mem buffer_output = clCreateBuffer(context, CL_MEM_WRITE_ONLY, size, NULL, &err);
cl_mem buffer_weights = clCreateBuffer(context, CL_MEM_READ_ONLY | CL_MEM_USE_HOST_PTR, weights_size, weights, &err);

// 3. Transfer weights to M1 (PCM) of the remote module
clEnqueueWriteBuffer(queue, buffer_weights, CL_TRUE, 0, weights_size, weights, 0, NULL, &event_write);

// 4. Run kernel (MVM/conv)
cl_kernel kernel = clCreateKernel(program, "matmul", &err);
clSetKernelArg(kernel, 0, sizeof(cl_mem), &buffer_input);
clSetKernelArg(kernel, 1, sizeof(cl_mem), &buffer_weights);
clSetKernelArg(kernel, 2, sizeof(cl_mem), &buffer_output);
clEnqueueNDRangeKernel(queue, kernel, 2, NULL, global_size, local_size, 0, NULL, &event_exec);

// 5. Read the result
clEnqueueReadBuffer(queue, buffer_output, CL_TRUE, 0, size, output, 0, NULL, &event_read);
clFinish(queue);

// 6. Query telemetry
float temp, power, wear;
clGetDeviceInfo(device, CL_OPGPU_TEMPERATURE, sizeof(float), &temp, NULL);
clGetDeviceInfo(device, CL_OPGPU_POWER, sizeof(float), &power, NULL);
clGetDeviceInfo(device, CL_OPGPU_PCM_WEAR, sizeof(float), &wear, NULL);
printf("Temp: %.1f°C, Power: %.1fW, PCM Wear: %.1f%%\n", temp, power, wear);
```

### 6.5 OpenCL compiler → optical microprograms

The OPGPU compiler converts OpenCL kernels (SPIR-V/LLVM IR) to optical microprograms:

1. **Frontend:** ingests SPIR-V (from OpenCL C/C++).
2. **Analysis:** identifies supported ops (GEMM, conv, element-wise, reductions).
3. **Partitioning:** assigns ops to MZI tiles of the remote module.
4. **Tiling/memory:** maps tensors to M0/M1/M2, generates DMA transfers.
5. **Microprogram generation:** optical pulse sequences (λs, timing, power).
6. **Fallback:** unsupported ops → host CPU/GPU.

**Supported ops (level 1):**
- `clBLAS`-like: `clSgemm`, `clDgemm`, `clHgemm` (FP16).
- Convolution: `clConv2D` (im2col + GEMM).
- Element-wise: add, subtract, multiply, ReLU, sigmoid.
- Reductions: sum, max, min (bounded).

**Future ops (level 2-3):**
- Attention (transformers): softmax, batched GEMM.
- FFT: `clFFT` integration.
- Sparse: SpMV, SpGEMM.

---

## 7. Electrical, thermal, and mechanical specifications

### 7.1 Transceiver form factor

| Parameter | Low-profile | Full-height |
|---|---|---|
| **Length** | <170 mm | <170 mm |
| **Height** | 70 mm | 110 mm |
| **Slots** | 1 slot | 1-2 slots |
| **Connectors** | 1x LC/APC (data) + 1x LC/APC (control) | 1x MPO (12/24 fibers) |
| **Power** | 25-50W | 50-75W |
| **Cooling** | Passive heatsink + slot fan | Passive heatsink + slot fan |

### 7.2 Electrical specifications

| Rail | Voltage | Max current | Power |
|---|---|---|---|
| **12V (slot)** | 12V ±5% | 6A (75W) | 72W |
| **3.3V (slot)** | 3.3V ±5% | 2A | 6.6W |
| **6-pin aux (optional)** | 12V ±5% | 6A (75W) | 72W |
| **Total transceiver** | - | - | 25-75W |

**Remote module (external supply):**
| Rail | Voltage | Max current | Power |
|---|---|---|---|
| **12V/48V (external supply)** | 12V or 48V ±5% | 10-20A | 120-960W |
| **Total remote module** | - | - | 100-500W (typical) |

### 7.3 Thermal specifications

| Component | Operating temperature | Storage temperature |
|---|---|---|
| **Transceiver (FPGA/SerDes)** | 0-70°C | -20-85°C |
| **Remote module (photonics)** | 10-50°C (ambient) | -20-85°C |
| **PCM (local in module)** | - | 300°C (point write) |
| **VO2 (local in module)** | - | 68°C (switching threshold) |

**Remote module cooling:**
- **Forced air:** 100-200W, 40-80mm fans.
- **Cold plate (water):** 200-500W, flow 1-2 L/min, inlet temperature 20-30°C.
- **Immersion (Fluorinert):** 500-1000W, sealed tank.

### 7.4 Mechanical specifications

**Transceiver:**
- Material: FR4 PCB, aluminum/copper heatsink.
- Connectors: PCIe edge (gold), LC/APC (ceramic).
- Weight: 200-400g.

**Remote module:**
- Material: aluminum chassis, SiPh optical backplane, Si/SiN photonic chips.
- Connectors: LC/APC or MPO (ceramic).
- Weight: 2-10 kg (depending on form factor and cooling).
- Form factor: 1U-4U rack or standalone (desktop).

---

## 8. Implementation plan

### Phase 1: Transceiver prototype (6-12 months)
1. **Frozen specification:** this v1.0 document.
2. **FPGA platform:** PCIe 5.0 x8, DDR5, MSI-X (Xilinx/AMD Alveo or Intel Agilex).
3. **E/O-O/E:** eval modules with tunable WDM lasers + PDs.
4. **Firmware:** Command Processor, DMA scatter-gather, queues, module detection.
5. **OpenCL driver (level 1):** Linux KMD, minimal runtime, precompiled kernels (GEMM).

### Phase 2: H3 photonic module (12-24 months)
1. **Optical backplane:** commercial AWG + splitters.
2. **2.5D photonic chips:** MZI tiles + PCM (Sb2S3).
3. **Local control:** FPGA with OMCC, autonomous calibration, telemetry.
4. **Cooling:** cold plate + water.
5. **Integration:** transceiver + fiber + H3 module.

### Phase 3: OpenCL ecosystem (18-30 months)
1. **OpenCL ICD (level 2):** buffers/queues/events, compilation of a subset of ops, host fallback.
2. **OPGPU extensions:** telemetry, calibration, module information.
3. **Tools:** profiler, debugger, documentation.
4. **Certification:** Khronos OpenCL conformance (optional).

### Phase 4: Open standard (24-36 months)
1. **Publish the specification:** this document as an open standard (CC0 1.0).
2. **Registration in organizations:** Khronos, OCP (Open Compute Project), IEEE.
3. **Multi-vendor adoption:** SiPh foundries, transceiver manufacturers, software developers.
4. **Compatibility certification:** "OPGPU Compatible" certification program.

---

## 9. Compatibility with other standards

### 9.1 OpenVINO (complementary)
- **OpenVINO plugin for OPGPU:** translates inference subgraphs (MatMul/Conv/Attention) to OPGPU OpenCL kernels.
- **Advantage:** Intel ecosystem, pre-trained models, AI-specific optimizations.
- **Disadvantage:** tied to inference, not general-purpose compute.

### 9.2 CUDA (interop)
- **CUDA interop via OpenCL:** NVIDIA supports OpenCL-CUDA interop (shared buffers).
- **Advantage:** mature NVIDIA ecosystem, many existing CUDA applications.
- **Disadvantage:** tied to NVIDIA hardware, not an open standard.

### 9.3 SYCL (future alternative)
- **SYCL (Khronos):** C++ standard for heterogeneous accelerators (based on OpenCL).
- **Advantage:** more modern, higher-level abstraction, multi-backend support (OpenCL, CUDA, HIP).
- **Disadvantage:** adoption still limited vs OpenCL.

**Recommendation:** OpenCL 3.0 base + OPGPU extensions, with a bridge to OpenVINO for AI and SYCL as a future evolution.

---

## 10. Intellectual property and public domain

### 10.1 CC0 1.0 intent
This specification is published with public-domain intent (CC0 1.0) to:
- Ease broad adoption without license barriers.
- Make third-party registration harder (defensive disclosure).
- Allow any manufacturer to implement compatible transceivers/modules.

### 10.2 Patents
- **No FTO guarantees:** the disclosure does not guarantee freedom to operate against third-party patents.
- **Recommended FTO search:** before commercial fabrication, run a patent search on PCIe, WDM, photonic PCM, MZI weight banks.
- **Defensive publication:** this specification creates prior art to make future patents on the concepts described here harder.

### 10.3 Trademarks
- "PCIe", "PCI Express" are trademarks of PCI-SIG (nominative use).
- "OpenCL" is a trademark of the Khronos Group (nominative use).
- "OpenVINO" is a trademark of Intel (nominative use).
- "OPGPU" is the project name (no trademark registration intended).

---

## 11. References and resources

### 11.1 Related standards
- **PCIe 5.0:** PCI-SIG, "PCI Express Base Specification Revision 5.0", 2019.
- **OpenCL 3.0:** Khronos Group, "OpenCL Specification", 2020.
- **WDM:** ITU-T G.694.1, "Spectral grids for WDM applications", 2020.
- **Optical fiber:** IEC 60793-2-50, "Optical fibres - Part 2-50: Product specifications - Class B single-mode fibres", 2019.

### 11.2 Reference implementations
- **Transceiver:** Xilinx/AMD Alveo U50 (PCIe 5.0, OpenCL), Intel Agilex FPGA Development Kit.
- **Photonic module:** AIM Photonics (SiPh foundry), TowerSemi (SiPh + PCM).
- **Tools:** Lumerical FDTD (optics), COMSOL (thermal), Vivado/Quartus (FPGA).

### 11.3 OPGPU project documentation
- Repository: https://github.com/Eremosisima/multilambda-voxel-sim
- Strategy specifications: `hardware/current-strategies-schematics-and-instructions.md`
- Risk analysis: `ANALISIS_RIESGOS_POR_ESTRATEGIA.md`
- Disaggregated architecture: `ARQUITECTURA_DISAGGREGATED.md`

---

*Conceptual specification; it is not legal advice, nor a fabrication-ready design, nor a performance/FTO guarantee. Published with public-domain intent (CC0 1.0) as a defensive disclosure.*
