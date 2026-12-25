# PCIe compatibility electronics — OPGPU (OpenCL and OpenVINO)

> **Status:** Conceptual reference design (v0.9-disaggregated). Defines the edge electronics that make the OPGPU photonic plane compatible with a host over **PCIe** and expose it as an accelerator for **OpenCL** and (where possible) **OpenVINO**.
> **Strategic change v0.9:** disaggregated architecture. The PCIe transceiver is now a compact device (low-profile card or SFF module) that only does E/O-O/E transduction. The photonic compute module resides in a remote module connected by optical fiber with liquid cooling.
> **Public domain (stated goal):** schematics and instructions for free use by everyone, published as **prior art/defensive disclosure** to make registered ownership by third parties harder (see `PUBLIC_DOMAIN_DEDICATION.md`; effective CC0 1.0 dedication subject to adjustments by rights holders; no absolute guarantee).
> **Notice:** not an electrical/mechanical design ready for fabrication or certification (PCIe, EMC, safety). Requires SI/PI, thermal validation, firmware/software, and formal testing. PCIe, OpenCL, and OpenVINO are nominative trademarks/names; real conformity/compatibility depends on the implementation, CTS/conformance, and the supported driver/plugin ecosystem.
> **Licenses (current in this version):** CERN-OHL-S v2 (hardware), Apache-2.0 (firmware/software), CC BY-SA 4.0 (documentation) — see the transition plan to the public domain.

## 1. Objectives and scope

- **Physical transport/compatibility:** robust PCIe endpoint (Gen4 x8/x16 target, with a Gen3 option for the prototype) with DMA, MSI/MSI-X, and MMIO BARs.
- **Domain bridge:** conversion and timing between the electrical domain (host/PCIe) and the photonic domain (E/O, O/E, microsequencer, OMCC).
- **OpenCL model:** expose platform/device, command queues, hierarchical memory (mapped to M0–M3), events/IRQ, and kernel execution (optical microprograms) through the runtime/driver.
- **OpenVINO path:** enable network execution (inference) through an **OpenVINO plugin/device** that relies on the accelerator driver/runtime (directly or through the OpenCL backend), subject to operator coverage and precision.
- **Modularity:** stable interface to the interchangeable photonic module (H3/G2/G3/H1/H4, etc.).

## 2. Edge electronics architecture (block schematic) — v0.9 disaggregated

**v0.9 change:** the photonic module is no longer on the PCIe card. It resides in a remote module connected by optical fiber with liquid cooling. The PCIe transceiver is compact (low-profile or SFF).

```text
                                   HOST (CPU + RAM)
                                          |
                               PCIe x8/x16 (Gen3/4/5 target)
                                          |
+-----------------------------------------v------------------------------------------+
|  PCIe-to-Optical TRANSCEIVER (compact low-profile card or SFF module)              |
|  Form factor: <150 mm length, 25-75W                                               |
|                                                                                    |
|  [PCIe edge connector] -> [Retimers/Redrivers (if applicable)] -> [PCIe PHY/SerDes]|
|                                                                     |              |
|                                                          [PCIe Controller/EP]      |
|                                                                     | (AXI/IF)     |
|  [Flash/QSPI boot]   [DDR4/DDR5 (staging 4-16 GB)]  [CLK/PLL]  [T/V/I sensors]     |
|         \                 |           |               |             /               |
|          \                v           v               v            /                |
|           +------> [Control SoC: FPGA/ASIC (+MCU) ] <---------+                   |
|                     |  - DMA engines (SG)         |                                |
|                     |  - Command Processor (CP)   |  BAR0 CSRs/MMIO, MSI/MSI-X      |
|                     |  - Scheduler/queues         |  (BAR1 staging apertures, opt)  |
|                     |  - Telemetry/monitoring     |  (BAR2 fast doorbells, opt)     |
|                     +----+-----------+------------+                                |
|                          |           |            |                                 |
|                    [Micro-     [TX E/O:     [RX O/E:                                |
|                     sequencer]   DAC/drv +    PD/TIA/ADC                            |
|                          |      WDM lasers +     + CDR/sync]                       |
|                          |      modulators]      ^                                 |
|                          |           |            |                                 |
+--------------------------|-----------|------------|---------------------------------+
                           |           |            |      (lenses/GRIN, ±5 µm)
                           |     [Single-mode fiber 0.5-5 m]
                           |     Latency: ~10 ns/m (round trip)
                           |     Loss: <0.01 dB/m + connectors (0.2-0.5 dB each)
                           v
+------------------------------------------------------------------------------------+
|  REMOTE PHOTONIC MODULE (rack/standalone, liquid cooling)                          |
|  Form factor: 1U-4U rack or standalone, 100-500W                                   |
|                                                                                    |
|  [Optical backplane: WDM MUX/DEMUX, splitters, couplers]                           |
|      | distributes λs (data) and λc (control: 365/450/520/650/800)                 |
|      v                                                                             |
|  [2.5D/3D photonic chips: MZI, PCM, EO, resonator tiles]                          |
|      |  - M0: MZI/crossbar (compute)                                               |
|      |  - M1: PCM (NV weights, Sb2S3)                                              |
|      |  - M2: VO2 (volatile buffer)                                                |
|      |  - M3: azobenzene/spiropyran (trim/mask)                                    |
|      v                                                                             |
|  [Autonomous local control: FPGA/MCU]                                              |
|      |  - OMCC: thermal scheduling, wear-leveling, remapping                       |
|      |  - Closed-loop calibration (thermal, EO, PCM actuators)                    |
|      |  - Telemetry: reports T, optical power, BER proxy every N ms               |
|      v                                                                             |
|  [Cooling: cold plate + Fluorinert or forced air]                                 |
+------------------------------------------------------------------------------------+
  Transceiver power: 12V/3.3V slot + POL -> rails (FPGA/core, SerDes, lasers)
  Remote module power: external 12V/48V supply -> rails (TEC, heaters, FPGA)
  Transceiver thermal: passive/active heatsink (25-75W)
  Remote module thermal: cold plate + liquid or forced air (100-500W)
```

### 2.1 Implementation options (prototype to product)

**PCIe transceiver:**

| Block | Prototype (fast) | Integration (efficiency/cost) | Notes |
|---|---|---|---|
| PCIe + control | FPGA with PCIe hard IP (e.g. Xilinx/AMD UltraScale+ family, Intel Agilex; nominative use) + soft DMA/CP | ASIC/SoC with PCIe EP + fixed accelerators | Prototype prioritizes flexibility of microsequences/protocols |
| Staging memory | DDR4 SODIMM/on-board (4-16 GB) | DDR5/HBM2e on-package (depending on cost) | Buffers, queues, firmware, calibration tables |
| Host MCU (optional) | MCU for bring-up/management | Integrated in SoC | Monitoring, secure boot, updates |
| E/O-O/E | Eval modules + external photonics | PIC + integrated/co-packaged drivers | Depends on the candidate (H3/G2/G3/H1/H4) |
| Fiber interface | LC/APC connectors + lenses/GRIN | Multichannel MPO + passive alignment | ±5 µm margin with lenses/GRIN |

**Remote photonic module:**

| Block | Prototype (fast) | Integration (efficiency/cost) | Notes |
|---|---|---|---|
| Optical backplane | Commercial AWG + splitters | Custom PIC (SiPh) | WDM MUX/DEMUX, λs distribution |
| Photonic chips | Eval modules (MZI, PCM) | Custom 2.5D PIC (SiPh + PCM) | MZI tiles + PCM/EO/VO2/trim cells |
| Local control | Eval FPGA (Xilinx/Intel) | Integrated ASIC/SoC | OMCC, autonomous calibration, telemetry |
| Cooling | Commercial cold plate + water | Custom cold plate + Fluorinert | 100-500W, PCM duty cycle 0.5-1.0 |

## 3. PCIe interface, BAR/MMIO, and command flow

### 3.1 PCIe configuration (target)
- **EP** with **scatter-gather DMA** support, **MSI/MSI-X** (multiple vectors: queues, errors, telemetry), **optional ACS/ATS** (future SVM), **optional SR-IOV** (future multi-context).
- **Link:** start at Gen3/Gen4 x8 for bring-up; scale to Gen4/Gen5 x16 according to SI margin and BW need.
- **Resets/errors:** FLR, AER handling, timeouts, and recovery; telemetry exposed through CSRs.

### 3.2 BAR/CSR map (reference contract)

| Region | Size (ref.) | Content |
|---|---:|---|
| **BAR0 (MMIO, 64-bit)** | 64 KB–1 MB | ID/capabilities, FW version, state/link, reset/power control, queue **doorbells**, head-tail pointers or AQL-like indices, MSI-X table/PBA or pointers, clock/thermal control, logs/telemetry, OMCC register window |
| **BAR1 (aperture, 64-bit, opt.)** | configurable | Window to M0–M3/diagnostic regions through sliding windows (not full direct mapping), debug/calibration access |
| **BAR2 (fast doorbells, opt.)** | 4–64 KB | Low-latency submit registers for small kernels/micro-batches |

**Minimum CSRs (example):**
- `DEV_ID`, `FW_VER`, `CAP0` (number of queues, number of CUs/tiles, BW, GPU/NPU/TPU modes, M0–M3 sizes, supported precision)
- `STATUS`, `ERR_*`, `TEMP_*`, `POWER_*`
- Per queue `q`: `Q_BASE_LO/HI`, `Q_SIZE`, `Q_HEAD`, `Q_TAIL`, `Q_DOORBELL`, `Q_CTRL`
- `OMCC_CMD/STS`, `CALIB_*`, `RAS_*` (wear/ECC counters, verification status)

### 3.3 Queue and command model (OpenCL-compatible)
- **Ring buffer**-type queues in host memory with descriptors for: DMA transfer (H2D/D2H), weight load/update (M1), route/mask configuration (M0/M3), kernel launch, barrier/event, calibration.
- **Flow:** runtime writes descriptor + buffer → MMIO doorbell → CP/OMCC fetch DMA → translates to optical microsequences/timing → execution in the photonic plane → O/E + result/completion write → **MSI-X/event**.
- **Synchronization:** events and fences mapped to commit points (end of PCM write/volatile state and end of O/E readout) for explicit coherence.

## 4. Signal chain and E/O-O/E conversion — v0.9 disaggregated

**v0.9 change:** the chain now includes optical fiber between the transceiver and the remote module.

```text
Host data (tensors/activations)
   -> [DMA in + formatting/tiling CP] -> [frame queues in staging DDR]
   -> [TX: serializer + DAC/driver] -> [WDM modulators/λs]
   -> [Lenses/GRIN ±5 µm] -> [Single-mode fiber 0.5-5 m]
      Latency: ~10 ns/m (round trip)
      Loss: <0.01 dB/m + connectors (0.2-0.5 dB each)
   -> [MUX/DEMUX in remote module]
   -> [Photonic core: M0-M3, MZI/PCM/EO tiles]
   -> [PD in remote module] -> [TIA] -> [ADC/CDR]
   -> [Return fiber 0.5-5 m]
   -> [Lenses/GRIN ±5 µm in transceiver]
   -> [PD in transceiver] -> [TIA] -> [ADC/CDR]
   -> [deframing + optional verification/CRC]
   -> [DMA out + completion/event] -> host

Control: [microsequencer in transceiver] -> laser/pulse drivers (650, 800, 365/450/520, EO/thermal)
                              -> [λc control fiber] -> [actuators in remote module]
                              -> [local loop in remote module for autonomous calibration]
```

**Updated design considerations:**
- **Clock/timing:** PLL/common reference clock for PCIe, DMA, microsequencer, and ADC in the transceiver. The remote module has its own clock for local control. Synchronization via PTP/SyncE or asynchronous design with buffers.
- **Link budget:** optical power, IL per element/coupling (includes fiber and connectors), RX sensitivity, WDM margins; power/BER proxy telemetry. Total IL increased by ~0.4-2 dB for connectors/fiber vs the integrated architecture.
- **Integrity:** CRC on edge frames, post-write verification readout (PCM/photochemicals), RAS counters.
- **Domain isolation:** optical/thermal faults in the remote module must not hang PCIe; watchdog, tile/cell quarantining, and error reports.
- **Autonomous local control:** the remote module runs OMCC, closed-loop calibration, and telemetry without host intervention (reduces control latency).

## 5. Power, thermal, and SI/PI (electronics feasibility) — v0.9 disaggregated

**v0.9 change:** the PCIe transceiver has much lower thermal requirements (25-75W vs a full card). The remote module handles the photonic compute dissipation (100-500W) with liquid cooling.

| Domain | Key requirements | Reference implementation |
|---|---|---|
| **Transceiver power** | Rails for FPGA/SoC, SerDes, DDR, WDM lasers, E/O drivers | 12V/3.3V from slot/aux → POL (buck/LDO), sequenced, I/V telemetry, OCP/OVP protection. Total: 25-75W. |
| **Remote module power** | Rails for control FPGA/MCU, thermal actuators, PCM/EO drivers, TEC | External 12V/48V supply → POL. Total: 100-500W depending on PCM duty cycle and cooling. |
| **SI (PCIe/DDR/SerDes)** | Controlled impedance, loss, return path, crosstalk | Controlled stackup, differential routing, backdrill/HDI vias as needed for speed, retimers if margin is low, validation with SI simulation |
| **PI** | Noise and transients (drivers/lasers, switching) | Solid plane, hierarchical decoupling, PDN target impedance, separation of sensitive domains |
| **Transceiver thermal** | FPGA/SerDes/driver dissipation (25-75W) | Spreader + passive/active heatsink, sensors, fan PWM |
| **Remote module thermal** | Photonic compute dissipation (100-500W), PCM control (~300°C local) | Cold plate + water/Fluorinert, sensors, thermal control loops, **OMCC thermal scheduling** (duty cycle 0.5-1.0 feasible) |
| **Safety** | Laser and local high temperature (PCM ~300°C) | Packaging/laser class, interlocks, firmware limits, temperature sensors |

> The thermal feasibility of the photonic module is no longer the main limiter with liquid cooling. The feasible PCM duty cycle rises from ~0.12 to 0.5-1.0, allowing continuous writing without violating the VO2 margin (68°C).

## 6. Software stack for OpenCL

```text
OpenCL application
   -> [OpenCL ICD Loader]
      -> [OPGPU OpenCL ICD / user driver]
         -> [Compiler backend: OpenCL C/SPIR-V -> optical microprogram + tiling/memory plan]
         -> [Runtime: queues, buffers, events, M0-M3 mapping, synchronization]
            -> [KMD / kernel driver: PCIe BAR/MMIO, DMA, MSI-X, resets, memory]
               -> [Edge CP/OMCC firmware] -> [Photonic plane]
```

**Components to implement (Apache-2.0 recommended for software):**
- **KMD:** PCIe discovery, BAR management, coherent DMA allocation, ISR/MSI-X, power/reset management, ioctl/uAPI interface.
- **Runtime/ICD:** OpenCL objects (platform/device/context/queue/buffer/program/kernel/event), descriptor construction and submission, explicit memory management, and coherence per commit.
- **Compiler (incremental):** ingest SPIR-V/LLVM IR, partition supported ops (GEMM/GEMV/conv→im2col+GEMM, point-to-point, bounded reductions), allocate tiles/M1/M2, generate the microprogram; **fallback** to host/CPU for unsupported kernels.
- **Telemetry/vendor extensions:** temperature queries, M1 wear, effective precision, power/latency profiles.

**Support levels (realistic):**
1. **Level 1 (prototype):** "custom" device with its own API + minimal runtime; precompiled kernels (matmul/conv) can be demonstrated.
2. **Level 2 (functional OpenCL):** ICD that passes the relevant subset of tests (not full CTS at first), explicit memory, quantized/FP16 formats according to analog precision.
3. **Level 3 (conformance):** CTS work, completeness of built-ins and semantics; depends on compiler maturity and precision.

## 7. OpenVINO compatibility (integration path)

OpenVINO runs models (IR: `.xml/.bin`) through a device **plugin** that compiles/runs operators on a backend. For OPGPU, options:

| Option | Description | Feasibility | Effort | Performance |
|---|---|---|---:|---:|
| **A. Native OpenVINO plugin (recommended medium term)** | Implement a plugin that translates supported subgraphs (MatMul/Conv/FullyConnected and inference patterns) to OPGPU microprograms through its own runtime | High if the runtime/driver is stable | High | Best (direct control, fusion/tiling) |
| **B. Through the OpenVINO OpenCL backend** | Use the existing OpenVINO OpenCL plugin pointing at the OPGPU ICD (OpenCL device) | **Conditional**: requires a sufficiently compatible OpenCL ICD and kernels/precisions that the OpenCL plugin generates and the OPGPU compiler supports | Medium | Medium (depends on generality) |
| **C. Heterogeneous (CPU/GPU fallback)** | OPGPU runs supported ops; the rest falls back to CPU or another device through hetero/plugin | High (pragmatic) | Medium | Depends on partition |
| **D. Precompiled network import** | Load already compiled blobs/microprograms for target topologies | High for demos | Low-medium | Good in fixed cases, little flexibility |

**Path recommendation:**
1. **Short term:** (C)+(D) to demonstrate inference (e.g. simple MLP/conv, INT8/FP16) with partition and blobs; validate effective precision and E2E latency.
2. **Medium term:** (B) if OpenCL Level 2 is reached, as a quick bridge; in parallel develop (A) for native operators and quantization.
3. **Key considerations:** OpenVINO assumes the semantics and precision of its backends; the analog nature/noise/drift of OPGPU requires calibrated quantization, verification, and a clear accuracy statement (not bit-exact with CPU/GPU).

## 8. Implementation plan (electronics + software)

1. **Frozen specification (IF v0):** BAR/CSR map, descriptor format, queue/event protocol, photonic module interface (electrical/optical/thermal).
2. **Prototype platform:** FPGA with PCIe + DDR + E/O-O/E mezzanine; link bring-up (LTSSM), DMA loopback, and MSI-X.
3. **Edge firmware:** CP, SG DMA engine, microsequencer, basic OMCC (M0–M3 mapping, thermal scheduling, verification).
4. **KMD + minimal runtime + own API:** end-to-end execution of precompiled microprograms/kernels (GEMM).
5. **OpenCL ICD (Level 1→2):** buffers/queues/events, compilation of a subset of ops, host fallback.
6. **OpenVINO integration (C/D → B/A):** heterogeneous partition and/or plugin, precision/performance validation on target models.
7. **Validation:** SI/PI, thermal, PCIe/DMA stress, numerical precision vs reference, RAS/endurance, laser/thermal safety.
8. **Hardening:** AER/robustness, secure firmware updates, telemetry, and (if applicable) a path to conformance.

## 9. Verification checklist

- [ ] PCIe enumerates, trains to the target width/speed, and passes DMA/stress tests without AER errors.
- [ ] MSI/MSI-X and doorbells operate under load with bounded latency.
- [ ] E2E path: host → DMA → microsequences → E/O → optical compute → O/E → DMA → host works correctly.
- [ ] Thermal control keeps VO₂/sensitive regions < threshold and sequences PCM writes (300 °C) without disturb.
- [ ] Calibration/RAS (verification, counters, managed degradation) are operational.
- [ ] Runtime/ICD runs supported kernels with event/memory coherence.
- [ ] OpenVINO demo (heterogeneous or native) with reported accuracy and latency metrics.

## 10. Internal references

- `hardware/opencl-compatibility.md` (OpenCL/memory/queue mapping)
- `hardware/coprocessor-and-improvements.md` (OMCC)
- `hardware/current-strategies-schematics-and-instructions.md` (strategies/candidates/modules)
- `hardware/schematics-deep-dive.md`, `hardware/open-photonic-gpu-v1-schematic-pcie.md` (edge/system schematics)
- `hardware/manufacturable-dimensions-and-ai-accelerators.md` (thermal/manufacturable dimensions)
- `simulate_opgpu_system.py`, `outputs/opgpu_system_*` (system simulation)
